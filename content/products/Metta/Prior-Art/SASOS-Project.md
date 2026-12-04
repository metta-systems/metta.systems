+++
title "SASOS project"
date "2025-06-15"
extra { source "https://cs.dartmouth.edu/~dfk/research//project/sasos/index.html" }
tags "clippings"
+++

## SASOS project (1993-1996)

- [Summary](#summary)
- [Download](#download)
- [People](#people)
- [Funding](#funding)
- [Papers](#papers)

**Related keywords:** \[[security](https://cs.dartmouth.edu/~dfk/research//keyword/security/index.html)\]

Recently active: [Kotz research](https://cs.dartmouth.edu/~dfk/research//index.html)

---

## Summary

In this "SASOS" project we explored the potential for "single address-space operating systems". In the mid 1990s there was a lot of interest in operating systems that used a single, large address space, made possible by the new 64-bit microprocessors, to hold all processes and persistent data. Although the concept was interesting, it required an address to be used once and then never reused. We actually *measured* the usage of live computer systems to get a good estimate on how quickly such an address space would be consumed \[[kotz:jaddrtrace](https://cs.dartmouth.edu/~dfk/research//project/sasos/#kotz:jaddrtrace)\].

### Related projects elsewhere

The following single-address-space operating system projects provided us with summaries of their work
- [Angel](https://cs.dartmouth.edu/~dfk/research//project/sasos/projects/Angel)
- [BMX](https://cs.dartmouth.edu/~dfk/research//project/sasos/projects/BMX)
- [Mungi](Mungi/index.md)
- [Texas](https://cs.dartmouth.edu/~dfk/research//project/sasos/projects/Texas)
The following SASOS projects have their own WWW pages:
- [Nemesis](http://www.cl.cam.ac.uk/Research/SRG/pegasus/)
- [Opal](http://www.cs.washington.edu/homes/levy/opal/)
- [Sombrero](Sombrero.md)

## Download

There was an electronic mailing list for people interested in such systems. The list is archived as a [text file](https://cs.dartmouth.edu/~dfk/research//project/sasos/list-archive.txt).

## People

Preston Crow and David Kotz.

## Funding

This research was supported in part by NASA Graduate Student Research Assistantship NGT-51160 and by Digital Equipment Corporation (DEC) through ERP contract number 2043.

The views and conclusions contained on this site and in its documents are those of the authors and should not be interpreted as necessarily representing the official position or policies, either expressed or implied, of the sponsor(s). Any mention of specific companies or products does not imply any endorsement by the authors or by the sponsor(s).

## Papers

\[Also available in [BibTeX](https://cs.dartmouth.edu/~dfk/research//project/sasos/kotz-project-sasos.bib)\]

Papers are listed in reverse-chronological order.

**1996:**

- David Kotz and Preston Crow. **The Expected Lifetime of Single-Address-Space Operating Systems.** *Computing Systems*, volume 9, number 3, pages 155–178. MIT Press, Summer 1996. \[[Details](https://cs.dartmouth.edu/~dfk/research//kotz-jaddrtrace/index.html)\]

**1994:**

- David Kotz and Preston Crow. **The Expected Lifetime of “Single-Address-Space” Operating Systems.** *Proceedings of the ACM SIGMETRICS Conference on Measurement and Modeling of Computer Systems*, pages 161–170. ACM, May 1994. doi:10.1145/183019.183036. \[[Details](https://cs.dartmouth.edu/~dfk/research//kotz-addrtrace/index.html)\]

**1993:**

- David Kotz and Preston Crow. **The Expected Lifetime of “Single-Address-Space” Operating Systems.** Technical Report number PCS-TR93-198, Dept. of Math and Computer Science, Dartmouth College, October 1993. Revised version appeared in SIGMETRICS ’94, and revised again on March 15, 1996. \[[Details](https://cs.dartmouth.edu/~dfk/research//kotz-addrtrace-tr/index.html)\]
