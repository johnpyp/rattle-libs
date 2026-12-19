# rattle_otel

Record a span, a counter and a log in memory. This program starts a local
worker and requires no collector or environment configuration.

```rattle
#![dialect(Rust)]
use rattle_otel::{Memory, Signal, Telemetry, counter, info, span};
use std::time::Duration;

fn main() -> Result<(), String> {
    let sink = Memory::default();
    let otel = Telemetry::service("shop").export(sink.clone())?;
    let inventory = otel.scope("shop.inventory");
    inventory.in_scope(|| {
        span!("read stock", warehouse = "east").in_scope(|| {
            counter!("stock.reads", 1, source = "cache");
            info!("Stock checked", count = 12);
        });
    });
    let stats = otel.shutdown(Duration::from_secs(3))?;
    assert_eq!(stats.exported, 3);
    let batches = sink.take();
    assert!(batches.iter().any(|b| b.signal == Signal::Traces));
    Ok(())
}
```

Add `//lib/otel:rattle_otel` and `@rattle//library/std` to your target's
dependencies. Set `cc_deps = []` and `proved = False` on the hosted binary.
The [TLS client](../tls/README.md) is linked even when you choose a local sink.

A scope names the instrumentation that emits each record. `scope.in_scope`
selects it on one thread and restores the previous selection on return.
A span closes on drop or `finish()`. End spans before requesting shutdown.
The memory sink's `take()` drains batches, each with a signal, record count
and OTLP JSON body. The [console example](examples/src/main.rt) prints
the envelopes for a synthetic request.

## Forward trace context through HTTP

Read the incoming parent from ordered header pairs. Inject the outbound
client span into a fresh header list. The trace continues across the service
boundary, and each call has its own span ID. This example uses a synthetic
request and sends no network traffic.

```rattle
#![dialect(Rust)]
use rattle_otel::{Context, Kind, Memory, Telemetry};
use std::time::Duration;

fn main() -> Result<(), String> {
    let headers = [
        ("traceparent", "00-0123456789abcdef0123456789abcdef-0123456789abcdef-01"),
        ("tracestate", "shop=east"),
    ];
    let parent = Context::from_headers(&headers).ok_or("Expected one valid traceparent.")?;
    let otel = Telemetry::service("proxy").export(Memory::default())?;
    let scope = otel.scope("http");
    let request = scope.start("GET /stock", Kind::Server, Some(&parent));
    let outbound = request.in_scope(|| {
        let call = scope.start("read inventory", Kind::Client, Context::current().as_ref());
        let mut fields = Vec::new();
        if let Some(child) = call.context() {
            child.inject_headers(&mut fields);
        }
        fields
    });
    request.finish();
    otel.shutdown(Duration::from_secs(3))?;
    let forwarded = Context::from_headers(&outbound).ok_or("Missing outgoing trace.")?;
    assert_eq!(forwarded.trace_id(), parent.trace_id());
    assert_ne!(forwarded.span_id(), parent.span_id());
    assert_eq!(forwarded.tracestate(), "shop=east");
    Ok(())
}
```

For a real client, send the request inside `call.in_scope` so the span
measures the entire call. For a server that accepts untraced requests, pass
`Context::from_headers(&headers).as_ref()` directly to `scope.start`. A missing
or ambiguous parent then starts a new trace.

## Record work on another thread

Install a process default for application code. Capture the active span
before spawning a worker. Keep the guard alive until work finishes and call
`shutdown` separately to drain the pipeline.

```rattle
#![dialect(Rust)]
use rattle_otel::{Telemetry, capture, counter, info, span};
use std::time::Duration;

fn check_stock() {
    counter!("stock.reads", 1, source = "cache");
    info!("Stock checked", count = 12);
}

fn main() -> Result<(), String> {
    let otel = Telemetry::from_env("shop")?;
    let guard = otel.scope("shop.inventory").install();
    let result = span!("request").in_scope(|| {
        std::thread::spawn(capture().wrap(check_stock)).join()
    });
    drop(guard);
    let stats = otel.shutdown(Duration::from_secs(3))?;
    result.map_err(|_| "Inventory worker failed.")?;
    if stats.dropped + stats.rejected + stats.failed + stats.invalid > 0 {
        eprintln!("Some inventory telemetry was lost.");
    }
    Ok(())
}
```

`from_env` is off by default. Choose `OTEL_TRACES_EXPORTER=console` to see
spans locally. Set `OTEL_EXPORTER_OTLP_ENDPOINT=http://127.0.0.1:4318`
for a local collector. The newest live installation supplies the process
default. A captured snapshot preserves its own scope and parent until used.

Macros include `info!`, `warn!`, `counter!`, `gauge!`, `histogram!` and
`timer!`. Name fields with `count = n` or `"http.response.status_code": code`.
Disabled calls skip field evaluation. Keep credentials and private diagnostics
out of fields. The [guide](guide.md) covers explicit handles, exporters,
configuration and capacity limits.

```sh
bazelisk run //lib/otel/examples:otel_demo
bazelisk test //lib/otel/...
bazelisk run //lib/otel/examples:otel_bench
```

## Caveats / Unsupported

- `install()` shares only the recorder. Thread-local overrides and trace parents do not follow spawned work automatically. Call `capture()` before queuing a job. A snapshot keeps its original recorder and parent ID even if the process default changes.
- `span!("lookup")` creates a span. Use `span.in_scope(run)` to enter it. A snapshot does not keep the span open. Attach events directly with `event!(span, "cache.hit")` before the span ends.
- HTTP propagation covers `traceparent` and `tracestate` only. W3C baggage is unsupported.
- The built-in exporter sends uncompressed OTLP/HTTP JSON. gRPC and binary Protobuf are unsupported. Use HTTPS outside loopback.
- The worker exports only changed metric series. Sums and histograms are cumulative. Each pipeline tracks up to 512 instruments. The default limit of 2,000 series per instrument includes one overflow series.
- The in-memory queue drops new records at 2,048 records or an estimated 8 MiB by default. Dropping the installation guard does not wait for export. Call `shutdown(timeout)` before exiting and check `stats()` for losses. There is no durable spool.
