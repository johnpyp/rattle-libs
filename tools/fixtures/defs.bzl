"""Only tests using a tool bring its runtime into their runfiles."""

def on_worker(remote, local):
    return select({
        "//tools/fixtures:debian": remote,
        "//conditions:default": local,
    })

def _program(key, binary, runtime):
    return struct(
        data = on_worker([binary, runtime], []),
        env = on_worker({key: "$(rootpath %s)" % binary}, {}),
    )

POSTGRES = _program("TEST_INITDB", "@fixture_postgres//:usr/lib/postgresql/17/bin/initdb", "@fixture_postgres//:runtime")
ZSH = _program("TEST_ZSH", "@fixture_zsh//:usr/bin/zsh", "@fixture_zsh//:runtime")
