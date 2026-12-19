"""Each public Kit example also runs as an independent, headless test."""

load("@rattle//bazel:rules.bzl", "rattle_binary", "rattle_test")

def kit_example(name, src = None, deps = []):
    example = "examples/" + (src or name) + ".rt"
    rattle_binary(
        name = name,
        srcs = [example],
        root = example,
        cc_deps = [],
        proved = False,
        deps = [
            ":rune_kit",
            "//lib/rune/paint:rune_paint",
            "//lib/rune/runtime:rune_runtime",
            "@rattle//library/std",
        ] + deps,
    )
    rattle_test(
        name = name + "_test",
        size = "small",
        cc_deps = [],
        crate = ":" + name,
        proved = False,
    )
