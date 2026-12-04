+++
title "conversion plan"
+++

# Old Filesystems notes → current design: merge checklist

Old notes: `~/Obsidian Sync Vaults/second-brain/🤘🏼 Metta/Filesystems/`. Current design: `doc/agentic/`.
Line citations come from four comparison passes and are pointers to check before deleting anything.

## (a) Biggest differences

- [ ] **Storage engine.** Old: fixed index/metadata/blob zones, bitmap allocator, 64 MB circular WAL, index resident in RAM. Now: one bucket space with generations, write-once journal sets, `Checkpoint` entry with root list and id counters, 256 KiB B+ tree regions read through a block cache.
- [ ] **Cluster sync.** Old: replicated op log ordered by HLC, bitmap deltas. Now: state deltas from snapshot diffs; only direct assertions travel; each node derives its postings.
- [ ] **Index.** Old: bitmap per tag, hash-keyed KV index (SipHash), separate range tree, Direct/Materialized forward entries. Now: one exact term dictionary (equality, range, prefix), roaring postings holding derived terms, forward entries with direct terms only.
- [ ] **Ontology.** Old: global tag names merged by "compatible definitions", `TagSemantics` (Grouping / OrderedCollection / Hierarchical), role implication trees. Now: TagUid / TagId, collection flavours on attributes, Implies / ValueImplies / Bucket in a single-pass order, intersecting categories, vocabulary per module.
- [ ] **Subscriptions.** Old: HLC cursor into the op log, replay catch-up, live match cache, push delivery. Now: persisted pending events, poll/ack, membership at the acknowledged cursor, overflow diff, match index shared with placement rules.
- [ ] **Unix.** Old: path contexts with manifests, symlinks, tar/deb export in the filesystem. Now: plain `unix-path` attribute; exports built by applications.
- [ ] **Objects and content.** Old: flat record array with `inline_tags`, separate location table with absolute offsets. Now: per-node radix, 40 B content locator, shared extent and chunk-list trees, backpointers.

## (b) Already covered by the current design — can be removed

Delete after salvaging the (d) items they feed:

- [ ] `Design.md` — the spec began as a copy of it, same section numbers 1–18
- [ ] `Intermediate Design process.md` — spec §8–§10 and App. C paraphrase it; the pre-correction AES-GCM sections (≈ l.2877–2973, l.3028–3122) are wrong regardless
- [ ] `REDESIGN (Design update).md` — l.1–47 are spec §1 and App. B "Origins"
- [ ] `New - Dev project ontology.md` — copied almost verbatim into ontology-design's example module; keep as source for ONTOLOGY19 until that is done

Keep:

- [ ] `Prefer ontologies - Matuschak.md` — philosophy source; labeled associations not carried over, see (d) 4

## (d) In the old notes, missing from the current design — probably should be

Medium:

- [x] **4. Relation predicate declarations** (Ontology management, Dev ontology): symmetric / inverse / transitive, target constraints; and labeled, fine-grained associations (Matuschak) — a relation carrying context or pointing at a part or range of its target. (ONTOLOGY / INDEX)
- [x] **5. Constraints on collection members** (`element_constraint`, `MembersMustHave`, "tracks share `artist`"); `Requires` is tag-to-tag today. (ONTOLOGY "Rules and constraints")
- [x] **6. Single-valued attribute keys** (Dev ontology): `build-state = current | stale` without `Exclusive` sets; largely sidesteps ONTOLOGY-D9. (ONTOLOGY key options)
- [x] **7. Objects stored as several named parts** (`Plan.md` item 14: a `.o`'s code, data and debug info), addressable individually without separate files. (BLOB / METADATA)
- [x] **8. Disk health monitoring** (SMART, I/O errors, latency) — nothing defines who sets a disk `Faulted`. (POOL / RECONCILE; could use POOL-D5's event log)
- [ ] **9. Incompressible content** — without a marker, reconcile keeps rewriting objects stored raw under a compression policy. (BLOB / METADATA §1.1, RECONCILE §1.1)
- [ ] **10. What `Colocate` means** — declared, no semantics anywhere; specify or remove. (ALLOCATION / POOL / RECONCILE)

Small:

- [ ] **11.** Removing a module whose tags another module's rules still name — Purge can leave dangling references. (ONTOLOGY "Removal")
- [ ] **12.** An upgrade that tightens a constraint gets no violation report. (ONTOLOGY "Upgrade")
- [ ] **13.** Seeds for the reworked dev ontology (ONTOLOGY19):
  - [ ] roles, origin (`source | generated | vendored` — fixes `.dtb`), artifact kinds, asset kinds as repeatable keys
  - [ ] relations `derived-from`, `links`, `depends-on`, `bundles`
  - [ ] an input-hash attribute for rebuild detection (the old map value needs a Blob or per-input relation)
  - [ ] the two missing reverse-dependency queries: projects depending on libcore; the release build's full dependency graph
- [ ] **14.** Defaults and future crypto:
  - [ ] pinned default tombstone grace period (7 days) (METADATA6 / POOL)
  - [ ] cheap object copies sharing extents (reflinks), ruled out by owner-based tweaks (ENCRYPTION-D6 / BLOB)
  - [ ] a generation byte in the HCTR2 tweak for key rotation (ENCRYPTION)
- [ ] **15.** Give the IPFS namespace-layer idea a formal home (CLUSTER future work) or drop it. (can provide a namespace layer on top of ipfs, the missing link!)
