# Exporting OpenTelemetry data

[Quick start](README.md)

## Bind a recorder

`scope.install()` sets a process default without sharing a trace parent. The newest live installation wins. Dropping a guard removes just its installation, even out of order or on another thread. Shut down the pipeline separately.

`scope.in_scope(run)` overrides the recorder on this thread and keeps the current trace. `span.in_scope(run)` binds both. A nested call restores the previous state on return, including a returned error. Use `Scope::default().in_scope(run)` to suppress ambient recording. Exporter workers do this automatically to avoid feedback. Rattle aborts on panic, so a panic can bypass cleanup and lose pending data.

Capture the pair before queuing work. A snapshot keeps the chosen scope even if the process default changes. It holds a parent identity without keeping a span open.

```rattle
use rattle_otel::{Snapshot, capture, info};

fn enqueue() -> Snapshot {
    capture()
}

fn process(job: &Snapshot) {
    job.in_scope(|| info!("Job received"));
}
```

Reuse or clone the snapshot, or consume it with `capture().wrap(work)` for a one-shot job. `Snapshot::new(scope, None)` clears any worker trace. `Snapshot::default()` clears both recorder and trace. `Context::in_scope` changes just the trace.

## Record explicitly

`Scope::current()` returns the effective recorder. You can still use a named scope directly. For example, `let reads = shop.counter("stock.reads")` creates a reusable handle for `reads.increment()` or `measure!(reads, 1, source = "cache")`. The bare `counter!("stock.reads")` increments by one. `up_down_counter!` accepts signed changes and `timer!` records seconds.

Log with `trace!`, `debug!`, `info!`, `warn!`, `error!` or `fatal!`. The default minimum is Info. To target an open span, use `event!(span, "cache.hit", fresh = true)` or `log!(span, Level::Info, "Found")`. For dynamic keys use `Fields::new().with(key, value)`. Invalid labels reject a metric measurement to prevent merging unrelated series.

## Propagate context

```rattle
use rattle_otel::{Context, Kind, Scope};

fn forward<T>(scope: &Scope, headers: &[(String, String)], send: impl FnOnce(&[(String, String)]) -> T) -> T {
    let parent = Context::from_headers(headers);
    let server = scope.start("GET /stock", Kind::Server, parent.as_ref());
    server.in_scope(|| {
        let call = scope.start("lookup", Kind::Client, Context::current().as_ref());
        let mut outbound = Vec::new();
        if let Some(context) = call.context() {
            context.inject_headers(&mut outbound);
        }
        call.in_scope(|| send(&outbound))
    })
}
```

