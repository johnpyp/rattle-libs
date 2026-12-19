"""Optional algorithm groups, independently linked by Rattle."""

load("@rattle//bazel:rules.bzl", "rattle_library")
load("@rules_cc//cc:cc_library.bzl", "cc_library")

FAMILIES = [
    "aead",
    "curve25519",
    "curve448",
    "ecdsa",
    "hashes",
    "mldsa",
    "mlkem",
    "password",
    "rsa",
    "sha2",
]

FAMILY_DEPS = [":rattle_crypto_" + name for name in FAMILIES]

def _assembly(group):
    """Expand the upstream .base64 directives for older system assemblers."""
    source = group + "_verified.s"
    native.genrule(
        name = group + "_asm",
        srcs = ["vendor/" + group + ".asm"],
        outs = [source],
        cmd = "$(execpath :expand) $< $@",
        tools = [":expand"],
    )
    return source

def crypto_group(group, sources = [], deps = [], test_deps = [], const_eval = False):
    """Keep assembly reachable only from callers of the selected library."""
    name = "rattle_crypto_" + group
    cc_library(
        name = group + "_x86_64",
        srcs = sources or [_assembly(group)],
        linkstatic = True,
    )
    rattle_library(
        name = name,
        root = group + "/lib.rt",
        srcs = native.glob([group + "/**"]),
        cc_deps = [":" + group + "_x86_64"],
        deps = deps + [":rattle_crypto_core", "@rattle//library/std"],
        const_eval = const_eval,
        test_deps = test_deps,
        proved = False,
        visibility = ["//visibility:public"],
    )
