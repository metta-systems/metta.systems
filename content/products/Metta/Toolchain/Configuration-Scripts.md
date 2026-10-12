+++
title "Configuration Scripts"
+++
1. QEMU

```sh
#!/bin/sh

scripts/git-submodule.sh update ui/keycodemapdb tests/fp/berkeley-testfloat-3 tests/fp/berkeley-softfloat-3 dtc capstone slirp

rm -rf _build_
mkdir _build_
pushd _build_

../configure --prefix=/usr/local/opt/qemu/HEAD-51db2d7cf2-mmudebug --cc=clang --host-cc=clang \
    --extra-cflags=-DNCURSES_WIDECHAR=1 \
    --target-list=aarch64-softmmu,x86_64-softmmu --enable-tcg-interpreter \
    --enable-cocoa --disable-sdl --disable-gtk --disable-vde \
    --disable-bsd-user --disable-linux-user --disable-guest-agent --disable-curses \
    --disable-docs --disable-modules --disable-gnutls --disable-nettle --disable-gcrypt \
    --enable-debug && \
ninja && \
sudo ninja install

popd
```

2. OpenOCD

```sh
#!/bin/sh

rm -rf _build_
mkdir _build_
pushd _build_

../configure --enable-jlink --enable-verbose --prefix=/usr/local/opt/openocd/4d6519593-rtt --disable-doxygen-html && \
    env PATH=/opt/homebrew/opt/texinfo/bin:"$PATH" make -j6 && \
    sudo make install

popd
```

3. GDB

```sh
#!/bin/sh

rm -rf _build_
mkdir _build_
pushd _build_

../configure --prefix=/usr/local/opt/gdb/10.1-aarch64 --target=aarch64-unknown-elf && \
    make -j6 && \
    sudo make install

popd
```
