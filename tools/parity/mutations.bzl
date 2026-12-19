"""Exercise the same Rattle verification command with known-broken variants."""

load("@rules_shell//shell:sh_test.bzl", "sh_test")

def proof_mutations(crate, cases = "mutations.txt", name = "mutations_test"):
    checker = ":" + crate + ".dev"
    sources = [checker, "src/lib.rt", "specs/Lib.antt", cases]
    sh_test(
        name = name,
        size = "medium",
        timeout = "moderate",
        srcs = ["//tools/parity:mutations.sh"],
        data = sources,
        args = ["$(rootpath %s)" % source for source in sources],
    )
