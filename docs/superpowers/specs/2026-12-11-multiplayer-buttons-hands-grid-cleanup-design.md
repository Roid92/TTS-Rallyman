# Multiplayer button fix, Update Time on the table, second hand, Rekee grid, code cleanup

Status: draft for approval (2026-12-11)

## Why

In a two-player game loaded from a save, the second player (client) could not use the table buttons
(Take Gear, Update Time), new buttons appeared crooked over the track tiles, and "Take N seconds"
buttons stayed on his screen after they were removed on the host. Everything worked for the host.
Reconnecting removed the stuck "Take N seconds" buttons for him.

Root cause found for the table buttons: the table surface `c86088` carries the Take Gear buttons,
the rate reminder label and the "Take N seconds" button. The last two are created and removed
(`removeButton`) during play. A click from a client is sent to the host as "object + button
index"; `removeButton` shifts the indexes of every later button, and when the client's button list
gets out of step with the host's (a removal that did not reach the client), the client's clicks hit
the wrong button or none, and later buttons land in the wrong places. Other mods report the same
client-only symptoms; the common advice is to hide buttons with `editButton` instead of removing
them.

Update Time (on the player box, never removed) also did not work for him, even after reconnecting.
Cause unknown. It is not investigated further: the button moves to the table and is rewritten (2).

Second request, from playing: with 6 cars on a long track the hand does not fit all Time cards.
Hand zones are 15 wide and placed every ~15.4 along one line, so they cannot be widened.

Third: tracks imported from Rekee (and the WRC selector) are sometimes half a hex off the TTS
grid, so a tile moved by a player snaps out of line with the rest.

## Goals

1. **Table buttons never change during play.** No `removeButton` on the table surface. Buttons
   that come and go are created once in `onLoad` and hidden/shown with `editButton`. Button
   indexes are always looked up by `click_function` (unique per button), never hard-coded.
   Applies to "Take N seconds" and the rate reminder label.
