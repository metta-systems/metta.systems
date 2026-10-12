+++
title "DTrace"
+++
> https://gitlab.com/pmdj/macos-dtrace-scripts

dtruss is fairly buggy, use the above to fix ^

> https://stackoverflow.com/questions/60908765/mac-osx-using-dtruss

Instead of blanket `csrutil disable` use the following:

```
csrutil disable
csrutil enable --without dtrace --without debug
```

`--without debug` is important on M1 Macs for dtrace to work.
