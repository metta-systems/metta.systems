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

{% <crate name="cargo-aoc" gh="gobanos/cargo-aoc"> %} - Advent of Code helper.{% </crate> %}

{% <crate name="cargo-audit" gh="rustsec/rustsec"> %} - audit Cargo.lock for security vulnerabilities.{% </crate> %}

{% <crate name="cargo-binutils" gh="rust-embedded/cargo-binutils"> %} - proxy for LLVM tools like llvm-nm, llvm-objdump and llvm-size. Beware of nasty LLVM bugs like [this one](https://github.com/llvm/llvm-project/issues/58407).{% </crate> %}

{% <crate name="cargo-bloat" gh="RazrFalcon/cargo-bloat"> %} - find out what takes most of the space in your executable.{% </crate> %}

{% <crate name="cargo-bundle" gh="burtonageo/cargo-bundle"> %} - create OS-specific app bundles from rust binaries.{% </crate> %}

{% <crate name="cargo-cache" gh="matthiaskrgr/cargo-cache"> %} - manage and clean cargo cache.{% </crate> %}

{% <crate name="cargo-clippy" gh="rust-lang-nursery/rust-clippy"> %} - over 300 lints to make your Rust code tidy.{% </crate> %}

{% <crate name="cargo-deny" gh="embarkstudios/cargo-deny"> %} - manage large dependency graphs, check licenses, security advisories or outright ban certain packages.{% </crate> %}

{% <crate name="cargo-dfu" gh="dfu-rs/cargo-dfu"> %} - flash embedded firmware using DFU.{% </crate> %}

{% <crate name="cargo-edit" gh="killercup/cargo-edit"> %} - `cargo add`, `cargo rm`, and `cargo upgrade` Cargo.toml dependencies.{% </crate> %}

{% <crate name="cargo-expand" gh="dtolnay/cargo-expand"> %} - show result of macro expansion and `#[derive]` expansion.{% </crate> %}

{% <crate name="cargo-fix" gh="rust-lang-nursery/rustfix"> %} - automatically apply fix-it suggestions from rustc and clippy to entire project. For better effect, run `cargo clean` first, then `cargo fix --clippy`.{% </crate> %}

{% <crate name="cargo-fmt" gh="rust-lang-nursery/rustfmt"> %} - format Rust code, applies rustfmt to entire crate.{% </crate> %}

{% <crate name="cargo-fuzz" gh="rust-fuzz/cargo-fuzz"> %} - use libFuzzer to fuzz your code easily.{% </crate> %}

{% <crate name="cargo-geiger" gh="anderejd/cargo-geiger"> %} - count number of `unsafe` operations in crate and its dependencies.{% </crate> %}

{% <crate name="cargo-generate" gh="ashleygwilliams/cargo-generate"> %} - generate cargo project from a given template.{% </crate> %}

{% <crate name="cargo-graph" gh="kbknapp/cargo-graph"> %} - create GraphViz DOT files and dependency graphs.{% </crate> %}

{% <crate name="cargo-insta" gh="mitsuhiko/insta"> %} - snapshot testing using [insta](https://insta.rs/).{% </crate> %}

{% <crate name="cargo-make" gh="sagiegurari/cargo-make"> %} - a decent replacement for make.{% </crate> %}

{% <crate name="cargo-outdated" gh="kbknapp/cargo-outdated"> %} - display out-of-date dependencies.{% </crate> %}

{% <crate name="cargo-play" gh="fanzeyi/cargo-play"> %} - instant playground. Run your code from single .rs file like if it was a full rust project.{% </crate> %}

{% <crate name="cargo-release" gh="sunng87/cargo-release"> %} - for when you're ready to share your crate with the world, automates mundane release tasks - bumping versions, tagging repo, updating docs, etc.{% </crate> %}

{% <crate name="cargo-show-asm" gh="pacak/cargo-show-asm"> %} - see the assembly (with `cargo asm --asm`) or llvm-ir (with `cargo asm --llvm` or `--llvm-input`) generated for Rust code. This is an updated version
of the unmaintained `cargo-asm` crate. Install with `cargo install --locked --all-features cargo-show-asm`.{% </crate> %}

{% <crate name="cargo-src" gh="nrc/cargo-src"> %} - detailed rust source code browser with semantic details.{% </crate> %}

{% <crate name="cargo-sweep" gh="holmgr/cargo-sweep"> %} - clean unused build files.{% </crate> %}

{% <crate name="cargo-testify" gh="greyblake/cargo-testify"> %} - show popup notifications about testing results.{% </crate> %}

{% <crate name="cargo-tree" gh="sfackler/cargo-tree"> %} - visualise crate dependencies as a tree.{% </crate> %}

{% <crate name="cargo-update" gh="nabijaczleweli/cargo-update"> %} - add `cargo install-update` command to upgrade already installed binaries.{% </crate> %}

{% <crate name="cargo-vendor" gh="alexcrichton/cargo-vendor"> %} - vendor dependencies into a local directory.{% </crate> %}

{% <crate name="cargo-watch" gh="passcod/cargo-watch"> %} - add a `cargo watch` command to monitor and rebuild source in case of changes.{% </crate> %}

{% <crate name="cargo-web" gh="koute/cargo-web"> %} - automatically build and run web projects (use with [parcel](https://github.com/koute/parcel-plugin-cargo-web) for amazing results).{% </crate> %}

## Standalone commands

Sorted alphabetically:

{% <crate name="aarch64-esr-decoder" gh="google/aarch64-esr-decoder"> %} - decode aarch64 Exception Syndrome Register values quickly.{% </crate> %}

{% <crate name="bandwhich" gh="imsnif/bandwhich"> %} - a CLI network monitor.{% </crate> %}

{% <crate name="bat" gh="sharkdp/bat"> %} - cat with wings. Replace your cat command with a nicer one by doing "alias cat bat".{% </crate> %}

{% <crate name="bingrep" gh="m4b/bingrep"> %} - cross-platform binary parser and colorizer. See binary file headers in a nice way.{% </crate> %}

{% <crate name="biodiff" gh="8051enthusiast/biodiff"> %} - compare binary files using sequence alignment. Makes it easier to see diffs in files that are aaaalmost the same.{% </crate> %}

{% <crate name="bootimage" gh="rust-osdev/bootimage"> %} - create a bootable OS image from a kernel binary. Integrates with cargo.{% </crate> %}

{% <crate name="broot" gh="canop/broot"> %} - a CLI file manager with nice tree navigation.{% </crate> %}

{% <crate name="cc-cli" gh="sousandrei/cc-cli"> %} - git hook for conventional commits - "git commit" and pick details using a CLI.{% </crate> %}

{% <crate name="clog-cli" gh="clog-tool/clog-cli"> %} - conventional commits changelog generator. Old.{% </crate> %}

{% <crate name="cocogitto" gh="cocogitto/cocogitto"> %} - conventional commits swiss army knife. Does everything.{% </crate> %}

{% <crate name="commit-emoji" gh="berkus/commit-emoji"> %} - git hook to add emoji to your conventional commits. Disclosure: This is my crate.{% </crate> %}

{% <crate name="convco" gh="convco/convco"> %} - conventional commits tooling, similar to cocogitto.{% </crate> %}

{% <crate name="dirstat-rs" gh="scullionw/dirstat-rs"> %} - graphical (CLI) directory tree size statistics. Really nice and fast.{% </crate> %}

{% <crate name="dts_viewer" gh="yodaldevoid/dts_viewer"> %} - a CLI viewer for device tree files (DTS, source).{% </crate> %}

{% <crate name="du-dust" gh="bootandy/dust"> %} - graphical (CLI) disk usage statistics. Pretty and fast.{% </crate> %}

{% <crate name="dua-cli" gh="byron/dua-cli"> %} - Disk Usage Analyzer. Graphical (CLI) disk usage statistics.{% </crate> %}

{% <crate name="elfcat" gh="ruslashev/elfcat"> %} - generates a cross-referenced HTML file with contents of an input ELF binary.{% </crate> %}

{% <crate name="erdtree" gh="solidiquis/erdtree"> %} - a nicely looking file tree. Be sure to set up one of [Nerd Fonts](https://nerdfonts.com) in your terminal.{% </crate> %}

{% <crate name="eza" gh="eza-community/eza"> %} - a modern `ls` replacement. Do `alias ls eza`.{% </crate> %}

{% <crate name="fd-find" gh="sharkdp/fd"> %} - super fast and simple alternative to `find`. Do `alias find fd` for your interactive sessions (the CLI is not compatible with find so keep the scripts happy).{% </crate> %}

{% <crate name="fdtdump" gh="rs-embedded/fdtdump"> %} - dump device tree files (DTB, compiled).{% </crate> %}

<!-- [flamegraph]() -

[git-cliff]() -

[git-work]() -

[grcov]() -

[hck]() -

[hexdmp]() -

[hx]() -

[hyperfine]() -

[jilu]() - -->

{% <crate name="just" gh="casey/just"> %} - a quick and easy tool runner, useful for automating repeated tasks.{% </crate> %}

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

{% <crate name="version-sync" gh="mgeisler/version-sync"> %} - keep your version number in documentation and elsewhere in sync with version specified in Cargo.toml{% </crate> %}

<!-- [wasm-pack]() -

[xd]() -

[ytop]() -

[zellij]() - -->