2. **Update Time moves to the table.** Same place on screen as now: just above each player box
   (the two buttons "Update Time" and the time display "-"), but created on the table surface,
   computed from the box position at load. Any player may click any colour's button:
   - left click: count that colour's time, show it on the display button, chat to all:
     `Blue updated Yellow's time: 2:31` (the existing private details text is kept as the
     display button's tooltip);
   - right click: clear the display to "-", chat to all: `Blue cleared Yellow's time.`;
   - negative time keeps the existing TARDIS message.
   The buttons on the player boxes are removed (not created any more).
   The displayed times are saved with the game (onSave/onLoad) and restored on load.
3. **Second hand per colour ("previous gears").** One more hand zone per colour (6 zones),
   added to the save file by script (copy of the existing HandTrigger of that colour, same X,
   size and rotation, placed right behind it, further from the table centre). The user replaces
   the local save with the edited one; the edit is made on the user's latest save.
   - Hand 1 = the zone of that colour closest to the table centre; hand 2 = the next one.
     Hands are told apart by distance, not by TTS hand index.
   - Hand 1 holds the current Gear card, the SISU token, the Spare Tire card and Second tokens.
     Hand 2 holds all earlier Gear cards and a used Spare Tire card.
   - On Take Gear (left or right click), hand 1 is checked before the new card is dealt:
     - 0 Gear cards (first turn, or the previous one already moved): deal the new card;
     - exactly 1 Gear card: it moves to hand 2, then the new card is dealt;
     - 2 or more Gear cards: no card is dealt; chat to all players:
       `You have 2 Gear cards in your current hand. Keep only the current one there (move the
       others to your second hand), then take a new card.` (the number is the actual count;
       the message is prefixed with the player colour so others know who it is for).
     In the first two cases a face-down Spare Tire card in hand 1 also moves to hand 2.
     Cards keep the side they show. SISU, Second tokens and an unused (face-up) Spare Tire card
     stay in hand 1.
   - Tyre change: a turn spent changing the tyre takes no Gear card, so the player only flips the
     Spare Tire card in hand 1 face down. Nothing moves at that moment; the next Take Gear finds
     1 Gear card + the face-down Spare Tire in hand 1 and moves both to hand 2.
   - The new Gear card arrives in hand 1 (as now). Second tokens from "Take N seconds" go to hand 1.
   - Update Time counts hand 1 + hand 2.
   - No hand 2 for a colour (zone not created): Take Gear behaves exactly as today.
   - A player may flip a card in hand after taking it (Loss of Control taken with a left click):
     the side is read when the time is counted, so this keeps working in either hand.
4. **Rekee tracks on the TTS grid.** Every imported tile lies on the TTS hex grid (save grid:
   hex, xSize 6.235, ySize 6.267, alternate rows offset). Today rows are shifted by the parity of
   the Rekee row number, which matches the grid only when the bottom row (`ymax`) is even
   (MCO SS1, ymax 56: on grid; MCO SS2, ymax 55: half a hex off; 14 of 24 WRC stages are off).
   Fix: keep the per-row shift as it is (the track's shape does not change) and, when `ymax` is
   odd, move the whole track by one row (4.7 along Z) so that its shifted rows coincide with the
   grid's shifted rows.
5. **Code cleanup without behaviour change.** Temporary globals → `local` (`bag`, `tile`, `pos`,
   `deck_obj`, `color`, `time`, `newcard`, `rot`, ...), `scandebug = true` left on, the
   never-true `found` check in `randomize_decks_onload`, empty `onPlayerConnect`, inactive
   `DeleteMonsters` buttons in `table_surface.xml`, style consistency. Audit `onSave`/`onLoad`:
   list every piece of game state held only in Lua variables and decide for each whether it must
   survive save/load (the displayed times of goal 2 must).

## Non-goals

- Automatic time update, time board, "Pay N seconds", keyboard alternative to the Keypad — later.
- Moving the existing hand zones.
- Remembering each player's current gear (for a number above the car) — a later feature. It must
  be read from the contents of hand 1 whenever a hand changes (a card can be dragged into the hand
  without Take Gear), not recorded by Take Gear. The later automatic time update needs the same
  detection, but for changes in either hand (1 and 2) of a player.
- Moving Second tokens taken by hand from the bags (keys 1–4) anywhere: TTS puts them where it does.
- Investigating why the old Update Time failed for the client.

## Anti-goals

- A client's view of table buttons can differ from the host's (any change that removes or
  re-creates table buttons during play reintroduces the bug).
- A card changes side when moved to hand 2.
- A track that is on the grid today (even `ymax`) moves.

## Approaches considered

- Table buttons: (a) hide/show with `editButton` — chosen: button list never changes;
  (b) `clearButtons` + rebuild everything on each change — still changes the list during play;
  (c) put the dynamic button on its own object — more objects, same risk on that object.
- Hand overflow: (1) second hand zone — chosen (user's variant: current gear in hand 1, previous
  gears in hand 2, seconds in hand 1); (2) "bank" cards into the player box with a saved sum —
  more work, cards harder to review; (3) smaller cards — only delays the problem.
- Grid: (a) shift the whole track by one row when `ymax` is odd — chosen, shape unchanged;
  (b) choose each row's shift by its table row parity — would mirror the hex offsets and break
  the track's shape.

## Order of work

1 → 2 → 3 → 4 → 5. 1 first (it is the multiplayer bug). 5 last, verified by the test suite and by
comparing old/new call logs, like the earlier restructure.

## Verification

- Tests (fengari harness): table surface button count and order never change across a whole
  game script (load, tile placed, flat out rolls, clicks, clean table); Update Time from any
  colour, message text, save/load of the display; hand 2 moves (gear cards, face-down Spare Tire
  stays face down, SISU/tokens/unused tire stay; 2+ Gear cards refused with the message; 1 Gear + face-down tyre both move); no-hand-2 fallback; all 24 WRC stages on the
  grid and stages with even `ymax` unchanged.
- In game, two players (host loads the save, second joins later): both can use Take Gear,
  Update Time, Take N seconds; no stuck or crooked buttons. MCO SS1 and SS2 both on the grid.

## Left to the builder

- Hidden state of a button: label "", width/height 0, position moved out of sight; exact values.
- How the moved cards are positioned into hand 2 (set position above the zone vs. other API),
  as long as the side is kept.
- Exact world offsets of the Update Time buttons (derived from the current box-local positions).
