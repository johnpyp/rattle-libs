"""Reuse the incremental compiler's modules from the pinned source distribution."""

def _sources(ctx):
    sources = {}
    for f in ctx.files.upstream + ctx.files.local:
        if "/src/" in f.short_path:
            sources[f.short_path.split("/src/")[-1]] = f
    for dest in ctx.outputs.outs:
        key = dest.short_path.split("/driver/")[-1]
        ctx.actions.symlink(output = dest, target_file = sources[key])
    return [DefaultInfo(files = depset(ctx.outputs.outs))]

_driver_sources = rule(
    implementation = _sources,
    attrs = {
        "local": attr.label_list(allow_files = [".rt"]),
        "upstream": attr.label(default = "@rattle//compiler/cli/rattle:rattle_files"),
        "outs": attr.output_list(),
    },
)

def driver_sources(name):
    modules = [
        "crates",
        "executable",
        "fresh",
        "incremental",
        "jobs",
        "kept",
        "round",
        "sources",
        "specialized",
        "stamp",
    ]
    _driver_sources(
        name = name,
        local = native.glob(["src/**/*.rt"]),
        outs = ["driver/%s.rt" % m for m in ["main", "bodies", "notes", "config", "build"]] +
               ["driver/build/%s.rt" % m for m in modules],
        tags = ["manual"],
    )
