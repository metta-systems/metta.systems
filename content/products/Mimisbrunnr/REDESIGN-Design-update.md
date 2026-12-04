+++
title "REDESIGN Update"
+++

# Mímisbrunnr — The Well of Knowledge

**An associative filesystem for the Mettā operating system**

_Mímisbrunnr is the well at the root of Yggdrasil that holds all knowledge and wisdom. Odin sacrificed an eye for a single drink from it. In our system, each node sacrifices a few hundred megabytes to replicate all metadata — and gains the ability to see everything._

**Mímir** — the guardian of the well — is the query engine. You ask Mímir a question (a tag query), Mímir looks into the well (bitmap indexes), and returns answers.

---

# 1. High-level concepts

Mímisbrunnr abandons hierarchical directories entirely. There are no folders, no paths, no tree structure. Every object (file) exists in a flat space and is discoverable through **associative queries** over its metadata — tags, attributes, relations, and ontological inference.

The design separates three concerns completely:

- **Metadata** (tags, attributes, ontology) — small, replicated everywhere, always searchable
- **Content** (blob data) — large, lives where placed, fetched on demand
- **Policy** (placement, tiering, encryption, compression) — driven by the ontology, not by location

This separation means any node in a cluster can search the entire filesystem instantly (metadata is local), while blob content only moves over the network when actually opened.

---

# 2. Design requirements

(see-also::[[Prefer ontologies - Matuschak]])

## 2.1 Required properties
 
 * support for uninterpreted data storages (aka files)
 * support for multiple interpretations of files
 * support for optional database alike properties to make data and metadata indexing simpler (@sa beagle/kerry) and application-data storage easier (@sa akonadi) (@sa BFS metadata)
 * support seamless volumes across a number of hardware devices. (@sa Btrfs/Bcachefs)
 * _non-hierarchical_ (associative) fs
 * support filesystem quotas
 * journalled/atomic
 * proper acls - list of users and groups that can access files (@sa NTFS)

## 2.2 Nice-to-have properties

 * versioning/snapshotting support (@sa Btrfs) - stores only modified blocks plus updated metadata.
 * sort of file change logs (necessary for servers, nice to haves for desktop - e.g. for backup software? - also eliminates need for atime, @sa relatime)
 * VxFS-like - upgradeable on-disk format while mounted.

---

# 3. Data model

## 3.1 Objects

## 3.2 Assertions


# Disk storage layout

# Disk pools

###### WIP AREA

```
NodeId = u64

object id = 64 bit node uuid + 64 bit local object counter
(node uuids because their must be able to choose ids for themselves independently without conflict)

tag id = 32 bits (node-local)

attribute value = enum Value {
    Text(String),
    Int(i64),
    Float(f64),
    Timestamp(i64),
    Blob(Vec<u8>),
}

/// Hybrid Logical Clock timestamp for total ordering without coordination.
///
/// Combines wall-clock milliseconds, a logical counter for same-ms ordering,
/// and the originating node ID for tie-breaking.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct HybridTimestamp {
    pub wall_ms: u64,
    pub logical: u16,
    pub node_id: NodeId,
}
```

# Appendix A: Examples

```
brunnr create /dev/nvme0n1 /dev/sda      # forge the well across disks
brunnr mount                             # open the well

mimir query "electronic AND year=2024"   # consult the wise one
mimir tag obj:42 ambient chill           # add knowledge to the well
```

# Appendix B: Emerging properties

1. Can be used as a "namespace layer" for IPFS (which lacks naming, only content-address access).
