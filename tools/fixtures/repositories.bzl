"""Pinned programs for tests on a Debian 13 x86-64 execution platform."""

# Debian trixie Release -> Packages -> Filename and SHA256. Extract only
# package payloads. Never run postinst, create system users or start services.
_PACKAGES = {
    "postgres": {
        "p/postgresql-17/postgresql-17_17.12-0+deb13u1_amd64.deb": "72443dcedfa0bdfa79dafdf414c18498b89929eeee1555e987c87154f3082fea",
        "p/postgresql-17/postgresql-client-17_17.12-0+deb13u1_amd64.deb": "53466b127f3f6e95c7a30352db7fcdd7b83d2143a03efbdcd005032b5047aa83",
    },
    "zsh": {
        "z/zsh/zsh_5.9-8+b25_amd64.deb": "4f8187d415f1335c51bc2411ae0472d0d1521768998ccf179aecb02a34ee3a0a",
        "z/zsh/zsh-common_5.9-8_all.deb": "400c958c7fdb66a945cad32c0edc81cedcfface0059b5e2beb46097a457099bd",
    },
}

def _debian(ctx):
    for filename, digest in _PACKAGES[ctx.attr.tool].items():
        ctx.download_and_extract(
            url = "https://deb.debian.org/debian/pool/main/" + filename,
            sha256 = digest,
            output = "package",
        )
        ctx.extract("package/data.tar.xz")
        ctx.delete("package")
    ctx.file("BUILD.bazel", ctx.read(ctx.attr.build_file))

debian_fixture = repository_rule(
    implementation = _debian,
    attrs = {
        "tool": attr.string(mandatory = True, values = _PACKAGES.keys()),
        "build_file": attr.label(mandatory = True),
    },
)
