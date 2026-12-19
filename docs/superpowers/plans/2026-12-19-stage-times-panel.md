# Stage times panel — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A screen panel with the ranked times of all colours and a copy field for the Google Sheet.
**Architecture:** New Global module `src/global/stage_times.lua`: pure functions build the ranking
and the copy text from `player_times`; `stage_times_refresh()` writes them into static Global XML
(`src/global/ui.xml`) and is called whenever a time display changes. A "Times" button toggles the
panel per player through the panel's `visibility` attribute.
**Tech Stack:** TTS Lua + Global XML UI, tests `node tests/run.js` (fengari, `tests/tts_mock.lua`).
**Spec:** `docs/superpowers/specs/2026-12-19-stage-times-panel-design.md`

## Global Constraints
- Fixed colour order everywhere: `Red, Yellow, Blue, Green, Orange, Purple`.
- Table times in the display format (`2:31`, `-0:05`); gap `(+0:14)` from the 2nd row on, ties `(+0:00)`.
- Copy text: always 6 lines joined by `\n`, each `H:MM:SS` (`0:02:31`, `-0:00:05`, `1:02:05`), empty line = no time.
- Colours whose display shows `-` (or an unparsable label) have no time.
- Nothing new is saved; existing displays, Update Time and Auto time behaviour unchanged.
- Work on `main`; commit only when the user asks.

## Review Focus
- Saved times at load must appear in the panel → test `panel_filled_after_load`.
- Auto time / Update Time / right-click clear must refresh the panel → test `panel_follows_displays`.
- All colours cleared → empty table, copy text is 5 newlines → test `copy_text_all_empty`.
- Two players open the panel, one closes it → still visible to the other; nobody → inactive (`visibility=""` would show it to everyone) → test `toggle_per_player`.
- Malformed saved label (`"abc"`) → no time, no error → test `bad_label_is_no_time`.

---

### Task 1: Ranking and copy text (pure logic)

**Files:**
- Create: `src/global/stage_times.lua`
- Modify: `src/global/player_boxes.lua` (`local function time_label` → global `time_label`), `src/global/main.lua` (`require("src/global/stage_times")`)
- Test: `tests/stage_times_test.lua` (`-- target: Global.-1.lua`)

**Interfaces:**
- Produces: `time_label(total) -> string` (global, unchanged behaviour); `time_label_seconds(label) -> number|nil` (`"2:31"`→151, `"-0:05"`→-5, `"-"`/`"abc"`/non-string → nil); `STAGE_TIMES_COLORS`; `stage_times_ranking(times) -> {{color=, label=, gap=string|nil}, ...}` (`times` shaped like `player_times`: colour → `{label=}`); `stage_times_copy_text(times) -> string`.

- [ ] **Step 1: Write failing tests**
  - `label_seconds`: `time_label_seconds("2:31")==151`, `("-0:05")==-5`, `("0:00")==0`, `("-")==nil`, `("abc")==nil`, `(nil)==nil`.
  - `ranking_order_and_gaps`: times Red `2:45`, Blue `2:31`, Green `3:02` → colors `Blue, Red, Green`; gaps `nil, "(+0:14)", "(+0:17)"`; labels as given.
  - `ranking_ties_keep_colour_order`: Yellow `2:31`, Red `2:31` → `Red, Yellow`, Yellow gap `"(+0:00)"`.
  - `ranking_negative_first`: Green `-0:05`, Red `2:31` → `Green, Red`, Red gap `"(+2:36)"`.
  - `bad_label_is_no_time`: Red `{label="abc"}`, Blue `{label="-"}` → ranking empty, copy text `"\n\n\n\n\n"`.
  - `copy_text_fixed_order`: Red `2:45`, Blue `2:31`, Green `3:02` → `"0:02:45\n\n0:02:31\n0:03:02\n\n"`.
  - `copy_text_negative_and_hours`: Red `-0:05`, Yellow `62:05` → first two lines `-0:00:05`, `1:02:05`.
  - `copy_text_all_empty`: `{}` → `"\n\n\n\n\n"`.
