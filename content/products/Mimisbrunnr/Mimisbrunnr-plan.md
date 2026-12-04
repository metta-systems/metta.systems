+++
title "plan in graphics"
+++

```mermaid
%%{init: {'theme': 'base', 'themeVariables': {'background': '#ffffff', 'primaryColor': '#e8edf3', 'primaryTextColor': '#1b1f24', 'primaryBorderColor': '#5b6b7f', 'lineColor': '#7a828c', 'clusterBkg': '#f6f7f9', 'clusterBorder': '#9aa3ad', 'titleColor': '#1b1f24', 'edgeLabelBackground': '#ffffff', 'fontSize': '14px'}}}%%
flowchart LR
  classDef default fill:#e8edf3,stroke:#5b6b7f,color:#1b1f24
  classDef ready fill:#bfe3b4,stroke:#2f6b25,stroke-width:2px,color:#10260b
  classDef dec fill:#f6d98b,stroke:#8a6500,stroke-width:2px,stroke-dasharray:5 3,color:#2b1f00

  subgraph btree [B+ tree]
    BTREE4["BTREE4 · separator keys: node descent"]
    BTREE5["BTREE5 · append-on-flush, whiteouts"]
    BTREE7["BTREE7 · region compaction"]
  end

  subgraph engine [Engine]
    ENGINE1["ENGINE1 · long-lived LoadedNode per tree"]
    ENGINE2["ENGINE2 · compaction inside commit"]
    ENGINE3["ENGINE3 · COW region placement in buckets"]
    ENGINE4["ENGINE4 · retire zones and fixed areas: layout"]
    ENGINE5["ENGINE5 · backpointers wired into engine"]
    ENGINE6["ENGINE6 · oplog out of legacy blob"]
    ENGINE7["ENGINE7 · id counters from checkpoint"]
    ENGINE8["ENGINE8 · delete legacy CBOR blob"]
    ENGINE10["ENGINE10 · no_std build of the stack"]
    ENGINE11["ENGINE11 · chunking defaults into pool state"]
    ENGINE12["ENGINE12 · spec superblock + root list"]
    ENGINE13["ENGINE13 · step-driven embedding API"]
  end

  subgraph journal [Journal]
    JOURNAL2["JOURNAL2 · trim point respects pins"]
    JOURNAL4["JOURNAL4 · checkpoint cadence driver"]
    JOURNAL10["JOURNAL10 · group commit, Sync/Buffered"]
    JOURNAL11["JOURNAL11 · one barrier + extent verify"]
    JOURNAL12["JOURNAL12 · root in journal, superblock hint"]
    JOURNAL13["JOURNAL13 · retained history"]
    JOURNAL14["JOURNAL14 · CreateObject/FinalizeObject replay"]
  end

  subgraph allocation [Allocation]
    ALLOCATION2["ALLOCATION2 · freelist seeded at format"]
    ALLOCATION3["ALLOCATION3 · generation check on deref"]
    ALLOCATION4["ALLOCATION4 · per-disk bucket table"]
    ALLOCATION5["ALLOCATION5 · per-disk freespace LRU"]
    ALLOCATION7["ALLOCATION7 · write points per kind/stream"]
    ALLOCATION10["ALLOCATION10 · derived live_sectors"]
  end

  subgraph metadata [Metadata]
    METADATA1["METADATA1 · multi-level radix object table"]
    METADATA3["METADATA3 · packed-key backpointers"]
    METADATA4["METADATA4 · drop CBOR proxies"]
    METADATA6["METADATA6 · blob reclaim, tombstone expiry"]
    METADATA7["METADATA7 · ObjectRecord with content locator"]
    METADATA8["METADATA8 · content map tree"]
  end

  subgraph blob [Blob]
    BLOB1["BLOB1 · one-chunk write path"]
    BLOB2["BLOB2 · read path"]
    BLOB3["BLOB3 · dedup chunk writes"]
    BLOB5["BLOB5 · locator replicas"]
    BLOB6["BLOB6 · drop in-memory blob map"]
    BLOB8["BLOB8 · tiny objects in journal"]
    BLOB9["BLOB9 · streaming objects"]
  end

  subgraph index [Index]
    INDEX12["INDEX12 · term dictionary: replaces KV/range"]
    INDEX13["INDEX13 · roaring postings: replaces tag index"]
    INDEX14["INDEX14 · forward index by TermId"]
    INDEX15["INDEX15 · sequences: ordered/ranked"]
    INDEX16["INDEX16 · query/FUSE/watch over containers"]
    INDEX17["INDEX17 · term reclamation"]
    INDEX18["INDEX18 · hierarchical-key tries"]
    INDEX19["INDEX19 · n-gram postings"]
    INDEX20["INDEX20 · edge annotations"]
    INDEX6["INDEX6 · footprint benchmark"]
  end

  subgraph ontology [Ontology]
    ONTOLOGY10["ONTOLOGY10 · per-record ontology tree"]
    ONTOLOGY1["ONTOLOGY1 · one tag-id allocator"]
    ONTOLOGY11["ONTOLOGY11 · ontology journal ops"]
    ONTOLOGY12["ONTOLOGY12 · constraints"]
    ONTOLOGY14["ONTOLOGY14 · host-compiled modules"]
    ONTOLOGY15["ONTOLOGY15 · tag uids, name resolution"]
    ONTOLOGY16["ONTOLOGY16 · attribute flavours, key options"]
    ONTOLOGY17["ONTOLOGY17 · record fields, system labels"]
    ONTOLOGY18["ONTOLOGY18 · rework cost measurement"]
    ONTOLOGY20["ONTOLOGY20 · module dependencies"]
    ONTOLOGY21["ONTOLOGY21 · relation predicates"]
    ONTOLOGY3["ONTOLOGY3 · adopt orphan tags"]
    ONTOLOGY5["ONTOLOGY5 · upgrade diff"]
    ONTOLOGY6["ONTOLOGY6 · derived postings for new rules"]
    ONTOLOGY7["ONTOLOGY7 · withdraw derived postings"]
    ONTOLOGY8["ONTOLOGY8 · upgrade with blocked changes"]
    ONTOLOGY9["ONTOLOGY9 · scrub policies"]
  end

  subgraph query [Query]
    QUERY1["QUERY1 · Contains"]
    QUERY2["QUERY2 · range/prefix via dictionary"]
    QUERY3["QUERY3 · HasKey, Ne"]
    QUERY4["QUERY4 · Related via postings"]
    QUERY5["QUERY5 · ORDER BY sequence"]
    QUERY6["QUERY6 · GROUP BY, HAVING"]
    QUERY7["QUERY7 · projections, DISTINCT"]
    QUERY9["QUERY9 · ORDER BY attribute"]
    QUERY10["QUERY10 · SQL traversal, closure"]
    QUERY11["QUERY11 · positional Query encoding"]
    QUERY12["QUERY12 · subtree/path queries"]
    QUERY13["QUERY13 · full query algebra"]
    QUERY14["QUERY14 · compiled streaming execution"]
    QUERY15["QUERY15 · record-field columns"]
    QUERY16["QUERY16 · per-object evaluator"]
    QUERY17["QUERY17 · predicate properties"]
  end

  subgraph subscriptions [Subscriptions]
    SUBSCRIPTION1["SUBSCRIPTION1 · membership containers"]
    SUBSCRIPTION2["SUBSCRIPTION2 · per-subscription COW"]
    SUBSCRIPTION3["SUBSCRIPTION3 · match index"]
    SUBSCRIPTION4["SUBSCRIPTION4 · debounce in step"]
    SUBSCRIPTION5["SUBSCRIPTION5 · mimir watch stream"]
    SUBSCRIPTION6["SUBSCRIPTION6 · overflow catch-up"]
    SUBSCRIPTION7["SUBSCRIPTION7 · positional record, counter ids"]
    SUBSCRIPTION8["SUBSCRIPTION8 · pending events, poll/ack"]
    SUBSCRIPTION9["SUBSCRIPTION9 · expiry"]
  end

  subgraph access [Access]
    ACCESS1["ACCESS1 · visibility mask in executor"]
    ACCESS2["ACCESS2 · existence hiding"]
    ACCESS3["ACCESS3 · tag visibility"]
    ACCESS4["ACCESS4 · sessions and rights"]
    ACCESS5["ACCESS5 · subscriptions under visibility"]
  end

  subgraph pool [Pool]
    POOL1["POOL1 · one disk-descriptor tree"]
    POOL2["POOL2 · ontology-driven placement"]
    POOL3["POOL3 · pool state via root list"]
    POOL4["POOL4 · placement-rule evaluator"]
    POOL5["POOL5 · placement-rules tree"]
    POOL6["POOL6 · evacuation on removal"]
    POOL7["POOL7 · pool from devices, no pool.toml"]
    POOL8["POOL8 · admin changes by checkpoint"]
    POOL9["POOL9 · presence rules"]
    POOL10["POOL10 · disk health"]
    POOL12["POOL12 · disk ids from counter, journal by superblock"]
  end

  subgraph reconcile [Reconcile]
    RECONCILE1["RECONCILE1 · reconcile trees"]
    RECONCILE2["RECONCILE2 · reconcile_step consumer"]
    RECONCILE3["RECONCILE3 · copy GC"]
    RECONCILE4["RECONCILE4 · replica repair"]
    RECONCILE5["RECONCILE5 · autotier"]
    RECONCILE6["RECONCILE6 · snapshot cleanup"]
    RECONCILE9["RECONCILE9 · scans"]
    RECONCILE10["RECONCILE10 · background dedup"]
  end

  subgraph cluster [Cluster]
    CLUSTER1["CLUSTER1 · peer records"]
    CLUSTER2["CLUSTER2 · apply and merge"]
    CLUSTER5["CLUSTER5 · partially present content"]
    CLUSTER6["CLUSTER6 · convergence test suite"]
    CLUSTER7["CLUSTER7 · no local ids in exports"]
    CLUSTER8["CLUSTER8 · ontology by uid"]
    CLUSTER9["CLUSTER9 · change export"]
    CLUSTER10["CLUSTER10 · chunk transfer"]
    CLUSTER11["CLUSTER11 · transfer records"]
  end

  subgraph encryption [Encryption]
    ENCRYPTION1["ENCRYPTION1 · cipher modes in transform"]
    ENCRYPTION2["ENCRYPTION2 · key hierarchy"]
    ENCRYPTION3["ENCRYPTION3 · encrypted journal sets"]
    ENCRYPTION4["ENCRYPTION4 · encrypted node blocks"]
    ENCRYPTION5["ENCRYPTION5 · encrypted data extents"]
  end

  subgraph other [Snapshots, Unix, Tooling]
    SNAPSHOT4["SNAPSHOT4 · visibility, retention, rollback"]
    UNIX1["UNIX1 · paths from the index"]
    UNIX3["UNIX3 · real file attributes"]
    UNIX10["UNIX10 · content import"]
    TOOLING3["TOOLING3 · end-to-end CLI tests"]
    TOOLING13["TOOLING13 · engine tests on in-memory device"]
  end

  %% edges: prerequisites --> dependant
  QUERY14 --> ACCESS1
  ACCESS1 --> ACCESS2 & ACCESS3 & ACCESS4
  ACCESS1 & SUBSCRIPTION8 --> ACCESS5
  ENGINE3 & METADATA3 --> ALLOCATION10
  ALLOCATION4 --> ALLOCATION2 & ALLOCATION5
  ENGINE3 --> ALLOCATION3
  POOL1 --> ALLOCATION4
  ENGINE3 & METADATA7 --> BLOB1
  BLOB1 --> BLOB2 & BLOB5
  BLOB2 & BTREE4 & METADATA3 & METADATA8 --> BLOB3
  BLOB2 --> BLOB6 & BLOB8
  ALLOCATION7 & BLOB3 & JOURNAL10 & JOURNAL14 & METADATA8 --> BLOB9
  BLOB3 & METADATA8 --> CLUSTER10
  CLUSTER10 --> CLUSTER11 & CLUSTER5
  CLUSTER1 --> CLUSTER9
  CLUSTER9 --> CLUSTER2
  CLUSTER11 & CLUSTER2 --> CLUSTER6
  CLUSTER9 & INDEX12 --> CLUSTER7
  CLUSTER9 & ONTOLOGY10 --> CLUSTER8
  ENCRYPTION1 & ENCRYPTION2 --> ENCRYPTION3 & ENCRYPTION4
  BLOB1 & ENCRYPTION1 --> ENCRYPTION5
  ENGINE8 & POOL7 --> ENGINE10
  POOL3 --> ENGINE11
  JOURNAL12 --> ENGINE12
  ENGINE1 & JOURNAL4 --> ENGINE13
  BTREE5 & JOURNAL2 --> ENGINE1
  BTREE7 & ENGINE1 & ENGINE3 --> ENGINE2
  ENGINE12 & ENGINE3 & INDEX13 & INDEX14 & POOL3 --> ENGINE4
  BLOB1 --> ENGINE5
  JOURNAL13 --> ENGINE6
  BLOB6 & ENGINE6 & ENGINE7 & UNIX1 --> ENGINE8
  INDEX12 --> INDEX13
  INDEX12 & INDEX13 --> INDEX14
  INDEX13 --> INDEX15 & INDEX16
  INDEX12 & JOURNAL13 & RECONCILE1 --> INDEX17
  INDEX14 & ONTOLOGY16 --> INDEX18
  INDEX12 & INDEX13 & ONTOLOGY16 --> INDEX19
  INDEX14 & ONTOLOGY21 --> INDEX20
  INDEX12 & INDEX14 --> INDEX6
  BLOB1 & JOURNAL10 --> JOURNAL11
  ENGINE3 --> JOURNAL12
  JOURNAL2 --> JOURNAL13
  ENGINE1 & JOURNAL10 --> JOURNAL4
  BTREE4 & ENGINE3 & METADATA7 --> METADATA1
  METADATA1 & METADATA3 --> METADATA4
  BLOB1 & ENGINE5 & METADATA8 --> METADATA6
  INDEX14 --> METADATA7
  BLOB1 & BTREE4 & METADATA3 & METADATA7 --> METADATA8
  ONTOLOGY10 --> ONTOLOGY11 & ONTOLOGY15 & ONTOLOGY1
  ONTOLOGY6 --> ONTOLOGY12 & ONTOLOGY18 & ONTOLOGY7
  ONTOLOGY11 & ONTOLOGY15 --> ONTOLOGY14
  INDEX15 & ONTOLOGY10 --> ONTOLOGY16
  METADATA7 & ONTOLOGY6 --> ONTOLOGY17
  ONTOLOGY14 & ONTOLOGY15 --> ONTOLOGY20
  ONTOLOGY12 --> ONTOLOGY21
  ONTOLOGY9 --> ONTOLOGY3
  ONTOLOGY14 --> ONTOLOGY5
  INDEX14 & RECONCILE9 --> ONTOLOGY6
  ONTOLOGY5 & ONTOLOGY7 --> ONTOLOGY8
  ONTOLOGY14 & ONTOLOGY7 --> ONTOLOGY9
  POOL1 & POOL8 --> POOL10
  POOL7 --> POOL12
  BLOB1 & POOL4 & RECONCILE5 & TOOLING3 --> POOL2
  ENGINE12 --> POOL3
  QUERY11 --> POOL5
  BLOB1 & ENGINE5 & POOL4 --> POOL6
  POOL1 & POOL3 --> POOL7
  JOURNAL12 & POOL3 --> POOL8
  CLUSTER11 & POOL4 --> POOL9
  QUERY4 --> QUERY10
  INDEX18 & QUERY1 --> QUERY12
  INDEX14 & ONTOLOGY16 & ONTOLOGY17 --> QUERY13
  INDEX16 & QUERY13 --> QUERY14
  METADATA7 --> QUERY15
  QUERY13 & QUERY14 --> QUERY16
  INDEX20 & ONTOLOGY21 & QUERY4 --> QUERY17
  INDEX12 & INDEX19 --> QUERY1
  INDEX12 --> QUERY2 & QUERY3
  INDEX13 --> QUERY4
  INDEX15 --> QUERY5
  QUERY7 --> QUERY6 & QUERY9
  BLOB3 & BLOB9 & RECONCILE2 --> RECONCILE10
  ALLOCATION5 & RECONCILE9 --> RECONCILE3
  RECONCILE9 --> RECONCILE4 & RECONCILE5
  SNAPSHOT4 --> RECONCILE6
  RECONCILE2 --> RECONCILE9
  INDEX13 --> SUBSCRIPTION1
  ENGINE1 --> SUBSCRIPTION2
  INDEX14 & QUERY14 --> SUBSCRIPTION3
  SUBSCRIPTION8 --> SUBSCRIPTION4 & SUBSCRIPTION5 & SUBSCRIPTION9
  METADATA7 & SUBSCRIPTION8 --> SUBSCRIPTION6
  ENGINE7 & QUERY11 --> SUBSCRIPTION7
  SUBSCRIPTION1 & SUBSCRIPTION3 --> SUBSCRIPTION8
  POOL7 --> TOOLING13
  BLOB1 --> UNIX10
  INDEX18 & INDEX19 --> UNIX1
  METADATA7 --> UNIX3

  %% green: no open prerequisite and no open decision; yellow dashed: waits on a decision
  class BTREE4,BTREE5,BTREE7,ENGINE3,ENGINE7,JOURNAL2,JOURNAL10,JOURNAL14,ALLOCATION7,METADATA3,INDEX12,ONTOLOGY10,QUERY11,POOL1,POOL4,RECONCILE1,RECONCILE2,SNAPSHOT4,TOOLING3 ready
  class ACCESS1,ACCESS2,ACCESS3,ACCESS4,ACCESS5,BLOB8,CLUSTER1,CLUSTER2,CLUSTER5,CLUSTER9,CLUSTER10,ENCRYPTION1,ENCRYPTION2,ENCRYPTION4,ENCRYPTION5,INDEX15,METADATA6,ONTOLOGY8,ONTOLOGY9,POOL9,QUERY3,QUERY7,QUERY10,SUBSCRIPTION5,UNIX3,UNIX10 dec
```
