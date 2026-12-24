# Changelog

## 1.31.0

**Hunters: your hawks among your debuffs.** The hawk timers have a third display: each hawk takes its place
in the row of your debuffs over the target, as if the game followed it there.

- **The same icon**: the game's own debuff icon, at the size you set for them, with its turning shade and
  its countdown.
- **The same order**: a new hawk takes the next place, a debuff cast after it goes behind it, and the row
  closes up when one ends. On another target, the hawks come after the debuffs already there.
- **To turn it on**: Comfort › Target timers › Display › *With your debuffs*. The round hawk icons beside
  the target's level (still the default) and the bars stay as they were.

## 1.30.0

**Dual specialization: each of your talents has its own buttons, by itself.** The first time your talents
change, your buttons, wheels and bars are copied into a new profile for them: change it as you like. Back to
your first talents, your first setup comes back as it was.

- **Nothing to set up**: the chat tells you when the copy is made, and each talents' profile then comes back
  with them, at login too. In a fight, the change waits for its end. A spell the talents don't have yet
  leaves its slot empty, and comes back once you learn it.
- **In your hands** (Profiles tab): pick another profile for either talents, *None* (they change nothing),
  or turn it all off. If you had linked profiles to your talents yourself, they stay as they are, and off if
  you had turned it off. A character has 5 profiles at most: with all 5 taken, none is made and the chat
  says so.