Pass the incoming HTTP fields and a function that sends the outbound request. Both spans stay open until that function returns. `Context::from_headers` accepts string pairs, including `request.headers.fields()` from `rattle_http`. It matches field names case-insensitively, rejects ambiguous parents and joins repeated [W3C tracestate fields](https://www.w3.org/TR/trace-context-2/#tracestate-header-field-values) in order. `inject_headers` replaces existing trace fields, including stale vendor state. For custom carriers use `Context::extract(parent, state)` and `context.inject(put)`.

`scope.span(name)` inherits the current context. `scope.start(name, kind, None)` starts a separate root. By default children inherit their parent's sampling decision. Unsampled spans still propagate a child ID. When tracing is disabled, the [non-recording span](https://opentelemetry.io/docs/specs/otel/trace/api/#behavior-of-the-api-in-the-absence-of-an-installed-sdk) carries its parent unchanged. This keeps logs correlated and lets a gateway forward traces without an exporter.

The current context is local to one thread. Pass `span.context()` across a worker boundary and call `context.in_scope(|| ...)` there. Use `span.link(&other, fields!{})` for related work with a different parent.

## Choose a sink

```rattle
use rattle_otel::{Memory, Telemetry};
use std::time::Duration;

fn check() -> Result<(), String> {
    let sink = Memory::default();
    let otel = Telemetry::service("test").export(sink.clone())?;
    otel.scope("test").counter("requests").increment();
    let stats = otel.shutdown(Duration::from_secs(2))?;
    assert_eq!(stats.exported, 1);
    assert_eq!(sink.take().len(), 1);
    Ok(())
}
```

Use `Console` to write one envelope per stdout line. For a collector, pass `Otlp::http("http://127.0.0.1:4318")?` to `export`. Only loopback addresses accept plain HTTP. Use HTTPS elsewhere. The [shared client](../http/) verifies certificates and follows no redirects. Set a header with `.header("Authorization", token)?`. Implement `Exporter` to receive a `Batch` and return a `Delivery` decision.

`Telemetry::from_env` is **off by default**. `Telemetry::configure` accepts the same settings through a lookup function.

| Setting | Behavior |
| --- | --- |
| `OTEL_EXPORTER_OTLP_ENDPOINT` | Enable OTLP and append `/v1/traces`, `/v1/logs` or `/v1/metrics` to this base. |
| `OTEL_EXPORTER_OTLP_HEADERS`, `OTEL_EXPORTER_OTLP_TIMEOUT` | Comma-separated `key=value` pairs with percent-encoded values, and a timeout in milliseconds. |
| `OTEL_EXPORTER_OTLP_TRACES_ENDPOINT` | Exact URL for traces. `LOGS` and `METRICS` work too. Each signal can override its headers and timeout. Only uncompressed `http/json` is supported. |
| `OTEL_TRACES_EXPORTER`, `OTEL_LOGS_EXPORTER`, `OTEL_METRICS_EXPORTER` | Select `console`, `otlp` or `none` individually. Explicit `otlp` without an endpoint uses loopback port 4318. |
| `OTEL_TRACES_SAMPLER`, `OTEL_TRACES_SAMPLER_ARG` | Choose `always_on`, `always_off` or `traceidratio`, optionally prefixed with `parentbased_`. Ratios run from 0 to 1. |
| `OTEL_SERVICE_NAME`, `OTEL_RESOURCE_ATTRIBUTES` | Override the service name or add comma-separated resource attributes. |
| `OTEL_SDK_DISABLED=true` | Disable all signals. |

## Bound work

The first queue limit reached drops new records. The first batch limit reached triggers export. The queue tracks estimated memory. The exporter measures the final JSON and splits at whole records or metric points. An individual record that cannot fit counts as dropped.

| Builder method | Default | Accepted range |
| --- | --- | --- |
| `queue_capacity` | 2048 records | 1–65536 |
| `queue_bytes` | 8 MiB | 1 KiB–256 MiB |
| `batch_size` | 256 records | 1–4096 |
| `batch_bytes` | 1 MiB | 512 bytes–4 MiB |
| `flush_every` | 5 seconds | 1 millisecond–1 hour |
| `retry_limit` | 3 retries | 0–8 |
| `series_limit` | 2000 series per instrument | 1–65536 |

`OTEL_BSP_MAX_QUEUE_SIZE`, `OTEL_BSP_MAX_EXPORT_BATCH_SIZE` and `OTEL_BSP_SCHEDULE_DELAY` configure the shared queue, batch count and flush interval in milliseconds. Each set of attributes accepts up to 128 keys and 32 KiB of values and keys, with at most 8 KiB per value.

Counters and up/down counters accumulate signed 64-bit sums. `gauge(name).set(value, fields)` keeps the latest finite value. Histograms accept nonnegative measurements and use [inclusive upper bounds](https://opentelemetry.io/docs/specs/otel/metrics/data-model/#histogram). Use `timer(name)` for durations in seconds. Change histogram boundaries with `.bounds(&[0.001, 0.01, 0.1, 1.0])?`.

Only changed series export, with cumulative totals and the latest sampled exemplar. The worker tracks at most 512 instruments. `series_limit` defaults to 2000 per instrument including one overflow series.

`flush(timeout)` waits for earlier records. `shutdown(timeout)` also stops recording for all clones. Call it before the host exits. A timeout leaves the worker draining. Inspect `stats()` for dropped, invalid, overflowed, rejected and failed records. The worker retries the same body up to three times on transport failures or HTTP 429, 502, 503 and 504. It honors `Retry-After` up to 30 seconds and abandons longer waits. A partial success counts rejected records and never triggers replay.
