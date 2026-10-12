+++
title "Mungi FAQ"
+++
---
title: "Mungi : faq"
source: "https://web.archive.org/web/20050713195426/https://www.disy.cse.unsw.edu.au/Software/Mungi/faq.pml"
author:
published:
created: 2025-06-15
description:
tags:
  - "clippings"
---
The Wayback Machine - https://web.archive.org/web/20050713195426/https://www.disy.cse.unsw.edu.au/Software/Mungi/faq.pml

## Mungi FAQ

- **How does Mungi prevent users from bypassing the capability-based protection system? When are capabilities validated?**
	All objects are in virtual memory (VM). A thread can only access data in VM if the page containing the data is mapped (i.e., the TLB and page tables contain approriate entries). If a page is not mapped, an access will trigger a page fault, which is served by the OS by establishing the mapping. The OS will only do this if the access is valid, i.e., if the thread's protection domain contains an appropriate capability. Hence, capabilities are validated at page-fault time.  
	*\[98-11-04\]*
- **How are objects located in the system?**
	Objects are identified by their virtual address. (Converting human-readable names to VM addresses is left to user-level naming services.) The OS maintains mappings from virtual addresses to RAM frames (for resident pages) and to disk blocks (for initialised pages).  
	*\[98-11-04\]*
