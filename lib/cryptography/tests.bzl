"""Tests of the cryptography groups and of their linked machine code."""

load("@rattle//bazel:rules.bzl", "rattle_test")
load("@rules_python//python:py_test.bzl", "py_test")

def linked_test(group, program, families):
    """Check the exact executable that the Rattle test harness runs."""
    inputs = [program, program + ".imports", "vendor/common.json"]
    for family in families:
        inputs.append("vendor/" + family + ".json")
        if family == "sha2":
            inputs.append("vendor/sha256.sha256")
    py_test(
        name = "linked_" + group + "_test",
        size = "small",
        srcs = ["vendor/check.py", "vendor/elf.py", "vendor/verify.py"],
        args = ["$(rootpath %s)" % path for path in inputs],
        data = inputs,
        main = "vendor/check.py",
        imports = ["vendor"],
    )

def crypto_tests(group, also = []):
    """Run the Rattle suite and check its imported assembly."""
    name = "rattle_crypto_" + group
    rattle_test(
        name = name + "_test",
        size = "small",
        cc_deps = [],
        crate = ":" + name,
        proved = False,
    )
    linked_test(group, ":" + name + "_test_harness", [group] + also)
