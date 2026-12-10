# "Take N seconds" button after a Flat Out roll — design

Small change. Part of the next Workshop update.

## Intent
After a Flat Out roll (game key `o`) the player has to count the dice and take Second tokens
from three bags by hand. A button next to the dice does it in one click.

## Rules (core rulebook p.16–17)
- One Second per Gear, Coast or Leader die used in the Flat Out roll, even dice that rolled a
  sign. Red Brake dice give nothing. Boost is not listed, so it gives nothing either.
- Seconds are taken even if the Flat Out ends in a Loss of Control (p.17).
- Tokens exist as 1, 3 and 5 seconds.

## Goals
- After `o`, a button "Take N seconds" appears on the table above the dice, in the colour of
  the player who rolled.
- Clicking it puts N seconds of tokens into that player's hand and removes the button.
- Switchable in the Settings panel: "Flat Out seconds button", default ON.

## Non-goals
- No automatic detection of success / Loss of Control (not needed: seconds are always taken).
- No change to the Flat Out roll itself or its chat message.

## Anti-goals
- Nobody but the roller can take the seconds.
- A stale button must not stay on the table once the dice are touched.

## Approaches
- Button on the player's box next to Update Time — rejected by the user.
- **Button on the table above the dice (chosen).**

## Design (as decided by the user)
- N = number of dice with tag `Dice` that were rolled by `o` and have GM Notes 1–12
  (Gear 1–6, Coast 7–9, Leader 10–12). Brake (13–15) and Boost (16) are not counted.
  If N = 0, no button.
- Shown when the rolled dice have come to rest (after they are returned to their spots, if
  that setting is on). Static position: just above (towards +Z, the far side of the table from
  the players) the top-most rolled die.
- Button colour = roller's player colour, label "Take N seconds".
- Only the roller can click it; anyone else gets a private chat message.
- Removed when: clicked; any die is picked up (`onObjectPickUp` with tag `Dice`); dice are moved
  with the Keypad; a new `i` or `o` roll starts; Clean Table.
- Only one such button exists at a time.
- Tokens: fewest tokens first (5s, then 3s, then 1s), taken from the infinite bags
  "Five second tokens" (50bf9b), "Three Second tokens" (39ccc6), "One second tokens" (e331d0)
  and placed in the roller's hand.

## Calls made by Claude
- The button is a button on the table surface object (c86088), like the rate reminder text.
- Height (user): the button sits 1.1 above the table surface (world Y = surface Y + 1.1,
  about 1.97), so it is never hidden inside a track tile or under a die. Kept as a constant.
- Chat message on click: `<Color> took N seconds.`
- Boost die does not count (rules list only Gear, Coast, Leader).

## Left to the builder
- Exact horizontal offset above the top die, button size and font.
- How tokens are moved into the hand (deal vs take + move).
