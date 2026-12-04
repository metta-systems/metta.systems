+++
draft #true
title "Merge me"
+++

#todo try remote debugging with Zed

LLDB article

https://krinkinmu.github.io/2020/12/26/position-independent-executable.html


[LLDB with bare-metal](https://stackoverflow.com/questions/36287351/how-to-setup-lldb-with-openocd-and-jtag-board)

```
(lldb) target create "bin/token.elf"
Current executable set to 'bin/token.elf' (arm).
(lldb) platform select remote-gdb-server
  Platform: remote-gdb-server
  Connected: no
(lldb) platform connect connect://localhost:5557
  Platform: remote-gdb-server
  Hostname: (null)
  Connected: yes
(lldb) target list 
```

https://github.com/spevans/swift-project1/blob/main/lldb-cmds

https://raw.githubusercontent.com/llvm-mirror/lldb/master/docs/lldb-gdb-remote.txt

https://github.com/daniel5151/gdbstub

---

![lldb-embedded-target](image/lldb-embedded-target.png)

https://llvm.org/devmtg/2016-03/Tutorials/LLDB-tutorial.pdf

>  log enable gdb-remote packets

---

https://www.llvm.org/devmtg/2013-11/slides/Riley-DebugginWithLLDB.pdf

---

> $ **lldb** -o "**platform** select remote-linux" -o "**platform** connect connect://<**target**-ip>:9000" -o "**target** **create** corerun" -o "settings set **target**.run-args hello.exe" -o "plugin load libsosplugin.so" -o "process launch -s" -o "process handle -s false SIGUSR1 SIGUSR2" -o "breakpoint set -n LoadLibraryExW" -o "process continue" -o "sos ClrStack"

[from](https://github.com/dotnet/runtime/issues/5713)

---

https://github.com/llvm-mirror/lldb/blob/master/examples/python/armv7_cortex_m_target_defintion.py
