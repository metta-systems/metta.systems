+++
title "plan"
+++

- [ ] Native "files" should be possible to store in multiple blobs (for example, an object file some.o can be split into code, data and debug info sections stored separately, but accessed as a single thing - copying would copy all sections at the same time for example; but it will make linking much easier - for example no need to copy debug info around, just refer to this particular sub-blob).

#### Similar filesystems

 * [Btrfs](http://btrfs.wiki.kernel.org/index.php/Main_Page)+BeFS might be a good starting point.
 * ZFS is too complicated.
 * BcacheFS? [Architecture](https://bcachefs.org/Architecture/)

Pools and their associated ZFS file systems can be moved between different platform architectures, including systems implementing different byte orders. The ZFS block pointer format stores filesystem metadata in an endian-adaptive way; individual metadata blocks are written with the native byte order of the system writing the block. When reading, if the stored endianness doesn't match the endianness of the system, the metadata is byte-swapped in memory.

### Design

- [Encryption](https://en.wikipedia.org/wiki/Disk_encryption_theory) (LRW, XTS, HCTR2, HBSH)
- Metadata database
- Content-addressable-storage
- Snapshotting
- Journaling

### Details

#### Notes

http://en.wikipedia.org/wiki/Log-structured_file_system

https://en.wikipedia.org/wiki/Semantic_file_system
- [SemFS](https://web.archive.org/web/20091124184129/http://www.uni-koblenz.de/FB4/Institutes/IFI/AGStaab/Research/SemFS/)

There's something being developed at PARC that pretty much looks like Mettā's assocfs: [Content-Centric Network](http://www.xconomy.com/san-francisco/2012/08/07/the-next-internet-inside-parcs-vision-of-content-centric-networking/?single_page=true). (**DEAD LINK**)

----

#### How to make assocfs navigable for users

 * through helper components that make manipulating and querying relevant attributes easy

Example: software project. Source files are tagged with `PROJECT=myproj,PROJECT_FILETYPE=source`.
Adding file to project is as easy as adding these two attribs, however user should be free from doing this manually.
Need to scope attribute namespaces, dev/project and business/project are not quite the same types of projects - a non-hierarchical namespaces on attributes themselves? Seems to be getting complicated.

A naming context style attributes, serialized to disk? Needs efficient lookup in huge context graphs...
