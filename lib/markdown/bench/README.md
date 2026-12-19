# Measure Markdown parsing and live layout

```sh
bazelisk run //lib/markdown/bench:throughput -- 0 32 7
bazelisk run //lib/markdown/bench:throughput -- 131072 1 3 fence line prose
```

The arguments are document bytes, chunk bytes, measured rounds and an optional list of workloads. Zero for the first argument runs 4 KiB, 64 KiB and 512 KiB. The [benchmark](src/main.rt) builds at `-O3`, warms each operation once, reports the median elapsed nanoseconds and checks both final events and final ANSI text against fresh batch output outside the timed region.

| CSV column | Measured operation |
|---|---|
| `parse_ns` | Parse a complete string into an owned document |
| `ansi_ns` | Lay out an already parsed document and format ANSI text at 96 columns |
| `stream_ns` | Push raw chunks into the parser, then finish |
| `live_ns` | Push into the incremental renderer, visit changed row spans after each push and finish |

The live measurement includes parsing and layout. It excludes terminal I/O, screen diffing and formatting the whole accumulated answer after each chunk. `changed_rows` counts the suffix of the screen invalidated by each update, including final reconciliation. See [work counters](../guide.md#how-much-gets-reparsed) for byte accounting.

## One local run

These are milliseconds per document on a shared Ryzen 7 7800X3D running Rattle `3237c149` with 32-byte chunks and seven measured rounds. Timings depend on machine load and compiler version. Repeated synthetic text makes the measurements reproducible and can favor CPU caches.

| Workload | 512 KiB batch parse | 512 KiB ANSI | 512 KiB stream parse | 4 KiB live | 64 KiB live | 512 KiB live |
|---|---:|---:|---:|---:|---:|---:|
| Mixed chat | 5.52 | 13.14 | 10.18 | 0.24 | 3.87 | 40.46 |
| Plain sentence repeated | 0.077 | 1.47 | 0.87 | 0.070 | 1.12 | 9.11 |
| Open Rust fence | 0.36 | 11.51 | 1.09 | 0.18 | 3.04 | 28.42 |
| One huge unfinished code line | 0.035 | 10.79 | 0.38 | 0.26 | 4.32 | 34.99 |
| Fence in a quote and list | 0.36 | 10.08 | 1.87 | 0.23 | 3.78 | 29.67 |
| One rich paragraph | 2.50 | 2.79 | 26.13 | 0.49 | 7.99 | 64.61 |
| Multiline prose | 0.44 | 1.81 | 15.70 | 0.30 | 5.14 | 42.65 |
| Task list | 6.17 | 6.28 | 14.42 | 0.24 | 3.83 | 30.66 |
| Late reference definition | 6.98 | 3.25 | 9.27 | 0.12 | 1.91 | 16.06 |
| Three-column table | 4.39 | 17.77 | 8.09 | 0.37 | 5.11 | 41.88 |

The reference case appends a 17-byte definition after the requested size. All other sizes in this run are exact.

The unfinished code line used 24 preview bytes at each size. Of 524,288 bytes, 524,256 used the direct extension path, and none entered the inline parser. For the 512 KiB mixed chat, the parser examined 641,447 inline bytes including all provisional updates. The 512 KiB table invalidated 80,927 rows across 16,384 pushes and EOF. The table keeps stable column widths after the first few rows. A new widest cell can require a full table layout.