- [ ] **Step 2:** `cd tests && pnpm install && node run.js stage_times` → FAIL (functions not defined).
- [ ] **Step 3:** Implement in `stage_times.lua`; ranking sorts by seconds, ties by index in `STAGE_TIMES_COLORS` (stable); gap = `"(+" .. time_label(diff) .. ")"`.
- [ ] **Step 4:** `node run.js` → all PASS (existing tests included).

### Task 2: Screen panel, refresh and per-player toggle

**Files:**
- Modify: `src/global/ui.xml` (static panel), `src/global/stage_times.lua`, `src/global/player_boxes.lua` (`time_display_show` calls `stage_times_refresh()`), `src/global/main.lua` (`stage_times_onload()` after `player_times_load`), `tests/tts_mock.lua` (Global `UI` mock), `README.md` (module list), `workshop/updates/DRAFT_stage-times.txt` (change note)
- Test: `tests/stage_times_test.lua`

**Interfaces:**
- Consumes: Task 1 functions, global `player_times`.
- Produces: `stage_times_refresh()`; `stage_times_toggle(player)` (XML `onClick`, `player.color`); `stage_times_onload()`.
- XML ids: button `stage_times_button` (text `Times`, `onClick="stage_times_toggle"`, visible to all); panel `stage_times_panel` (`active="false"` initially); rows `stage_times_row_1..6` with Texts `stage_times_place_i`, `stage_times_color_i`, `stage_times_time_i`, `stage_times_gap_i`; InputField `stage_times_copy` (`readOnly="true"`, `lineType="MultiLineNewline"`, 6 lines high). Title `Stage times`, hint `Ctrl+A, Ctrl+C`.
- Mock: global `UI` table with `setAttribute/getAttribute/setValue/getValue/setXml/getXml`, state reset in `mock_reset()`.

- [ ] **Step 1: Write failing tests**
  - `panel_follows_displays`: Red hand 0:29 (as in `update_time_test.lua`), `box_update_time_Red(...)` → `UI.getValue("stage_times_color_1")=="Red"`, `UI.getValue("stage_times_time_1")=="0:29"`, `UI.getAttribute("stage_times_row_1","active")` true, row 2 inactive, `UI.getValue("stage_times_copy")=="0:00:29\n\n\n\n\n"`; right-click clear → row 1 inactive, copy `"\n\n\n\n\n"`; `player_time_set("Blue", 151, 0)` (Auto time path) → row 1 Blue.
  - `panel_filled_after_load`: `onLoad('{"times":{"Blue":{"label":"2:31"}}}')`, `run_waits(0.1)` → row 1 Blue `2:31`, copy `"\n\n0:02:31\n\n\n"`.
  - `toggle_per_player`: `stage_times_toggle({color="Red"})` → panel active, visibility `"Red"`; Blue toggles → visibility contains both, joined with `|`; Red toggles → `"Blue"`; Blue toggles → panel inactive.
- [ ] **Step 2:** `node run.js stage_times` → new tests FAIL.
- [ ] **Step 3:** Implement: XML layout (style close to the Settings panel: dark rows, white text; place it at the screen's top-right under the TTS menu, button just above it — builder's call); `stage_times_refresh` writes rows 1..n active with texts, rest inactive, place text `1`,`2`,…, gap `""` for row 1, copy text via `UI.setValue`; `stage_times_onload` resets the opened set and schedules `Wait.frames(stage_times_refresh, 1)` (Global UI may not be ready during onLoad); toggle keeps an ordered set of colours.
- [ ] **Step 4:** `node run.js` → all PASS.
- [ ] **Step 5:** Docs: README module line `stage_times.lua — screen panel "Times": ranked stage times and copy field for the championship sheet`; workshop draft (English, style of `2026-12-12_auto-time-cars-garages.txt`).
- [ ] **Step 6: Manual check in TTS (user):** Save & Play, click Times, check ranking and gaps, Ctrl+A/Ctrl+C in the field, paste into Google Sheets → 6 cells, `0:02:31` read as a duration.
