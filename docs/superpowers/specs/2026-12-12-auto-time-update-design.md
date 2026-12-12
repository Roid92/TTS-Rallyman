# Auto time update — short design

Status: approved 2026-12-12.

**Intent.** Players should not have to press Update Time: each colour's time display follows the
cards and tokens in that player's two hands by itself. The Update Time button stays and works as
before.

**Behaviour.**
- New setting "Auto time update", default ON (Settings panel; the Settings block is resized to fit
  the new row, in code and in the save).
- Every 1 second (one constant) the script builds a signature of both hands of every colour:
  objects (GUID), side (face down or not) and quantity. If a colour's signature changed and the
  computed time differs from what its display shows, the display is updated and chat to all:
  `Red's time updated automatically: 2:31`. A signature change with the same time (e.g. SISU moved)
  updates nothing.
- Negative time: chat `Red's time updated automatically: negative? Well OK, Doctor Who, with your
  TARDIS going backwards in time.`; display unchanged.
- First check after load only records the signatures; if a display differs from the computed time
  it is corrected silently (no burst of 6 messages).
- Setting OFF: no automatic changes; displays keep their last value. Back ON: the next check
  updates every display that differs, with the message.
- Time is computed exactly like the button (both hands, same rules); saved with the game like the
  button's result.

**Approaches.** (a) Polling once a second — chosen: catches drags, deals, flips and tokens; TTS has
no "hand changed" event, and whether zone/rotate events fire for hand zones is undocumented.
(b) Events only (`onObjectEnterZone`/`onObjectLeaveZone`/`onObjectRotate`) — instant but
coverage unknown. (c) Events + polling — more code for the same guarantee. Interval: 1 s
(user's choice over 3 s; cost is a few hand lookups per second).

**Non-goals.** Removing the Update Time button; time board UI; current-gear tracking.

## Changes after the final review
- A hand change is acted on only after it stays the same for two checks in a row, and never while the player is dragging something or Take Gear is still moving cards (no announcements of half-moved hands).
- Empty hands reset the display to 0:00 with a message; a display that was never set ("-") stays "-". (User's decision.)
- A negative time is announced (TARDIS) only when the hands hold at least one Gear card; Second tokens taken before the first Gear card are silent. (User's decision.)
- Negative times are shown on the display ("-0:05"). The button still announces the TARDIS text; the automatic update announces it only with a Gear card in hand, otherwise it only updates the display. (User's decision.)
- All script messages on screen are white. (User's decision.)
