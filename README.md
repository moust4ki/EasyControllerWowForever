<img src="docs/icon.png" alt="Easy Controller - Forever" width="128" align="right">

# Easy Controller - Forever

*Formerly Controller Keyboard.* Download: [CurseForge](https://www.curseforge.com/wow/addons/easy-controller-forever)

**WoW Forever's gamepad play, made easy**, without changing the game's own gamepad UI: a **chat
keyboard** with word prediction, a **gamepad mapping** (the gamepad bar's slots, game functions on
the free buttons and back paddles), and **quest** helpers. RB + D-pad down opens the configuration.

The **gamepad keyboard** types in **WoW Forever**'s chat, with **smartphone-style word prediction**
that learns the way you write. Two input methods: a **daisywheel** and a **split keyboard** (one half per
stick).
Everything is also clickable with the mouse, so it works with the Steam Controller trackpad too.

The look follows WoW Forever's gamepad UI: bronze and gold rims, Friz Quadrata font, the game's own
button icons.

Besides the keyboard, a few quality of life modules for gamepad players: a **gamepad mapping**
window that adds the missing game functions (run / walk, game menu...) on the free buttons and the
**back paddles** without changing WoW Forever's own gamepad UI, **quest items** marked "do not sell",
and **quest links** in the chat. Each module can be turned off in the options.

## Languages

The interface is translated into English, French, German, Spanish and Italian, following the game
client's language. Suggestions and keyboard layout also follow it by default: a German client gets
QWERTZ and the German dictionary.

## Installation

1. Download the repository (*Code > Download ZIP*) and extract it, or grab the zip from CurseForge.
2. Rename the folder to **`EasyController`** (exact name) and put it in
   `World of Warcraft/_classic_beta_/Interface/AddOns/`.
3. **Fully restart the game** after installing or updating (`/reload` does not load new files).

## Gamepad

The keyboard opens by itself with the chat. It is disabled in combat (the game blocks too many
actions there, "Not possible in combat") and comes back after combat if the chat is still open.

Choose the input method in the options or with `/ec mode wheel|stick`.

### Common to the daisywheel and the split keyboard

| Button | Action |
|---|---|
| A | send the message (secure macro `/s`, `/y`, `/p`, `/g`… following the channel, or a direct whisper) |
| B | empty the message; with an empty message, B is the game's own and closes the chat |
| D-pad ↓ / ↑ | go to the channel row / back to the suggestions |
| D-pad ← → | move in the active row: suggestion, or chat channel |
| Right stick click | suggestions row: insert the suggestion; channel row: confirm the channel and go back to the suggestions |

**X** (channels), **Y** (tab settings), **Start** and **Select** stay with the game's gamepad UI.

### Daisywheel

```
            [a b c d]
   [. , ? !]         [e f g h]
 [y z ' -]     (•)     [i j k l]
   [u v w x]         [m n o p]
            [q r s t]
```

Drawn on the 8-section wheel: the petal picked lights up, the others dim, a gold pastille marks the
aimed character and the centre shows it in large. Option **Daisywheel look**: groups circled (a ring
around each group of 4) or characters only.

- **Left stick**: pick a petal.
- **Right stick**: flick toward the letter to type (left / top / right / bottom of the petal).
- **Left stick centered**: the right stick moves in the active row (← →), ↑ inserts the suggestion,
  ↓ deletes.

| Button | Action |
|---|---|
| LB | delete (hold to repeat) |
| RB | space |
| LT | shift (tap = one capital, double tap = caps lock) |
| RT or left stick click | numbers, accents and symbols |

### Split keyboard

A full keyboard (AZERTY, QWERTY, QWERTZ, Spanish QWERTY with ñ or Italian QWERTY; option or
`/ec layout azerty|qwerty|qwertz|es|it`), with a numbers / accents / symbols layer whose accents follow
the language (é è à ç… / ä ö ü ß / á é í ó ú ñ ¿ ¡ / à è é ì ò ù), cut in two halves: the **left stick** drives a cursor on
the left half (columns 1-5), the **right stick** on the right half (columns 6-10). Each stick's
**tilt is its cursor's position** around the center of its half: released, the cursor is at the
center; push fully to reach an edge or a corner. The keys near the middle of the keyboard are at the
edge of their half, so they are easy to hit. A line links each center to its cursor; a magnet keeps
the highlight from flickering. Keys over the middle (Space) belong to both halves. The columns are
aligned in every row (Shift and 123 one key wide, Backspace two); the left target is copper, the right
one amber, and the key typed flashes.

| Button | Action |
|---|---|
| Left stick / right stick | move the left / right cursor (absolute position) |
| LT / RT | type the left / right cursor's key (one pull = one letter) |
| LB | delete (hold to repeat) |
| RB | space |
| Left stick click | numbers, accents and symbols |

Shift is the keyboard's own Shift key (tap = one capital, double tap = caps lock). The suggestions
and channels are driven with the D-pad.

Options: layout, stick dead zone, stick response (linear, gentle, fast), magnet strength, cursor
lines. Pick a larger window size in the options if the keys feel small.

## Mouse / Steam Controller

Every letter and suggestion is clickable, and under the split keyboard the actions too (Shift, 123,
Space, Delete, Send, X; the daisywheel has no such row). The game's gamepad UI closes the chat on the
first click: the keyboard then stays open and keeps the message, "Send" sends it to the chat channel
and "X" closes the keyboard.

## Chat channels

A row under the keyboard shows `/s`, `/y`, `/p`, `/ra`, `/g`, `/1`, `/w`, `/r` in their channel
colors. You have to reach for it, so you never switch by mistake: press **D-pad ↓** to make it the
active row, then **D-pad ← →** (or the right stick in the daisywheel); **D-pad ↑** goes back to the
suggestions. With the mouse, simply **hover** a channel (no click needed). The message is then sent
there with A. Unavailable channels are greyed out and skipped (party / raid / guild you are not in,
`/r` with nobody to reply to). Switching never loses the chat focus.

The chosen channel also becomes the chat's own sticky channel, as if you had typed `/p` in the
game: every following message goes there, including text typed on a physical keyboard or by a
dictation tool, and the keyboard reopens on it. Only the channel is set, never the chat's text, and
never in combat; this can be turned off in the options.

With `/w`, first pick the recipient: type the name (names may contain a space) and insert a
suggestion (recent correspondents, group members, online friends, guild) or press A to confirm what
you typed; then type the message. Deleting on an empty message goes back to the name.

## The game's other fields

The keyboard also opens when a field of the game gets the focus: the **Auction House search**, the
bags' search, mail, notes... (Keyboard › Opening › Open in the game's fields, on by default). What you
type goes into the field as you type it; **A** is Enter there (the Auction House searches), **B**
closes the keyboard and leaves the field (what you typed stays). A field for numbers opens on the
numbers. The channel row does nothing there. Never for the chat (it has its own keyboard), password
fields, the game's confirmation popups, settings and key bindings, nor in combat.

## Quest links and drafts

- The channel row ends with a **Quests** chip: select it to turn the suggestions row into the list of
  your quests, then insert one with the right stick click.
- Links inserted with **Shift+click**, or with the game's own **Share in chat** (gamepad quest log:
  Y > Share in chat), go into the keyboard's message.
- When the game closes the chat (another panel opens, combat), the message is kept as a **draft**
  and comes back with the chat: type "LFM", open the quest log, share the quest, and the keyboard
  holds "LFM [quest]". B empties it as usual; a draft is dropped after 10 minutes.
- Backspace deletes a link as a whole.

## Quick phrases

