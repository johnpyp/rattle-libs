"""Derive the compiler session's crate graph directly from the application's Bazel graph."""

load("@rattle//bazel:rules.bzl", "CrateInfo")

_Graph = provider(fields = ["libraries", "files", "sources", "name"])

def _collect(target, ctx):
    crate = target[CrateInfo]
    name = ctx.label.name.partition(".")[0]
    below = [dep[_Graph] for dep in ctx.rule.attr.deps]
    if ctx.label.repo_name:
        if ctx.label.repo_name != Label("@rattle//library/std").repo_name or not ctx.label.package.startswith("library/"):
            fail("Only the Rattle standard library can be precompiled in this session: %s" % ctx.label)
        files = depset([crate.interface, crate.codegen_interface], transitive = [crate.exports, crate.dev_objects])
        return [_Graph(
            name = name,
            files = depset(transitive = [files] + [dep.files for dep in below]),
            libraries = depset([(name, crate.interface)], transitive = [dep.libraries for dep in below], order = "postorder"),
            sources = depset(),
        )]
    source = (name, ctx.rule.file.root, "".join(["," + dep.name for dep in below]))
    return [_Graph(
        name = name,
        files = depset([ctx.rule.file.root] + ctx.rule.files.srcs, transitive = [dep.files for dep in below]),
        libraries = depset(transitive = [dep.libraries for dep in below], order = "postorder"),
        sources = depset([source], transitive = [dep.sources for dep in below], order = "postorder"),
    )]

_graph = aspect(implementation = _collect, attr_aspects = ["deps"])

def _quote(word):
    return "'%s'" % word.replace("'", "'\\''")

def _argument(name, root, deps = ""):
    # Editable roots must stay relative to BUILD_WORKSPACE_DIRECTORY.
    # Bazel outputs (including generated Rattle) exist only in runfiles.
    base = "" if root.is_source else '"$runfiles/"'
    return _quote(name + "=") + base + _quote(root.short_path + deps)

def _session(ctx):
    graph = ctx.attr.crate[_Graph]
    libraries = graph.libraries.to_list()
    tools = [ctx.executable.driver, ctx.executable._linker]
    if ctx.executable.image:
        tools.append(ctx.executable.image)
    crates = [_argument(name, root) for name, root in libraries]
    crates += [_argument(name, root, deps) for name, root, deps in graph.sources.to_list()]
    program = ctx.actions.declare_file(ctx.label.name)
    ctx.actions.expand_template(
        template = ctx.file._template,
        output = program,
        is_executable = True,
        substitutions = {
            "@DRIVER@": ctx.executable.driver.short_path,
            "@IMAGE@": ctx.executable.image.short_path if ctx.executable.image else "",
            "@LINKER@": ctx.executable._linker.short_path,
            "@NAME@": graph.name,
            "@LIBRARIES@": ",".join([name for name, _ in libraries]),
            "@CRATES@": "\n    ".join(crates),
        },
    )
    runfiles = ctx.runfiles(files = tools, transitive_files = graph.files)
    return [DefaultInfo(executable = program, runfiles = runfiles)]

_session_rule = rule(
    implementation = _session,
    executable = True,
    attrs = {
        "crate": attr.label(aspects = [_graph], providers = [CrateInfo]),
        "image": attr.label(executable = True, cfg = "target"),
        "driver": attr.label(executable = True, cfg = "target", mandatory = True),
        "_linker": attr.label(default = "@rattle//:bootstrapped", executable = True, cfg = "target"),
        "_template": attr.label(default = "//tools/dev:session.sh", allow_single_file = True),
    },
)

def rattle_session(name, program, hosted = False):
    """Run the upstream incremental driver or add a hosted linker for a native program."""
    target = native.package_relative_label(program)
    _session_rule(
        name = name,
        crate = target.same_package_label(target.name + ".crate") if hosted else target,
        image = target.same_package_label(target.name.replace(".", "_") + "_image") if hosted else None,
        driver = Label("//tools/dev:incremental") if hosted else Label("@rattle//:bootstrapped"),
        tags = ["manual"],
        visibility = ["//visibility:public"],
    )
