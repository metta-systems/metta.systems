+++
title "Useful cargo commands"
tags "rust" "tools" "cargo"
aliases "/blog/useful-cargo-commands/"
+++
Some additional cargo commands exist to provide unprecedented level of support and extensibility
to regular cargo. Here's a list of commands I use (will be updated over time, last update 2025-01-12):

<!-- more -->

## Commands that run via `cargo`

Sorted alphabetically:

{{ crate "cargo-aoc" gh="gobanos/cargo-aoc" }} - Advent of Code helper.

{{ crate "cargo-audit" gh="rustsec/rustsec" }} - audit Cargo.lock for security vulnerabilities.

{{ crate "cargo-binutils" gh="rust-embedded/cargo-binutils" }} - proxy for LLVM tools like llvm-nm, llvm-objdump and llvm-size. Beware of nasty LLVM bugs like [this one](https://github.com/llvm/llvm-project/issues/58407).

{{ crate "cargo-bloat" gh="RazrFalcon/cargo-bloat" }} - find out what takes most of the space in your executable.

{{ crate "cargo-bundle" gh="burtonageo/cargo-bundle" }} - create OS-specific app bundles from rust binaries.

{{ crate "cargo-cache" gh="matthiaskrgr/cargo-cache" }} - manage and clean cargo cache.

{{ crate "cargo-clippy" gh="rust-lang-nursery/rust-clippy" }} - over 300 lints to make your Rust code tidy.

{{ crate "cargo-deny" gh="embarkstudios/cargo-deny" }} - manage large dependency graphs, check licenses, security advisories or outright ban certain packages.

{{ crate "cargo-dfu" gh="dfu-rs/cargo-dfu" }} - flash embedded firmware using DFU.

{{ crate "cargo-edit" gh="killercup/cargo-edit" }} - `cargo add`, `cargo rm`, and `cargo upgrade` Cargo.toml dependencies.

{{ crate "cargo-expand" gh="dtolnay/cargo-expand" }} - show result of macro expansion and `#[derive]` expansion.

{{ crate "cargo-fix" gh="rust-lang-nursery/rustfix" }} - automatically apply fix-it suggestions from rustc and clippy to entire project. For better effect, run `cargo clean` first, then `cargo fix --clippy`.

{{ crate "cargo-fmt" gh="rust-lang-nursery/rustfmt" }} - format Rust code, applies rustfmt to entire crate.

{{ crate "cargo-fuzz" gh="rust-fuzz/cargo-fuzz" }} - use libFuzzer to fuzz your code easily.

{{ crate "cargo-geiger" gh="anderejd/cargo-geiger" }} - count number of `unsafe` operations in crate and its dependencies.

{{ crate "cargo-generate" gh="ashleygwilliams/cargo-generate" }} - generate cargo project from a given template.

{{ crate "cargo-graph" gh="kbknapp/cargo-graph" }} - create GraphViz DOT files and dependency graphs.

{{ crate "cargo-insta" gh="mitsuhiko/insta" }} - snapshot testing using [insta](https://insta.rs/).

{{ crate "cargo-make" gh="sagiegurari/cargo-make" }} - a decent replacement for make.

{{ crate "cargo-outdated" gh="kbknapp/cargo-outdated" }} - display out-of-date dependencies.

{{ crate "cargo-play" gh="fanzeyi/cargo-play" }} - instant playground. Run your code from single .rs file like if it was a full rust project.

{{ crate "cargo-release" gh="sunng87/cargo-release" }} - for when you're ready to share your crate with the world, automates mundane release tasks - bumping versions, tagging repo, updating docs, etc.

{{ crate "cargo-show-asm" gh="pacak/cargo-show-asm" }} - see the assembly (with `cargo asm --asm`) or llvm-ir (with `cargo asm --llvm` or `--llvm-input`) generated for Rust code. This is an updated version
of the unmaintained `cargo-asm` crate. Install with `cargo install --locked --all-features cargo-show-asm`.

{{ crate "cargo-src" gh="nrc/cargo-src" }} - detailed rust source code browser with semantic details.

{{ crate "cargo-sweep" gh="holmgr/cargo-sweep" }} - clean unused build files.

{{ crate "cargo-testify" gh="greyblake/cargo-testify" }} - show popup notifications about testing results.

{{ crate "cargo-tree" gh="sfackler/cargo-tree" }} - visualise crate dependencies as a tree.

{{ crate "cargo-update" gh="nabijaczleweli/cargo-update" }} - add `cargo install-update` command to upgrade already installed binaries.

{{ crate "cargo-vendor" gh="alexcrichton/cargo-vendor" }} - vendor dependencies into a local directory.

{{ crate "cargo-watch" gh="passcod/cargo-watch" }} - add a `cargo watch` command to monitor and rebuild source in case of changes.

{{ crate "cargo-web" gh="koute/cargo-web" }} - automatically build and run web projects (use with [parcel](https://github.com/koute/parcel-plugin-cargo-web) for amazing results).

## Standalone commands

Sorted alphabetically:

{{ crate "aarch64-esr-decoder" gh="google/aarch64-esr-decoder" }} - decode aarch64 Exception Syndrome Register values quickly.

{{ crate "bandwhich" gh="imsnif/bandwhich" }} - a CLI network monitor.

{{ crate "bat" gh="sharkdp/bat" }} - cat with wings. Replace your cat command with a nicer one by doing "alias cat bat".

{{ crate "bingrep" gh="m4b/bingrep" }} - cross-platform binary parser and colorizer. See binary file headers in a nice way.

{{ crate "biodiff" gh="8051enthusiast/biodiff" }} - compare binary files using sequence alignment. Makes it easier to see diffs in files that are aaaalmost the same.

{{ crate "bootimage" gh="rust-osdev/bootimage" }} - create a bootable OS image from a kernel binary. Integrates with cargo.

{{ crate "broot" gh="canop/broot" }} - a CLI file manager with nice tree navigation.

{{ crate "cc-cli" gh="sousandrei/cc-cli" }} - git hook for conventional commits - "git commit" and pick details using a CLI.

{{ crate "clog-cli" gh="clog-tool/clog-cli" }} - conventional commits changelog generator. Old.

{{ crate "cocogitto" gh="cocogitto/cocogitto" }} - conventional commits swiss army knife. Does everything.

{{ crate "commit-emoji" gh="berkus/commit-emoji" }} - git hook to add emoji to your conventional commits. Disclosure: This is my crate.

{{ crate "convco" gh="convco/convco" }} - conventional commits tooling, similar to cocogitto.

{{ crate "dirstat-rs" gh="scullionw/dirstat-rs" }} - graphical (CLI) directory tree size statistics. Really nice and fast.

{{ crate "dts_viewer" gh="yodaldevoid/dts_viewer" }} - a CLI viewer for device tree files (DTS, source).

{{ crate "du-dust" gh="bootandy/dust" }} - graphical (CLI) disk usage statistics. Pretty and fast.

{{ crate "dua-cli" gh="byron/dua-cli" }} - Disk Usage Analyzer. Graphical (CLI) disk usage statistics.

{{ crate "elfcat" gh="ruslashev/elfcat" }} - generates a cross-referenced HTML file with contents of an input ELF binary.

{{ crate "erdtree" gh="solidiquis/erdtree" }} - a nicely looking file tree. Be sure to set up one of [Nerd Fonts](https://nerdfonts.com) in your terminal.

{{ crate "eza" gh="eza-community/eza" }} - a modern `ls` replacement. Do `alias ls eza`.

{{ crate "fd-find" gh="sharkdp/fd" }} - super fast and simple alternative to `find`. Do `alias find fd` for your interactive sessions (the CLI is not compatible with find so keep the scripts happy).

{{ crate "fdtdump" gh="rs-embedded/fdtdump" }} - dump device tree files (DTB, compiled).

<!-- [flamegraph]() -

[git-cliff]() -

[git-work]() -

[grcov]() -

[hck]() -

[hexdmp]() -

[hx]() -

[hyperfine]() -

[jilu]() - -->

{{ crate "just" gh="casey/just" }} - a quick and easy tool runner, useful for automating repeated tasks.

<!-- [kibi]() -

[koji]() -

[kokai]() -

[licensor]() -

[miniserve]() -

[probe-rs]() - прошивка МК

[procs]() -

[release-plz]() -

[remote_serial]() -

[resin]() -

[ripgrep]() -

[ruplacer]() -

[rustfilt]() -

[srgn]() -

[starship]() -

[svgbob_cli]() -

[tokei]() -

[trippy]() -

[trunk]() -

[ugdb]() - -->

{{ crate "version-sync" gh="mgeisler/version-sync" }} - keep your version number in documentation and elsewhere in sync with version specified in Cargo.toml

<!-- [wasm-pack]() -

[xd]() -

[ytop]() -

[zellij]() - -->