- A window of ready-made phrases, five a row by theme: social, status, combat, moving, emotes (the
  game's own commands) and a row of your own, in the game's language.
- Open it with the **bubble** at the end of the keyboard's suggestions (D-pad right up to it, then
  the right stick's click), from any button or layer (Gamepad tab › Macros › Quick phrases), a key
  binding (Escape > Key Bindings > AddOns) or `/ec phrases`.
- D-pad to pick, **LB / RB** the channel (say, party, raid, guild, yell, reply: the ones not there are
  skipped; opened from the keyboard, its channel; else raid, party or say), **A** sends and closes.
  From the keyboard on the chat, the chat closes too (the send presses the game's own B); **B**
  brings the keyboard back with what it held.
- A phrase starting with `/` is a command, run as typed (`/wave`, `/roll`...).
- **X** rewrites a phrase (the default ones too) or a row's name: the window stays, the cell shows
  what is typed, with the controller's keyboard or a physical one (Enter confirms, Escape cancels).
  The keyboard module turned off: the window's field alone, typed with any keyboard (a physical one,
  a handheld's on-screen one), Enter or A confirms, Escape or B cancels (not while the game's chat
  is being typed in).
  An empty name deletes the row (asked first when it holds phrases); **+ Add a row** at the bottom,
  up to 8. **Y** opens the keyboard with the phrase, to add to it; the keyboard module turned off,
  the message is written in the window's field from the phrase (any keyboard), **LB / RB** the
  channel, **A** sends it and closes, B or Escape cancel (Enter only lets go of the field, Y takes it
  back).
- The phrases are the account's, the same for every character. Keyboard › Quick phrases: the bubble
  on or off, and back to the default phrases. Out of combat only.

## Configuration panel

**RB + D-pad down** opens the addon's own panel (only watched, never bound: the game's own buttons stay as they are;
Home › Shortcut learns any other pair: press A on it, then hold a button and press a second one;
also `/ec config`, a key binding, or *Options > AddOns > Easy Controller - Forever*).

Six tabs, LB / RB to go from one to the next. In each, its sections on the left, their settings in
the middle, and on the right what the selected one does. The help bar at the bottom shows where you
are and the buttons that work there (click them with the mouse too). The D-pad moves and changes
values, A checks or chooses, B goes back to the sections, then closes. The panel reopens where you
left it. Forgetting the learned words, restoring the game's buttons and deleting a wheel ask a
second A.

- **Home**: every module with its state, Y on one jumps to its settings; the panel's shortcut;
  button glyphs (Auto: your controller's, or Xbox / PlayStation / Nintendo Switch, which the game's own
  interface takes too), the game's button icons, font, the centre dot for OLED screens; automation at
  merchants.
- **Gamepad**: the mapping below.
- **Wheels**: the tabbed wheel, your own wheels, the consumables, the usable items, the emotes and the
  phrases, the wheels' look, where they open.
- **Keyboard**: opening, input method and layout, size, sticks, prediction, position.
- **Comfort** (named Alerts before): the vibrations, the bag counters, the quest items, the better items, the
  auction house prices and the error messages below.
- **Profiles**: this character's profiles and the talents' ones (see Profiles).

### First launch guide

On a new install (no saved settings yet) six screens open by themselves over the panel, once the
game is free, a few seconds in; an install that already ran the addon doesn't see them. Again any
time from **Home › Guide** or `/ec welcome`. The D-pad moves, A chooses, B goes back a step (on the
first: Later), LB / RB change step; each choice is the panel's own setting, saved at once.

1. **Welcome**: what the addon does, the panel's shortcut, the buttons' icons, the Steam Input tip.
2. **Back paddles and touchpads**: *Identify my paddles* asks for each one in turn (X skips, 5 seconds
   with nothing: the next one), then the touchpad buttons turned on; each touchpad ticked becomes 4
   buttons; RT as a modifier.
3. **The gamepad bar**: its size, previewed live (the window shrinks to the top of the screen, at the
   bottom if the bar is up there; A keeps, B puts the size back); Triggers: press to switch; Edit
   Mode's compact bar: its button saves a copy of the game's Gamepad layout (*Easy Controller*) with
   compact on, with the game's own functions (no Edit Mode frame touched), then reloads the
   interface, the guide coming back at that step.
4. **The chat keyboard**: on or off, daisywheel or split keyboard, their layout and suggestions.
5. **The wheels**: the consumables and usable items wheels, each on or off; *Choose its key* waits for
   the button pressed next, LT / RT held for their layers (B alone cancels; A, X and Y alone stay the
   game's, LB and RB alone too: its targeting), and puts the wheel there as the Gamepad tab does;
   hold to show. For the healing classes,
   Healer mode explained.
6. **Comfort**: red when out of range, quest items, better items, bag counters, sell greys and repair,
   vibrations, stay seated; a summary; *Put my spells* (the Gamepad tab) or *Finish*.

A fight closes it; it comes back at the same step once the fight is over.

## Gamepad mapping

The Gamepad tab (`/ec map`) draws your controller, each button where it is, with what it does in the
layer shown: alone, LT, RT, LT + RT (the row above the controller, or hold the triggers). Each button
is in one of five states: the game's function, a slot of the game's gamepad bar (gold ring), yours
(cyan ring and diamond), free (+), unavailable (striped; the right panel says why). The D-pad goes
from button to button, up to the layers, down to the actions under the controller.

- **The game's own buttons** are shown with what they do and its icon: jump, interact, back, inspect,
  targeting, Start menu... They can be replaced too (below).
- **The gamepad bar's slots** (D-pad and A / B / X / Y in the four layers, but the fixed jump /
  interact / back / inspect) take a spell, an item or a macro: press A on one, pick it, and it goes
  in the game's own slot, like with its action bar editor (X empties it).
- **The lists** (LB / RB, on two rows): Game, Spells, Party/Healer (spells cast through the party
  wheel, below), Items, Macros (the addon's wheels first), Bar.
- **Start and Select stay the game's** (its radial menu, the interface's focus), in every layer:
  they can't be changed.
- **L3 / R3 with a trigger, LT + RB and RT + LB**: while the button alone keeps the game's function
  (L3: autorun, R3: ping, LB / RB: targeting), the game takes its trigger layers too: the controller
  sends the button without the trigger. Put a spell, a wheel or **Nothing** (first in the Game list)
  on the button alone, and the game's function on another button if you want it: then its trigger
  layers take what you put there. The same when you put a game function on L3 / R3 alone yourself
  (Jump, Autorun...): its trigger layers are locked and say why. LT + LB and RT + RB stay the game's
  class actions.
- **The free inputs get the missing functions**: L3 / R3, trigger combinations nothing is bound to
  and the back paddles. Press A on one and pick in the lists on the right, LB / RB
  to change list:
  - **Game**: first **the game's own gamepad functions**: jump, back, interact and inspect (the
    game's fixed A / B / X / Y buttons, pressed: their own behaviour, the smart interact
    included), the Start menu, interface focus, ping, ally and enemy targeting (held); then run /
    walk, autorun, game menu, map, bags, character, spellbook, quest log, open the keyboard... and
    every key binding of the game, by its own categories;
  - **Spells**, **Items** (the usable items in your bags), **Macros** (the addon's own first: the
    consumables wheel, the quick phrases, your wheels; then your macros);
  - **Bar**: press a button of the gamepad action bar ("LT + RT A"...).
- X gives a button back to the game, empties a slot or removes yours; B closes the lists. Everything
  is clickable with the mouse too.

### Replacing the game's own buttons

- A, B, X, Y, the D-pad, LB / RB (alone) and the sticks' buttons the game uses take any
  function from the lists too, in any layer. A slot of the gamepad bar still takes a spell, an item or a
  macro in the slot itself; anything else replaces the button, and what the slot held stays in it,
  under the picture of your function, for when you give the button back (X).
- The game's menus keep their buttons: a gamepad window of the game puts its own over the
  replacements while it has the focus and hands them back when it closes, in combat too (1.25.2;
  before, the replacements were taken away and only came back after a fight). LB / RB with a trigger
  stay the game's (its class and pet actions read them directly), and so do LT / RT.
- Each layer needs a key of its own, so LT and RT become modifiers (the game's gamepad setting, like
  LT already sending Shift); the other layers of a replaced button keep what the game does there.
- **LB / RB held with a face button or the D-pad stay the game's**: its targeting bars (a party
  member on the D-pad, yourself on A...) still get them on a replaced button, never what you put on
  the button alone. Limit: RB adds no modifier, so a button whose other layer holds a game function
  of yours (bound directly, not through its router) still runs yours with RB held.
- **Restore (N)**, under the controller (A, then A again to confirm),
  gives every replaced button back to the game, as the game sets it. Only those: what you put in the
  game's slots, on the free buttons, on the paddles and in your wheels stays.
