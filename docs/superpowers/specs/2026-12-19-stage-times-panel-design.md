# Stage times panel — design

## Why

Championship points are calculated in a Google Sheet. After each special stage the times of all
cars have to be typed in by hand from six separate displays at the player boxes. The panel shows
all times in one place and gives a text that can be copied and pasted into the sheet in one go.

## Goals

- One screen panel (Global XML UI) with the times of all colours for the current stage.
- A ranked table to read who is ahead and by how much.
- A copy field whose text pastes straight into a column of the Google Sheet.

## Non-goals

- No history of earlier stages, no championship totals or points in the mod.
- No real clipboard: TTS Lua has no clipboard API. The player selects the field text and presses Ctrl+C.

## Approaches

- **A. Screen panel (Global UI)** — chosen. Always at hand and takes no room on the table.
  The copy field cannot be edited by mistake.
- B. Board on the table (like Settings): visible to everyone but takes room on the table, and
  the camera has to be moved to it.
- C. Notebook tab written by the script: copying is built in, but the tab is hidden in the
  Notebook menu and any player can edit it.

## Design

**Source of data.** The panel shows what the time displays at the player boxes show
(`player_times` in `src/global/player_boxes.lua`). It is rebuilt whenever any display changes:
the Update Time button, Auto time update, or a right-click clear. Colours whose display shows
"-" (never set or cleared) are "no time".

**Ranked table.**
- One row per colour that has a time, sorted from the smallest time (best) up.
- Columns: place, colour name, time in the display format (`2:31`, negative `-0:05`).
- From the second row on: the gap to the row above in brackets, `(+0:14)`.
- Equal times get consecutive rows in the fixed colour order; the gap is `(+0:00)`.

**Copy field.**
- A read-only input field (XML `InputField`) the player can select from with Ctrl+A, Ctrl+C.
- Always 6 lines in the fixed order Red, Yellow, Blue, Green, Orange, Purple. No colour names.
- Each line is the time as `H:MM:SS`: 2 minutes 31 seconds is `0:02:31`.
- A colour without a time is an empty line, so the other lines stay in their places.
- A negative time is written with a leading minus: `-0:00:05` (builder's call; rare at the end of a stage).

**Opening and closing.** A small "Times" button on the screen opens and closes the panel. Each
player opens and closes it for themselves, so it does not pop up for the others.

**Saving.** Nothing new is saved: the panel is built from `player_times`, which is already saved.

## Left to the builder

- Where on the screen the button and the panel sit, sizes and colours (keep the style close to
  the Settings panel).
- How per-player visibility is done in XML UI.
- Tests in `tests/` for the ranking, the gaps and the copy text (fixed order, empty lines, `0:02:31`,
  negative times).