- **Action bars 4 and 5** are kept by the profiles too while the addon shows them, and so are the groups of
  spells on your bars (the hunter's aspects).
- **Macros in the wheels**: a macro now shows the cooldown of the spell or item it runs, and turns blue
  without the mana for it, grey when it can't be used, red when too far, as a spell does. Mini wheels, D-pad
  wheels and big ones.
- **Every food and drink of the game** is now known by the consumables wheel (374 of them): battleground
  rations, juices, raw fish, feasts and all that Cooking makes. Some were missing, others were taken for
  potions. The wheel now goes up to 5 pages (it was 3).

Fixed:

- **Items you set down** (a sleeping bag, a campfire kit): since 1.29.1 the game could answer "Out of
  range". Once the item is picked, the game's circle shows on the ground: aim it with the camera, then **X**
  puts it there and **B** cancels, without opening the wheel again. Out of combat; in a fight, pick the item
  again in the wheel to put it down.
- **Profiles linked to your talents**: 2 seconds after a change of talents, the bars of the new ones were
  written into the profile of the old ones.
- **A slot emptied right after a change of profile** came back full the next time.
- **Macros on the paddles**: one that uses an item now shows that item's cooldown.

## 1.29.1

- **Tabbed wheel: its tabs in order of use**, so that any wheel takes fewer presses. From left to right:
  Usable items, Consumables, Healing, Emotes, then the phrases. It opens on Healing, in the middle (with
  nothing to heal in your bags: on Consumables): LB goes to what you eat and use, RB to the emotes and the
  phrases. If you had ticked or moved tabs, your own order stays: Wheels › Tabbed wheel › *Original tabs*
  gives the new one. It now opens on Healing wherever you put that tab.
- **Items you set down** (a sleeping bag, a campfire kit): picked in a wheel, they only showed the game's
  circle on the ground, and the wheel had to be opened and the item picked again to confirm. They are now
  set down at once, where the middle of the screen points. Other items of that kind (a battle standard, a
  camping item) ask once more the first time, then no longer. Quest items and those thrown at enemies keep
  the circle, so that you can aim.

## 1.29.0

**Every wheel on a single button.** Your consumables' button now opens the **tabbed wheel**: LB and RB
go from one wheel to the next, as in the game's main menu. To have each button open its wheel alone, as
before: Wheels › Tabbed wheel, untick *On your other wheel buttons too*.

- **Its tabs**: Healing (potions, healthstone, mana gem, bandages), Consumables (food, drink, elixirs,
  scrolls), Usable items, Emotes, and phrases ready to send in your language and in English (French,
  German, Spanish and Italian can be ticked too). Your own wheels can be added. **LB / RB**: the next
  wheel; **D-pad left / right**: its pages. An empty tab is skipped.
- **On the buttons you have**: the consumables' opens it on Healing, the usable items' on its own tab,
  and a big wheel of yours on its own once you tick it as a tab. Or give the tabbed wheel a button of its
  own (Wheels › Tabbed wheel › Its button, or the Gamepad tab's Macros list). Its tabs are ticked and put
  in order there, for each profile.
- **Phrases**: sent to the raid, to the party, or said out loud when you are alone; the channel shows in
  the middle. Wheels › Phrases: rewrite them, move them, add some (up to 24 a language). The quick phrases
  window stays, with its own.
- **Emotes**: 16 to pick from (Wheels › Emotes), 8 ticked at first.
- **Big wheels redrawn**, in the style, the font and the yellow of the game's own radial menu. **Two looks**
  (Wheels › Look), the same for all of them: **Crown** (by default) and **Ring**. The mini wheels, the
  D-pad wheels and the Party/Healer wheel keep theirs.
- **What each slot is, under its icon**: its name, the health (green) or the mana (blue) it gives back,
  and Well Fed for the foods that give it. The middle of the wheel says what the item aimed at does.

Fixed:

- **Hold to show**: the usable items' wheel stayed open and used nothing when you let go of its button. A
  big wheel put on A, B, LB or RB now uses what you aim at when you let go, too.
- **Hawk timers**: a friend's stun on your target was drawn under your hawks; they now move to its right
  while it lasts. In a fight, a hawk that is over no longer leaves an empty place, and the first one is
  no longer under the target's level.

## 1.28.5

- **Poison menu: the number on its button** (reported): it could show 0, in red, with poisons in your
  bags, once an older rank had run out (Instant Poison used up, Instant Poison II carried). It is now
  the total of all the poisons in your bags, in a fight too. The icon, the glow and the colour are
  still those of the poison closest to running out, now with one rank looked at for each kind: the
  strongest you carry. A kind you have none left of still glows red.
- **Poison menu: the low stock vibration** follows the same rule: no more vibration for an older rank
  running out with a newer one in your bags.

## 1.28.4

Bugs you reported, fixed.

- **Your buttons back to the game's in a fight** (reported): when a fight started at the wrong moment,
  some of your buttons stayed the game's own until it ended. It happened with RB held for the game's
  targeting (D-pad down), with one of the addon's wheels open, or with the chat keyboard, the quick
  phrases or the panel just closed. They are now set again as the fight starts.
- **Triggers: press to switch, with LB + LT and RB + RT** (reported): opening the pet's wheel, the
  aspects or the game's other class menus no longer switches the bars.
- **Triggers: press to switch, with a window open**: the bar you switched on is still on when you close
  the bags or another window, and the triggers are no longer the game's for a whole fight when a
  window was open as it started. Tapping RB while you hold a trigger no longer drops that trigger's
  bar either.
- **Game windows left open with the pad back on your character** (Select): closing the addon's panel or
  the quick phrases meanwhile no longer leaves you with the game's buttons.
- **Paddles with a game function** (reported, issue 35): a key binding on a paddle alone (hide the
  interface, the map, another addon's key...) no longer turns off what you put on LT and RT with that
  paddle, when the paddle sends a keyboard key. It relies on the modifiers your triggers have in the
  game's gamepad settings.

## 1.28.3

- **The game's own round menus** (the pet's orders, its spells, the hunter's aspects): every button
  works again while one is open, in a fight too, and **B closes it**. With *Let go of the stick to
  use*, a mini wheel on the stick or a party spell on a button, only the sticks worked: B didn't
  close the menu, and Start did nothing. Aiming with the right stick and letting it go to cast
  hasn't changed.

## 1.28.2

Bugs you reported, fixed.

- **Main menu** (reported on a Steam Deck): L1 / R1 change its pages again, and its D-pad shortcuts
  (sit...) answer again. The addon could put its own buttons back while the menu was open.
- **Macros and profiles** (reported, issue 23): macros on the gamepad bar stay after switching profiles
  and back. They weren't recorded before: macros already lost have to be put back once.
- **Characters with the same first name**: when the game gives a character's first name only at login,
  two of them no longer share one profile (wheels gone, another character's buttons on the bars).
- **Let go to use**: letting go of the right stick works right after logging in, or with a controller
  turned on later, without a `/reload`.
- **Use the highest ranks**: the spellbook's button no longer says everything is at its highest rank
  when it isn't. It waits for the game to load the spells' ranks, and says how many it checked and
  what it couldn't change.
- **Chat preview** (reported, issue 22): a long message scrolls line by line while you type, its end
  always in view.
- **Cooldown on replaced buttons** (reported, issue 19): a spell, an item or a macro put on A, B, X, Y
  or the D-pad shows its cooldown.
- **Red when out of range** (reported, issue 18): also with *Triggers: press to switch*.
- **Healer/Buff mode**: Dispel Magic and Holy Shock are in the Party/Healer list.
- **Spells that couldn't be placed** (reported: Feral Charge, Ghost Wolf): a spell the game doesn't
  hand over by itself is taken from the spellbook, like when you drag it.
- **Camping items**: the Mana Well, the Fermenter and the Alchemy Laboratory are on the usable items
  wheel, no longer among the mana potions.
- **Edit Mode** (reported, issue 32): no more Lua error at each buff while it is open.
- **Settings** (reported, issue 33): no more Lua error opening the game functions' list with some other
  addons.

## 1.28.1

- **X attacks only the chosen target** (reported: X still attacked an enemy, after a fight): since
  its latest build, the game in its gamepad mode also makes an enemy that attacks you your target,
  and a harmful spell cast with nothing targeted picks an enemy by itself; X then attacked that
  enemy. The option now turns those two off as well. What stays: with nothing targeted, X attacks an
  enemy right under the dot in the middle of the screen (the game's aim, which has no setting).
- **Spell cooldowns on the wheels in a fight**: the wheels' spell slots showed no cooldown in combat.
  The game keeps spell cooldowns secret from addons in a fight; the wheels now draw them through the
  game's own cooldown object, the global cooldown included.

## 1.28.0

- **X attacks only the chosen target**: Home › Gamepad (off by default). In its gamepad mode, the
  game's X with nothing targeted targets the enemy in front of you and attacks it (its enemy soft
  targeting). Turned on, that soft targeting is off: X attacks only a target you chose yourself
  (RB), and still talks to NPCs, loots and gathers. Your spells no longer go to an enemy you haven't
  chosen either. The game turns its soft targeting on again at each switch to the gamepad: the addon
  turns it off again after it, once each time. Turned off, the game's way comes back.
- **Quest items no longer needed**: Comfort › Quest items › Mark the ones no longer needed (off by
  default). The game's quest items that no quest of your log needs any more get a mark at the top
  right of their bag slot:
  - a **red cross** when their quest was turned in, or when they start a quest you already did:
    destroy them;
  - the **bank's icon** when their quest was abandoned, or isn't known: keep them in the bank in case
    you take the quest again.

  Their tooltip names the quest instead of "do not sell", and the sell warning leaves them alone. The
  cloth or meat a quest asked for is never marked. Still needed while a quest of your log asks for
  one: an item to collect, the item the quest gives you to use, its name in the quest's text (a
  letter to deliver). The addon notes for each character which quests asked for which items, the
  items a quest gave you as you took it and the quests turned in; items from before only know your
  current quest log, so they get the bank's icon, never the cross. `/ec questitems` lists each quest
  item of your bags with its verdict and why.

## 1.27.0

- **Hawk timers (hunters)**: Comfort › Target timers. Your hawks (one or two at once) on the
  nameplate over your target, with their time left:
  - **Hawk icons** (the default): the game's own hawk icon, the same as under your pet's frame, with
    its countdown under it, at the right of the target's level; as big on the screen as the game's.
    The game keeps the turning shade of its icon to itself, so only the countdown counts down.
  - **Bars**: a bar like the nameplate's cast bar for each hawk, under the cast bar, with the hawk's
    name and countdown; its thickness (by default the cast bar's own) and its gap under the cast bar
    are yours to set.

  The icons under your pet's frame stay as they are. Enemy nameplates must be shown.
- **Poison menu (rogues)**: Comfort › Bag counters › Poison menu (off by default). Your poison
  counters become one button: a click lists every poison you carry, a click on one shows your two
  weapons, a click on a weapon applies it. A right click opens the bags. It works in combat; the list
  of poisons changes once out of combat.
- **Reminders**: Comfort › Reminders, two options (off by default):
  - **Ore and herb tracking**: with Mining or Herbalism, an alert when no tracking is on (another one
    on, Find Treasure..., is your choice: nothing said);
  - **Poisons on the weapons** (rogues): an alert when you carry poisons and a weapon has none.

  The alert is a gold message at the top of the screen, a sound and the new **Reminder** vibration,
  in the chat the first time, then every 2 minutes while it lasts. Never while dead, in combat, on a
  flight or resting (a city, an inn): it comes as you leave.
- **Profit in the professions window**: Comfort › Auction house (off by default). Next to each
  recipe you know, what crafting it to sell brings with every reagent counted as bought (at the
  merchant's price when one sells it, else the auction house's lowest), the item sold 1 copper under
  the lowest, less the cut and the deposit. Red for a loss, "?" when a price is missing; the crafted
  item's tooltip gives the details. The merchants' prices are noted at their window.
- **Other addons' keys left to them** (reported, Forever Fishing): a key another addon takes for
  itself (Forever Fishing's X while its fishing bar is open, the D-pad in another addon's window) is
  left to it until it gives it back. Easy Controller took it back at once, even with only Nothing
  set on LT + X. The other layers of that button stay yours; `/ec binds` lists the keys held by
  another addon.

## 1.26.0

- **Action bars 4 and 5 in the gamepad UI**: Home › Gamepad › Side bars, none, bar 4, or bars 4
  and 5, on the right edge where the game puts them with keyboard and mouse (scaled to fit under the
  minimap). The game hides its bars 2 to 8 in its gamepad UI; these two are the addon's, made of the
  game's own pieces: its slots for those bars (kept on its servers, the same as with keyboard and
  mouse), its buttons, its key bindings (Key Bindings › Action Bar 4 / 5, for a keyboard next to the
  controller) and a mouse click. Drag and drop out of combat, with the game's lock, tooltips,
  cooldowns, range and charges as on its bars. Two options under it:
  - **Move the quest tracker** (off by default): the tracker goes left of the bars, as the game does
    for its own; unticked, it stays where the game puts it and the addon never touches it.
  - **Hide empty buttons**: only the slots with an action, all of them while you carry a spell or an
    item to drop.

  The game's boxes in Options › Action Bars stay its own, for its keyboard and mouse UI. A spell
  group (flyout) in one of these slots does nothing (the game would refuse to open it from an
  addon's button), and open bags go over the bars (the game moves them for its own bars only).
- **A wider watch for "blocked" errors**: the chat now also says once if the window with the
  gamepad's focus is ever marked by an addon (seen once after opening the map), the details kept for
  a bug report.

## 1.25.2

- **Replaced buttons kept in a fight after a game window** (reported): with bags or loot opened
  before a fight and closed during it, your replaced buttons (B as your attack...) were the game's
  until the fight ended. The addon took them away while one of the game's gamepad windows had the
  focus, and the game doesn't let addons bind keys in combat. They now stay yours: the window's own
  buttons go over them while it is open and hand them back when it closes, in combat too. Closing
  the quick phrases as a fight starts sets them again at once too.
- **Paddle layers with a bar button** (reported): a paddle whose own action was one of the game's
  bar buttons (RT + D-pad up...) ran it in every layer: Steam Input sends the paddle's key without
  the triggers' modifiers, and that key was bound straight to the button. The bar buttons now go
  through the paddle's router like spells: RT + paddle runs its RT layer, LT + paddle its LT layer,
  a layer with nothing runs nothing.
- **A macro's cooldown on the extra buttons** (reported): a macro on a paddle or a stick showed no
  cooldown. It now shows the one of what it runs: its spell, or its item (`/use 13`: the trinket you
  wear), again when you change gear or edit the macro.
- **L3 / R3 show your choice** (reported): a function put on a stick's click the game uses
  (autorun, ping) ran, but the stick's button next to the bar and its tooltip kept showing the
  game's.
- **Korean, Chinese and Russian clients** (reported: the Korean spell names broken): the addon's
  fonts are the game's Latin-only files; on those clients it writes with the game's own font.

## 1.25.1

- **Your bars on two computers** (reported): the addon no longer puts its own copy of the game's
  gamepad bar slots back at login. The game keeps them on its servers, the same on every computer,
  while the addon's copy is one per computer: playing on a PC and on a handheld, each one took back
  the bars changed on the other at every login. At login, the bars as the game has them are now the
  profile in use's; a profile's slots are placed when you switch to it (by hand, or by your talents,
  at login too). Actions kept for later still come back where their slot is empty. The addon's other
  settings (buttons, paddles, wheels, the profile in use) stay one per computer: copy
  `WTF/Account/<account>/SavedVariables/EasyController.lua` to keep both alike.
- **No more "blocked" window after binding spells from the spellbook** (reported): the addon's
  buttons in the game's windows (*Use the highest ranks* in the spellbook, *Scan prices* and *Post
  all* at the auction house, the one in the game's options) ran their tooltip inside the game's
  gamepad navigation, which then marked the game's bar with the addon's name: B and the interact icon
  refused (ADDON_ACTION_FORBIDDEN, the "blocked" window) until a /reload. Their tooltips now come
  from the addon's own code, apart, and they are never disabled the game's way (their text greys).
- **A watch for that kind of error**: should the game's gamepad bar ever be changed from an addon's
  code again, the chat says it once and what led there is kept in the addon's saved variables, for a
  bug report. Silent otherwise.

## 1.25.0

- **Highest ranks in one press** (asked): a button at the bottom left of the game's spellbook, *Use
  the highest ranks* (also `/ec ranks`). Each spell of a lower rank you placed becomes the highest
  rank you know: the game's gamepad bar (every page, the stance bars), the addon's buttons, paddles,
  replaced buttons, wheels and party spells, in all the character's profiles. The chat lists what
  changed. Never by itself (a lower rank kept for its mana stays until you press it); not in combat.
- **Errors: the red text and the voice apart** (asked): Comfort › Errors now has two options, *Hide
  the red messages* and *Silence the error voice*. Text alone: the message shows, silent. Voice
  alone: no message, the voice once while it would be on screen. With 1.24's option on, both are on.

## 1.24.0

- **Hide the errors of each key press** (asked; an option, off until you turn it on: Comfort ›
  Errors): the game's red messages at the top of the screen and their voice when a key can't act
  (*Not enough energy*, *Ability is not ready yet*, *Out of range*...) are neither shown nor heard
  any more. The ones that ask you to act stay, with their voice: bags full, quest log full, pet
  dead, not enough money, the auction house, the mail, a trade, loot, pick pocketing. The yellow
  messages (quest progress) don't change.

## 1.23.2

- **A spell that lacks mana is blue in the wheels, not greyed** (reported: spells greyed in a mini
  wheel "while I can use them", low on mana), as on the game's bars. Greyed is kept for a spell the
  game refuses for another reason, red for one too far, and every wheel shows it again while it is
  open: the mana back, blue no more.

## 1.23.1

- **Fixed: every character's wheels and buttons gone after the game's update of November 20**
  (reported: "character not known" in Profiles). The game no longer gives addons the realm's name,
  and each character's settings were kept under its name and realm: none was found, the shared
  settings showed instead. Nothing was lost: each character finds its own again, by its name, then
  by the character itself; the auction prices too.
- **Fixed: no global cooldown on traps in the wheels** (reported): during it the game refuses a
  trap ("not ready yet") but its slot showed nothing. Every spell's slot now shows it.

## 1.23.0

- **Quest mobs** (asked): beside the health bar of a mob your quests need, a skull and what is left:
  **3/10** (to kill, or an item it drops), **3/10 · 1/8** when it counts for two quests, the skull
  alone for a single one; nothing once done. The game tells it itself (the quest lines of the mob's
  tooltip), so Forever's own quests count too, and the counts follow the quest log in combat. On
  with Quest items (Comfort › Quest items › *Count on quest mobs*); enemy nameplates must be shown.
- **The merchant's advice says what the auction house would bring** (reported: "AH 1s58, merchant
  1s: why the merchant?"): after its 5 % cut and the 1 silver to post, *» Merchant (AH after fees:
  50c)*, or *a loss after fees*; for one, or for the stack with Shift (LT).
- **Fixed: Silk Bandages left out of the consumables wheel** (reported): the game gives every
  bandage the same item level, so the first one in the bags passed for the best. Bandages are now
  ranked by how much they heal.

## 1.22.2

- **Fixed: a recipe's tooltip showed the prices of the item it makes** (reported: a pattern's
  tooltip had the crafted bracers' auction price, usual price, merchant price and disenchanting,
  while Post all priced the pattern itself, much higher). The game gives that tooltip the crafted
  item's link: the recipe's own prices now, no disenchanting.

## 1.22.1

- **Fixed: a wheel on a trigger layer opening in the middle of the screen in combat** (reported: a
  D-pad wheel on LT + up), with the game's compact gamepad bar. That bar shows only the layer of the
  trigger held, every layer in the same place, so the button of an LT or RT key was never on screen
  before a fight. D-pad wheels, mini wheels and party spells now open on their button there too.

## 1.22.0

- **Mini wheels on the D-pad** (asked): a third type of wheel of your own, **4 slots in a cross** (up,
  right, down, left). It opens on its button like a mini wheel; a **D-pad direction uses its slot**
  at once (on the direction's release: LT + D-pad up can open it), an empty direction does nothing,
  B or its button again closes it. Each slot keeps its place, its D-pad glyph beside it. The sticks
  stay yours meanwhile (keep walking while you choose), and no stick setting is needed: it works in
  combat from the first press.
- **Type** (asked: the editor's French labels were cut already): the wheel editor's *Mini wheel*
  button becomes **Type**, a chooser over the wheel with the three types (Wheel, Mini wheel: stick,
  Mini wheel: D-pad), each with its picture and what it does. **New wheel** asks it first (B cancels
  the new wheel). A D-pad wheel shows its cross only; turning an 8-slot wheel into one sets its
  diagonals aside (said), back with an 8-slot type.
- **Fixed: the character jumping by itself in water, and Y (inspect) doing nothing** (reported), once
  something of the addon's was on a layer of A or Y (a wheel on LT + A...): the game's button got the
  press but never the release. Its jump now stops, its inspect and interact act, as without the addon.
- **Fixed: the bag counters stayed on screen with the gamepad UI turned off** (reported): they show
  with the game's gamepad UI and its bar only, the extra buttons too.

## 1.21.1

- **Post all: 1 copper under the lowest price** (reported: cheap items went up at 1 silver while
  others sold them around 50 copper). The addon followed retail's whole silver rule, but WoW
  Forever's auction house takes copper: an item at 50c is now posted at 49c, no longer rounded up
  to 1s. Auctions already posted keep their price: cancel and post again the ones that don't sell.

## 1.21.0

- **Disenchanting in the tooltips** (asked): green, blue and purple armour and weapons show what
  disenchanting gives (WoW Forever's table, by the level the item requires), with the chances, the
  counts, each result's price at your last auction house scan and the average. For a character who
  can disenchant, **» Disenchant** (and **DE** in the bags) when it is worth more than selling the
  item; such items are kept out of Post all. An option in Comfort › Auction house.

## 1.20.1

- **Mini wheels** (asked): one option per wheel of yours (its editor: *Mini wheel*) turns it into a
  small wheel like the game's flyouts (the hunter's aspects, the pet's) and the Party/Healer wheel.
  On a button from the Gamepad tab, it opens on that button, its slots around it, aimed with the
  right stick; let go, that slot is used (a short press: aim, then A), in combat too. Only from a
  button: its key binding opens nothing.
- **Clearer marks in the bags** (asked: the coin read as "merchant"): each item says where it sells
  best, written in its corner: **AH** in green for the auction house, **Vendor** in yellow for
  the merchant (bound to you, or worth less at the auction house), **?** for an item
  never seen at the auction house (the merchant until a scan finds it; its tooltip says Merchant
  too). Words, not pictures: the game's auction house picture is a pile of coins, and grey items
  keep the game's own coin (they are never marked). Nothing written: the merchant doesn't buy it.
- **Ignored items** (asked: arrows, a fish bowl...): Comfort › Auction house › *Ignore an item
  from your bags*. An ignored item is never marked nor posted; its tooltip keeps the prices and says
  it is ignored. Untick it in the list to take it back.

## 1.20.0

- **Auction house prices** (Comfort › Auction house, off by default; asked): a **Scan prices**
  button under the auction house window (or its key binding) reads the whole auction house in one go
  (the game allows it about once every 15 minutes; the button counts down and shows the progress).
  Each item's lowest price, how many are listed and its usual price (the median of the last 14 days)
  are kept for all the characters of your account on that realm. Every item tooltip shows them with
  the merchant's price and where to sell: the auction house when its price less its 5 % cut and the
  1 silver posting fee beats the merchant's, else the merchant (always the merchant for an item
  bound to you); *never seen* without a price. Prices for one, Shift (LT) for the whole stack. An
  item no longer listed keeps its last price, greyed, with its age. A small gold coin marks in the
  bags the items better sold at the auction house (an option).
- **Post all** (asked), next to it (or its key binding): those items posted for 24 h, one press each
  (the game asks a press for every post), at 1 silver under the lowest price, checked again just
  before; one no longer worth it is left in the bags.
- **Bag counters placed from the gamepad bar** (asked: the same place on a PC and on a handheld or a
  TV of another resolution, without placing them again): their place is now kept from the game's
  gamepad bar and they take its size; they follow it wherever Edit Mode puts it. A place saved
  before is converted once (when the game lets addons read the bar's place; else the default place,
  centred above the bar). Dragged with the mouse and moved with the D-pad as before.
- **Minimap labels removed** (reported broken): the game's latest build no longer lets addons
  move the minimap's hover point (checked in game: every point given answers for the mouse only),
  so its dots can't be read any more. Their settings are dropped, and a button given to them is
  free again.
- **Autorun's arrow points up** (reported): the L3 icon showed the ping's arrow pointing down.

## 1.19.4

- **Move / size works again with the game's latest build** (reported: errors over and over while
  placing the bar). Since its build of 2 November the game hides the exact place and size of its
  gamepad bar's buttons from addons; the addon no longer computes with them. In Move / size the
  D-pad goes by the addon's own places when the game's are hidden; the bar's size, the trigger
  toggle's background, the party wheels' places and the guide leave things as they were instead
  of erroring.

## 1.19.3

- **The game fixed its Edit Mode bug**: the gamepad bar no longer leaves your own Edit Mode layouts
  (with Compact on) at the next launch. The warnings about it are gone: the chat message, the
  guide's note (step 3, its compact bar now a plain explanation) and the description's.

## 1.19.2

- **L3 / R3 with a game function alone: their trigger layers locked** (reported: Jump on L3 alone,
  a spell on LT + L3 jumped instead, in water kept swimming up; Autorun on R3 alone, Quick phrases
  on LT + R3 ran Autorun). With a trigger held, the game passes the stick on without the trigger,
  and a game function (Jump, Autorun, Ping...) can only be a key binding: those layers could never
  work. They are now locked and say why, as the D-pad and A / B / X / Y already were; put a spell,
  a wheel or Nothing on the stick alone to use them.

## 1.19.1

- **Mouseover cast on the paddles** (reported: a heal on a back paddle never went on the raid frame
  under the cursor, while the game's own D-pad and face buttons did). Spells and items on the
  addon's buttons (paddles, free buttons, replaced game buttons) now follow the game's mouseover
  cast like its own buttons: with it on, a heal goes on the friendly unit under the cursor (gamepad
  cursor, gyro mouse...), a harmful spell on the enemy there, the setting's modifier held if one is
  set; with nobody there, on your target or yourself as before. Works in combat. Macros keep their
  own options.
- **No more empty circles on the bar** (reported): a paddle with nothing in the layer on screen is no
  longer drawn as an empty circle next to the hidden ones; it shows up when you hold the trigger of a
  layer where it does something. Move / size still shows them all.

## 1.19.0

- **Let go of the stick to use** (asked, Wheels › Opening, off by default): aiming with the right
  stick, push it toward an item and let it go, the item is used, no A needed, like the
  Party/Healer wheel. For the consumables, the usable items and your own wheels; easier while
  moving, the same thumb no longer has to leave the stick for A. Sliding round the rim uses nothing
  on the way, only the last item aimed when you let go; A and B still work. Off by default: a press
  confirms, so nothing is used by accident while you aim. While it is on, the game's stick direction
  keys are on (the release needs them); your own setting comes back when you turn it off.

## 1.18.5

- **A trigger setting not kept: restarting the game is now suggested too** (reported: for one
  player the setting only changed once the game was restarted, a /reload wasn't enough). The
  chat message now ends with it: still refused, restart the game.

## 1.18.4

- **A trigger setting the game doesn't keep is now said** (reported: "RT as a modifier" wouldn't
  stay ticked, and nothing said why). Making RT a modifier (Home › Gamepad, or the guide), or
  replacing a game button, writes the game's own setting for the triggers. The addon now checks it
  was kept, at once and a moment later: if another addon refuses it or puts it back, the chat says
  so (and the window, if open), with what to do: turn other controller addons off, /reload, try
  again.

## 1.18.3

- **The centre dot's colour works again** (reported: it no longer changed). The game's update of
  16 October rebuilt its gamepad reticle (the dot now sits beside a new swing timer), and the
  addon no longer found the dot to colour it. Home › Look › Centre dot: its colour and its
  changing colour are back; hidden worked throughout.

## 1.18.2

- **Move / size: the gamepad bar says where it moves** (reported as a bug: picked up, the bar
  turned green as if it could move, and the D-pad did nothing). Since the game's patch of 9
  October its place belongs to the game's Edit Mode: its green frame now says it right over the
  bar, its size here (LB / RB), to move it the game's Edit Mode. Your extra buttons move as before.

## 1.18.1

- **Supplies are now called bag counters** (Comfort › Bag counters): the round buttons that count
  your free bag slots, ammunition and reagents, and glow when you run low. A clearer name, nothing
  else changes (your settings are kept). The low supplies vibration keeps its name.

## 1.18.0

- **The game's own button icons follow your style** (asked): until now the addon's glyph setting
  changed only its own icons, while the game's interface kept those of the controller it detected.
  Picking Xbox, PlayStation or Switch (Home › Look, or the guide's first screen) now sets the
  game's too: its windows and prompts after a reload (a "Reload" row appears right there, no
  /reload to type), the icons over NPCs once the game is restarted. The addon writes the style
  into the game's controller config, keeps what was there, and puts it back on **Auto**.
- **Auto (your controller's)**: a new first choice, the default on a new install: the addon's
  icons follow the controller detected, the game's left as they are. An update keeps the style you
  had, and the game untouched until you pick one.
- Safe: in combat nothing is written; refused by the game, or the controller no longer read with
  it, everything is put back and said in the chat; if the game loses the style (an update), it is
  set again at login.
- **The Alerts tab is now called Comfort** (its vibrations, supplies, quest items, better items and
  minimap labels: the guide's word for the same options). Nothing else changes.

## 1.17.0

- **Minimap labels** (asked, for a hunter's tracking): each dot of the minimap named beside it, no
  mouse needed: tracked creatures and humanoids, herbs, ore, the dwarves' treasure, your group.
  - Creatures in white, with their level in the game's colours once one of that name was seen up
    close (nameplate, target; the level is an option); a quest's creatures to kill in gold.
  - Players in their class colour; enemy players (PvP) in red.
  - Herbs and ore in the colours of your Herbalism or Mining (red: too low, then orange, yellow,
    green, grey): WoW Forever's own nodes, in the five languages.
  - Quest areas are never named (their objectives, "4/12", stay off the minimap); your pet neither.
- **Kept readable**: the nearest dots first, at most 12 (a setting), the same names close together
  on one label ("Boar x3"), never two labels over each other, on several lines rather than past the
  minimap's edge, the text size yours (smaller when the minimap is zoomed out). The labels follow
  their dots as you move and turn.
- **Alerts › Minimap**: on by default on a new install (an update leaves it off: turn it on there).
  Shown always (its button hides them) or only while its button is held; its button picked right
  there (A, then the button, as in the guide) or in the Gamepad tab (Macros › Minimap labels).
- The minimap is read the way WoW Forever allows for the gamepad's soft cursor (as Improved
  Forever's gathering labels do); should the game ever refuse it, the labels turn off for the
  session and say so in the chat.
- **Restart the game after this update** (new files: a /reload doesn't load them).

## 1.16.5

- **Guide: LB and RB alone are refused** (reported: "the consumables wheel bind is locked to LB…
  this unbinds the game's friendly targeting"). The guide's "Choose its key" took the first button
  pressed: pressing LB to start an "LB + A" put the wheel on LB alone, replacing the game's friendly
  targeting (RB: the hostile one), and choosing other keys afterwards only added keys. LB and RB
  alone are now refused there, the help bar saying why. Already on LB? Gamepad tab: select LB, X
  gives it back to the game.
- **Quick phrases: Y works with the keyboard turned off too.** It said the keyboard was off; it now
  writes the message in the window's field, starting from the phrase, with any keyboard: LB / RB
  pick the channel, A sends it and closes the window, B or Escape cancel. Enter only lets go of the
  field (Y takes it back): the message goes out through A's button, as a phrase does. Not while the
  game's chat is being typed in.

## 1.16.4

- **Quick phrases: editable with the keyboard turned off** (reported, ROG Ally: the player types
  with the handheld's own keyboard and turned ours off, and could no longer change the phrases).
  With the keyboard module off, X (or A on an empty phrase, a row's name, + Add a row) now opens the
  window's own field: type with any keyboard (a physical one, the system's on-screen one), Enter or
  A confirms, Escape or B cancels. Not while the game's chat is being typed in (close it first).
  With the keyboard on, nothing changes.
- **Guide, keyboard step**: the quick phrases explained, and their button picked there, like the
  wheels'.

## 1.16.3

- **The panel's shortcut: back to how it was before 1.16.2** (reported: LB + RB + B, the game's
  bags, no longer worked). Changing D-pad down's bindings while RB was held got in the way of the
  game's own RB combinations. Holding RB no longer changes anything; RB + D-pad down runs D-pad
  down's action again, as before 1.16.2: if it bothers you, pick another shortcut in Home ›
  Shortcut (RB + a D-pad direction you don't use, for example).
- **Move / size: the gamepad bar reached again from the extra buttons** (reported: once on L4,
  L5..., the bar could never be selected again). The bar was found by its game frame's centre, much
  larger than its buttons since the game's patch of 9 October (an Edit Mode system); it is now its
  buttons' bounds, as its gold frame: pressing the D-pad toward it from any side selects it.
- **Guide**: the wheels' hold option said in full: "Hold the button to show the wheel", with what it
  does on and off.

## 1.16.2

- **The panel's shortcut no longer runs D-pad down's action** (reported: "every time I want to open
  the options the character does mushrooms"). The game has no function of its own on RB + D-pad
  down (its hostile targeting bar, RB held, only uses A, B, X and Y), so the D-pad down action of the
  bar ran with each opening. Now, while the shortcut's first button is held (out of combat, nothing
  else having the pad), its second one only opens the panel: neither the game's action on it nor the
  addon's runs, whatever modifier the first one sends. Back as soon as it is let go, or a fight
  starts. It follows the shortcut you set (Home › Shortcut); off, nothing changes.

## 1.16.1

- **Triggers: press to switch, every bar shown** (reported: without the game's compact bar, nothing
  said which bar was on). The bar switched on now takes the game's own active-bar look, the one it
  gets when its trigger is held: its buttons large and spread out, the top bar small again, the
  game's light on its trigger icon (lit once, a glow kept behind it), and the game's active-bar
  background if Edit Mode shows it. The addon draws those two bars in the game's own layout over the
  game's bar, whose buttons of those two bars are only made invisible meanwhile (nothing moved, back
  as soon as the bar goes off). A trigger really held: the game's own look. While a bar is on this
  way, the effects the game draws on its own buttons (proc glow, casting animation, its range dot)
  don't show on those two bars, as in the compact layout.
- **Triggers: press to switch, both pressed together** (reported: one trigger's bar came on): the
  bottom bar (LT + RT) now comes on once both are let go, and shows until then; together again:
  back to the top bar.

## 1.16.0

- **First launch guide** (asked): six screens over the configuration panel, shown once on a new
  install (an install that already ran the addon doesn't see it), again from Home › Guide or
  `/ec welcome`. Driven with the gamepad (D-pad, A, B back, LB / RB a step); each choice is the
  panel's own setting, saved at once.
  1. **Welcome**: what the addon does, the panel's shortcut, the buttons' icons (Xbox, PlayStation,
     Switch), the Steam Input tip.
  2. **Back paddles and touchpads**: the paddles identified live, each asked in turn (X skips; 5
     seconds with nothing: the next one); each touchpad turned into 4 buttons; RT as a modifier.
  3. **The gamepad bar**: its size previewed live (the window shrinks to the top of the screen; A
     keeps, B puts the size back); Triggers: press to switch; Edit Mode's compact bar, with a button
     that turns it on (a copy of the game's Gamepad layout named Easy Controller, saved with the
     game's own functions, then the interface reloaded, the guide back at that step) and the game's
     bug explained.
  4. **The chat keyboard**: on or off, daisywheel or split keyboard, their layout and suggestions.
  5. **The wheels**: the consumables and usable items wheels, each on or off and given a key by
     pressing it (LT / RT held for their layers; B alone cancels; A, X and Y alone stay the game's);
     hold to show; Healer mode explained for the healing classes.
  6. **Comfort**: red when out of range, quest items, better items, supplies, sell greys and repair,
     vibrations, stay seated; a summary, then Put my spells (the Gamepad tab) or Finish.

  A fight closes it; it comes back at the same step once the fight is over.
- **Healer/Buff mode: each member's health as a ring around their portrait** (asked): a thin ring
  that empties clockwise from the top, green when full, yellow at half, red near nothing; the
  percentage stays on the portrait. Dead or offline: no ring, a grey track. In combat the game hides
  health from addons: each part of the ring is lit by the game's own health percentage through a
  curve, never read by the addon. The names moved out past the ring.
- **Usable items wheel: on or off** (Wheels › Usable items, or the guide): off, its key does nothing.
- **Restart the game after this update**: new files (a /reload doesn't load them).

## 1.15.11

- **Back paddles not identified: the Gamepad tab says so** (reported: forms on L4 / R4 never cast,
  the paddles sent as numpad keys by Steam Input). Until a paddle's key is learned, the addon expects
  the controller's own paddle button. Now a paddle's details say its key isn't identified yet (instead
  of the default button's name, which looked set), putting an action on one reminds you to identify
  it, and opening the Gamepad tab with such paddles in use says so, once a session. Identify them
  once (Identify paddles, or Y on a paddle, then press it) and the reminders are gone.

## 1.15.10

- **Red when out of range: the replaced buttons too** (reported: Wrath on X and Moonfire on Y never
  turned red). X and Y alone are game functions (interact, inspect): a spell put there replaces them,
  the addon's picture over the game's button. That picture now turns red as well when its spell is
  out of range of your target.

## 1.15.9

- **Usable items wheel** (asked): a new wheel, like the consumables one, for every item of your bags
  you can use, the consumables aside (they keep their own wheel): a sleeping bag, a battle standard, a
  quest item to use somewhere, a quest's first page... Items you wear (a trinket in the bags) are left
  out. Quest items first, then by name, 8 a page (LB / RB for more). Give it a key in the Gamepad tab
  (Macros list: *Usable items wheel*) or in the game's key bindings. It opens, aims and uses like the
  consumables wheel, in combat too.
- **Wheels › Usable items**: what the wheel holds now, each ticked when shown; untick an item to hide
  it from the wheel (it stays in your bags). The hearthstone is hidden by default.
- `/ec wheel` also tells how many items the usable items wheel holds, and how many are hidden.

## 1.15.8

- **Healer/Buff mode: each member's health on their portrait** (asked): their health in %, outlined
  to be read over any face, rounded up as the game's own frames show it (never 0 % while alive),
  green when full, yellow at half, red near nothing, with every shade between; Dead or Offline in
  grey. Refreshed five times a second while the wheel is open. In combat, where the game may hide
  health from addons, the percentage and its colour are worked out by the game itself.

## 1.15.7

**After this update, quit and restart the game**: it adds files, which a /reload doesn't load.

- **Wheels: the stick that aims, left or right** (asked): Wheels › Opening › Stick that aims. The
  consumables wheel and your own wheels are aimed with the left stick (the default, as before) or the
  right one. The Party/Healer wheel keeps the right stick. The wheel's help, its hint and the options'
  tips name the stick chosen. Changed in combat, it applies once the fight ends.
- **Translations in their own files** (asked on CurseForge): `Locales/`, one file per language
  (`enUS.lua` the base, `frFR.lua`, `deDE.lua`, `esES.lua` also for esMX, `itIT.lua`); `Core.lua`
  keeps only the code. Every text stays the same in every language. To add a language: copy a file,
  translate it, list it in the TOC (README › Translations).
- **Updated while the game was running**: if the game didn't load the new files (a /reload after an
  update), the addon no longer fails: it says in the chat to restart the game.

## 1.15.6

- **The game's patch of 9 October: its gamepad bar in Edit Mode.** The game now places its gamepad
  bar in Edit Mode, which also holds its compact layout. The size of the gamepad buttons goes through
  the game's own function, never through Edit Mode's (no blocked actions); the bar's place is set in
  Edit Mode (Move / size: its size only, the old steps no longer used); "Triggers: press to switch"
  reads the compact layout from Edit Mode.
- **A game bug told in the chat**: since that patch, the game removes its gamepad bar from your own
  Edit Mode layouts every other launch (no bar, not even in Edit Mode, and a /reload doesn't help).
  The addon says so once in the chat, with what to do: quit and relaunch the game, or use the game's
  Gamepad layout.

## 1.15.5

- **Chat keyboard: ConsolePort's keyboard no longer offered**: two input methods, the daisywheel and
  the split keyboard (Keyboard tab, `/ec mode wheel|stick`). A player who had chosen ConsolePort's
  keyboard is back on the daisywheel.

## 1.15.4

- **Party/Healer wheel: no longer opens in the middle of the screen**: a fight begun with LB or RB
  held (the game's targeting bar then hides the top bar's buttons) lost the place of the wheel's
  button, and the wheel opened in the middle of the screen until the fight's end. Its button hidden
  a while (LB / RB held, a vehicle, a form), the wheel keeps the place where it was last seen.

## 1.15.3

- **Back paddles: Nothing alone no longer blocks a trigger layer** (found by new randomized tests): a
  paddle with Nothing alone and an action on LT (or another trigger layer) did nothing when Steam
  Input sent the paddle without the trigger's modifier; the paddle's key now goes to the part of the
  addon that reads the triggers held, Nothing still doing nothing alone.
- New randomized tests, run with every check: random actions on random buttons and layers (over
  100,000 presses each run, every result checked against what the Gamepad tab shows), long random
  sequences (fights with changes waiting, the panel opened and closed, RT a modifier or not), the
  party wheel aimed in every direction with random parties, the gamepad bar's size and placing.

## 1.15.2

- **The size of the gamepad buttons** (asked): the game's whole gamepad bar bigger or smaller, from
  70 % to 150 % in steps of 5, all at once: its four bars (no trigger, LT, RT, LT + RT), the targeting
  bars (LB / RB), the class actions. It grows from its bottom middle, where the game anchors it, so it
  keeps its place. What the addon adds follows it: the extra buttons and their places, the pictures on
  the game's buttons replaced, the trigger toggle's bar, and each party wheel opens on its button
  where it is now. Set in Home › Gamepad (**Size of the buttons**, D-pad left / right) or while
  placing: **Move / size** on the Gamepad tab (was Move buttons), the bar picked up, LB / RB its size,
  X the game's place and size, B both back. Out of combat (in combat: once it ends).
- **Placing made clearer** (reported: a big green rectangle, no telling what it moved): a thin frame
  around the bar's buttons only (the game's frame is much larger than them), and a tag over what is
  selected with its name (the bar: its size too), gold chosen, green picked up.

## 1.15.1

- **Party/Healer wheel: letting the stick go casts reliably** (reported: a buff never went to the
  member up right but with A, and the stick's release worked only sometimes). The addon's secure code
  sees the stick only through the game's stick direction keys, near the middle of the stick, and the
  game sends only the last direction's release: up right gave UP, then RIGHT, then RIGHT's release
  alone, and the spell went to the member up left (a heal unnoticed, a buff refused) or nowhere. Each
  flick now keeps its strongest reading of the stick (else the directions it went through, only when
  they point at one member clearly: never a guess), and the last direction's release lets the stick
  go. Simulated: 7680 flicks (each member, the game's threshold, its keys, the stick read at once or a
  frame late, quick or slow), all on the member aimed, the sequence seen in game too. Sliding the
  stick round the rim from one member to another may cast on the way: aim, then let go.
- `/ec wheel` also shows each stick direction as the game sends it, the member each party spell went
  to, and the game's refusal if any (too far, out of sight, a stronger buff).
- The **Party** list is now **Party/Healer** (Groupe/Soins in French), its actions too.

## 1.15.0

- **Party spells** (asked: heal and buff the group easily). The Gamepad tab has a new **Party** list:
  your spells for allies (heals, buffs). Put one on a button and that button opens a small wheel like
  the game's own flyouts (the hunter's aspects), centred on the button, the spell in its middle, with
  the members of your party around it: only those who are there, each always in the same place (you
  at the bottom, member 1 on the left, then clockwise), their portrait and name in their class's
  colour. Push the right stick toward someone and let it go: the spell is cast on them, your target
  kept. Holding the button, aiming and letting the button go does it too; a short press leaves the
  wheel open, B or the button again closes it. A member too far for the spell has a red portrait, a
  dead or offline one is greyed (still there for a resurrection). It works in combat, in every
  trigger layer, on the game's buttons replaced, on back paddles and free buttons, on LT + RB /
  RT + LB, with Triggers: press to switch, and per profile. In a raid: your subgroup.
  - Letting the stick go is seen through the game's stick direction keys (its
    GamePadStickAxisButtons setting): on while a party spell is on a button, your own value given
    back when none is left and at logout. The game's own flyouts (aspects, pet) close on those keys:
    while one is open, the addon keeps them from it.
  - `/ec wheel` also shows the party wheel's last presses and stick directions, timed.
- **Bind list**: its 6 lists (Game, Spells, Party, Items, Macros, Bar) on two rows of 3, twice as
  wide (the Spanish and Italian names were cut).
- **The game's buttons replaced**: the addon's picture over them follows their shape, square with the
  game's corners on the D-pad (reported with a party spell: round there).

## 1.14.4

- **Supplies: a readable count** (reported: orange or red on the brown bag, hard to read): the count
  now sits on a small pill with a dark edge, dark with a white count above the low threshold, orange
  with a dark count at low, red with a white count at critical. Its width follows the count, and it is
  lower on the small buttons. The glow around the button is unchanged.

## 1.14.3

- **`/ec` opens the options** (asked), like `/ec config`; the keyboard is now `/ec keyboard` (or
  `/ec clavier`, `/ec kb`). Typed in the chat, the options open at once: with the gamepad keyboard
  the send closes the chat too, and typed on a physical keyboard (the game keeps its chat open after
  a command) they open over the chat, B closing them (reported: Escape was needed). The chat
  keyboard closes meanwhile, a message being typed kept as a draft. Another game window with the pad
  still makes them wait.

## 1.14.2

- **A sends again** (reported by two players: A did nothing, or opened the game's own chat menu): the
  game binds its chat's own buttons (A send, X channels, Y tab settings) again whenever its gamepad
  focus is refreshed, and could take them back from the keyboard. While it is open, the keyboard now
  keeps its buttons: one taken is set back at once. B stays the game's on an empty message (it closes
  the chat). `/ec binds` tells what took a button.
- **ConsolePort keyboard: a space after a suggestion** (reported): RB puts the word in with a space
  after it, the cursor after the space, like the other methods; none after an elision ("j'") or when a
  space follows already.

## 1.14.1

- **ConsolePort keyboard: our prediction too** (asked): its suggestions now start with the addon's,
  the next word from what you wrote when nothing is typed ("je" -> suis, vais...), the word's
  completions in its context ("je s" -> suis), a command's while it is typed ("/rel" -> /reload, RB
  puts it in with a space). ConsolePort's own matches follow, typos forgiven ("bonjuor" -> bonjour).
- **Daisywheel: no mouse buttons row** (asked): the row of mouse buttons (Shift, 123, Space,
  Delete, Send, X) is gone from under the wheel; the wheel's keys stay clickable. The split keyboard
  keeps it (Keyboard › Mouse buttons, now for the split keyboard only).

## 1.14.0

- **Profiles** (asked: a druid healing and feral, a warrior's stances...): up to 5 sets of a
  character's buttons, replaced buttons, wheels and the game's bar slots, in a tab of their own
  (Profiles, the last one). Pick the one in use from a list, or with `/ec profile <name>`; rename,
  delete, add one (it starts from nothing). Only that character's: never offered to another one. Its
  supplies and consumables wheel categories are the same for all its profiles.
- **The game's bar slots follow the profile** (reported: spells taken off the D-pad in one profile
  were gone from all): the spells on the D-pad and the face buttons alone, and the stance / form bars
  once you've been in them, are each profile's own; switching puts them back. Out of combat (in
  combat: once the fight ends). An action that can't be placed now (a spell of the other talents) is
  kept for later.
- **With the talents** (option): the primary talents put one profile in use, the secondary another.
- **ConsolePort keyboard**, a third input method (asked): ConsolePort's own keyboard, its code and art
  (ConsolePort by Sebastian Lindfors, Artistic License 2.0, see LICENSE-ConsolePort.md), its layout and
  its word ranking, on the addon's dictionaries. 8 groups of 4 around the left stick, typed with
  Y / B / A / X; without a group: A space, B send (then the chat closes, like Enter), X erase (LB + X:
  everything), Y escape. LT capitals, LB numbers and symbols, LT + LB commands and raid markers, RT
  the language's accents. D-pad up / down picks a suggestion, RB puts it in; D-pad left / right
  changes the channel (shown above the text), LB + left / right moves the cursor in the text. A
  whisper to no one yet suggests the known names. The ring floats: with no group chosen the right
  stick moves it, the suggestions on the side with room. Keyboard › Input, or
  `/ec mode consoleport`.

## 1.12.2

- **LB / RB with a replaced button stay the game's** (reported: with the quick phrases on D-pad
  down, LB + D-pad down opened them instead of targeting party member 3). LB + a face button or the
  D-pad, and RB too, now reach the game's targeting bar shown (a party member on the D-pad, yourself
  on A, the enemy actions with RB), never what you put on the button alone. Only the buttons holding
  something of the addon change; the LT / RT layers, the paddles and the other buttons are as they
  were.

## 1.12.1

- **Triggers: press to switch**: the bar on now shows its trigger, LT, RT or LT + RT, where the game
  shows its own icon when a trigger is held (reported: nothing said which bar was on). In the button
  style picked (Xbox, PlayStation, Switch).

## 1.12.0

- **Quick phrases** (asked by a player, like Controller Forever's Quick Chat): a window of ready-made
  phrases, five a row by theme (social, status, combat, moving, emotes, your own), in the game's
  language. A sends the one picked on the channel picked with LB / RB (say, party, raid, guild,
  yell, reply; the ones not there are skipped) and closes; a phrase starting with / is a command
  (the emotes row uses the game's own commands). X rewrites any phrase, the default ones too, or a
  row's name (an empty name deletes the row, asked first when it holds phrases); rows can be added,
  up to 8. While one is written the window stays, the cell shows what is typed, and a physical
  keyboard types in it too (Enter / Escape). Y opens the keyboard with the phrase to add to it. The
  phrases are the account's; Keyboard › Quick phrases puts the default ones back.
- Opened with the bubble at the end of the keyboard's suggestions (D-pad right up to it, then the
  right stick's click): sending closes the chat too (the game's own B, run by the send), B brings
  the keyboard back with what it held. Or put on any button or layer from the Gamepad tab, a key
  binding (Escape > Key Bindings > AddOns) or `/ec phrases`. Out of combat only.
- **Gamepad tab**: the addon's own actions (the consumables wheel, the quick phrases, your wheels)
  are now at the top of the **Macros** list, under "Easy Controller", instead of among the items.

## 1.11.17

- **A new character no longer gets another's spells** (reported: a new druid had the rogue's
  Stealth and Stoneform on its back paddles). A character's first setup is a copy, of the old
  profile of its first name (up to 1.11.6, every "Fraicheur ..." shared one) or of the account's
  configuration: the spells in it the character doesn't have are now left out, from its buttons,
  replaced buttons and wheels, once its spell book is read. Only once: a spell lost later (talents...)
  keeps its button. The consumables wheel, items and game functions stay.

## 1.11.16

- **Red when out of range**: on the game's buttons, their icon itself turns red, in the button's own
  shape, like on the addon's extra buttons (reported: a red cross past the ring of the round
  buttons). Nothing is hooked on the game's buttons: the range is checked five times a second.
- **Staying seated while eating or bandaging**: the game's radial menu (Start), a game window with
  the gamepad's focus (the map...), and the addon's keyboard, wheels and panel get the sticks while
  they are open (reported: the radial menu couldn't be used while eating). Getting up isn't counted
  meanwhile.
- **Triggers: press to switch**: the round icons use a whole circle mask.

## 1.11.15

- **Unavailable layers explain themselves** (reported: "Game function" on LT + RB / RT + LB, and no
  way to know why): A on a layer locked by its button alone (L3's autorun, LB / RB's targeting, a
  game function on a face button alone) shows why, and frees it on the spot: Nothing on the button
  alone (or the button given back to the game), another action for it, or leave it. Once freed,
  the layer's choice opens right away. The other unavailable cells (LT + LB, a trigger held, Start)
  say why on A too.
- **Staying seated while eating** (reported): the right stick turns the camera again while the
  sticks are kept (the addon turns it, at the game's gamepad camera speeds), and getting up is
  quicker: the left stick pushed far for a quarter of a second (it was half a second, all the way).
- **Stay still while bandaging** (new, Wheels › Consumables, on by default): a nudge no longer
  interrupts a bandage, the same way.
- **Triggers: press to switch**: an empty slot of the bar switched on no longer shows the top bar's
  icon through it (reported).

## 1.11.14

- **Triggers: press to switch**: the bar's icons drawn over the top bar are pressed in on each press,
  like the game's buttons (reported: no press shown at all), and the round ones no longer show the
  spell picture's edge inside the circle.
- **Quick presses**: pressing a button several times in a row shows each press on the addon's
  buttons (reported: shown only once).

## 1.11.13

- **Stances, stealth and forms with the addon on a button** (reported: a wheel on D-pad up alone,
  and RT + D-pad up did nothing for a warrior; reproduced in stealth): the addon pressed the hidden
  normal bar's button instead of the stance bar's. It asked the game with the macro option
  [bonusbar], which WoW Forever answers "no" even in stealth. It now reads the game's bonus bar
  itself on each press, as the game does to show its stance bar.

## 1.11.12

- **A face or D-pad button given a game function alone** ("Target allies" on X...): the controller
  sends the button without the trigger, so that function took its trigger layers too (seen in game:
  RT + X targeted an ally instead of casting the right bar's spell). Its LT / RT layers are now shown
  locked in the Gamepad tab, with how to free them (a spell, a wheel or Nothing on the button
  alone), as for L3, R3, LB and RB.
- **Game functions are no longer offered on a trigger layer** of a controller button, where they
  never run for the same reason; one kept from before shows as inactive, explained.

## 1.11.11

- **Red when out of range**: the red follows the button's shape, round on the face buttons, square
  on the D-pad (reported: a big red square over a round button).
- **Triggers: press to switch**: the bar's icons drawn over the top bar no longer show their square
  edges on the D-pad, and the cooldown (the global cooldown when casting) is round on the round
  buttons (reported: square corners over the spells).

## 1.11.10

- **Macros in the game's gamepad bar slots work through the addon** (reported: a macro on RT + A did
  nothing once the addon handled A, for example with a wheel on LT + A; the spell alone in that slot
  worked). The addon pressed the game's button with a small macro of its own, and a macro started
  from a macro doesn't run. A slot holding a macro is now run directly, as the game does (its page
  and the stance bar's in a stance included); spells and items keep the game's button press.
- **Triggers: press to switch**: the same with a bar switched on.

## 1.11.9

Fixes contributed by rampagingrhinoceros (thanks!):

- **Learned words**: past the limit (8000 by default), only the excess is forgotten, the least
  used first. Before, every word seen only once was erased at once, a large part of what was learned.
- **Next-word suggestions**: the filler words ("and", "the"...) follow the chosen language; they
  were French for every language.
- **Upgrade arrows**: an equipped item the game hasn't loaded yet is no longer taken for an empty
  slot (wrong "upgrade" arrows); the comparison waits for it.
- **Vibrations**: an important one (death, loss of control) is no longer cut by the small
  vibration of a key or a wheel.

## 1.11.8

- **Red when out of range**: drawn as a red veil of the addon's own over the game's gamepad bar
  buttons, which are no longer hooked at all (reported: a Lua error, "attempt to call a nil value"
  in ActionButton.lua, when the game refreshed its bar with its taint log on).

## 1.11.7

- **Macros**: the keyboard no longer opens in the macro window, nor in any field of several lines
  (reported: macros could not be edited, and were saved on one line, "/startattack /cast ..."
  running nothing but /startattack). Those fields are typed on a physical keyboard as before.
- **Red when out of range**, off (the default): the game's bar buttons are no longer touched at all;
  they are only hooked once the option is turned on.
- **Profiles with WoW Forever's surnames** (reported: a bind removed on the warlock was gone on the
  shaman too): characters are named with a first name and a surname there ("Fraicheur Rog",
  "Fraicheur Hunt"), and the profiles were kept by the first name alone, so every character sharing
  a first name shared one. They are kept by the full name now. At its first login after the update,
  each character starts from a copy of the profile it shared, so nothing is lost, then they are
  apart. Realms without surnames: no change.

## 1.11.6

- **/ec profile**: the character recognised and whether its settings are its own, what each
  character holds (buttons, game buttons replaced, wheels), and a reminder that the slots of the
  game's gamepad bar (D-pad, A / B / X / Y) are saved by the game, outside the profiles.
- **A character not known when the addon loaded** (its name or realm not given yet) gets its own
  settings once the world is loaded, instead of the ones common to every character.

## 1.11.5

- **Macros work again with the addon on** (reported: a macro with /startattack and /cast did
  nothing while the addon was on, from its buttons or the game's bar). Choosing a channel on the
  keyboard wrote it into the game's chat box, as its own sticky channel; the game copies that box's
  channel into the one that runs every macro line, and a value an addon wrote there taints the
  macro: the game then blocks its /cast, /startattack... The keyboard now keeps the chosen channel
  itself (Keyboard › Messages › Channel sticks) and never writes into the game's chat. A channel
  chosen in the game's chat since (a /p typed on a keyboard) wins. A /reload clears a session
  already affected.

## 1.11.4

- **Stay seated while eating** (Wheels › Consumables, on by default, reported: food picked from a
  wheel with the left stick, the stick still pushed when it closed, and the character walked off,
  the meal wasted): while you eat or drink, a stick nudged doesn't stand you up; push the left stick
  all the way for half a second to get up. The camera stays still too while you eat. Never in
  combat.
- **Supplies buttons**: their tooltip says they are Easy Controller's, and where to set or hide them
  (Alerts › Supplies, with the panel's shortcut): players didn't know what the buttons over the bars
  were.

## 1.11.3

- **L3 / R3 trigger layers, LT + RB and RT + LB** (reported: a spell on LT + L3 never ran; LT + RB
  neither): while the button alone keeps the game's function (L3: autorun, R3: ping, LB / RB:
  targeting), the game takes its trigger layers too, the controller sending the button without the
  trigger (checked in game). Those layers are now shown unavailable, with why and what to do. Put a
  spell, a wheel or **Nothing** (new, first in the Game list) on the button alone, and its trigger
  layers work, read with the triggers held. What was already on them is kept and works once the
  button alone is freed. LT + LB and RT + RB stay the game's class actions.

## 1.11.2

- **Profiles are automatic**: each character keeps its own buttons, paddles, wheels and supplies,
  with no option any more (no Profiles tab, no shared settings, no copy, no start from scratch).
  Reported: start from scratch on an alt erased every character's settings. Two causes found and
  fixed: a character on the shared settings changed the configuration new characters start from,
  and an error at logout could save a character's settings in its place. A character left on the
  shared settings keeps what it used, as its own. A character is also found again when the game gives
  its realm name late at login.
- **Start and Select stay the game's** (its radial menu, the interface's focus): they can no longer
  be changed or replaced, in any layer (reported: a spell put on RT + Start never ran). What an older
  version saved on them is removed, and the chat says once what was there, to put it on another
  button. L3 and R3 stay free.

## 1.11.1

- **Stealth, forms and stances**: in a stance, the game's stance bar takes the place of one of the
  gamepad bars (its gamepad settings, Stance bar) with slots of its own. The Gamepad tab now shows and
  sets that bar's slots while you are in the stance (reported: in stealth it couldn't be set). And a
  layer left to the game on a replaced button (or a game bar button chosen for a free button or a
  paddle) pressed the hidden bar's button: RT + a button ran the spell from outside stealth. It now
  presses the stance bar's in a stance, in combat too. Characters with no stance or form keep their
  bindings as they were.

## 1.11.0

- **The keyboard in the game's other fields** (requested on CurseForge): it also opens when a field of
  the game gets the focus, like the Auction House search, the bags' search, mail or notes (Keyboard ›
  Opening, on by default). What you type goes into the field; A is Enter there (the Auction House
  searches), B closes the keyboard and leaves the field, what you typed kept. A field for numbers
  opens on the numbers. Never for the chat (it keeps its own keyboard), password fields, the game's
  confirmation popups, settings and key bindings, nor in combat.
- **Supplies**: a character without ammo no longer gets a row named "item:0" (WoW Forever answers 0
  for an empty ammo slot).

## 1.10.0

- **Hold to show a wheel** (Wheels › Opening, off by default, requested on CurseForge): hold a
  wheel's button to show it, aim with the left stick, let go to use what it aims at; the stick in the
  middle closes it without using anything. A still uses while it is held. Every wheel, on any button
  or paddle, in combat too. With Triggers: press to switch on and a bar switched on, the wheel opens
  on a press as before.
- **Each layer of a button runs its own, wheels too** (reported on CurseForge): a wheel on a button
  opened in every layer (the consumables wheel on D-pad down opened with RT held too, the game's
  RT + D-pad down lost), and a wheel on a trigger layer (LT + D-pad down) never opened, the button's
  own function ran instead. The key could reach the addon without the trigger's modifier. The
  gamepad's buttons with something of yours on them (spells, items, macros, wheels, replaced
  buttons) now read the triggers held when pressed, like the back paddles since 1.8.2: each layer
  runs what you put there, else the game's bar button of that layer. A button with a game function
  on one of its layers keeps working as before.
- **The character and the camera back right after a wheel** (reported on CurseForge): closing a
  wheel with a stick still pushed kept the sticks up to 6 seconds, while any stick read as pushed
  (keep pushing to walk on, or a stick that never reads as let go). Now only the stick that aims the
  wheel counts, and only for a moment (0.4 s at most), so the character doesn't walk off.
- **/ec config typed in the chat** opens the panel at once: it waited for a game window that was
  only shown (the gamepad on the character) to close.
- **A saved file with broken entries** no longer stops the addon: a button, a supplies entry, an
  item added, a wheel or a wheel's slot that the addon can't read is left out at load and when a
  character's profile is put in use; the good ones are kept. Another character's broken profile is
  left out of the Profiles tab.

## 1.9.0

- **Profiles** (a new tab, issue #4): each character has its own buttons and paddles, its own wheels,
  supplies and consumables wheel categories. On first load, every character starts from a copy of the
  configuration, so nothing is lost and a player with one character sees no change. The Profiles tab
  sets a character on its own settings or on the shared ones, copies another character's, or starts
  from scratch. The paddles' keys, the look, the keyboard and the vibrations stay the same for all.
- **LT + RB and RT + LB in the Gamepad tab** (issue #5): in 1.8.2 their cells still showed
  "Unavailable"; they now open on A like the other cells.

### Also since 1.8.0 (1.8.1 and 1.8.2)

- **Triggers: press to switch** (Home › Gamepad, off by default): LT pressed alone keeps the left bar
  on, pressed again back to the top bar; same for RT; LT then RT: the bottom bar. Holding still works.
  Needs the game's compact action bar.
- **Back paddle layers with Steam Input** (Steam Deck, Steam Controller): each trigger layer of a
  paddle sent as a keyboard key now runs its own action.
- **Trigger layers kept apart**: an action on one layer of a button no longer runs on its other layers.
- **Spells cast by name**, with the rank you chose: Ghost Wolf and the shapeshift forms now cast from
  buttons, paddles and wheels.
- **LT + RB and RT + LB** can take a spell, an item, a macro or a wheel. LT + LB and RT + RB stay the
  game's class and pet actions.
- **Aggro lost vibration** for tanks (off by default). No critical hit vibration: WoW Forever keeps the
  combat log to its own UI.
- **The panel's shortcut alone**: RB + D-pad down no longer also runs what you put on D-pad down.
- `/ec keys` shows the modifiers and triggers held with each key; `/ec fish` lists the game's events
  for a minute.
- **Fixes**: the merchant's sale total counts grey items whose price wasn't loaded yet; greyed rows at
  the end of a section scroll into view; the vibration rows' help bar shows the D-pad first; an old
  saved tab name reopens on its section; the panel no longer redraws itself once closed.

## 1.8.2

- **Back paddle layers with Steam Input** (issue #3): with the paddles sent as keyboard keys (Steam
  Controller, Steam Deck), the key could reach the game without the triggers' modifiers, and every
  layer ran the paddle's "alone" action. Each paddle now has one secure button for its four layers,
  bound to its key with every modifier: the layer comes from the triggers held (the gamepad's state),
  or the modifier in the key, or the modifier held. A layer with nothing does nothing.
- **Spells cast by name** (issue #2): some spells (Ghost Wolf, shapeshift forms) didn't cast from a
  button or a wheel, while a macro did. Spells now cast by their name, with the rank you chose.
- `/ec keys` shows the modifiers and triggers the game sees held with each key.
- **LT + RB and RT + LB** can take an action (issue #5): the game leaves them to its targeting. LT + LB
  and RT + RB stay the game's class actions.
- **Vibrations**: **Aggro lost** (tanks, issue #6): a mob you held goes for someone else, in combat
  (not when it dies or the fight ends; at most every 3 s; off by default). No critical hit vibration
  (issue #7): WoW Forever keeps the combat log to the Blizzard UI, an addon reading it is blocked.
- `/ec fish` lists the game's events for a minute: to find which one tells a fish bites (issue #8).
- **Triggers: press to switch** (Home › Gamepad, off by default, issue #1): no need to hold a trigger
  any more. LT pressed alone keeps the left bar on (A, B, X, Y and the D-pad use it), pressed again
  back to the top bar; same for RT; LT then RT: the bottom bar. Holding a trigger with a button still
  works as before. The paddles, L3 / R3 and the extra buttons follow the bar on. Needs the game's
  compact action bar: the bar switched on shows in place of the top bar. Back to the top bar after
  combat (option, on). Off, nothing changes.
- **Fixes**: at merchants, the chat line counts a grey item whose price wasn't loaded yet (it says
  what the merchant paid); a section whose last rows are greyed (a module off) scrolls to show them;
  the vibration rows' help bar shows the D-pad first, like every other row; an old saved tab name
  reopens on its section; the panel no longer redraws itself after it closed.

## 1.8.1

- **Trigger layers kept apart**: a function on a button in one layer only (a wheel on L3, a spell on
  a paddle...) no longer runs in its other layers too. The game ran a key with LT / RT held that had
  nothing of its own as the key without them; those layers now do nothing, unless the game has its own
  function there.
- **The panel's shortcut alone**: with something of yours on D-pad down (a wheel...), RB + D-pad down
  opened it together with the configuration panel. While RB is held, out of combat, D-pad down is
  left to the game, and comes back on release.

## 1.8.0

- **Extra buttons** (Home › Gamepad): up to 8 more buttons, 4 a side, for both controllers with
  more buttons (Vader Pro...) and touchpads set as buttons (Steam Deck, Steam Controller). Make each
  button send a keyboard key in Steam Input (F17 to F24 for example), turn on the ones you use, one by
  one, then Identify paddles learns their keys. They work like the back paddles: the four trigger
  layers, spells, items, macros, game functions, shown next to the gamepad bar. The Gamepad tab lists
  them under the controller.
- **Free placement** of the extra buttons (Home › Gamepad): anywhere, a few pixels at a time with
  the D-pad or dragged with the mouse, instead of the fixed places.
- **Red when out of range** (Home › Gamepad): the whole spell turns red on the gamepad bar and the
  extra buttons when the target is too far (or too close for a hunter), not only the game's small dot.
- "Place bar" is now **Move buttons**, and the Gamepad tab's Display options are in **Home › Gamepad**,
  with the Gamepad extras switch at the top (it turns on the functions on the free buttons, paddles
  and extra buttons; the options that need it are greyed while it is off).
- **Keyboard suggestions** are never cut with "...": each one is as wide as its word, and the ones
  that don't fit whole are left out (the daisywheel's row is narrow).

## 1.7.0

- **OLED screens** (Home › Look › Centre dot): the gamepad UI's dot in the middle of the screen, always
  lit at the same place, can burn into an OLED screen. Keep the game's white dot, give it a colour
  (amber, cyan, red, green, magenta, blue, grey, black), let it change colour every 5 minutes, or hide
  the reticle completely.
- **Nintendo Switch button glyphs** (Home › Look › Button glyphs), with the game's own Switch icons:
  B at the bottom, A on the right, L / R, ZL / ZR, + and -.

## 1.6.2

- **Consumables wheel**: raw fish and the other trade goods the game lets you eat or drink now
  show with the food and drinks.

## 1.6.1

Fixes found by a second round of end-to-end tests.

- **Wheels**: the mouse clicks the item drawn even when the bags change with the wheel open; a tick
  when the item under a held stick changes page; bandages in your own wheels go on you; your replaced
  buttons come back after a wheel closes.
- **Chat keyboard**: a quest link can no longer become a whisper's recipient; a whisper's draft never
  comes back on a public channel, nor a message typed with the mouse for someone else; the "!" chip
  keeps your channel when reached with the mouse too; a warning when the new textures need a restart.
- **Split keyboard**: the gold flash on the key typed always shows.
- **Configuration panel**: holding a direction into a list no longer changes its first setting;
  Escape cancels the paddles' wizard; a captured button held long no longer acts on its release;
  the size steps from a custom scale no longer go the wrong way; the help bar offers A only where it
  acts.
- **Better items**: no arrow on an item scoring lower than yours.
- **Supplies**: the bar no longer moves after an update or when its direction changes; the reagent
  bag's items can be added.
- **Quest items and merchants**: leaving a merchant is always noted; turned back on, quest items read
  the quest log again; the repair waits for items still being sold.
- Shorter labels ("Daisywheel look" translated, German Shift).

## 1.6.0

- **A new look for the chat keyboard** (Claude Design), in the style of the wheels and the game's
  radial menu: a dark window with a bronze edge, dark rows, copper pills for the chosen word, channel
  and mode.
- **Daisywheel**: drawn on the 8-section wheel; the petal picked with the left stick lights up in
  copper and the others dim, a gold pastille marks the character aimed with the right stick, which
  the centre shows in large. New option (Keyboard › Input › Daisywheel look): **groups circled** (a
  ring around each group of 4 characters) or **characters only**.
- **Split keyboard**: new keys, columns aligned across all rows (Shift and 123 one key wide, Backspace
  two, Space across both halves), the left target in copper and the right one in amber, a short
  flash on the key typed with LT / RT, a divider between the halves, new cursors.
- **Quests chip**: moving along the channel row to the "!" no longer leaves you on the last channel
  passed; the channel you were on comes back, and the quest link goes there.

## 1.5.0

- **Wheels that fit what they hold** (Claude Design): the consumables wheel and your own wheels are cut
  in as many sections as the page holds, from 1 to 8: two items, two halves; five items, five
  sections. Same look as the game's radial menu: the aimed section lights up, what can't be used now
  is veiled, each name sits beside its icon in the game's font, the banner right under the wheel.
  Your own wheels show their filled slots only, in their order. Works in combat as before.

## 1.4.2

Fixes found by end-to-end tests of the whole addon.

- **Chat keyboard**: a command typed while on a whisper (/g, /dance...) is run, never whispered to the
  person; Enter on an empty chat box no longer wipes the message typed with the pad; Battle.net
  whispers are sent; text typed on a physical keyboard and sent with A is not taken again; B always
  empties the message; LT then RT typed quickly no longer loses a letter; /ec in the chat opens the
  keyboard with the IM chat style; /r works without the game's deprecated functions; a draft only
  comes back in a whisper to the same person; the combat message follows the keyboard's settings.
- **Wheels**: no more vibration while a wheel is closed; A always uses the item drawn, even when the
  bags change with the wheel open; the wheels work after a /reload in combat; two wheel keys held
  together no longer close the wheel; food and drink greyed in combat in your own wheels too; a
  wheel's name is cut at 40 letters, never inside one; editor fixes (Delete disarmed by the mouse, A
  on a slot opens its list on what it holds).
- **Configuration panel**: closing the panel or entering combat while placing something no longer
  breaks the panel's shortcut; B while placing the supplies or the wheel puts them back, A saves;
  the panel reopens on the last tab after a reload; a held direction never repeats forever; lists
  scroll back when they shrink; a single list has no tab row; the shortcut's buttons, still held
  after it is learned, no longer act on the panel.
- **Gamepad**: two paddles can no longer end up on the same key (they swap); LB / RB given their own
  function back while the panel is open; X and B work while a paddle is awaited; the help bar only
  offers what works; B while moving an extra button puts every button back.
- **Bindings**: replaced buttons no longer take the chat keyboard's or an open wheel's keys.
- **Better items**: arrows in the reagent bag; a one-hand weapon compared with the weapon only when
  you carry a shield; plain armor and empty slots judged by item level; the status says when the
  game gives no stats.
- **At merchants**: the repair waits for the grey items' money; never in combat; bags excluded from
  junk selling are left alone; quest items stay protected with their module off.
- **Supplies**: the bar grows from its first button; an unticked resource no longer vibrates.
- **Quest items**: borders in the reagent bag; turned off, they go at once.
- A damaged saved settings file no longer stops the addon; help texts brought up to date.

## 1.4.1

- **Better items** (Alerts › Inventory, on): a green arrow at the bottom right of a bag item better
  than what you wear in its slot. Items are compared by their stats, weighed for your class: a
  weapon's damage per second first, then strength, agility, stamina, intellect, spirit, attack and
  spell power, armor (a hybrid by the talent tree with the most points: a holy paladin weighs
  intellect and healing, a protection one stamina and armor); the side panel shows your weights. Only
  for what you can use, of your class's armor type (or the type you already wear there). Rings,
  trinkets and one-hand weapons are compared with the weaker of the two, a two-hand weapon with both
  hands.
- **At merchants** (Home › Automation, off until you turn them on): **sell grey items**, one after the
  other, with a line in the chat saying what they brought (quest items never sold); **repair**, once
  the grey items are sold, with a line saying what it cost; **with the guild's money** first, as an
  option, when the guild allows it.

## 1.4.0

- **A new configuration panel** (Claude Design). Five tabs: Home, Gamepad, Wheels, Keyboard and
  Alerts. In each, its sections on the left, their settings in the middle, and on the right what the
  selected one does; short labels, the long explanations in that side panel. The help bar at the
  bottom shows where you are and only the buttons that work there (they can be clicked). LB / RB
  change tabs, B goes back to the sections then closes; the panel reopens on the tab and section you
  left. Forget learned words, Restore the game's buttons and Delete a wheel ask a second A (B, a move
  or 4 seconds cancel). Short messages confirm what was done.
- **Home**: every module with its state (input method, "N yours", "N tracked", "N events"), Y on one
  jumps to its settings; the panel's shortcut; button glyphs, game icons and font.
- **Gamepad**: your controller drawn over an Xbox controller, its 20 buttons where they are, each with
  what it does in the layer shown (alone, LT, RT, LT + RT) and one of five states: the game's function,
  a slot of the game's bar (gold ring), yours (cyan ring), free, unavailable (striped, with the reason).
  The D-pad's slots are square, like the game's gamepad bar. The D-pad goes from button to button, up
  to the layers, down to the actions; A opens the lists on the right (Game, Spells, Items with the
  wheels first, Macros, Bar); X gives the button back, empties the slot or removes yours; Y learns a
  paddle's key again. Under the controller: **Identify paddles** (the steps in the right panel, X skips
  one), **Place bar**, **Display** (extra buttons next to the bar, L3 / R3, their names, RT as a
  modifier) and **Restore (N)**.
- **Wheels**: your wheels as cards, New wheel first, each showing its 8 slots, its name and the button
  it is on. Its editor: the wheel with its slots around it, the lists always on the right; a choice
  fills the slot aimed at and goes on to the next one, with a cyan diamond on what is already in the
  wheel. Rename in a box over the wheel; **Assign a button** takes you to the Gamepad tab, where the
  button you pick gets the wheel. The consumables wheel and the wheels' position have their own
  sections.
- **Keyboard**: opening, input, sticks (the dead zone is a slider), prediction, position.
- **Alerts**: vibrations (each event: A turns it on or off, the D-pad picks its pattern, Y tests it,
  the intensity is a slider), supplies (items added from your bags with the lists), quest items.

## 1.3.0

- **Your own wheels** (Wheels tab, formerly Wheel): up to 8 wheels of your own, 8 slots each, filled
  with the spells, items and macros you choose, in an editor of their own: the wheel drawn with its
  slots around it, the chosen slot's list beside it (Spells / Items / Macros); a choice fills the slot
  and goes on to the next one. Named with the addon's keyboard or a physical one. They look and work
  like the consumables wheel, in combat too, and each one gets a key: Gamepad tab, Items list (any
  free button, a paddle), or the game's Key Bindings. Deleting a wheel takes it off its buttons.
- **Every button remappable from the start.** The game's buttons switch is gone: A, B, X, Y, the D-pad,
  LB / RB, Start and Select take any function right away. In its place, **Restore the game's
  buttons (N)** (A, then A again) gives every replaced button back to the game, and only those: the
  game's slots, free buttons, paddles and wheels keep what you put there.
- **Vibrations**: low health and big hit removed. WoW Forever hides your health from addons in combat,
  so they could never work there.

## 1.2.1

- **The game's own gamepad functions on any free button.** The Gamepad tab's Game list starts with
  them: jump, back, interact and inspect (the game's fixed A / B / X / Y buttons, pressed from the
  other button: their exact behaviour, the smart interact included), the Start menu, interface
  focus, ping, and ally / enemy targeting (held). Put jump on a back paddle, the Start menu on
  LT + L3...
- **Replace the game's own buttons (optional, off by default).** A switch at the top right of the
  Gamepad tab: "Game's buttons: left alone / replaceable". Turned on, A, B, X, Y, the D-pad, LB / RB
  (alone), Start and Select take any function, in any layer: a slot of the gamepad bar still takes a
  spell, an item or a macro in the slot; anything else replaces the button, with its picture over
  the game's, and X gives the button back (with what its slot held). The game's menus keep their
  buttons; LT and RT become modifiers so that each layer has a key of its own. Turned off again,
  every replaced button gets the game's default binding back (the game's slots, free buttons and
  paddles keep theirs). `/ec binds` shows the replaced keys.
  Ping put on a button is held to open the wheel and released to send: the game's own gamepad ping
  waits for its key to be pressed again, and a key changed meanwhile left its listener over the
  screen, every A in a menu becoming a ping.
- **Consumables wheel**: after a reload, the banner under the wheel was empty on its first opening.

## 1.2.0

- **Vibrations** (new tab). The controller vibrates on the events you choose: one switch and one
  intensity, then each event with its own pattern (micro tick, tick, double tick, pulse, long,
  heartbeat, crescendo) or Off, picked with the D-pad; A tests it, X turns it on or off.
  - Combat: death, your spell interrupted (by someone, not by moving), loss of control, aggro,
    entering combat, spell proc, action impossible. Low health and big hit are listed as
    unavailable when WoW Forever hides your health from addons in combat.
  - Social: whisper, group or raid invite, ready check, resurrection or summon, trade or duel.
  - Progress: level up, quest objective or quest complete, rare loot, bags full, gear almost broken.
  - Easy Controller: low supplies, little room in the bags, the wheel's slots, chat keyboard keys.
  - `/ec vibe` shows what the client allows and plays a pattern.
- **Supplies** (new tab). A round button per resource, in the gamepad bar's style: free bag slots
  (special bags apart), the equipped ammunition, the class reagents once carried (soul shards,
  powders, candles, symbols, seeds, poisons...) and any item added from your bags. Each shows its
  count and glows under its low threshold, bigger and redder down to the critical one; thresholds
  are set with the D-pad, each resource can be turned off. The bar is placed freely (dragged with
  the mouse while unlocked, or moved with the D-pad), grows right, left, down or up, in 3 sizes. A
  click opens the bags, through the game's own backpack button.
- **Consumables wheel** (new tab). A key of its own (Gamepad tab, Items list: any free button, or a
  back paddle in any layer; or the game's key bindings) opens a wheel drawn with the game's own
  radial menu art: food, drink, healing and mana potions, healthstone, mana gem, bandages (used on
  yourself), buff food, elixirs and flasks, scrolls from your bags, the best of each kind first,
  8 a page (LB / RB turn the pages, up to 3).
  - Point at an item with the left stick and press A to use it; the stick back in the middle points
    at nothing; B cancels. The right stick stays the game's, for its own spell wheels. The mouse
    works too.
  - While it is open, and after it closes until you let the stick go, the sticks don't move the
    character or the camera: eating isn't cut short.
  - It works in combat (food and drink greyed there); its content is updated out of combat. Items
    above your level are left out. No game setting is changed.
  - `/ec wheel` lists what it holds, and why an item of your bags is not in it.
- The configuration panel's tabs share the room for the new ones, and the panel can be dragged
  anywhere with the mouse.
- New icon, in the game's addon list too.

## 1.1.1

- Mapping window: the gamepad bar slots that hold a flyout (hunter aspects, tracking, pets) or
  anything else than a spell, an item or a macro show its name instead of "empty".
- The actions the game won't take off its gamepad bars (hunter aspects, pet actions while the pet
  has its bar) can no longer be replaced or cleared from the mapping window: it shows the game's own
  message, like its action bar editor.
- With a list open, the side panel no longer writes over the list's tabs.

## 1.1.0

- The addon's folder and package are now **EasyController** (were ControllerKeyboard). Settings saved
  under the old name stay in `WTF/.../SavedVariables/ControllerKeyboard.lua`: copy that file to
  `EasyController.lua` (game closed) to keep them. Remove the old `ControllerKeyboard` folder.
- `/ec` is the command (also `/easycontroller`; `/ck` still works).
- **Back paddles in every trigger layer.** L4 / R4 / L5 / R5 take a spell, an item or a macro in the
  RT and LT + RT layers too, without RT being a modifier: the paddle's key goes to a secure button
  that reads the triggers when it is pressed (the game lets secure code read the gamepad) and runs
  that layer's action. Game functions (key bindings) still need a key of their own: with "RT acts as
  a modifier" on, every layer has one. A game function on a paddle alone takes the key in the
  layers that share it; the mapping window says so.
- **Quest items: a border instead of the glow.** The items a quest asks to collect (meat, cloth...),
  which the game doesn't mark, get the game's own quest item border in orange; the pulsing glow is
  gone, and items the game already marks are left alone. Their tooltip line names the quest.

## 1.0.0

The addon is now **Easy Controller - Forever** (formerly Controller Keyboard): the name players see changes, the
addon's folder and all settings stay the same. `/ec` works as well as `/ck`.

### Configuration panel

- The addon has its own configuration panel, driven with the gamepad or the mouse: **RB + D-pad down**
  (only watched, never bound, so the game's buttons stay as they are; any other pair can be learned
  in the General tab: hold a button, press a second one), `/ck config`, or its key binding. Tabs **General**,
  **Keyboard** and **Gamepad** (LB / RB), D-pad to move and change values, A to choose, B to close.
  The game's options only point to it.
- The addon is a set of modules, and every function can be turned on or off in the General tab:
  keyboard (auto-open, quest links, Shift+click links, drafts, sticky channel), quest items (tooltip
  line, sale warning, merchant selection warning), gamepad mapping (extra buttons on screen), the
  RB + D-pad down shortcut.

### Gamepad mapping

- The Gamepad tab (`/ck map`) shows the whole controller in its four trigger layers (alone, LT, RT,
  LT + RT). Holding LT / RT shows their layer.
- WoW Forever's gamepad UI is never changed: the buttons the game uses are shown with what they do
  and their icon (jump, interact, back, inspect, targeting, Start menu...) and left as they are.
- The gamepad bar's own slots (D-pad and A / B / X / Y in the four layers, but the fixed jump /
  interact / back / inspect) take a spell, an item or a macro from the same window, placed in the
  game's slot like its own action bar editor does (X empties it).
- The free inputs get the missing functions: L3 / R3, trigger combinations nothing is bound to
  (LT + Start...) and the back paddles. Each one can run a game function (run / walk, autorun, game
  menu, map, bags, any key binding of the game, listed by its own categories), a spell, an item, a
  macro, or press a button of the gamepad action bar.
- Back paddles (L4 / R4 / L5 / R5, Steam Deck and others): set each paddle to a keyboard key in Steam
  Input (F13 to F16 for example), then "Identify the back paddles" asks for each paddle in turn (B
  skips one). Controllers whose paddles the game sees directly (PADPADDLE1-4) work as they are.
- The extra buttons that do something (back paddles, L3, R3) are shown around the gamepad action bar,
  in its round slot style, with the action's icon (zoomed like the game's), count, cooldown and
  usability; they show the held trigger layer's action, and press down like the game's buttons.
  Their name (R4...) shows on the outer side (left / right, or up / down following each button's
  place), above, below, left, right, or not at all (option).
  L3 / R3 can be shown too, with what the game does with them (autorun, ping...) or what you put on
  them. Spells are listed and shown with their rank.
- "Place the bar and extra buttons": the game's gamepad bar moves by steps with the D-pad (only its
  place on the screen, out of combat; X puts it back), the extra buttons following it; each extra
  button goes on one of the fixed places around the bar's controls
  (outer columns, two rows above, two below): the D-pad chooses the bar or a button, A picks it up,
  the D-pad moves it (taken places swap), A puts it down, B puts it back; or by clicking; the right side mirrors the left (Y turns it off). Places follow the compact layout.
- Game functions and the game's own L3 / R3 actions use interface icons (ping markers, the gamepad
  jump icon), never spell icons.
- When RT is no modifier in the game's gamepad settings (the RT and LT + RT layers then don't exist
  for the extra buttons), an option makes it one (Alt, or Ctrl), like LT already sends Shift.
- Bindings are set out of combat, only on inputs the game leaves free, and set again when one of the
  game's gamepad windows closes. `/ck keys` lists the keys the game receives and which pad buttons
  act as Shift / Ctrl / Alt.

### Quest items

- Item tooltips show an orange "Quest item: do not sell" line on quest items, including the items a
  quest asks to collect (cloth, ore, meat...), which the game does not mark; in the bags they also get
  a slowly pulsing orange glow (the game's own bag glow).
- Selling one to a merchant shows a warning with a reminder of the Buyback tab. At a merchant, with
  the gamepad bag tooltips turned off, selecting a quest item shows the warning too.

### Quest links and drafts

- The channel row ends with a "Quests" chip: it turns the suggestions row into the list of your
  quests, the right stick click inserts the quest link.
- Links inserted with Shift+click or the game's "Share in chat" go into the keyboard's message.
- When the game closes the chat (a panel opens, combat), the message is kept as a draft and comes back
  with the chat: type "LFM", open the quest log, "Share in chat", and the keyboard holds
  "LFM [quest]". Backspace deletes a link as a whole.

### Fixes

- Sending with Enter on a physical keyboard now always empties the keyboard's copy of the message
  (the game no longer calls the old `ChatEdit_SendText`).

## 0.4.2

- German, Spanish and Italian: dictionaries (12,000 words each), keyboard layouts for the split
  keyboard (QWERTZ with ö ä ü ß, Spanish QWERTY with ñ, Italian QWERTY), and the accents of the 123
  layer follow the language (ä ö ü ß / á é í ó ú ñ ¿ ¡ / à è é ì ò ù). A single language setting
  replaces the French / English switches; the old setting is converted.
- Interface translated into German, Spanish and Italian.
- Language and layout default to the game client's language.
- Fix: words with "à" (città, voilà…) could be cut in two in the suggestions.
- Spanish ¿ and ¡ no longer block the word search.

## 0.4.1

- Right stick click on the channel row confirms the channel and goes back to the suggestions, without
  inserting a suggestion.
- The channel picked in the channel row becomes the chat's own sticky channel, as if `/p` had been
  typed in the game: following messages go there too, including text from a physical keyboard or a
  dictation tool (Handy…), and the keyboard reopens on it. Option to turn it off.

## 0.4.0

### New

- Second input method, "split keyboard": a full AZERTY / QWERTY keyboard with a numbers / accents /
  symbols layer, cut in two halves. The left stick moves a cursor on the left half, the right stick
  on the right half; each stick's tilt is its cursor's absolute position around the center of its
  half (released = center), so the keys near the middle are at the edge of their half and easy to
  hit. LT / RT type the left / right cursor's key, LB deletes, RB space, left stick click 123. Dead
  zone, magnet against flicker, a line from each center, edge keys reachable from 80 % tilt. Large
  keys (54 x 50 px, 600 px wide panel), every key clickable.
- Keyboard size option with 4 presets: small (80 %), normal, large (125 %), extra large (150 %).
- Linear stick response on each axis (no acceleration toward the edges), with a "stick response"
  option: linear, gentle (precise near the center) or fast.
- Options: input method, layout, dead zone, magnet, cursor lines. Commands: `/ck mode wheel|stick`,
  `/ck layout azerty|qwerty`. The options panel scrolls with the mouse wheel.

### Changes

- B empties the message (both methods). With an empty message, B is the game's own and closes the
  chat.
- Code split into a common core (`Message.lua`) and input methods (`Wheel.lua`, `StickKeyboard.lua`).

## 0.3.0

### New

- Chat channel row under the wheel: `/s`, `/y`, `/p`, `/ra`, `/g`, `/1`, `/w`, `/r`. D-pad ↓ / ↑ picks the
  active row (channels or suggestions), D-pad ← → and the right stick move inside it; with the mouse,
  hover a channel (no click, so the chat keeps its focus). Unavailable channels are greyed out and
  skipped.
- `/w` always available: pick the recipient first (suggested names from recent correspondents,
  group, friends and guild, or A to confirm what you typed; names with a space work), then type the
  message. Deleting on an empty message goes back to the name.
- Option to hide the mouse buttons row (Shift, 123, Space, Delete, Send, X); the panel gets shorter.
- Suggestions default to the client's language: French on a French client, English otherwise (both
  12,000-word dictionaries are included; change it in the options).

### Changes

- The message now lives in the keyboard's own bar and A sends it (secure macro, or a direct whisper);
  the game's chat box is never written to. B still closes the chat.
- The keyboard is disabled in combat: trying to open it shows "Not possible in combat". The chat works
  as usual, and the keyboard comes back by itself after combat if the chat is still open.
- The wheel center no longer shows the gesture legend; it only shows the letter aimed with the right
  stick.

### Fixes

- Crashes and "action blocked" cascades in combat: text typed by the addon into the game's chat box
  tainted WoW Forever's gamepad UI when it read it back.
- The keyboard could be blocked from opening ("ControllerKeyboardFrame:Show()").
- LB / RB / LT / RT could stay captured by the addon until the end of combat.

## 0.2.0

- New look matching WoW Forever's gamepad UI: dark 8-petal wheel with bronze and gold rims, Friz
  Quadrata font, the game's own gamepad button icons.
- Dual-stick typing: left stick picks a petal, right stick flicks toward the letter.
- iPhone-style prediction: message starters with nothing typed, next word from your own 2 and 3 word
  sequences plus built-in French phrases.
- Slash command autocomplete: `/reload`, `/p`, `/ra`, `/g`, `/w` first, then your most used commands.
- Options panel in *Escape > Options > AddOns*: lock, auto-open, size, font, button style, language,
  learning, reset position, forget learned words.
- Mouse / Steam Controller: the keyboard stays open and keeps the message when a click closes the chat.
- `/ck lock` to lock / unlock the position.
- A, B, X, Y, Start and Select are left to the game's gamepad chat UI.
- Fixes for WoW Forever's gamepad UI: no more "blocked action" popup or client freeze when sending.

## 0.1.0

- First version: daisywheel keyboard, French word prediction, learning from sent messages.
