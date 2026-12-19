package(default_visibility = ["//visibility:public"])

exports_files(["usr/bin/zsh"])

filegroup(
    name = "runtime",
    srcs = glob([
        "usr/lib/x86_64-linux-gnu/zsh/5.9/**/*.so",
        "usr/share/zsh/functions/Completion/**",
        "usr/share/zsh/functions/Misc/**",
        "usr/share/zsh/functions/Zle/**",
    ]),
)
