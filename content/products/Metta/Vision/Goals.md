+++
title = "About"
draft = true
+++

My goal is to make Mettā the platform for social, efficient and fun life on the internet. I call such internet egocentric, because it revolves around your needs and desires. It's not about corporations and websites, it's about your personality, you creating and sharing with your friends and colleagues.

### Hello there.

I'm going to describe a "sideways" architecture view of Metta. Sideways means we view architecture from both low and high levels at the same time.

Low level architecture I will also call "mechanisms" - this is the "how" of the implementation. High level is also known as "policies" - this is the "what" and the "why" of my system.

Understanding the "why" gives us better view of "what" is needed. Understanding the "what" brings us to "how" it is done.

### So, why?

Metta aims to be your mithril compass, that is, a device powerful in determining what is worth and what is not worth doing, in determining when it is the right time for doing so and also on doing the things it can do, without taking up your time.

Imagine a device that knows your habits, your medicinal prescriptions, your work schedule and deadlines, synchronized to your circadian rhythms. A device designed to make your everyday life easier and more pleasant. This is "why".

I have chosen three essential areas where I target current system: mobile, multimedia and social. Mobile means accessing all data when on the move, being able to do your tasks even when away from laptops or conventional internet access. Multimedia brings up not only text-based activities, but video, audio, presentations and everything else you might want to do with your device. Social keeps you connected with your colleagues, friends and, most importantly, family.

### What can make your everyday life more enjoyable?

Fun, of course.

With Metta it's fun to carry out your activities. Metta doesn't get in the way. Actually, it doesn't let other applications get in the way, too. It also predicts your actions and puts things where you will need them next, so once you reach out - they're already there. Fun!

Your information flows should become more organized and filtered. Information pressure is higher and higher every day and finding interesting bits and pieces becomes more and more exhausting. Metta's agents, filters and social recommendations will address finding things that actually interest you without spending too much time googling. Relevant data will be mined for you and presented the very moment you need it.

Metta will let you focus on things you do as deep as you want to - from a cheerful website skimming and chatting and whatnot to a very focused research work with no distractions. It helps you to do it by creating "managed distractions" called "contexts" or "modalities". In a given context, you arrange things how you like them and the system will remember it. You could give context a name if you want, so it is easy to recall it later.

You only need to have your work done, talk to your family and find yourself some good reading and entertainment, not necessarily on the net. You want your handheld and house devices to be a friendly, helping utilities. This is "what" Metta strives to achieve.

### The "how".

[](./Contexts-and-Modalities)

#### How associative data retrieval works?

Human memory works associatively - you remember bits and pieces of information with relation to other bits and pieces. Wouldn't it be nice to be able to tell your computer "show me that nice picture I saw on reddit a couple days ago"?

When you add some kind of thoughts about an object, you create an association. This association may be deepened and cross-linked and used to retrieve this object later.

Metta provides you with fully associative storage. Agents running in background may enrich this stored data with new links and relations they find. For things you found interesting and related to something else, the system may dig up and present hundreds more relations, filter and sort them and show to you when you try to recall it.

Folder heirarchies are a thing of the past. Users tend to build complicated and difficult to manage file systems, or alternatively drop all of their files into a single folder, usually Desktop. Instead of relying on the user to build a structure for organising their own data why don't we allow the computer to use information already present, and information supplied by the user to organise data.

Associative storage works like your external memory. It's a helper to your [exocortex](https://github.com/berkus/metta/wiki/Architecture#exocortex), it works even while you sleep to deepen your knowledge.

This concludes the public goals section, next up will be more technical description of "how" Metta achieves these goals.

### More technical "how"s.

___This page is still under construction___

#### How all your devices stay in sync?

There are no central servers, so how do devices see all the updates meant for them?

Metta organizes all devices into a network, each device running Metta is called a node. All nodes in a network communicate in a peer-to-peer fashion, without contacting any central servers.

Such a dynamic network needs constant updates of routing information, which could cause a lot of routing flood. A two layer scheme is implied - static nodes use netsukuku protocol to keep routing information up to date. Mobile nodes use combination of simpler high locality protocols with knowledge of multiple static routing nodes. Therefore, connectivity requirements are easier on mobile devices, which usually do not have enough battery power for full peer-to-peer communication all the time.

AP of CAP: Eventual Consistency of data between nodes. (TODO, @sa You can't give up partitioning in CAP)

The off-site backup system’s goals are to support recovery after a disaster by keeping snapshots of file systems at other Internet sites. The system spreads the data over many sites in order to balance storage and network load. This striping also allows very large file systems to be backed up onto a set of hosts with individually limited disk space. (@sa [Chord](http://pdos.csail.mit.edu/papers/chord:cates-meng.pdf))

#### How data security is achieved?

All network connections between Metta Nodes are end-to-end encrypted. There is simply no way to establish a non-encrypted session. (TODO)
The data storage on nodes is encrypted as well, with various sections of data encrypted with different keys, depending on requirements - someone else's data will be encrypted with their own keys.

#### How files are versioned and de-duped.

Our data is everywhere, and it's not always the same. Over time we end up with out of date copies, forked documents and lost copies and sometimes we wish we could just rewind to how our thesis looked last night.

Metta's assocfs uses content-addressable storage similar to git. An object has a content hash. Different objects have different hashes - saving a modified version will save a different object. Same objects will have same hash and will therefore be stored in the same location, providing transparent deduping.

No directories - so no problems with directories contents. Views (which act as a sort of a very dynamic directories) may contain both object hashes (to point to exact version) or UUIDs (to point to a versions tree).

----

_Excerpt from old front page - rework for Goals._

Being at the center of your personal internet means being social, mobile, giving you expressive freedom.

 * Multimedia
  1. View videos created by others, without delays, without hiccups.
  1. Listen to music and podcasts created by others, without delays, without hiccups, everywhere.
  1. Create your own videos and music easily, without tedious setup and grinding to a halt CPUs.

 * Augmented reality
  1. Lets you create environment around you, which anybody can see. Metta helps to keep this data closer to where it is used, making augmented reality experience fast and fluid.

 * Easy publishing platform
  1. Not owned by Facebook, Twitter or any other service - you own it, you control it.
  1. Copied redundantly over the network to provide backups.
  1. Synchronized automatically between all your devices.
  1. Access ranging from private to public, with easy control on who can see, edit, remix and provide feedback.

 * Social
  1. You decide whom you're talking to on the internets. You decide how open or close you are about it.
  1. Your relation with people around you influences the information flows coming through these people - an information "sieve" if you like.

 * Mobile
  1. There are no central authorities like DNS which could limit your accessibility, Metta will run in fully peer-to-peer fashion on all mobile devices, always connected.
