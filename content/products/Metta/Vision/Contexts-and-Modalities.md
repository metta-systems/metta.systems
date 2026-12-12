+++
title "Contexts and Modalities"
weight 4
+++

Central to your workflow are modalities, or contexts. We'll call your current context the "focus context" or simply your focus. Managing the foci efficiently is what makes Metta worthwhile.

#### How are contexts created?

While you are working on something, you might realise that your current setup lends itself well for some kind of work. In this case just click on "Create Context" button and your current focus setup will be remembered under some name. Recalling a context by name will bring up entire environment as it was before.

You can add special properties into your current modality, like "Do Not Disturb" or "Show me all news related to XYZ continuously".

#### How are contexts persisted?

Contexts are always there, and you are always in some context. When you first start playing with Metta, there's only one default context and you use it without noticing. Whenever you grow ready for adding new contexts your just click "Create Context" button and get a new one right away.

Recalling a different context remembers current context as it is and restores the new context in its place.

Metta may guess that you need a modality change, for example, when it sees that you are visiting a website recorded as part of some modality. To improve guesses Metta should take into account some other factors, but this needs more research first (on some prototype implementation).


# Presentation mode

когда ты ведешь презентацию, открываешь ее на весь экран например, система сама переходит в модальность Presentation - отключаются все попап диалоги и нотификации, все звуковые оповещения, и ни одно событие в системе кроме `BATTERY_LOW` не может украсть у окна презентации фокус. в таком вот духе


##### Contexts

http://www.remem.org/ The Remembrance Agent - Context data miner.

http://en.wikipedia.org/wiki/Memex - Associative trails


Contexts - the kind of activity you have at your computer. For example, a Chat context would definitely enable all popups and sounds and open multiple chat windows and have a browser preloaded in case
your peers share some links.
On the other hand a Presentation context will suppress all popups (your colleagues love to see these "Oh, honey, it was great last night" bubbles during presentations or even worse, don't they?), set your status as DND everywhere, suppress sounds and other programs like wifi password dialogs - all you don't need to get in the way when giving presentation.
A Screensaver context would kick in when screensaver activates or you lock the screen manually. It will set you to Away everywhere (or even Not Available - depending on options available in particular IM protocol), it will reserve whole screen space for running the screensaver app - no more popups _getting through the screensaver_ like it sometimes happens on X11 with badly written apps, and run it with specified process priority.
You can have a Browsing context for example, too. It will fire up your favourite browser(s), have it open the sites you read regularly without need to reopen tabs or load a saved web profile manually.

Hope you can see the power of contexts already.
