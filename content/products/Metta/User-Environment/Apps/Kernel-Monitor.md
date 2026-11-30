+++
title = "Kernel monitor"
draft = true
+++

- [ ] Kernel Monitor/debugger shell

- [ ] Activates upon some keypress (like Ctrl+Esc)
- [ ] Uses kernel debugger server
- [ ] Memory inspector
    - [ ] To see what is allocated where, associate stretches and domains with allocated frames.
    - [ ] Display it at runtime at the bottom of the screen ...
- [ ] Implement kernel shell, similar to SBenitez courses


> What happens is that seL4 gets a “virtual memory fault” and delivers this to something called the monitor which then prints out the errors you are seeing with `MON|ERROR`. The monitor acts as the initial task and default fault-handler for Microkit.

From [Microkit](https://docs.sel4.systems/projects/microkit/tutorial/part1.html)
