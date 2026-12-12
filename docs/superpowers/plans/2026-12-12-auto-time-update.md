# Auto time update — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans.

**Goal:** Displays of player times follow the hands automatically (setting, default ON).
**Architecture:** `player_boxes.lua` splits the counting into a pure `player_time_compute(color)`; a
new `auto_time.lua` polls with `Wait.time(..., 1, -1)` started from `onLoad`, compares hand
signatures and calls a shared `player_time_show_result(color, result, announce_prefix)`.
**Tech Stack:** TTS Lua, `node tests/run.js`.
**Spec:** `docs/superpowers/specs/2026-12-12-auto-time-update-design.md`

## Global Constraints
- Chat texts exactly as in the spec. Interval constant `AUTO_TIME_INTERVAL = 1`.
- Update Time button behaviour and messages unchanged.
- Settings block fitted to 3 rows in the save (scaleZ/posZ of 3a22c8, top edge kept, width 8).

## Review Focus
- Load burst: first check silent → test `first_check_after_load_is_silent`.
- Same time after a hand change → no message → test `same_time_no_message`.
- Setting OFF then ON → test `setting_off_then_on`.
- Flip of a card in hand (side only) → update → test `flip_in_hand_updates`.
- Colour without a hand (spectator colours) → no error → covered by polling all six colours with `player_hands` nil.

### Task 1: Auto time update
**Files:** Create `src/global/auto_time.lua`; modify `src/global/player_boxes.lua`, `src/global/settings.lua` (new def), `src/global/main.lua` (require + start), `save/rallyman_dirt_dev.json`; tests `tests/auto_time_test.lua`, `tests/settings_panel_test.lua` (3 rows fit unchanged-save check).
**Interfaces:** `player_time_compute(color)` → `{total = seconds, second_tokens = n}`; `auto_time_tick()` (global, called by the timer, callable from tests); `auto_time_onload()`.
- [ ] Step 1: failing tests (`auto_update_after_card_taken` [chat `Red's time updated automatically: 0:30`, display `0:30`], `same_time_no_message`, `flip_in_hand_updates`, `first_check_after_load_is_silent`, `setting_off_then_on`, `negative_time_auto_message`, `setting_default_on`).
- [ ] Step 2: run `node tests/run.js auto_time` — FAIL.
- [ ] Step 3: implement; add the setting; resize the save block.
- [ ] Step 4: `node tests/run.js` — all PASS.
- [ ] Step 5: commit `Auto time update`.
### Task 2: Wrap-up
- [ ] README module line, `workshop/description.txt` (Update Time paragraph + Settings list), new `workshop/updates/DRAFT_auto-time.txt`; commit.
