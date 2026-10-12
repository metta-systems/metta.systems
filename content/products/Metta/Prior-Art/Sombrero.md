+++
title "Sombrero Publications and Presentations"
+++
---
title: "Sombrero Project"
source: "https://web.archive.org/web/20050404222746/http://www.eas.asu.edu/~sasos/sombrero.htm"
author:
  - "[[Alan C. Skousen]]"
published:
created: 2025-06-15
description:
tags:
  - "clippings"
---
The Wayback Machine - https://web.archive.org/web/20050404222746/http://www.eas.asu.edu:80/~sasos/sombrero.htm

**SOMBRERO PROJECT**

---

**SOMBRERO GALAXY** [![](https://web.archive.org/web/20050404222746im_/http://www.eas.asu.edu/~sasos/images/m104.jpg)](https://web.archive.org/web/20050404222746/http://www.eas.asu.edu/cgi-bin/imagemap/sasosmap) **SOMBRERO: A VERY LARGE SINGLE ADDRESS SPACE DISTRIBUTED OPERATING SYSTEM** **Modern computer hardware has matured sufficiently that it can now provide a unique address for every datum that it must store. Modern computer operating systems are lagging behind this opportunity. OS designs remain ram-centric requiring all information to be translated into and out of a temporary volatile store which is inadequate to contain all of the data at once. This limitation forces the use of alternate name spaces such as file systems, and multiple virtual address spaces. The main limitation which forces this use of alternate name spaces is the lack of address space. In the past few years the advances in silicon fabrication technology and VLSI design techniques have led to the manufacture of microprocessors with 64-bit internal data paths, registers and arithmetic units. These modern processors can support a 64-bit virtual address space. Simple arithmetic shows that one could create a new 4 gigabyte object, the size of a full virtual address space on a conventional 32-bit processor, once a second for 136 years and not exhaust the available namespace. This large address space is sufficient to store all of the data associated with most applications for the lifetime of the application. Single Address Space Operating Systems (SASOSs) are operating systems which take advantage of the properties of the large address spaces now available. Sombrero is a SASOS which is designed from the outset to be distributed over a network. Effectively it creates the view of a network as a large Non Uniform Memory Access (NUMA) multiprocessor distributing a single Virtual Address Space over the entire network. It uses the properties of a single address space to eliminate costly Inter Process Communication, file systems, multiple Virtual Address spaces, unnecessary mappings and other overhead associated with conventional Distributed Shared Memory and IP addresses. Instead all principal activities are distributed and shared by default. At the same time Sombrero’s protection domain strategy forms hard walls between principal activities. Sombrero also provides backward compatibility to process oriented systems. The Sombrero design does much to move implementation costs and processor activity back to benefit the intended application by reducing complex application program development time and operating system overhead. Our research group has written a series of documents and presented a number of talks. We have two objectives making them available here. First, we want to get our ideas out on the net and hear what you think of them. Second, they serve as an information basis for proposals we are making to industry to obtain hardware and software platforms on which to complete and extend the current Sombrero prototype and for proposals to government and industry for funding of the research effort.**

---

## Sombrero Publications and Presentations

**Following is a list of currently available [publications](https://web.archive.org/web/20050404222746/http://www.eas.asu.edu/~sasos/#Publications), [MS theses and MCS projects](https://web.archive.org/web/20050404222746/http://www.eas.asu.edu/~sasos/#MS%20Theses%20and%20MCS%20Projects), [other documents](https://web.archive.org/web/20050404222746/http://www.eas.asu.edu/~sasos/#Other%20Documents) and [presentations](https://web.archive.org/web/20050404222746/http://www.eas.asu.edu/~sasos/#Presentations) related to the Sombrero Single Address Space Operating System project. All documents are in PDF format and presentations are in Powerpoint. Please read the [readme.doc](https://web.archive.org/web/20050404222746/http://www.eas.asu.edu/~sasos/readme.doc)   or [readme.pdf](https://web.archive.org/web/20050404222746/http://www.eas.asu.edu/~sasos/readme.pdf) for more information on contents each of these. An Acrobat reader for PDF is available from [Adobe](https://web.archive.org/web/20050404222746/http://www.adobe.com/prodindex/acrobat/readstep.html) and Microsoft Powerpoint is required to view the slide presentations.****

### Publications

[Reduction of Software Development Costs under the Sombrero Distributed Single Address Space Operating System](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/pdpta2002.pdf) R. Feigen, A. Skousen and D. Miller, *The 2002 International Conference on Parallel and Distributed Processing Techniques and Applications (PDPTA'2002)*, June 2002.

[The Sombrero Single Address Space Operating System Prototype A Testbed for Evaluating Distributed Persistent System Concepts and Implementation.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/pdpta2000.pdf) A. Skousen and D. Miller, *The 2000 International Conference on Parallel and Distributed Processing Techniques and Applications (PDPTA'2000)*, June 2000.

[Using a Single Address Space Operating System for Distributed Computing and High Performance.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/ipccc99.pdf) A. Skousen and D. Miller, *18th IEEE International Performance, Computing, and Communications Conference*, February 1999, pages 8-14.

[Using a Distributed Single Address Space Operating System to Support Modern Cluster Computing.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/hicss-32.pdf) A. Skousen and D. Miller, *Proceedings of the 32nd Hawaii Interntional Conference on System Sciences (HICSS-32)* January 1999.

[Operating System Structure and Processor Architecture for a Large Distributed Single Address Space.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/pdcs98.pdf) A. Skousen and D. Miller, *10th IASTED Parallel and Distributed Computing Conference (PDCS98)*, October 1998, pages 631-634.

[The Sombrero Distributed Single Address Space Operating System Project.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/usenix_nt.pdf) A. Skousen and D. Miller, *2nd USENIX Windows NT Symposium*, August 1998, page 168.

### Ph.D. Dissertation, MS Theses and MCS Projects

[SOMBRERO: Implementation of a Single Address Space Paradigm for Distributed Computing Exhibiting Reduced Complexity.](https://web.archive.org/web/20050404222746/http://www.eas.asu.edu/~sasos/docs/alan_dissertation.pdf) Alan C. Skousen, Ph.D. Dissertation, Computer Science and Engineering Department, Arizona State University, August 2002.

[Distributed Consistency Management in Sombrero, A Single Address Space Distributed Operating System.](https://web.archive.org/web/20050404222746/http://www.eas.asu.edu/~sasos/docs/j_olson_thesis.pdf) John Olson, MS Thesis, Computer Science and Engineering Department, Arizona State University, August 2002.

**

**[Reduction of Software Development Costs under Sombrero, A Single Address Space Distributed Operating System.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/rgf_thesis.pdf)**

**Ron Feigen, MS Thesis, Computer Science and Engineering Department, Arizona State University, December 2001.**

**[Distributed Scheduling in Sombrero, A Single Address Space Distributed Operating System.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/distr_scheduling.pdf) Milind H. Patil, MS Thesis, Computer Science and Engineering Department, Arizona State University, December 1999.**

**[Protection Structures in the Sombrero Operating System.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/sak%20thesis.pdf) Shahjehan A. Khatri, MS Thesis, Computer Science and Engineering Department, Arizona State University, December 1997.**

**[Sombrero System Interface.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/syscall.pdf) Mark Carnes, MCS Project Report, Computer Science and Engineering Department, Arizona State University, December 1996.**

**[RPLB Design Project Report.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/rplb%20report%20body.pdf) Michael J. Torla, MCS Project Report, Computer Science and Engineering Department, Arizona State University, July 1997.**

**[SOMBRERO: A Very Large Single Address Space Distributed Operating System.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/acs%20thesis.pdf) Alan C. Skousen, MS Thesis, Computer Science and Engineering Department, Arizona State University, December 1994.**

**

### Other Documents

[An Operating System that Reduces the Complexity of Applications in Distributed Systems.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/nsf04_PS_and_PD.pdf) D. Miller, Proposal to National Science Foundation, November 2004.

[Operating System Design to Reduce the Complexity of Distributed Systems.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/nsf2003.pdf) D. Miller, Proposal to National Science Foundation, December 2003.

[Sombrero version 0.002 - Sombrero Distributed SASOS Prototype.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/wip_final.pdf) D. Miller, Work in Progress submitted to SOSP'03, October 2003.

[A Hardware Supported Single Address Space Operating System Prototype.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/nsf98.pdf) D. Miller, Proposal to National Science Foundation, November 1998.

[Resource Access and Protection in the Sombrero Protection Model, Software Protection Data Structures and Hardware Range Protection Lookaside Buffer.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/wp02g.pdf) A. Skousen and D. Miller, ASU Computer Science and Engineering Department Technical Report TR-95-013, January 1996 (White Paper 02).

[Implementing a Very Large Single Address Space across Multiple Nodes: Memory Partitioning, Protection Domain Migration, Kernel Replication, Consistency and Fault Tolerance.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/wp10f.pdf) A. Skousen and D. Miller, ASU Computer Science and Engineering Department Technical Report TR-95-021, January 1996 (White Paper 10).

### Presentations

**

**[Sombrero: Implementation of a Single Address Space Paradigm for Distributed Computing Exhibiting Reduced Complexity](https://web.archive.org/web/20050404222746/http://www.eas.asu.edu/~sasos/docs/acs_dissertation_talk.ppt)**.

**Ph.D. Dissertation Defense Presentation, by Alan Skousen, ASU, August 2002.**

**[Distributed Consistency Management in Sombrero, A Single Address Space Distributed Operating System](https://web.archive.org/web/20050404222746/http://www.eas.asu.edu/~sasos/docs/j_olson_pres_talk.ppt) . MS Thesis Defense Presentation, by John Olson, ASU, August 2002. [Additional Figures for Presentation](https://web.archive.org/web/20050404222746/http://www.eas.asu.edu/~sasos/docs/j_olson_Pres_PICS.ppt).**

**

[Reduced Development Costs in the Sombrero Operating System.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/rgf_talk.ppt) MS Thesis Defense Presentation by Ron Feigen, ASU, December 2001.

[The Sombrero Single Address Space Operating System Prototype A Testbed for Evaluating Distributed Persistent System Concepts and Implementation.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/pdpta2000pres.ppt) A. Skousen and D. Miller, Presentation by Donald Miller at PDPTA'2000, Los Vegas, Nevada, June 2000.

[Distributed Scheduling in Sombrero, A Single Address Space Distributed Operating System.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/distr_scheduling.ppt) MS Thesis Defense Presentation by Milind Patil, ASU, August1999.

[Using a single Address Space Operating System for Distributed Computing and High Performance.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/ipccc99.ppt) Presentation by Donald Miller at IPCCC99, Scottsdale, Arizona, February 1999.

[Single Address Spaces and Single Address Space Operating Systems.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/sass%20and%20sasoss.ppt) Presentation by Donald Miller to ASU Student Chapter of the IEEE Computer Society, ASU, September 1998.

[The Sombrero Single Address Space Operating System.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/the%20sombrero%20sasos.ppt) Presentation by Donald Miller to ASU Student Chapter of the IEEE Computer Society, ASU, September 1998.

[Operating System Structure and Processor Architecture for a Large Distributed Single Address Space.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/pdcs98.ppt) Presentation by A. Skousen at PDCS98, Las Vegas, Nevada, October 1998.

[Single Address Spaces, Single Address Space Operating Systems and Sombrero.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/sass%20sasoss%20and%20sombrero.ppt) Presentation by Donald Miller to Mungi SASOS Group and (partially) to Grasshopper SASOS Group, Sydney, New South Wales, Australia, June 1998.

[Protection Structures in the Sombrero Operating System.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/sombrero%20protection%20structures.ppt) MS Thesis Defense Presentation by Shah Khatri, ASU, December 1997.

[Effects of the Single Address Space Paradign on CPU and OS Design for a Distributed Computer System.](https://web.archive.org/web/20050404222746/ftp://ftp.eas.asu.edu/pub/cse/sasos/sas%20paradigm.ppt) Presentation by Donald Miller to ASU 64-bit OS Group during 97-98 academic year.

**

---

*Send comments to: [alan.skousen@asu.edu and donald.miller@asu.edu  
](https://web.archive.org/web/20050404222746/MAILTO:alan.skousen@asu.edu,donald.miller@asu.edu)http rev. 20 June 04  
This page formatted for Netscape (7.0) and Internet Explorer (6.0) browsers.*
