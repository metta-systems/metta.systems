+++
title "Verification"
weight 100
+++


|Goal|Choice|
|---|---|
|Prove an algorithm or mathematical specification|**Lean**|
|Verify actual Rust code, especially unsafe code|**Verus**, **Creusot**, or **Prusti**|
|Verify concurrent/distributed behavior and temporal properties|**TLA+**|
|Solve arithmetic, bit-vector, and SMT-heavy verification conditions|**Z3**|
|Large traditional foundational development|**Isabelle/HOL**|
|Very expressive dependent-type formalization, especially Coq ecosystem|**Rocq**|

For example:

- **Verus** proves that the Rust implementation preserves object-table invariants and checks authority correctly.
- **TLA+** models concurrent server interactions, crashes, retries, and protocol-level safety/liveness.
- **Lean/Rocq/Isabelle** proves deeper foundational theorems if you need a small independently trusted logical foundation or a connection to a machine-checked security theorem.
