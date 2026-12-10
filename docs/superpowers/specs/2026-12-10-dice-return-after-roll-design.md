# Dice return to their spot after a roll — design

Small change. Part of the next Workshop update.

## Intent
Rolling with the game keys (`i` — individual die, `o` — Flat Out) uses TTS physics, so dice
can roll away from where the player placed them on the track. Players want a real physical
roll, but afterwards every rolled die should sit back on its original spot showing the face it
rolled.

## Goals
- `i` and `o` keep rolling dice physically, exactly as now (same dice, same chat messages).
- Before the roll each rolled die's position is remembered.
- When the die comes to rest it is moved back to that position, rolled face up.

## Non-goals
- No change to which dice are rolled, to dice placement with the Keypad, to Return (`y`).
- Dice rolled any other way (TTS default R key, picking up and throwing) are not affected.

## Anti-goals
- The result must never change because of the return (a die must not land on another face).
- Must not leave dice floating, locked, or stuck if something goes wrong.

## Approaches
- **A. Physical roll, then return (chosen by the user).** Remember position, roll as now, wait
  until the die rests, read its face, move it back and set the same face.
- B. Roll in place (script picks a random face, die never leaves its spot). Rejected: loses the
  feel of a real roll.

## Design
- New module `src/global/dice_return.lua` with `dice_return_roll(die)`: remembers
  `die.getPosition()`, calls `die.randomize()` as before, then `Wait.condition` until
  `die.resting`, reads `die.getValue()`, moves the die back and restores the face with
  `die.setValue(value)`.
- `KBS_roll_die` and `KBS_roll_flat_out` call it instead of `randomize()` directly; the rest of
  those functions (checks, counting Brake dice, chat messages) is unchanged.
- Flat Out currently calls `randomize()` twice per die; the helper keeps that behaviour.

## Calls made by Claude (user can override)
- The move back is smooth (`setPositionSmooth`), not a teleport, so players see what happened.
- Wait at most 5 seconds for a die to rest; if it does not, leave it where it is.
- If a player picks the die up before it is returned (`held_by_color`), do not move it.
- Only the position is restored; the die's turn around the vertical axis stays as it landed.

## Risk and how it is checked first
The mod's dice are custom dice. The face is read and set through the die's rotation values;
if a die type lacks them, `getValue()`/`setValue()` will not work. So the work starts with a
trial for `i` only, checked by the user in the game, before Flat Out is switched over.

## Left to the builder
- Exact vertical offset when moving back (the remembered resting position should be fine).
- Logging to the console while testing.
