+++
title "Security"
+++

**This is a support/summary article, it doesn't bear any essential design decisions.**

> Operating systems must be flexible in their support for security policies, providing sufficient mechanisms for supporting the wide variety of real-world security policies. Such flexibility requires controlling the propagation of access rights, enforcing fine-grained access rights and supporting the revocation of previously granted access rights. Previous systems are lacking in at least one of these areas.

> Flask includes a security policy server to make access control decisions and a framework in the microkernel and other object managers in the system to enforce those access control decisions.

> It is more useful to define security policy flexibility by viewing a computer system abstractly as a state machine performing atomic operations to transition from one state to the next. Within such a model, a system could be considered to provide total security policy flexibility if the security policy can interpose atomically on any operation performed by the system, allowing the operation to proceed, denying the operation, or even injecting operations of its own.

> At the highest level of abstraction, the flexible security model for Flask is consistent with the Generalized Framework for Access Control (GFAC) \[2]. However, the GFAC model assumes that all controlled operations in the system are performed in the same atomic operation in which the policy is consulted, which is very difficult to achieve in a practical system and is the primary obstacle that the Flask system has had to overcome.

> The Flask security architecture is described here in the context of its implementation within a microkernel-based multiserver operating system. However, the security architecture only requires that the operating system include a reference monitor \[16, Ch. 10].

> The Flask prototype was derived from the Fluke microkernel-based operating system \[14]. The Fluke microkernel is especially well-suited for implementing the Flask architecture due to its lack of global resources \[14] and the atomic properties of its API \[13]. However, the original Fluke system was capability-based and was not in itself adequate to meet the requirements of the Flask architecture.

 * [+] lack of global resources
 * [+] atomicity of API calls

The Flask security architecture provides three primary elements for object managers.
 1. the architecture provides interfaces for retrieving **access, labeling and polyinstantiation decisions** from a security server. **Access decisions** specify whether a particular permission is granted between two entities, typically between a subject and an object. **Labeling decisions** specify the security attributes to be assigned to an object. **Polyinstantiation decisions** specify which member of a polyinstantiated set of resources should be accessed for a particular request.
 2. the architecture provides an access vector cache (AVC) module that allows the object manager to cache access decisions to minimize the performance overhead.
 3. the architecture provides object managers the ability to register to receive notifications of changes to the security policy.

Object managers are responsible for defining a mechanism for assigning labels to their objects. A control policy, which specifies how security decisions are used to control the services provided by the object manager, must be defined and implemented by each object manager. This control policy addresses threats in the most general fashion by providing the security policy with control over all services provided by the object manager and by permitting these controls to be configurable based on threat. Each object manager must define handling routines which are called in response to policy changes. For all uses of polyinstantiation, each object manager must define the mechanism by which the proper instantiation of a resource is chosen.

 * security context (opaque string) and security identifier (integer) (SID known/used by the nucleus to provide security info to object managers)

> An interesting aspect of the Flask microkernel is the controls that are imposed on relationships between objects. In Fluke, these relationships are defined through the use of object references (e.g. the state of a thread contains an address space reference). Unfortunately, these references are used in many different ways, in contrast to the way in which read and write access modes are used to control access to kernel objects. For example, a reference to an address space may be used to map memory into the space or to export memory from the space. Hence, Flask introduces separate controls over these relationships and provides finer-grained control than Fluke.

> have equal SIDs, while others involve explicit permissions, as described in detail in \[44, Sec. 3]. <- #DFN

> The need for effective atomicity stated in Section 2 is achieved by imposing two requirements on the system. The first is that after completion of a policy change, the behavior of the object manager must reflect that change. No further controlled operations requiring a revoked permission can be performed without a subsequent policy change. The second requirement is that object managers must complete policy changes in a timely manner.

This first requirement is only a requirement on the object managers, but it results in effective atomicity of system-wide policy when coupled with a well-defined protocol between the security server and the object managers. This protocol involves three steps.
 1. First, the security server notifies all object managers that may have been previously provided any portion of the policy that has changed. 
 2. Second, each object manager updates its internal state to reflect the change. 
 3. Finally, each object manager notifies the security server that the change is complete.

Sequence numbers are used to address the interleaving of messages providing policy decisions to the object managers and messages requesting changes to the policy. Both the synchronization protocol, which has been implemented, and an alternative approach based on theories of database consistency are described in \[45, Sec. 6]. <- #DFN

The latter solution was drawn from a model of transactional consistency, but solutions related to distributed shared memory consistency may also serve as useful models.

> Two properties of the Fluke API simplify revocation in the microkernel: it provides prompt and complete exportability of thread state and guarantees that all kernel operations are either atomic or cleanly subdivided into user-visible atomic stages \[13].

> The current Flask security server prototype implements a security policy that is a combination of four subpolicies: multi-level security (MLS) \[3], type enforcement \[6], identity-based access control and dynamic role-based access control (RBAC) \[10]. The access decisions provided by the security server must meet the requirements of each of these four subpolicies. The policy logic for the multi-level security policy is largely defined through the security server code, aside from the labels themselves. The policy logic for the other subpolicies is primarily defined through the policy database language.

> There have been several recent projects that do consider flexible tools for configuring the security policies (e.g., Adage \[53], ASP \[8], Dynamic DTE \[15], ARBAC \[41]) that nicely complement the Flask effort by potentially providing ways to manage the mechanisms provided by Flask.

