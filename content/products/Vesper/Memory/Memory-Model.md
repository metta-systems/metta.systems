+++
title "Memory Model"
weight 10
+++

Vesper provides address spaces and the operations to map and unmap frames in them, through
translation-table capabilities. It does not dictate how address spaces are arranged: whether
two components see a frame at the same virtual address is up to whoever maps it.

## Single address space is a policy

A single address space gives pointer transparency between processes: sharing a buffer is nearly
as simple as passing out its address, which matters for media-rich communication where large
buffers move between protection domains.

It needs no special kernel support. If the memory manager hands out globally unique virtual
ranges and always maps a shared frame at the same address in every address space, the result is
a single address space built entirely from ordinary map operations. Vesper therefore leaves it to
the layer above: Metta adopts it as [its policy](../../Metta/Architecture/SASOS.md), and another
system on Vesper could choose overlapping address spaces instead.
