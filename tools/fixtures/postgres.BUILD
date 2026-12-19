package(default_visibility = ["//visibility:public"])

exports_files(["usr/lib/postgresql/17/bin/initdb"])

filegroup(
    name = "runtime",
    srcs = [
        "usr/lib/postgresql/17/bin/pg_ctl",
        "usr/lib/postgresql/17/bin/postgres",
        "usr/lib/postgresql/17/bin/psql",
    ] + glob([
        "usr/lib/postgresql/17/lib/*.so",
        "usr/share/postgresql/17/*.*",
        "usr/share/postgresql/17/extension/plpgsql*",
        "usr/share/postgresql/17/timezonesets/**",
        "usr/share/postgresql/17/tsearch_data/**",
    ]),
)
