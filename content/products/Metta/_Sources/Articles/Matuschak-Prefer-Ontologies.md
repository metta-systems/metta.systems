+++
title "Tags are an ineffective association structure"
draft #true
+++
> [Prefer associative ontologies to hierarchical taxonomies](https://notes.andymatuschak.org/z29hLZHiVt7W2uss2uMpSZquAX5T6vaeSF6Cy) -- Andy Matuschak 

> Let structure emerge organically. When it’s imposed from the start, you prematurely constrain what may emerge and artificially compress the nuanced relationships between ideas.
>
> Our file systems, organizational structures, and libraries suggest that hierarchical categories are the natural structure of the world. But often items belong in many places. And items relate to other items in very different hierarchical categories.
>
> Worse, by presorting things into well-specified categories, we necessarily fuzz their edges. Things don’t always fit _exactly_. Maybe once enough new ideas are collected, a new category would emerge… except you can’t see its shape because everything’s already been sorted. And because everything’s already been sorted, further sorting requires undoing existing structure.
>
> It’s better to let networks of related ideas to gradually emerge, unlabeled: [Let ideas and beliefs emerge organically](https://notes.andymatuschak.org/zR5J4ZucL8A9xTWBmDZpNJQ). Once you can see the shape, then you can think about its character. This is one reason why [Evergreen notes are a safe place to develop wild ideas](https://notes.andymatuschak.org/zE92ANLEszr5pwoYatKzka8).
>
> But beware: [Tags are an ineffective association structure](https://notes.andymatuschak.org/zojJRcfGstU2Ss6JRMzd15).
>
> One consequence of following this advice: [It’s hard to navigate to unlinked “neighbors” in associative note systems](https://notes.andymatuschak.org/zPpqLzE6VWKxXF6BpsAfr4C).

## Tags are an ineffective association structure

Tags are an easy way to relate heterogenous items, but they’re quite a low-signal way of describing relationships.

All items with a given tag are presented as being related… but it’s hard to see how. They’re just a jumbled, unordered list.

Some of those items are more relevant to a particular tag’s topic than others, so we should [Prefer explicit associations to inferred associations](https://notes.andymatuschak.org/z8Ubad66AWp7ZLShUmRu3vu).

Some of those items have only a few sentences touching on a tag, but the tag is associated with the whole item. We should [Prefer fine-grained associations](https://notes.andymatuschak.org/zS27HJzP3uD366crN7PYDQU). Relatedly, tags are often pretty vague or broad. Better to link to associate ideas more precisely.

And sometimes, it would be very helpful to have a few words of context about _why_ an item relates to a particular tag. We should [Prefer labeled associations](https://notes.andymatuschak.org/zRaJxQBJgbD5wgRYLoqTpa3).

## Prefer explicit associations to inferred associations

When building an interconnected personal knowledge base, is it critical to build all the associations by hand? Tools like DEVONthink use machine learning to suggest “related” notes. And on the web, one’s history (perhaps even contextualized within a single tab’s timeline) can suggest some relationships between content. Or: can we just use search functionality when we want to navigate around a set of ideas?

Tools like these can be helpful for scaffolding the associative process, and they can serve as a second place to look for linkages, but we shouldn’t rely on them to do all the work.

First: the process of thinking about the relationships between items is part of how you can [Do your own thinking](https://notes.andymatuschak.org/zLdprTyt7Ca2z2LUGLtFMSs). It forces you to engage with new material more deeply.

Second: you want your associations to be high-signal so that you don’t have to try to evaluate some unordered list of links. Being able to quickly evaluate such a list without navigating among the items requires that you remember what all those items contain. Tightly-curated associations will be higher-signal.

Third: your terminology will evolve over time, so text-based linkages aren’t going to help long-term.

## Prefer fine-grained associations

Links between materials in an information system can be fine-grained (like a citation in the middle of a sentence of a paper) or coarse-grained (like a “see also” section).

It’s generally better to make fine-grained associations. For instance, rather than evaluating a jumbled list of papers related to the paper you’re reading, it’s more helpful to see that I noticed paper X relates to paragraph N.

This is particularly true when links are bidirectional, since you’ll need help to see why the “backwards” relationship makes sense.

## Prefer labeled associations

Edges linking nodes in information systems should themselves be labeled in some way which contextualizes the association. It’s often not enough to say “X is related to Y”: better to say “X goes into more detail about Y in the context of Z.”

The extra context will be a cue for your memory or evaluation of the linked material, which will help you effectively navigate the knowledge graph and retrace your former thought processes.

## It’s hard to navigate to unlinked “neighbors” in associative note systems

[Evergreen notes should be densely linked](https://notes.andymatuschak.org/zF8xCU4BwXwbmSyp7tmff9i), and if you follow the advice in [Prefer associative ontologies to hierarchical taxonomies](https://notes.andymatuschak.org/z8SU3r8xyZyvwRhyDdJasJ2), you’ll find it’s easy to navigate along trails of related ideas. But if several notes are related topically, or related _through_ another note, it’s difficult to navigate between them by the in-note links.

One example: if you have many small notes about techniques for solving problems in cloud systems, it may be helpful to see those “neighbor” notes when viewing a particular note. They’re not directly related, so it doesn’t make sense for them all to link to each other. You could make a “hub” note called “Solving problems in cloud systems” which contains links to all those notes, but you still wouldn’t be able to see those neighbors _from_ a given note. You lose the [Peripheral vision](https://notes.andymatuschak.org/z4geAr5cERWdJPrdhU5gy3N) of the backlinks section—you’d have to navigate to the “hub” note first.

Two solutions:

- “Outline notes” can create pseudo-hierarchies with order and structure by linking to many child notes. Then we need the UI to support navigating between neighbors “through” these outline notes.
- Tags (especially hierarchical tags) can help, but they lack authored order and structure: [Tags are an ineffective association structure](https://notes.andymatuschak.org/zojJRcfGstU2Ss6JRMzd15).
