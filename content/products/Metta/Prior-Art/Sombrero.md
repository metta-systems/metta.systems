+++
title "Sombrero"
date "2025-06-15"
extra {
  source "https://web.archive.org/web/20050404222746/http://www.eas.asu.edu/~sasos/sombrero.htm"
  author "Alan C. Skousen"
}
tags "clippings"
+++
from [The Wayback Machine](https://web.archive.org/web/20050404222746/http://www.eas.asu.edu:80/~sasos/sombrero.htm)

# Sombrero (1997-2004)

![Sombrero galaxy](https://web.archive.org/web/20050404222746im_/http://www.eas.asu.edu/~sasos/images/m104.jpg)

## SOMBRERO: A VERY LARGE SINGLE ADDRESS SPACE DISTRIBUTED OPERATING SYSTEM

Modern computer hardware has matured sufficiently that it can now provide a unique address for every datum that it must store. Modern computer operating systems are lagging behind this opportunity. OS designs remain ram-centric requiring all information to be translated into and out of a temporary volatile store which is inadequate to contain all of the data at once. This limitation forces the use of alternate name spaces such as file systems, and multiple virtual address spaces. The main limitation which forces this use of alternate name spaces is the lack of address space. In the past few years the advances in silicon fabrication technology and VLSI design techniques have led to the manufacture of microprocessors with 64-bit internal data paths, registers and arithmetic units. These modern processors can support a 64-bit virtual address space. Simple arithmetic shows that one could create a new 4 gigabyte object, the size of a full virtual address space on a conventional 32-bit processor, once a second for 136 years and not exhaust the available namespace. This large address space is sufficient to store all of the data associated with most applications for the lifetime of the application. Single Address Space Operating Systems (SASOSs) are operating systems which take advantage of the properties of the large address spaces now available. Sombrero is a SASOS which is designed from the outset to be distributed over a network. Effectively it creates the view of a network as a large Non Uniform Memory Access (NUMA) multiprocessor distributing a single Virtual Address Space over the entire network. It uses the properties of a single address space to eliminate costly Inter Process Communication, file systems, multiple Virtual Address spaces, unnecessary mappings and other overhead associated with conventional Distributed Shared Memory and IP addresses. Instead all principal activities are distributed and shared by default. At the same time Sombrero’s protection domain strategy forms hard walls between principal activities. Sombrero also provides backward compatibility to process oriented systems. The Sombrero design does much to move implementation costs and processor activity back to benefit the intended application by reducing complex application program development time and operating system overhead. Our research group has written a series of documents and presented a number of talks. We have two objectives making them available here. First, we want to get our ideas out on the net and hear what you think of them. Second, they serve as an information basis for proposals we are making to industry to obtain hardware and software platforms on which to complete and extend the current Sombrero prototype and for proposals to government and industry for funding of the research effort.

---

## Sombrero Publications and Presentations

Following is a list of currently available [publications](#publications), [MS theses and MCS projects](#ph-d-dissertation-ms-theses-and-mcs-projects), [other documents](#other-documents) and [presentations](#presentations) related to the Sombrero Single Address Space Operating System project. All documents are in PDF format and presentations are in Powerpoint. Please read the [readme.doc](https://web.archive.org/web/20050404222746/http://www.eas.asu.edu/~sasos/readme.doc) or [readme.pdf](https://web.archive.org/web/20050404222746/http://www.eas.asu.edu/~sasos/readme.pdf) for more information on contents each of these.

### Publications

[@feigenReductionSoftwareDevelopment2002; @skousenSombreroSingleAddress2000; @skousenUsingSingleAddress1999; @skousenUsingDistributedSingle1999; @skousenOperatingSystemStructure1998; @skousenSombreroDistributedSingle1998]

### Ph.D. Dissertation, MS Theses and MCS Projects

[@skousenSombreroImplementationSingle2002; @olsonDistributedConsistencyManagement2002; @feigenReductionSoftwareDevelopment2001; @patilDistributedSchedulingSombrero1999; @khatriProtectionStructuresSombrero1997; @carnesSombreroSystemInterface1996; @torlaRPLBDesignProject1997; @skousenSombreroVeryLarge1994]

### Other Documents

[@millerOperatingSystemThat2004; @millerOperatingSystemDesign2003; @millerSombreroVersion00022003; @millerHardwareSupportedSingle1998; @skousenResourceAccessProtection1996; @skousenImplementingVeryLarge1996]

### Presentations

[@skousenSombreroImplementationSingle2002; @olsonDistributedConsistencyManagement2002; @feigenReducedDevelopmentCosts2001; @skousenSombreroSingleAddress2000; @patilDistributedSchedulingSombrero1999; @skousenUsingSingleAddress1999; @millerSingleAddressSpaces1998a; @millerSombreroSingleAddress1998; @skousenOperatingSystemStructure1998; @millerSingleAddressSpaces1998b; @khatriProtectionStructuresSombrero1997; @millerEffectsSingleAddress1997]

---

Send comments to: alan.skousen@asu.edu and donald.miller@asu.edu

http rev. 20 June 04

This page formatted for Netscape (7.0) and Internet Explorer (6.0) browsers.