- `/ec binds` lists the replaced keys and what each one runs right now.

### Other addons' keys

A key another addon binds for itself (reported: Forever Fishing's X while its fishing bar is open;
the D-pad in another addon's settings window) is left to it until it unbinds it, then yours again.
Easy Controller set its keys back as soon as anything replaced them, as it must after the game's own
gamepad windows: the other addon's key came back to it at once (with only Nothing on LT + X, X
became the addon's). The other layers of that button stay yours (LT + X still does nothing). Another
addon is told from the game's by the code that binds; `/ec binds` lists the keys held that way.

### Stealth, forms and stances

In stealth, a druid form or a warrior stance, the game's **stance bar** takes the place of one of the
gamepad bars (the game's gamepad settings, *Stance bar*: the left, right or bottom bar of the first
page), with slots of its own. While you are in that stance, the Gamepad tab shows that bar's slots in
its layer, and what you put there goes in the stance bar, as with the game's own editor. The layers
left to the game on a replaced button, and a game bar button chosen for a free button or a paddle,
press the stance bar's button while you are in a stance (in combat too). A character with no stance
or form keeps its bindings as they were.

### Back paddles (L4 / R4 / L5 / R5) and extra buttons

For the Steam Deck and other controllers with back paddles: set each paddle to a keyboard key in
Steam Input (F13 to F16 for example), then **Identify paddles** (under the controller) asks you to
press each one in turn; X skips a paddle your controller doesn't have, B stops. Y on one paddle
learns it again. `/ec keys` lists the keys the game receives, with the modifiers and triggers it sees
held. Controllers whose paddles the game sees directly (PADPADDLE1-4) work as they are.

The paddles have the four layers: alone, LT, RT, LT + RT. When a paddle is pressed, the addon reads
the triggers held from the game's secure code (the gamepad's state, or the modifier a trigger adds)
and runs that layer's **spell, item, macro or wheel**; a layer with nothing does nothing. This works
whether or not the key a paddle sends comes with the triggers' modifiers (Steam Input's keyboard keys
may come without them). A game function (run / walk, map...) is a key binding, which the game only runs
from a key of its own: the trigger must be a modifier in the game's gamepad settings (turn on **RT as a
modifier** in Home › Gamepad), or its layers share the game function. While such a trigger is held, the
paddle's key is given to what you put on that layer, so it works too when the key comes without the
modifier; a layer where you put nothing then keeps what the paddle does alone. Spells are cast by their name
(with the rank you chose), like a macro: shapeshift forms such as Ghost Wolf cast too.

L3 / R3 can be shown too (Home › Gamepad), with what the game does with them (autorun, ping...) or what
you put on them. Spells are listed with their rank.

Spells and items on the addon's buttons (paddles, free buttons, replaced game buttons) follow the
game's mouseover cast like its own bar buttons: with its `enableMouseoverCast` setting on, a helpful
one goes on the friendly unit under the cursor (a raid frame hovered with the gamepad cursor, a gyro
mouse...), a harmful one on the enemy there, the setting's modifier held if one is set; otherwise on
your target or yourself, as the game decides. Macros keep their own options.

The extra buttons that do something (back paddles, L3, R3) appear around the gamepad action bar, in
its round slot style: the action's icon, count, cooldown and usability, the held trigger layer's
action, and the game's pressed look when you press them. A paddle with nothing in the layer on screen
isn't drawn: it shows up when you hold the trigger of a layer where it does something. **Move / size** resizes the game's gamepad
bar with LB / RB once picked up (X then gives back the game's size, B the size it had; out of combat),
and puts each extra button
on one of the fixed places around the bar's controls (two columns on the outer side, two rows above and
two below): the D-pad chooses the bar or a button (LB / RB too), A picks it up, then the D-pad moves it
(a button goes from place to place, onto a taken place the two buttons swap), A puts it down and B puts
it back; the mouse clicks a button then a place; the right side mirrors the left (Y turns it
off), X puts a button back. Places follow the compact layout. With **Free placement** on (Home ›
Gamepad), the buttons go anywhere: a few pixels at a time with the D-pad, or dragged with the mouse.
While placing, a thin frame goes round the bar's buttons (the game's frame is much larger than them)
and a tag over what is selected says its name (the bar: its size), gold chosen, green picked up.

**Size of the buttons** (Home › Gamepad, D-pad left / right): the game's whole gamepad bar from 70 %
to 150 % in steps of 5. Since the game's patch of 9 October 2026 the bar is placed in the game's Edit
Mode (along with its compact layout, empty bars and button prompts); the addon only sets its size,
through the game's own function, never through Edit Mode's. Its scale takes all of it at once: its four bars (no trigger, LT, RT, LT + RT),
the targeting bars (LB / RB), the class actions are its children. It grows from its bottom middle,
where the game anchors it (its offsets divided by its scale to keep its place). What the addon adds
follows it: the extra buttons hang on its anchors at its scale, the pictures on replaced buttons are
on its buttons, the trigger toggle's bar takes its scale, and each party wheel opens on its button
where it is now (recomputed with each change). Out of combat (the bar is protected; in combat: once
it ends).

### LT + RB and RT + LB

They take a spell, an item, a macro or a wheel once RB alone (or LB alone) holds something of yours
or Nothing: while RB alone is the game's targeting, the game takes LT + RB too (the controller sends
RB without the trigger). LT + LB and RT + RB stay the game's class and pet actions.

### Profiles

Each character has its own buttons and paddles (and the game's buttons replaced), its own wheels,
bag counters and consumables wheel categories, automatically: nothing to set, and nothing done on one
character ever changes another's. On its first load, a character starts from a copy of the
configuration you had before profiles (1.9), if any: nothing is lost on an update. The paddles' keys,
the look, the keyboard and the vibrations are the same for all.

A character can have up to 5 profiles (1.14), each with its buttons, replaced buttons, wheels and the
game's gamepad bar slots: the spells on the D-pad and the face buttons alone, each stance or form
bar once the character has been in it, and the action bars 4 and 5 while the addon shows them. The
Profiles tab picks the one in use from a list, adds one (empty), renames or deletes them.
`/ec profile <name>` too. Switching happens out of combat (in combat: once it ends); an action that
can't be placed now is kept for later. They're the character's only; its bag counters and
consumables wheel categories are shared by its profiles.

**Dual specialization** (asked), by itself: the first time your talents change, your buttons, wheels
and bars are copied into a new profile, *Secondary talents*, for you to change; the one you had is
linked to your first talents and comes back with them, as it was. The chat tells it. Profiles › With
the talents picks another profile for either, *None* (these talents change nothing) or a new copy at
the next change; the option there turns it all off (left off where you had linked profiles yourself
and turned it off). A profile picked by hand stays until the talents change. With 5 profiles already,
none is created and the chat says so.

At login, the bars as the game has them are the profile in use's (1.25.1): the game keeps them on its
servers, the same on every computer, and a profile's slots are placed only when you switch to it. The
addon's own settings (buttons, paddles, wheels, the profile in use) are one per computer, in
`WTF/Account/<account>/SavedVariables/EasyController.lua`: copy that file to play the same way on two
computers (a PC and a handheld).

### Highest ranks

A button at the bottom left of the game's spellbook, **Use the highest ranks** (or `/ec ranks`;
asked): each spell of a lower rank you placed becomes the highest rank you know, by the rank's number
or the game's own word on a lower rank (the spellbook lists every rank, its IDs not in order). The game
loads the ranks' texts apart: the press waits for them (3 seconds at most), and says if some spells
couldn't be checked or if a bar slot refused its new rank. Where: the game's gamepad bar (every page,
the stance bars), the addon's buttons, paddles, replaced buttons, wheels and party spells, in all the
character's profiles. The chat lists each spell changed (*Arcane Shot: Rank 1, Rank 2 › Rank 3*).
Never by itself: a lower rank kept on purpose (its mana) stays until you press it. Not in combat.
It is the addon's own button, not an entry in the game's settings menu: an addon's entry there makes
the game's gamepad focus fail when the menu closes ("blocked" window). Its tooltip comes from the
addon's own code, apart: the game's gamepad navigation runs a button's hover code inside its own,
which marked the game's bar with the addon's name (1.25.1; the auction house buttons too).

