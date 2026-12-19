# Measure JSON decoding in a model stream

Run the [replay](src/main.rt) locally. It uses synthetic data and needs no model credentials.

```sh
bazelisk run --config=release //lib/json/bench:stream
bazelisk test //lib/json/bench:stream_test
```

The benchmark feeds byte chunks to `rattle_http1::sse::Decoder`, trims each payload, calls `parse_input`, then uses `from_value` twice on the same tree. It reads the routing tag first and the corresponding record second. Only the benchmark depends on HTTP.

The short stream cycles through eight text fragments, including multibyte UTF-8, a newline, quotes and a backslash. Half the events use a nested `content_block_delta` object and half use a flat `response.output_text.delta` object. A heartbeat precedes every 64 events. The long stream uses prose and quoted JSON fragments. The replay includes allocations and drops. It excludes fixture creation, network transport, model inference and downstream event handling.

## Release comparison

The same harness ran against the parsers from `88137b8b4` and the revised parsers on one fixed logical CPU of an AMD Ryzen 9 9955HX. Both builds used Rattle `3237c149` with `o3 = True`. Each launch warmed every operation and reported the median of seven timed batches. Twelve pairs of launches alternated which binary ran first.

Times are median nanoseconds per event across launches. The final column gives the median percentage reduction within each pair. Smaller chunks exercise more calls into the decoder.

| Operation | Chunk bytes | Before | After | Time saved |
| --- | ---: | ---: | ---: | ---: |
| SSE framing and trim | 512 | 198.0 | 39.3 | 80.1% |
| Parse pre-split JSON | | 214.7 | 177.4 | 17.2% |
| Typed reads on prebuilt trees | | 31.9 | 31.8 | 0.3% |
| Short stream, all stages | 512 | 469.3 | 263.5 | 43.7% |
| Short stream, all stages | 16 | 508.2 | 362.0 | 28.8% |
| Short stream, all stages | 1 | 926.4 | 872.0 | 5.9% |
| Long stream, all stages | 4,096 | 10,612.6 | 3,378.7 | 68.2% |

The short stream contains 256 events in 40,532 wire bytes. The long stream contains 32 events in 212,237 bytes. The decoder can scan complete lines directly in a chunk. JSON scans ordinary UTF-8 runs in blocks and reserves an object member with a single key lookup.

A second 12-pair run with the HTTP dependencies from `4d8993d` measured 43.9% less time for the short stream at 512 bytes and 68.3% less for the long stream. Typed reads alone rose from 31.8 to 32.4 ns in that run. Treat this stage as a control. The small, repeated feeds can benefit from warm caches, and timings vary with CPU and system load.
