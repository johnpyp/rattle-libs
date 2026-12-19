"""Generate one native Rattle crate from proto3 sources or a FileDescriptorSet."""

load("@rattle//bazel:rules.bzl", "rattle_library")

def _source_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + "/lib.rt")
    plugin = ctx.executable._plugin
    if ctx.file.descriptor:
        flags = ["--descriptor-set"]
        if ctx.attr.grpc:
            flags.append("--grpc=" + ctx.attr.grpc)
        if ctx.attr.descriptor_set:
            flags.append("--embed")
        ctx.actions.run_shell(
            inputs = [ctx.file.descriptor],
            tools = [plugin],
            outputs = [out],
            arguments = [plugin.path, ctx.file.descriptor.path, out.path] + flags,
            command = '"$1" "${@:4}" < "$2" > "$3"',
            mnemonic = "RattleDescriptorGen",
        )
    else:
        args = ctx.actions.args()
        args.add("--plugin=protoc-gen-rattle=" + plugin.path)
        options = []
        if ctx.attr.grpc:
            options.append("grpc=" + ctx.attr.grpc)
        if ctx.attr.descriptor_set:
            options.append("descriptor_set")
        prefix = (",".join(options) + ":") if options else ""
        args.add("--rattle_out=" + prefix + out.dirname)
        root = ctx.label.package
        if ctx.attr.proto_root:
            root = (root + "/" if root else "") + ctx.attr.proto_root
        args.add("--proto_path=" + (root or "."))
        args.add_all(ctx.files.srcs)
        ctx.actions.run(
            executable = ctx.executable.protoc or "/usr/bin/protoc",
            inputs = ctx.files.srcs + ctx.files.imports,
            tools = [plugin],
            outputs = [out],
            arguments = [args],
            mnemonic = "RattleProtoGen",
        )
    return [DefaultInfo(files = depset([out]))]

_source = rule(
    implementation = _source_impl,
    attrs = {
        "descriptor": attr.label(allow_single_file = True),
        "descriptor_set": attr.bool(),
        "grpc": attr.string(),
        "imports": attr.label_list(allow_files = [".proto"]),
        "proto_root": attr.string(),
        "protoc": attr.label(allow_single_file = True, cfg = "exec", executable = True),
        "srcs": attr.label_list(allow_files = [".proto"]),
        "_plugin": attr.label(
            default = Label("//lib/protobuf/codegen:protoc_gen_rattle"),
            cfg = "exec",
            executable = True,
        ),
    },
)

def rattle_proto_library(
        name,
        srcs = [],
        imports = [],
        proto_root = "",
        descriptor = None,
        grpc = False,
        descriptor_set = False,
        protoc = None,
        **kwargs):
    """Build a Rattle library from .proto files OR a binary FileDescriptorSet.

    Use descriptor for builds with no protoc dependency. For direct compilation,
    inputs are package-relative, imports supplies additional .proto files, and
    proto_root sets a package-relative import root. Provide a protoc tool label
    to override the host /usr/bin/protoc. grpc includes typed service handles.
    descriptor_set exports FILE_DESCRIPTOR_SET for server reflection.
    """
    if bool(srcs) == bool(descriptor):
        fail("Choose either srcs or descriptor for " + name)
    if descriptor and (imports or proto_root or protoc):
        fail("Include dependencies in the descriptor set for " + name)
    runtime = None
    if grpc == True:
        runtime = Label("//lib/grpc/services:rattle_grpc_services")
    elif grpc:
        runtime = native.package_relative_label(grpc)
    generated = name + "_generated"
    _source(
        name = generated,
        srcs = srcs,
        imports = imports,
        proto_root = proto_root,
        descriptor = descriptor,
        grpc = runtime.name if runtime else "",
        descriptor_set = descriptor_set,
        protoc = protoc,
        testonly = kwargs.get("testonly", False),
        tags = kwargs.get("tags", []),
    )
    deps = [
        Label("//lib/serde:rattle_serde"),
        Label("@rattle//library/std"),
    ]
    if runtime:
        deps.append(runtime)
    rattle_library(
        name = name,
        root = ":" + generated,
        srcs = [":" + generated],
        deps = deps,
        proved = False,
        **kwargs
    )
