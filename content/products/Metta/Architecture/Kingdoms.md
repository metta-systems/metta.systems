+++
title "Kingdoms"
+++

Access control based on credentials and access control lists, be it per item or per user/group approach, is often too much or not enough.

The `capabilities` approach comes handy. In  short, it works like this:
- an object A gives an object B some kind of token, which uniquely defines actions that B can perform on A.
- B then uses this kind of token to access A's services (`methods`)
This scheme has the best of credentials and access lists approaches, namely once the token has been given out (`credentials verified`) it can be used to access peer's resources until revoked (`access list established`).

Though, to limit impacts of this system for a wide use, there should be invited a system known as `domains` or `trust domains`. 

There are objects (`components`) that participate in achieving a particular task, they are bounded around a single Core Communication Component (known as C³). People familiar with `teams and chieftains` protection scheme will see that C³ is the chief here. Components never communicate peer-to-peer, all communications take place through C³.

The group of worker units around C³ (or `Chieftain`) form a domain, 
that freely exchanges trust tokens (`capabilities`) between its members.

In an ideal world we would have a set of such C³ teams representing each executing tasks, they would connect and communicate in a self-controlled manner.
However, they usually run on real hardware, which is limited and therefore must be virtualised.

All C³'s in a system communicate through a Master C³ called Master 
Chief or `The King`. The King allocates and virtualizes resources needed for proper execution of Chiefs and also maintains communications between them. As with worker units, Chiefs never communicate peer-to-peer.

The King with its vassal Chieftains form a Single Computer Domain, which represents a single machine on the network. As with lower level domains, members of Computer Domain can exchange trust tokens freely.
Several Kings can be concentrated around a Queen, which is the Chief of the Local Network Domain or, in other words a Kingdom. Unlike the below levels, Kings in a Kingdom can talk peer-to-peer, but the sole role of the Queen is to deliver trust tokens and establish Global Network communication.

Queens manage peer-to-peer communications by passing all traffic through them, giving proper tokens and then redirecting clients to do their own communication. For security purposes there can be more than one Queen in the domain. The other Queens (called `Princesses`) passively observe traffic and in case of emergency situation take control over.

The outer world communication is done entirely through the Queen. To enable this, Queens are not participating in a higher level domain, but establish a Neighbourhood Protocol (`Assembly`?), which allows Queens to talk peer-to-peer without establishing trust relationships.


Workers

Workers 

Workers