### Triggers: press to switch

Home › Gamepad › **Triggers: press to switch** (off by default): no need to hold a trigger to use its
bar. Press LT alone (no other button while it is down): the left bar stays on, A, B, X, Y and the
D-pad use it; press LT again: back to the top bar. Same for RT (the right bar); LT then RT, or both
pressed together (no other button: the bottom bar once both are let go, the top bar if it was on):
the bottom bar. Holding a trigger and pressing a button still works as before, the bar comes back once
you let go. The back paddles, L3 / R3 and the extra buttons follow the bar on.

- **With the game's compact action bar** (the game's Edit Mode, its gamepad bar selected): the game
  shows one bar, and the bar switched on shows in its place.
- **With every bar shown**: the game gives its active-bar look (buttons large and spread out, the
  others small, its trigger icon lit) to the bar of a trigger held, so to the top bar when none is.
  While a bar is switched on, the addon draws that bar and the top bar in the game's own layout
  (Blizzard_GamepadActionBars, ActionBarStyles: offsets from the bar's centre, 30 / 32 px small, 38 /
  40 px large), that bar large, the top bar small, with the game's light on its trigger icon (a flash
  over it in 0.3 s, a glow behind it from 0.7 to 0.2 in 0.5 s, kept while on, gone in 0.33 s) and the
  game's active-bar background if Edit Mode shows it. The game's own buttons of those two bars are only
  made invisible meanwhile (their alpha, allowed in combat; nothing moved), back as soon as the bar
  goes off, the option is turned off or the panel opens. A trigger really held: the game's own look.
  On those two bars, the effects the game draws on its own buttons (proc glow, casting animation, its
  range dot) don't show while a bar is on this way, as in the compact layout.

**Top bar again after combat**
(on by default) brings the top bar back when a fight ends; off, a bar stays on until you press its
trigger again. A game window, the panel or the chat keyboard get their buttons back while open.

Limits: the game's class actions (LT + LB, RT + RB) still need the trigger held (they don't switch the
bar); a game function put on a bar button used while holding a trigger counts as a press alone (the bar
switches on when you let go); in combat, a game window opened while a bar is on doesn't get A, B, X, Y back until it closes.

### Extra buttons

Up to 8 more buttons, 4 a side, for both: controllers with more buttons (Vader Pro...) and touchpads
set as buttons (Steam Deck, Steam Controller: 4 buttons a touchpad, 1 up, 2 right, 3 down, 4 left).
In Steam Input, make each button send a keyboard key (F17 to F24 for example). Turn on the ones you
use in Home › Gamepad › Extra buttons (TL1-TL4 on the left, TR1-TR4 on the right), then **Identify
paddles** asks for them after the back paddles. They work like the paddles (the four layers, spells,
items, macros, game functions) and show next to the gamepad bar; the Gamepad tab lists them under the
controller.

### Red when out of range