#### Inflexibilities

> The third potential source of inflexibility is the amount of state information available to the security policy for making security decisions. Based upon our previous analysis of policies for DTOS, the provision of a pair of SIDs is sufficient for most policies \[43, Sec. 6.3]. However, the limitation to two SIDs is a potential weakness in the current Flask design. The description of the Flask file server in Section A.1 identifies one case where a permission ultimately depends upon three SIDs and must be reduced to a collection of permissions among pairs of SIDs. An even worse situation is if the security decision should depend upon a parameter to a request that is not represented as a SID. Consider a request to change the scheduling priority of a thread. Here the security policy must certainly be able to make a decision based in part on the requested priority. This parameter can be considered within the current implementation by defining separate permissions for some classes of changes, for instance, increasing the priority can be a different permission than decreasing the priority. But it is not practical to define a separate permission for every possible change to the priority.
> This is not a weakness in the architecture itself, and the design could easily be changed to allow for a security decision to be represented as a function of arbitrary parameters. However, the performance of the system would certainly be impacted by such a change, because an access vector cache supporting arbitrary parameters would be much more complicated than the current cache. A better solution may be to expand the interface only for those specific operations that require decisions based upon more complex parameters, and to provide separate caching mechanisms for those decisions. The Flask prototype provides a research platform for exploring the need for a richer interface to better support policy flexibility.


> All measurements in this section were taken using the time-stamp counter register on a 200MHz Pentium Pro processor with a 256KB L2 cache and 64MB of RAM.


\[2] M. D. Abrams, L. J. La Padula, K. W. Eggers, and I. M. Olson. A Generalized Framework for Access Control: An Informal Description. In Proceedings of the 13th National Computer Security Conference, pages 135–143, Oct. 1990.

\[3] D. E. Bell and L. J. La Padula. Secure Computer Systems: Mathematical Foundations and Model. Technical Report M74-244, The MITRE Corporation, Bedford, MA, May 1973.

\[6] W. E. Boebert and R. Y. Kain. A Practical Alternative to Hierarchical Integrity Policies. In Proceedings of the Eighth National Computer Security Conference, 1985.

\[8] M. Carney and B. Loe. A Comparison of Methods for Implementing Adaptive Security Policies. In Proceedings of the Seventh USENIX Security Symposium, pages 1–14, Jan. 1998.

**Flask Network server implementation details:**
\[9] A. Chitturi. Implementing Mandatory Network Security in a Policy-flexible System. Master’s thesis, University of Utah, 1998. pp. 70. http://www.cs.utah.edu/flux/flask/.

\[10] D. F. Ferraiolo, J. A. Cugini, and D. R. Kuhn. Role-Based Access Control (RBAC): Features and Motivations. In Proceedings of the Eleventh Annual Computer Security Applications Conference, Dec. 1995.

\[13] B. Ford, M. Hibler, J. Lepreau, R. !McGrath, and P. Tullmann. Interface and Execution Models in the Fluke Kernel. In Proceedings of the 3rd USENIX Symposium on Operating Systems Design and Implementation, pages 101–116, Feb. 1999.

\[14] B. Ford, M. Hibler, J. Lepreau, P. Tullmann, G. Back, and S. Clawson. Microkernels Meet Recursive Virtual Machines. In Proceedings of the Symposium on Operating Systems Design and Implementations, pages 137–151, Oct. 1996. **\[fluke-rvm.pdf]**

\[15] T. Fraser and L. Badger. Ensuring Continuity During Dynamic Security Policy Reconfiguration in DTE. In Proceedings of the 1998 IEEE Symposium on Security and Privacy, pages 15–26, May 1998. **\[dtefw-oak98.pdf]**

\[16] M. Gasser. Building a Secure Computer Systems. Van Nostrand Reinhold Company, 1988.

\[41] S. G. Ravi Sandhu, Venkata Bhamidipati and C. Youman. The ARBAC97 Model for Role-Based Administration of Roles: Preliminary Description and Outline. In Proceedings of the Second ACM Workshop on Role-Based Access Control, pages 41–50, Nov. 1997.

\[43] Secure Computing Corp. DTOS Generalized Security Policy Specification. DTOS CDRL A019, 2675 Long Lake Rd, Roseville, MN 55113, June 1997. http://www.securecomputing.com/randt/HTML/dtos.html

\[44] Secure Computing Corp. Assurance in the Fluke Microkernel: Formal Security Policy Model. CDRL A003, 2675 Long Lake Rd, Roseville, MN 55113, Feb. 1999. http://www.cs.utah.edu/flux/flask/

\[45] Secure Computing Corp. Assurance in the Fluke Microkernel: Formal Top-Level Specification. CDRL A004, 2675 Long Lake Rd, Roseville, MN 55113, Feb. 1999. http://www.cs.utah.edu/flux/flask/

\[53] M. E. Zurko and R. Simon. User-Centered Security. In Proceedings of the New Security Paradigms Workshop, Sept. 1996.

Assurance:

 * Flexibility to support a wide range of security policies.
 * Transparency to applications, except those specifically designed to be security aware.
 * Minimal performance impact by the security mechanisms.
 * Assurability through modular design.


#### Security System ideas

 * No separate root user. An "admin" role instead which can be given to users who need to administrate computer.

Gaining admin capability is by running `/applications/system/admin` command, which will ask you for separate elevation password (different for each user).
