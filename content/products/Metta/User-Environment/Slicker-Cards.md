+++
title "Cards (since 27.05.2013)"
+++
#slicker #ui 

![slicker-large](../image/slicker-large.png)

![slicker-menu](../image/slicker-menu.png)

![slicker-infocenter](../image/slicker-infocenter.png)

![slicker-comparison](../image/slicker-comparison.png)

From http://slicker.org/setup/files/slicker_redesign_paper.pdf:

![slicker_redesign_paper](../image/slicker_redesign_paper.pdf)

From http://slicker.org/setup/files/usability.pdf (december 2009)

![slicker-usability](../image/slicker-usability.pdf)

## Cards (since 27.05.2013)

![slicker-cards](../image/slicker-cards.png)

Cards provide a frame work for embedded applets to be docked at the edge of the screen. These cards are "stackable" and provide a "retractable/extendable" work area.

There are several basic areas of the Cards — the TitleApp, notification icon, more arrow, app space, launch button, popup.

The TitleApp area by default reflects the name of the Kard, other applets can be written for this area, such as quicklaunch, Mixer, Instant Messenger controls.

The Notification Icon provides the Kard Applets a way of communicating with the user when the Kard is retracted. If more than one Applet needs to notify the user, then the icon will flash, and, if it is necessary, cycle through requesting applets Notification icons.

The Popup area provides a mechanism for applets to notify the user of events in a more intrusive and noticable way, that provides more information to the user. The user will be able to control how long this popup should be visible, or whether it should wait for user interaction (all on a per applet basis) ... the applet has the ability to over ride these settings in cases of critical notifications, but should allow the control of this to be managed by the user, along with any special effects used to display it.

The Appspace is an area in the Kard that the selected applets display in. Applets should have "break" points that will allow the Cards to split them out horizontal in the event the Kard is placed on the right or left sides of the screen. Applet examples would be the default kmenu, kprocess, sysinfo, PIM, IM, and media-player applets. Also a Custom menu applet would be built into the Cards to allow the user to create a custom menu.

The MoreArrow is an indicator that the card is either retracted or extended, and provides a "non-active" area to click on to extended/retract the card.

The Launch button, a button located at the base of the card, and remains their even when the card is extended, this also provides a place to allows a dedicated card to be created by the applet developer, which allows for special functions even while the card is retracted. (example kmenu, or possibly an IM applet)

## Slicker layout

Here are the colours used in my design for what is being called Slicker. In each case there is the colour block followed by the use of that colour and then the RGB and hex values. The colours are mainly based on a grey-blue to keep them quite neutral and I have kept the basic selection to a minimum as I think the function of the Kicker/Slicker is to work without being distracting. I suggest that these colours are used as the default but also that the user may choose their own.

-   Text Colour **R:74 G:75 B:79 @<font style="background-color: black; color:#4A4B4F">#4A4B4F</font>@
![slicker-text-colour](../image/slicker-text-colour.jpg)
-   Arrow Colour R:127 G:127 B: 127 @<font style="background-color: black; color:#7F7F7F">#7F7F7F</font>@
![slicker-arrow-colour](../image/slicker-arrow-colour.jpg)
-   Separator Colour **R:172 G:174 B: 182 @<font style="background-color: black; color:#ACAEB6">#ACAEB6</font>@
![slicker-separator-colour](../image/slicker-separator-colour.jpg)
-   LCD Panel BG Colour R:194 G:194 B: 202 @<font style="background-color: black; color:#C2C2CA">#C2C2CA</font>@
![slicker-lcd-panel-bg-colour](../image/slicker-lcd-panel-bg-colour.jpg)
-   Rear Card BG Colour **R:211 G:214 B: 223 @<font style="background-color: black; color:#D3D6DF">#D3D6DF</font>@
![slicker-rear-card-bg-colour](../image/slicker-rear-card-bg-colour.jpg)
-   Front Card BG Colour R:240 G:240 B: 248 @<font style="background-color: black; color:#F0F0F8">#F0F0F8</font>@
![slicker-front-card-bg-colour](../image/slicker-front-card-bg-colour.jpg)

### Card look

![slicker-card-look](../image/slicker-card-look.png)

The idea behind the colours and style of the apps that will be on the cards is that they should have an LCD look to them. I would like this to happen as the cards would be able to carry any application and it would help unify the card system if they had a similarity throughout them.

### Why the rounded corners?

The reason I have chosen rounded corners to the layout is that it is perceived by the user to be more 'friendly'. The right angled corners of a lot of a lot of Os's can be seen as hard and a lot less inviting.

## The Taskbar

![slicker-taskbar](../image/slicker-taskbar.jpg)

A typical taskbar with not so typical features... The taskbar is an "organic" app that cleanly expands or contracts as needed (with consideration to settings the User configures) Transparent, it organizes windows according to it's configuration. Can also be called as a Card applet, or as a miniapp.

## The Slider

![slicker-slider](../image/slicker-slider.jpg)

The slider is a corner piece to Slicker, it provides a constant, "solid" launching pad. The slider is comprised on two primary areas the shade and sheath, and is home of the miniapps.

The Sheath contains an area for miniapps, (volume, battery power, applaunchers) and is the docking base for the shade.

The shade provides a retractable toolbar of miniapps (which can be turned on/off)

Miniapps are small applets that usually are icon size, but can be wider (example: clock miniapp) These apps have have specialized menus that contain quickmenus (other Miniapp examples: PIM with quickmenu to basic areas of the PIM, or task performed by PIM, specific areas of the PIM Miniapps such as email, with quickcontact list, or folder list, calendar with todo list, etc etc)

The Miniapps also have the ability to create a Popup, like the Cards, to alert users to information.