Home › Gamepad › Red when out of range: the whole spell turns red on the gamepad bar and on the
extra buttons when the target is out of range (too far, or too close for a hunter's shots), instead of
the game's small red dot only. With *Triggers: press to switch* too, on the bar switched on.

### X attacks only the chosen target

In its gamepad mode, the game picks enemies for you. With nothing targeted, its X targets the enemy in
front of you and attacks it (the game's enemy soft targeting). An enemy that attacks you becomes your
target, and a harmful spell cast with nothing targeted takes an enemy by itself. Home › Gamepad › **X
attacks only the chosen target** (off by default) turns all three off: X then attacks only a target you
chose yourself (RB). X still talks to NPCs, loots and gathers. The game's aim stays: with nothing
targeted, X attacks an enemy right under the dot in the middle of the screen. Turned off, the game's own
behaviour comes back.

### Action bars 4 and 5

The game hides its action bars 2 to 8 in its gamepad UI. Home › Gamepad › **Side bars** brings two of
them back (1.26.0): none, bar 4, or bars 4 and 5, on the right edge where the game puts them with
keyboard and mouse, scaled to fit under the minimap. They are the addon's, made of the game's own
pieces: its slots for bars 4 and 5 (kept on its servers, the same as with keyboard and mouse), its
buttons, its key bindings (Key Bindings › Action Bar 4 / 5, for a keyboard next to the controller) and
a mouse click. Drag and drop works out of combat, with the game's lock (Options › Action Bars) and its
modifier to pick one up anyway; tooltips, cooldowns, range and charges show as on its bars.

- **Move the quest tracker** (off by default): the tracker, and what the game stacks with it on the
  right, goes left of the bars, as the game does for its own. Unticked, it stays where the game puts
  it and the addon never touches it. In a fight: once it ends.
- **Hide empty buttons**: only the slots with an action, all of them while you carry a spell or an
  item to drop (as the game's Always Show Buttons turned off). A slot filled in a fight shows once it
  ends.

The game's boxes in Options › Action Bars stay its own, for its keyboard and mouse UI. A spell group
(flyout) in one of these slots does nothing: the game refuses to open it from an addon's button. Open
bags go over the bars (the game moves them for its own bars only).

### Error messages

Comfort › Errors, two options apart (off until you turn them on; asked), for each press of a key that
can't act (Not enough energy, Ability is not ready yet, Out of range...):

- **Hide the red messages**: the game's red messages at the top of the screen are no longer shown.
- **Silence the error voice**: your character's voice for them is no longer heard.

With the text alone hidden, the voice still comes, once while the message would be on screen; with
the voice alone silenced, the message shows as the game shows it. The ones that ask you to act stay
whole, text and voice: bags full, quest log full, pet dead, not enough money, the auction house, the
mail, a trade, loot, pick pocketing. The yellow messages (quest progress) don't change. 1.24's single
option turns on both.

### Reminders

Comfort › Reminders, two options (off by default; asked):

- **Ore and herb tracking**: you know Find Minerals or Find Herbs and no tracking is on. Another
  tracking spell on (Find Treasure, Track Beasts...) is your choice: nothing is said.
- **Poisons on the weapons** (rogues): you carry poisons and a weapon has none; the alert names the
  hand.

The alert: a gold message at the top of the screen, a sound and the **Reminder** vibration
(Comfort › Vibrations), in the chat the first time; again every 2 minutes while it is forgotten.
Never while dead, in combat, on a flight or resting (a city, an inn): it comes as you leave.

## Vibrations

The controller vibrates on the game events you choose (Comfort › Vibrations): one switch and one
intensity for all, then each event with its own box and its own pattern (micro tick, tick, double
tick, pulse, long, heartbeat, crescendo): A turns it on or off, the D-pad picks its pattern, Y tests
it.

- **Combat**: death, your spell interrupted (by someone, not by moving), loss of control, aggro, aggro lost (tanks), entering combat, spell proc,
  action impossible.
- **Social**: whisper, group or raid invite, ready check, resurrection or summon, trade or duel.
- **Progress**: level up, quest objective or quest complete, rare loot, bags full, gear almost broken.
- **Easy Controller**: a key typed on the chat keyboard.

Only the two standard motors are used, so any controller the game drives vibrates. No vibration on
your health: WoW Forever hides it from addons in combat. `/ec vibe [pattern]` tells what the client
allows and plays a pattern.

## Bag counters

One round button per resource, in the gamepad bar's style (Comfort › Bag counters; named Supplies
before):

- **free bag slots** (quivers, ammo pouches and soul bags apart), the **equipped ammunition**, the
  **class reagents** (soul shards, infernal stones, arcane powder, runes, candles, symbols, seeds,
  ankhs, poisons, powders...) once you carry them, and **any item** added from your bags;
- the count on a pill (dark, orange under the **low threshold**, red at the **critical threshold**),
  and under the low threshold a glow that grows stronger, faster and redder down to the critical
  one; each resource can be turned off, its thresholds set with the D-pad;
- the bar is **placed freely**: dragged with the mouse while unlocked, or moved with the D-pad
  ("Move with the D-pad"), growing right, left, down or up, in 3 sizes; a click opens the bags
  (through the game's own backpack button);
- its place is kept **from the game's gamepad bar** and it takes the bar's size (1.20, asked: the same
  place on a PC and on a handheld or a TV of another resolution): it follows the bar wherever Edit
  Mode puts it, and grows with it. A place saved before is converted once (when the game lets addons
  read the bar's place; else the default place, centred above the bar);
- shown **with the game's gamepad UI** only (1.22, reported: it stayed on screen with the gamepad UI
  turned off), and with its bar (hidden in its Edit Mode); the extra buttons too;
- low supplies and little room left can vibrate (Comfort › Vibrations).
- **Poison menu** (rogues; Comfort › Bag counters › Poison menu, off by default): the poison
  counters become one button. Its number is the total of the poisons in your bags (1.28.5, reported);
  its icon, glow and colour are those of the poison closest to running out, one rank looked at for
  each kind (the strongest carried, among those followed): an older rank used up neither glows nor
  vibrates while another of its kind is in the bags. A left click opens
  the list of every poison carried, a click on a poison shows your two weapons (right hand, left
  hand; the left one only when it holds a weapon), with the time left on their poison, and a click on
  a weapon applies it (the game's own item use, then the weapon slot, in one click; it asks before
  replacing a poison). A right click opens the bags. It works in combat; the list changes once out
  of combat.

## Hawk timers

Comfort › Target timers (hunters only, off by default; asked): your hawks summoned (one or two at
once, the game's totem slots) on the nameplate over your target, with their time left. The game's
own round icons under your pet's frame stay as they are. Enemy nameplates must be shown. Three
displays:

- **Hawk icons** (the default): the game's hawk icon copied (its round icon, its ring, the countdown
  under it in its font, written by the game itself), at the right of the target's level box, side by
  side; as big on the screen as the game's, whatever the nameplate's scale. A stun the game shows there
  moves them to its right while it lasts.
- **With your debuffs** (asked): each hawk among your debuffs over the target, as if the game followed
  it there: the game's own icon frame, at its size, with its turning shade and countdown. A new hawk
  takes the next place of the row, a debuff cast after it goes behind it, the row closes up when one
  ends, and a long row goes on above, as the game's. The game's own list can't be given a hawk (it would
  stop in combat): the hawks are icons of the addon on its grid, and the game's icons after a hawk are
  moved along it. The game hides in combat which debuff is which: when one ends before its time (a
  dispel), the hawk may end up one place off its real order. On another target, the hawks come after the
  debuffs already there.
- **Bars**: a copy of the nameplate's cast bar for each hawk, under the cast bar: its background, a
  blue fill emptying from right to left, its spark, its frame; the hawk's icon and name and the
  countdown in or under the bar as your nameplates show a cast's name. **Bar thickness** (by default
  the cast bar's own) and the **gap under the cast bar** (negative: up toward the health bar) in
  pixels.

In combat the game hides the hawks' values from addons: their timers and icons go straight to the
game's own widgets, and an empty slot never shows. `/ec timers` tells what the game gives (the debuffs'
row and its order too).

## Tabbed wheel

Every wheel on a single button (asked), with their tabs above, gone through like the game's main menu:
**LB / RB** the next wheel, **D-pad left / right** its pages; pointing, using and cancelling as in the
consumables wheel below. It opens on Healing, wherever that tab is (empty: on Consumables, else on the
first tab that holds something); an empty one is skipped.

- **Its tabs** (Wheels › Tabbed wheel: A ticks one, X then the D-pad moves it; up to 10; each profile
  its own), in this order at first: *Usable items*, *Consumables* (food, drink, elixirs, scrolls;
  without Healing, all of them), *Healing* (healing and mana potions, healthstone, mana gem, bandages),
  *Emotes*, the phrases in English, French, German, Spanish and Italian (your language, then English,
  ticked at first), and your own wheels (not ticked at first). From Healing, LB goes to the things you
  use and eat, RB to the emotes and the phrases.
- **On your other wheel buttons too** (on by default): the consumables' button opens it on Healing, the
  usable items' on its tab, a big wheel of yours on its own once ticked. Off: each opens its wheel alone.
  The tabbed wheel can have a button of its own too: *Its button* there, or the Gamepad tab's Macros list.
- **Phrases** (Wheels › Phrases): sent to the raid, else to the party, else said; the channel shows in
  the middle. A rewrites one, X then the D-pad moves it, Y deletes it; up to 24 a language. One that
  starts with `/` is a command, run as it is. The account's, the same for every character, apart from
  the quick phrases window's.
- **Emotes** (Wheels › Emotes): 16 of the game's, 8 ticked at first; the account's too.
- **Look** (Wheels › Look), one for every big wheel: **Crown**, sections around a disc, the tabs in an
  arc above; or **Ring**, round slots on a circle, the phrases in bubbles around it. The mini wheels,
  the D-pad wheels and the Party/Healer wheel keep their own drawing.

## Consumables wheel

A key of its own opens a wheel of consumables from your bags (in the tabbed wheel, unless you turn that
off), drawn in the style of the game's own radial menu and cut in as many sections as the page holds
(two items: two halves; five: five sections), each one's name under its icon with the health or the mana
it gives back; up to 8 per page, **LB / RB** turn the pages (up to 5). Food, drink, healing and mana potions, healthstone, mana gem, bandages (used on yourself), buff food,
elixirs and flasks, scrolls. Every food and drink of the game is known by its ID (374, read from the
game's data, build 1.60.1.71542: what is eaten or drunk seated, the battleground rations, the juices,
raw sagefish, the feasts and all that Cooking makes), before the item's data has loaded; any other item
by its data. The best of each kind comes first (by the level it asks for, then its item level;
bandages by how much they heal), then the other variants you carry (an option); each
kind can be left out (Wheels › Consumables).

- Give it a key in the Gamepad tab (Macros list: any free button, or a back paddle in any layer) or
  in *Escape > Key Bindings > AddOns*.
- Open: **point at an item with the left stick and press A** to use it (the stick back in the middle
  points at nothing); **B** cancels; LB / RB turn the pages; the wheel's key closes it too. **Stick
  that aims** (Wheels › Opening): the left stick (by default) or the right one, for the consumables
  wheel and your own wheels (the Party/Healer wheel always aims with the right stick). The mouse works too. While it is open it takes
  the sticks, like the game's own wheels: the camera and the character stay still. The middle says what
  the aimed item does, the line under the wheel which buttons work.
- **Stay seated while eating** (Wheels › Consumables, on by default): while you eat or drink, a
  stick still pushed from aiming the wheel, or nudged, doesn't stand you up and waste the food; push
  the left stick all the way for half a second to get up. The camera stays still too while you eat.
  Never in combat.
- **Hold to show** (Wheels › Opening, off by default, every wheel): hold the wheel's button, aim
  with the left stick, let go to use what it aims at; let go with the stick in the middle closes it
  without using anything. A still uses while you hold it. With Triggers: press to switch on and a
  bar switched on, the wheel opens on a press as without the option. (With the right stick chosen to
  aim: the right stick.)
- **Let go of the stick to use** (Wheels › Opening, under Stick that aims, off by default, the right
  stick aiming): push the right stick toward an item and let it go, the item is used, no A needed,
  as the Party/Healer wheel does; for the consumables, the usable items and your own wheels. Sliding
  round the rim uses nothing on the way, the last item aimed when you let go; A and B still work.
  Off by default: a press confirms, so nothing is used by accident while you aim.
- No game setting is changed, but for that option: the game's stick direction keys
  (`GamePadStickAxisButtons`, which the release needs) are on while it is, and your own value comes
  back when it is turned off. `/ec wheel` lists what the wheel holds, and why an item is not in it.

### Usable items wheel

The same wheel for **every item of your bags you can use, the consumables aside** (they have their
own wheel): a sleeping bag, a battle standard, the camping items (Camp Chair, Mana Well...), a quest item
to use somewhere, a quest's first page...
Items you wear (a trinket in the bags) are left out: used from the bags, they would be put on. **Quest
items first, then by name** (accents aside), one of each, 8 a page (LB / RB for more). Its own key: the
Gamepad tab's Macros list (*Usable items wheel*), or *Escape > Key Bindings > AddOns*. It opens, aims
and uses like the consumables wheel, in combat too (what is in it is updated out of combat).
**An item to set down** (a sleeping bag, a campfire kit, a standard, a quest item to use somewhere): once
it is picked, the game's circle shows on the ground. Aim it with the camera, then **X** puts it there
(the item used again, as the game asks) and **B** cancels, without opening the wheel a second time. Out
of combat only: in a fight, pick it again in the wheel to put it down.
**Wheels › Usable items** lists what it holds now, each ticked when shown: untick one to hide it from
the wheel (it stays in your bags), tick it to show it again. The hearthstone is hidden by default.
*Use the wheel* at the top turns the wheel itself off (its key then does nothing).

### Your own wheels

Up to 8 wheels of your own, made in Wheels › My wheels with the gamepad: a card per wheel (its 8
slots, its name, the button it is on), **New wheel** first. In play, a wheel shows its filled slots
only, in their order, in as many sections. A on a card opens its editor: the wheel,
its name and count in the middle, its 8 slots around it, and the lists on the right (Spells, Items,
Macros; LB / RB change list). The D-pad (or LB / RB) goes from slot to slot; A aims the lists at a
slot, and a choice fills it and goes on to the next one, the lists still open (a cyan diamond marks
what is already in the wheel); X empties a slot, B goes back. **Rename** (Y) types its name in a box
over the wheel, with the addon's keyboard (A confirms, B cancels) or a physical one (Enter / Escape);
**Assign a button** takes you to the Gamepad tab, where the button you pick gets the wheel;
**Delete** asks twice. Each wheel shows and works like the consumables wheel (left stick, A, B; in
combat too) with its name above it, and gets a key of its own: Assign a button, the Gamepad
tab's Macros list (any free button or paddle), or the game's Key Bindings (under AddOns). What a wheel
holds changes out of combat only.
- It sits in the middle of the screen (unlocked, drag the open wheel with the mouse, or move it with
  the D-pad: Wheels › Position).
- It works **in combat**: the wheel and the keys it takes are secure, run by the game. Food and drink
  are greyed there (the game forbids them in combat). Its content is updated out of combat only (a
  rule of the game).
- A spell that **lacks mana is blue**, as on the game's bars; one the game refuses for another reason
  is greyed; one too far for your target is red. Every wheel, again while it is open. A **macro**
  shows the spell or item it runs now, as on the game's bars: its cooldown, blue, grey or red (asked).
- Moving from slot to slot can vibrate (Comfort › Vibrations).
- **Three types** (asked; the editor's **Type** button opens a chooser over the wheel, each type
  with its picture and what it does; **New wheel** asks it first, B cancelling the new wheel, then
  its slots): *Wheel* (above), *Mini wheel: stick* and *Mini wheel: D-pad*. Changes out of combat only.
- **Mini wheel: stick** (asked): the wheel turned small, like the game's flyouts (the hunter's
  aspects, the pet's) and the Party/Healer wheel. Put on a button from the Gamepad tab, it opens
  **on that button**, its filled slots around it in as many sections, its picture in the middle;
  **aimed with the right stick**, let go: that slot is used (a short press leaves it open: aim, then
  A; B or its button again closes it), in combat too. The aimed slot's name in the banner, cooldowns
  and counts on the slots, a spell red when the target is too far. Only from a button: its key
  binding opens nothing.
- **Mini wheel: D-pad** (asked): **4 slots in a cross** (up, right, down, left), opened on its
  button like the stick one, but chosen with the **D-pad**: a direction uses its slot at once and
  closes it (on the direction's release; the release of the button that opened it uses nothing, so
  LT + D-pad up can open it). Each slot keeps its place, an empty direction does nothing; B or its
  button again closes it. The sticks stay yours meanwhile: keep walking while you choose. No stick
  setting needed, so it works in combat from the first press. Each direction's glyph beside its
  slot. In the editor only the cross is shown (the D-pad's glyph before each name); turning an
  8-slot wheel into a D-pad one sets its diagonals aside (said, kept), back with an 8-slot type.

### Party spells

The Gamepad tab's **Party/Healer** list holds the spell book's spells for allies (the game's helpful
spells with a range: heals, buffs, resurrections). Put one on a button (a replaced button of the
game, a free one, a paddle, any layer) and that button opens the party wheel:
- small, like the game's own flyouts (the hunter's aspects), **centred on the button** that holds
  the spell (the game's bar button, the stance bar's in a stance, or the paddle's on screen; else
  where the wheels go), the spell in its middle, moved in just enough to stay whole on the screen;
- around it, **only the members there**, each **always in the same place**: you at the bottom,
  party member 1 on the left, then clockwise; their portrait and name in their class's colour, a
  dead or offline one greyed (still there: a resurrection), **a red portrait when too far** for the
  spell (its range, else the party's 40 yards), checked five times a second; **each member's health
  as a ring around their portrait and in % on it**: the ring empties clockwise from the top (40 arcs,
  each lit while the health is above its share), the percentage outlined, rounded up as the game's
  frames show it, both green when full, yellow at half, red near nothing (a gradient between); dead
  or offline: no ring, Dead / Offline in grey; refreshed with the range (in combat the game may hide
  health from addons: the arcs, the percentage and their colours are then the game's own, from
  `UnitHealthPercent` through curves, handed to the textures and the text);
- **push the right stick toward someone and let it go**: the spell is cast on them, the target
  kept (the slot's secure button has the unit: `/cast [@party1]`). The nearest member there to the
  stick's direction is the one aimed; alone, any direction is you. Holding the button, aiming and
  letting the button go does it too; a short press leaves the wheel open (aim, then let the stick
  go; B or the button again closes it);
- it works **in combat** (members who join meanwhile come with the next opening); in a raid, the
  members are your subgroup.

Letting the stick go is seen through the game's stick direction keys (its
`GamePadStickAxisButtons` setting): secure code only acts on keys, and reads the stick only when one
comes, near the middle; the game sends only the last direction's release. Each flick keeps its
strongest reading of the stick (else the directions it went through, when they point at one member
clearly), and the last direction's release lets the stick go. Sliding round the rim from one member
to another may cast on the way. `/ec wheel` shows each direction as the game sends it, the member each
spell went to, and the game's refusal if any. They are on while a party spell
is on a button (on only as the wheel opened, the game took a moment to send them); your own value
comes back when none is left and at logout. The game's own flyouts (aspects, pet actions, pet
spells) close on any button, those keys too: while the keys are on, an open one no longer listens to
the buttons, so the stick aims and every button does its usual job; B closes it, like the button
that opened it. A, B, LB and RB being the party wheel's while it is open, a party spell on one of
them gets its release through them.

## Quest items

Item tooltips show an orange **"Quest item: do not sell"** line on quest items, including the items a
quest asks to collect (cloth, ore, meat...) that the game itself does not mark: for those, the line
names the quest. In the bags they get the border the game puts on its own quest items, in orange
(the game's own quest items keep theirs). Selling one to a
merchant shows a warning with a reminder of the Buyback tab; with the gamepad bag tooltips turned
off, selecting one at a merchant warns too.

**No longer needed** (asked; off by default, Comfort › Quest items): the game's own quest items
(not the cloth or meat a quest asked for, ordinary goods once it is done) that no quest of your log
needs any more get a mark at the top right of their bag slot, and their tooltip says why:

- a **red cross** when their quest was turned in, or when they start a quest you already did: you
  can destroy them;
- the **bank's icon** when their quest was abandoned, or when no quest of your log asks for them and
  none ever did as far as the addon knows: keep them in the bank in case you take the quest again.

Still needed while a quest of your log asks for one: an item to collect (by its name), the item the
quest gives you to use, its name in the quest's text (a letter to deliver), the quests it was seen
with. The addon notes for each character which quests asked for which items, the items that came
into the bags as a quest was taken (the ones it gives you) and the quests turned in: items from
before it was installed only know your current quest log. `/ec questitems` lists the quest items of
your bags, each with its verdict and why.

**Quest mobs** (on with the module; asked): beside the health bar of a mob one of your quests needs,
a skull and what is left: **3/10** (to kill, or an item it drops), **3/10 · 1/8** when it counts for
two quests, the skull alone for a single one; nothing once done. The game says it itself: its data
for the mob holds the quest objective lines it shows on hovering it, so no quest database is needed
and Forever's own quests count too. In combat, when the game hides that data, a mob shows what
was last read for its kind, the counts still moving with the quest log. Enemy nameplates must be on.

## Better items

A green arrow at the bottom right of a bag item that would be better than what you wear in its slot
(Comfort › Inventory). Items are compared by their stats, weighed for your class: a weapon's damage
per second first, then strength, agility, stamina, intellect, spirit, attack and spell power, armor,
each with its weight (a hybrid's by the talent tree with the most points: a holy paladin weighs
intellect and healing, a protection one stamina and armor). The side panel shows your weights. Only
for what you can use (nothing in red in its tooltip: armor type, weapon skill, level, class), of
your class's armor type or of the type you already wear there (no cloth arrow for a warrior; plate
from level 40 for warriors and paladins, mail for hunters and shamans). Rings, trinkets and one-hand
weapons (when you can dual wield) are compared with the weaker of the two you wear, a two-hand weapon
with both hands, and with a two-hand weapon worn a one-hand weapon has to beat it whole. A client
that gives no stats compares the item levels.

## At merchants

Home › Automation (both off until you turn them on):

- **Sell grey items**: the grey (poor quality) items of your bags are sold one after the other, and a
  line in the chat says how much they brought. Quest items are never sold.
- **Repair at merchants**: once the grey items are sold, a merchant who repairs repairs everything,
  and a line in the chat says what it cost (or that the money was short). **With the guild's money**
  makes the guild pay first, when it allows you and has enough.

## Auction house prices

Comfort › Auction house (off until you turn it on; asked):

- **Scan prices**, a button under the auction house window (reachable with the gamepad), or its key
  binding (*Scan the auction house prices*, under AddOns; the Gamepad tab's Game list offers it too),
  reads the whole auction house in one go (`C_AuctionHouse.ReplicateItems`, the old "getAll", which
  the game allows once every 15 minutes or so; the button counts the minutes down and shows the
  progress). The answer is read 500 auctions a frame, never all at once, so the game doesn't freeze.
- For each item, for all the characters of the account (its own saved variables,
  `ControllerKeyboardPrices`), by realm and faction: its lowest buyout for one, how many are listed,
  when it was seen, and each day's lowest over the last 14 days. Random suffixes ("of the Bear") have
  a price of their own; battle pets are left out.
- **Item tooltips**, every item (grey, white, green, trade goods, food...):
  - *Auction house (seen 2 h ago, 140 listed)*: its lowest price; greyed with its age when it wasn't
    listed at the last scan; *never seen* without one;
  - *Usual (14-day median)*: the median of each day's lowest, once seen on two days;
  - *Merchant*: what the merchant pays (*won't buy it* for an item without a price);
  - **» Sell at the auction house** when its lowest price less the 5 % cut and the 1 silver posting
    fee (asked: counted) beats the merchant's, else **» Merchant** (also for an item never seen there). The stack in the bags is one
    auction, one fee: a single cheap cloth goes to the merchant, a stack of it to the auction house.
    With a price there, **» Merchant** says what the auction house would bring after those fees
    (*AH after fees: 50c*, for one or, Shift held, the stack; *a loss after fees* below nothing).
    An item bound to the player (soulbound, binds when picked up): the merchant only.
  - Prices for one; **Shift held (LT on the gamepad)**: for the whole stack (a line says so on a
    stack).
- **Marks in the bags** (on by default with the module; asked): on each item, written in its
  corner, where it sells best: **AH** in green for the auction house, **Vendor** in yellow for the
  merchant (bound to you, or worth less at the auction house), **?** for an
  item never seen at the auction house (the merchant until a scan finds it). Words, not pictures:
  the game's own picture for the auction house is a pile of coins, too close to the merchant's, and
  grey items keep the game's own coin (they are never marked). Nothing written: the merchant doesn't
  buy it.
- **Disenchanting** (asked; *Disenchanting in tooltips*, on with the module): on green, blue and purple
  armour and weapons, what disenchanting gives, with the chances, the count and each result's price
  at your last scan, then the average (Ø). The game tells addons none of it: WoW Forever's own table,
  by the level the item requires (uncommon armour 75 % dust, 20 % essence, 5 % shard, weapons the
  other way round; rare: a shard, a Nexus Crystal one time in 200 from 51; epic: 2 to 4 shards up
  to 50, then a Nexus Crystal). For a character who knows Disenchant: **» Disenchant** (and **DE**
  in purple in the bags) when the results less the cut are worth more than selling the item (bound
  items too); those items are left out of Post all.
- **Ignored items** (asked): *Ignore an item from your bags* picks one to leave out (your arrows,
  a fish bowl you keep...): never marked in the bags nor posted, its tooltip keeps the prices and
  says it is ignored; untick it in the list to take it back. By item, every random suffix of it.
- **Post all (12)** (asked), left of the scan button, or its key binding (*Post the next auction*):
  the items marked AH, **one press each** (the game asks a press for every post, an addon
  can't post them all in one go). Each one's lowest price is checked again just before (a search the
  addon sends by itself), then it is posted for 24 h at **1 copper under it** (WoW Forever's auction
  house takes copper; the same price when the lowest is yours; the last price seen when none is
  listed).
  One no longer worth it at that price (the cut and the deposit counted) is left in the bags and
  said. The game warns about a price (far from the usual one): the next press confirms. The button
  tells where it is (*Post 3/12: 2s each*), its tooltip which item.
- The game gives no answer in a minute (asked too soon): said in the chat. The window closed during
  the scan or the posting: stopped, nothing kept from the scan.
- **Profit in the professions window** (asked; off by default): next to each recipe you know, what
  crafting it to sell brings with everything bought: the item sold 1 copper under its lowest price
  (Post all's rule), less the cut and the deposit, less every reagent at the merchant's price when one
  sells it (noted at his window, for every character of the account), else at the auction house's
  lowest. The reagents in your bags are counted as bought too: farmed ones are pure gain. Green, red
  for a loss, "?" when a price is missing. The crafted item's tooltip (the recipe's big icon) gives
  the details. Not for enchantments nor items bound when picked up.

## Prediction

- **Word completion**: English, French, German, Spanish and Italian dictionaries of 12,000 words
  each, plus WoW slang (lfg, heal, dungeon…). Defaults to the client's language, changeable in the
  options (or French + English). Accents are ignored
  while searching: `ca` suggests "ça", `ete` suggests "été".
- **Next word, iPhone style**: your usual message starters as soon as the chat opens; after each word,
  the most likely next word from your own 2 and 3 word sequences, plus built-in common French phrases.
- **Slash commands**: a message starting with `/` suggests `/reload`, `/p`, `/ra`, `/g`, `/w`, then your
  most used commands and common ones (`/r`, `/roll`, `/dance`, `/ec lock`…).
- **Learning**: every message you send (gamepad or keyboard) feeds your words, message starters, word
  sequences and commands. The text after `/w`, `/g`… is never stored as a command. Everything stays
  local, in `WTF/.../SavedVariables/EasyController.lua`.

## Options

In the configuration panel (RB + D-pad down, `/ec config`):

- every module on or off (Home › Modules; Gamepad extras at the top of Home › Gamepad), each one's
  settings in its own tab;
- input method (daisywheel / split keyboard), daisywheel look (groups circled / characters only),
  keyboard layout (AZERTY, QWERTY, QWERTZ, Spanish, Italian), stick dead zone, stick response
  (linear, gentle, fast), magnet, cursor lines;
- lock position, open automatically, only when the gamepad is active;
- keyboard size: small (80 %), normal, large (125 %), extra large (150 %) — `/ec scale` for any
  other value; invert the sticks vertical axis, show / hide the mouse buttons row (split keyboard);
- font (Blizzard fonts: Friz Quadrata, Morpheus, Skurri, Arial Narrow, or the chat font; on a
  Korean, Chinese or Russian client, the game's own font or the chat font: the others have Latin
  letters only);
- button style (Auto, Xbox / PlayStation / Nintendo Switch) and the game's button icons. A style
  picked (here or in the guide) sets the game's own too: the game shows its icons by its controller
  config's label style (Letters, Shapes, Reverse), which the addon writes (`C_GamePad.SetConfig` +
  `ApplyConfigs`: the controller's own config when the game names it, else the one every controller
  reads, as with Steam Input), keeping what was there to put back on Auto. The game's windows take
  it after a reload (a Reload row offered), the icons over NPCs, drawn by the game itself, once it
  is restarted. Not in combat; refused, or the controller no longer read: put back and said;
  set again at login if the game lost it. Auto (a new install's default): the controller's icons,
  the game untouched;
- the gamepad UI's centre dot, for OLED screens: the game's, a colour, a colour changing every 5
  minutes, or hidden;
- suggestion language (French, English, German, Spanish, Italian, or French + English), learning;
- reset position, forget learned words.

## Commands

| Command | Effect |
|---|---|
| `/ec` | the options (configuration panel), like `/ec config` |
| `/ec keyboard` | open the keyboard (also `/ec clavier`, `/ec kb`) |
| `/ec lock` | lock / unlock the position (unlocking shows the keyboard to place it) |
| `/ec mode wheel\|stick` | daisywheel or split keyboard |
| `/ec layout azerty\|qwerty\|qwertz\|es\|it` | split keyboard layout |
| `/ec auto` | open automatically with the chat |
| `/ec pad` | only open automatically when the gamepad is active |
| `/ec learn` | turn learning on / off |
| `/ec lang fr\|en\|de\|es\|it\|both` | suggestion and accent language |
| `/ec scale 0.8` | keyboard size |
| `/ec invert` | invert the sticks vertical axis |
| `/ec reset` | reset the keyboard position |
| `/ec stats` | statistics |
| `/ec forget confirm` | forget learned words |
| `/ec config` | configuration panel (also RB + D-pad down) |
| `/ec map` | gamepad mapping (free buttons, back paddles) |
| `/ec keys` | list the keys and buttons the game receives, with the modifiers and triggers held (back paddles) |
| `/ec fish` | list the game's events for a minute, to find which one comes when a fish bites |
| `/ec vibe [pattern]` | test the controller vibration |
| `/ec wheel` | what the consumables wheel holds, and why an item is not in it; the party wheel's last presses |
| `/ec phrases` | the quick phrases window |
| `/ec profile [name]` | this character's settings and the others'; with a name, put that profile in use |
| `/ec binds` | the game's buttons replaced, what each key runs now, and the keys another addon holds |
| `/ec timers` | the hawk timers: the nameplate's cast bar style, the totem slots as the game gives them |
| `/ec questitems` | the quest items of your bags: needed or not any more, and why |
| `/ec ranks` | your spells at the highest rank you know (also a button at the bottom of the spellbook) |
| `/ec glyphs` | list the game's gamepad button icons |
| `/ec debug` | print received buttons and sticks |

**"Toggle keyboard"**, **"Easy Controller - Forever configuration"** and **"Gamepad mapping"** key bindings
are also available in *Escape > Key Bindings > AddOns*.

## Technical notes

- The addon never writes to the game's chat box: text set by an addon is tainted, and when the gamepad
  UI reads it back its own code gets blocked in combat, over and over until the client freezes. The
  message lives in the keyboard's bar and is sent through a secure macro button.
- WoW Forever's gamepad UI forbids addons from closing the chat or opening panels
  (`SetPreferredGamepadInteractTarget` error, which can freeze the client). The addon never closes the
  chat itself, creates its frames outside the gamepad UI's watch, and sends with the mouse through a
  secure macro button.
- Gamepad buttons are bound (override bindings) only while typing, and released before combat. The
  game binds its chat's own buttons (A send, X channels, Y tab settings) again whenever its gamepad
  focus is refreshed: while open, the keyboard checks its keys and sets them back when one was taken
  (a few times in a row at most; `/ec binds` tells what took it).
- The gamepad mapping never changes WoW Forever's gamepad UI. An input is "free" only when no game
  binding uses it (checked with ours removed); our bindings are plain override bindings of the
  addon's own frame, set out of combat while none of the game's gamepad windows has the focus, below
  the game's own window bindings, and set again when such a window closes. A paddle on a bar button
  is bound to a click on the game's button, which the game runs like its own D-pad and face buttons.
  The paddles on screen are plain frames that only read the game's buttons, so they update in
  combat.
- Quest items only add a line through the tooltip API and watch the buyback list; links and the
  chat's focus are followed through hooks and the game's own events, never by calling its chat code.
- B is bound only while the message holds text; the binding is removed when B is released, so with an
  empty message B goes back to the game, which closes the chat.
- Code layout: `Message.lua` is the common core (message, prediction, channels, sending),
  `Wheel.lua` and `StickKeyboard.lua` are the input methods (`ConsolePort.lua`, ConsolePort's keyboard,
  no longer offered), `UI.lua` the common panel, `Input.lua`
  the pad buttons and sticks; `ConfigWindow.lua` the configuration panel (`ConfigKit.lua` its parts,
  `Options.lua` the Home, Wheels, Keyboard and Comfort tabs, `MapWindow.lua` the Gamepad tab,
  `MyWheels.lua` the wheels' cards and editor); `ConsumableWheel.lua` every wheel's secure code,
  `WheelTabs.lua` the tabbed wheel's tabs, emotes and phrases, `WheelLooks.lua` the two looks; `Mapping.lua` / `Paddles.lua`,
  `QuestItems.lua` and `QuestLinks.lua` are the modules.
- Translations: `Locales/`, one file per language, named by the game's locale. `enUS.lua` is the
  base (`CK.L`); each other file puts its language in `CK.LOCALES.<locale>`, and `Core.lua` puts the
  client's language over English (a key left out stays English). To add a language, copy
  `Locales/frFR.lua` as `Locales/<locale>.lua` (`ruRU`, `ptBR`...), change the locale on its
  `CK.LOCALES.` line, translate the values (keep `%s`, `%d` and the `|c...|r` color codes as they are),
  and list the file in `EasyController.toc` before `Core.lua`.

## Roadmap

What is planned next (automation at merchants, better items in the bags...) is in
[ROADMAP.md](ROADMAP.md).

## Development

Textures (PNG sources in `design/textures/`, converted to TGA for the game; the shapes and the
controller silhouette are drawn by `render_textures.py`):

```bash
python tools/render_textures.py
python tools/convert_textures.py
```

Dictionaries ([FrequencyWords](https://github.com/hermitdave/FrequencyWords) frequency lists,
OpenSubtitles):

```bash
python tools/build_dict.py fr    # or en, de, es, it
```

CurseForge / release package (`dist/EasyController-<version>.zip`, page description in
`docs/curseforge.md`):

```bash
python tools/package.py
```

### Releases

Releases are automatic (`.github/workflows/release.yml`): set the new `## Version` in the TOC, add a
`## <version>` section to `CHANGELOG.md`, commit, then push a tag `v<version>`:

```bash
git tag v1.0.0
git push origin v1.0.0
```

GitHub then checks that the tag matches the TOC, builds the zip, creates the GitHub release and uploads
the file to CurseForge, both with that version's CHANGELOG section as release notes. A tag with a dash
(`v1.1.0-beta1`) is a beta. It needs the `CF_API_KEY` repository secret (a CurseForge API token); the
CurseForge game version is 1.60.1 (WoW Forever) unless the `CF_GAME_VERSION` repository variable says
otherwise. CurseForge has no API for the project page itself: paste `docs/curseforge.md` there when it
changes.

## License

Code under the MIT license (see `LICENSE`). The `Dict_*.lua` word lists (French, English, German,
Spanish, Italian) are derived from FrequencyWords (Hermit Dave) and remain under the
[CC-BY-SA-4.0](https://creativecommons.org/licenses/by-sa/4.0/) license. `ConsolePort.lua` and
`textures/consoleport/` come from [ConsolePort](https://github.com/seblindfors/ConsolePort) by
Sebastian Lindfors, modified, under the Artistic License 2.0 (`LICENSE-ConsolePort.md`).

## AI disclosure

This addon was built with the help of AI: the code was written with Claude Code (Anthropic) and the
visual design created with Claude Design, directed by the author, who defined the features and tested
the addon in game.
