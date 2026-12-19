# Native library links

Add the library you call to a hosted Rattle crate. The link flags travel with the crate.

```starlark
rattle_library(
    name = "records",
    cc_deps = ["//lib/native:sqlite3"],
    proved = False,
    deps = ["@rattle//library/std"],
)
```

Normal builds use the host development libraries. `--define=rattle_link=soname` selects versioned Linux shared objects for machines with only the runtime packages installed. The TLS target brings libcrypto with it.

| Target | Linux runtime |
| --- | --- |
| `crypto` | `libcrypto.so.3` |
| `ssl` | `libssl.so.3` and `libcrypto.so.3` |
| `sqlite3` | `libsqlite3.so.0` |
| `pq` | `libpq.so.5` |
| `pcre2_8` | `libpcre2-8.so.0` |
| `gcrypt` | `libgcrypt.so.20` |

## Caveats / Unsupported

These Bazel targets describe linking only. The build machine still needs headers for any C sources, and the runtime host must supply the selected shared libraries. The versioned names target Linux ELF systems.
