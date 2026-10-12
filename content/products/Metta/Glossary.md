+++
title "Glossary"
+++

Some terms collected over from old wiki, may be irrelevant.

**Protection domains** consist of a set of memory pages and a set of portals accessible to threads executing in that domain. Protection domains may share memory and portals. Protection domain can shortly be called a **task**.

A **region** is a way to share (export) memory from a task and a **mapping** is a way to accept (import) memory from another task.

A **thread** is a schedule-able entity that executes inside a task and may switch to another task by portal traversal. An **activation record** is a point of entry of a thread into a task.

The **nucleus** which is basically used to transfer control between protection domains is actually "glue code". The actual "kernel" is just a separate loadable component running in supervisor mode.
