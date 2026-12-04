+++
title "Unstructured UI design notes"
+++

#### Unstructured UI design notes

[Various UI style guides](https://aresluna.org/ui-style-guides/)

Right clicking an item brings up (fades in, curtains in) an (almost) fully-fledged window with clicked object positioned in window's top left corner.

# Persistent system snapshots

Persistence snapshot indication light in the top right corner:

  * when green, system is currently synced to disk and even if you forcedly power off it will recover to current state (persistent)
  * when yellow, minor actions unsaved (like newly started application)
  * when red, major actions unsaved (like typing in new data).
  * when red-yellow stripes flowing, system is syncing to disk.
  * turning into yellow-green stripes and then becoming green when snapshot is committed.

Click indicator light to force snapshot.

Snapshot Manager - application to list snapshots, their integrity status (ok, some parts unrecoverable, critical parts unrecoverable - cannot be used for running), freezing and unfreezing snapshots - useful for post-mortem analysis f.ex.
Disk usage monitor displays amount of data taken up by snapshots and how much can be freed (all snapshots except two most recent and frozen ones).

---

Global shortcut: 
**Open** - bring up document search and creation window. Allows to find documents and applications and manipulate them (run, edit etc). Behaves much like a general file manager (Dolphin).

**Address book** - brings up address book window which serves as a central Contact List for every contacted person. Search/filter navigation, can add new contacts by means of user search or direct entry. User search can be performed by any associated program (mail, skype, icq, any other protocol allowing search). From address book user communication may be initiated - write an email, send a skype IM, make a skype call, invite to netmeeting video conference - spectre of activites depends on installed software.
Regular IM programs don't have their CLs - they use different views into Address Book instead. You can have apps mark some contacts as having new incoming communications, make them float on the desktop or pop up notifications about such activities.
User communication history is logged and available via Address Book as well - all calls, IMs, emails exchanged are logged and available as timeline view (+search).

Один из простых экранов для начала:
Login screen - more or less Vista-like, with finger scanner window in the center, prefilled username above it. Possible changes: better user selection, probably a carousel view activated by Alt-Tabbing (i.e. alt-tab shows a rotating ring of users and activates next one, much like ring application switcher in Compiz).
On top, a mac-safari-dialog-like pop-down window with "Restoring snapshot..." and progress bar - when resuming system it will restore running state in the background after getting to the login screen.
Poweroff and reboot buttons in bottom left corner.

**Desktop/Workspace:**
challenges - should be possible to launch some central menu quickly - keyboard shortcut + analogue of "start" button - or active screen edge (or corner) for activating the Open dialog (see Global shortcuts above).
Variant: turn the desktop surface into a file manager itself. No need to save files "to desktop" if desktop can show any particular selection of files from the whole filesystem.

**Pull down menus, especially nested ones are very unhandy and error prone - avoid as much as possible.**

Plasma widgets (aka Mac Dashboards) - handy way to organize several utility apps. Challenges - how to indicate important updates to dashboard when it's not visible?

**Running applications:** probably use Mac-like bar for running apps and shortcuts for quick launch.

**Systray:** some applications might want to display important information, but most of the time it's the waste of screen space. Need place to allocate "always" visible icons. Maybe in the running apps bar itself - just some app icons will fade out and some become smaller when inactive, showing an analogue of system tray. When runbar is active again (mouse hover, key shortcut) - app icons fade in and grow back again.

Applications that might be interesting to be always visible: network signal strength and connection status, network traffic in/out, current keyboard layout, recently plugged in devices, audio or music playback volume. 
Otoh, while traffic counters and keyboard layout might be required to be visible, network signal and plugged in devices may show briefly (jump up like on mac and then fade out) only when changes occur.

**Archie-like command system:** press F1 and then type a few letters to enter a command. Commands show expected autocompletion (which can be typed over if you keep typing), press enter whenever you see appropriate command to start it. (Same can be done with voice command).

**Applications:**
Interaction-centric model. Actions with and on documents like "save from", "copy to", "share with" etc are logged with complete timeline.
Challenges - get rid of nested pulldown menus as much as possible. Ideally minimum amount of 1-level pull downs.
Placing menus on top of the screen is preferred due to usability reasons. "Toolbar" icons can be placed in the same top line to help aiming. Adjust toolbar icon sizes to fit Fitt's automagically (if you click Open 22 times, it will be slightly bigger than the rest of the toolbar - although, this could backfire).

**Window decorations:** challenge - find a way to manipulate window without window decorations and extra keys.
E.g. window title can briefly fade in when window is activated, so generally no need to display it all the time.

This is in contrast with e.g. Nitpicker where it should be always possible to tell the security realm each app runs in.

### Concepts of UI Architecture

Visual representation is built using basic elements:

 * Panel (have a ''layout'' - aligned, stacked, hbox/vbox, NWES (a.k.a LRBT), with absolute positioning & s.o.; can have a header and footer; everything inside is components and/or panels)
 * Component (button, label, input, icon...)

Nothing else, Desktop is a panel with icons as components and with optional panels at sides (so it must have the ability to stick other panels also, not just fit).

Some simple language to build panels, API (as a server, to fit in the UI communication scheme) and GUI Builder must be provided.

Language, for example (or Pythonic, w/o brackets):

```
[panel Desktop nwse desktop.png
   [icon 32. 16. stretch icon.png] # w/h - 32, t/l - 16
   [icon 32. 16 64 stretch icon.png] # w/h - 32, t - 16, l - 64
   [panel LeftBar vbox 
     [icon 32. 16 icon.png]
   ]
   ...
]
```

Example from Qt Declarative QML:

```
import Qt 4.6

Rectangle {
    id: container
    property string label
    signal clicked
    radius: 5; border.color: "black"
    color: mouse.pressed ? "steelblue" : "lightsteelblue"
    gradient: Gradient {
            GradientStop { position: mouse.pressed ? 1.0 : 0.0; color: "steelblue" }
            GradientStop { position: mouse.pressed ? 0.0 : 1.0; color: "lightsteelblue" }
    }
    MouseRegion { id: mouse; anchors.fill: parent; onClicked: container.clicked() }
    Text { anchors.fill: parent; text: container.label; anchors.centerIn: parent }
}
```

### Talks

про разрешение уи в сантиметрах:
design sketches made for 3 main resolutions:
  * 900x900 for big-resolution desktops found in big computers
  * 600x600 (or 800x600) representing medium-resolution mobile devices
  * 480x320 and 320x480 for low-resolution mobile devices in landscape and portrait orientations

Вот такая хренька должна быть доступна в UI для автоматизации задач, вместо cmdline:
  * [Lily Tutorial 1](http://www.vimeo.com/625084) - **dead link**

### Links

 * [Architecture Draft](http://dabbleboard.com/draw?b=Guest244198&i=0&c=9a9fdedbd6bd3aa9c3216e1e21e205523d9275f6) - **dead link**
 * [Menu Sketches](http://dabbleboard.com/draw?b=berkus&i=9&c=1239473d17a1e19c6a718af49d3ac381db0c7f8f) - **dead link**

#### Concepts, Modern & Future OS

 * [Pie menus in D&D](http://www.crunchgear.com/2010/02/10/hands-on-dd-on-the-microsoft-surface/)
 * [Qt: A Lighthouse with windows](http://labs.trolltech.com/blogs/2010/02/10/a-lighthouse-with-windows/)

 * [enso](http://www.humanized.com/enso) + [quicksilver](http://www.youtube.com/watch?v=EBvFUhTqKK4)

 * [Tangible Interfaces](Tangible-Interfaces.md)
 * [Zooming UI](Zooming-UI.md)
 * [Locus OS Concept](http://www.youtube.com/watch?v=1IxG6Su__n4)
 * [Slicker](http://slicker.org/index.php?page_id=107&language=en) ([Usability PDF](http://slicker.org/setup/files/usability.pdf)) -- note: use wayback archive or find the pdf in local saves.
 * [10/GUI](http://www.techcrunch.com/2009/10/13/10gui-one-very-slick-desktop-multi-touch-concept-video/)
 * [Xanadu UI Model](http://xanadu.com/zigzag/fw99/XUmodel.html)
 * [IPad Application Design](http://mattgemmell.com/2010/03/05/ipad-application-design), [Nexus vs IPhone](http://www.macworld.com/article/146788/2010/03/nexus_one_iphone.html)
 * [Future OS (File System) by Hyperworlds](http://hyperworlds.org/futureos.html)
 * [WinPhone 7 Series OS](http://www.wired.com/gadgetlab/2010/02/microsoft-phone/), [Microsoft Courier OS](http://www.youtube.com/watch?v=pFQWc79TYcU)

 * [Archy](http://en.wikipedia.org/wiki/Archy)
 * [Remem](http://www.remem.org/)
 * [low-level, GPU memory management](http://lwn.net/Articles/257417/)

#### Principles & Rules
 
 * [no modality](http://humanized.com/weblog/2008/07/18/designing-without-modal-overlays/)
 * [10 outdated UI elements](http://www.engadget.com/2010/01/21/editorial-10-outdated-elements-of-desktop-operating-systems/)
 * [mozilla way of touching](https://wiki.mozilla.org/Mobile/UI/Designs/TouchScreen/Proposal8)

#### Existing architectures

 * [Mac OSX Quartz & Aqua concept](http://arstechnica.com/apple/reviews/2000/01/macos-x-gui.ars/2)
 * [Mac OSX 10.4 architecture](http://arstechnica.com/apple/reviews/2005/04/macosx-10-4.ars/13)
 * [new XOrg architecture](http://www.freesoftwaremagazine.com/columns/the_new_xorg_features)
 
 * [DRM Architecture](http://archive.netbsd.se/view_attachment.php?id=7707980.96719)

 * [doc@trolltech.com](http://doc.trolltech.com)
 * [Qt Declarative UI](http://labs.trolltech.com/blogs/2009/05/13/qt-declarative-ui/)

#### Rendering libraries

 * [AGG](http://www.antigrain.com/)
 * [DirectFB](http://www.directfb.org/)
 * [Gallium 3D](http://wiki.freedesktop.org/wiki/Software/gallium)
 * [Cairo](http://en.wikipedia.org/wiki/Cairo_%28graphics%29)
 * [AmantiVG (2D)](http://www.amanith.org)

Resume:

 * Large targets are good 
 * It is much better when there is a minimum of things on your screen (even hidden from user) [+](http://habrahabr.ru/blogs/design/81564)
 * fingers are not good at clicking

### Drafts

#### Windows Shelf

The main idea of the shelf variant is to make the actions with choosing windows similar to taking books from bookshelf.

So, desktop is a concept of horizontal windows stack: any count of minimized (shown as back strips of books) windows - right shelf, then the opened current window (or several) (a blank list or list with text - "opened book"), and then, again, any count of minimized windows - left shelf. When working with single application, shelves are hidden. When user needs to open one of background applications, he opens a shelf with mouse (ring or little finger for multi-touch), then selects a required window, looking at titles like on backstrips, then clicks it (tips it with any finger), so window is expanded (or stacked near the existing window if multi-window mode is on).

Основная идея - в представлении активных окон (и действий с ними) в виде, схожем с книжной полкой.

Таким образом, рабочий стол представляет из себя горизонтальную стопку активных окон: любое количество свёрнутых (показанных в виде корешков книг) окон - правая полка, затем текущее открытое окно (или несколько) (чистый лист или лист с текстом - "открытая" книга), а затем снова любое количество свёрнутых окон - левая полка. Во время работы с одиним приложением, полки скрыты. Когда пользователю нужно открыть одно из фоновых приложений, он открывает полку кликом мыши (вытягивает мизинцем или безымянным пальцем в случае мультитача), затем выбирает нужное окно из представленных "корешков", кликает по нему (или выбирает пальцем), окно автоматически перемещается к краю полки и разворачивается на весь рабочий стол (или становится рядом с существующим окном в режиме с несколькими окнами). 

![the shelf](image/metta-ui-02-shelf-small.jpg)

Drawbacks:

 * User needs to remember in what shelf (left or right) his window is located. If there will be a way to make him easily know where window is, the problem will be solved.
 * If there is a large amount of windows in the shelf, user need to pull it through the screen.
 * Desktop becomes visually vertical (or even non-free), seems there is no space at the left or right for zoom or another actions because of shelves. (may be it is no matter if shelves will be hidden when user works with opened applications)

#### Events

Events are stacked vertically, as an opposite to horizontal shelves. There is a concept of endless events queue, which is divided in two parts: read events and unread events. When event appears, it is attached to the top side of window (from this moment, the most recent event is nearest to the top of the window, the events that appeared previously are moved up and then are hidden from desktop). When event is matched as read (touched with mouse or finger), it moves to the bottom of the window and previous event becomes most recent at the top, so user can see the full history. To see the full list of events (read or new), user moves current window down or up (with palm, for example) according to what he wants to see - so window is not fully visible, but the required part of events queue is seen.

![events](image/metta-ui-03-events-small.jpg)

----

Drag app window and drop to other box in Network Neighborhood to run it's UI there.

 * derives from BeOS-inspired app separation to server part and UI part - the server part stays on local box, while UI can migrate.
 * should be relatively easy to migrate server part as well.

----

Some ways to achieve userfriendly interface:

 * No text mode
 * Data persistence
 * Rich, friendly UI. Some navigational bits of Archie would be good to have from grounds up
 * Component based architecture, allowing constructing system out of blocks by choosing the ones you like more.
   * even connecting applications that would otherwise be command line utilies, using a graphical connection tool similar to CLAM makes it possible to create sophisticated and more flexible than unixish one-input - one-output command chaining. (a small toolbox icon on the main desktop, which opens this "tasklet" manager with a prepopulated set of ready-to-go tasklets)
