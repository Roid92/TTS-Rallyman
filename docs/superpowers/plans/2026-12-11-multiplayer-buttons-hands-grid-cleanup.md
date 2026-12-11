# Multiplayer buttons, Update Time on table, second hand, Rekee grid, cleanup — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Table buttons that never desync between host and clients, Update Time usable by anyone from the table, a second hand for earlier Gear cards, Rekee tracks on the TTS grid, then a behaviour-preserving cleanup.

**Architecture:** A new Global module `table_buttons.lua` owns every dynamic button on the table surface `c86088`: buttons are created once in `onLoad` and only ever edited (hidden = empty label, size 0). Update Time buttons move onto the table and use it. A `hands.lua` module tells a colour's hand 1 / hand 2 apart by distance from the table centre; Take Gear and Update Time use it. Rekee placement is extracted into pure functions so all 24 WRC stages are checked against the grid.

**Tech Stack:** TTS Lua (Global script split into `src/global/*.lua`, bundled by luabundle), tests in fengari via `node tests/run.js` with `tests/tts_mock.lua`.

**Spec:** `docs/superpowers/specs/2026-12-11-multiplayer-buttons-hands-grid-cleanup-design.md`

## Global Constraints

- Work directly on `main`; commit per task; push only when the user asks.
- No `removeButton` / `clearButtons` on the table surface `c86088` anywhere in the code after Task 1; `createButton` on it only during `onLoad`.
- A button is found by its `click_function`, which is unique per button on the surface.
- Chat texts (exact): `<Clicker> updated <Color>'s time: <m>:<ss>` · `<Clicker> cleared <Color>'s time.` · `<Color>: You have <N> Gear cards in your current hand. Keep only the current one there (move the others to your second hand), then take a new card.` (all to all players).
- Cards moved to hand 2 keep the side they show (never call `setRotation` on them).
- Tracks whose bottom Rekee row (`ymax`) is even land exactly where they land today.
- `node tests/run.js` green at the end of every task.

## Review Focus

- A client joining mid-game: the surface button list (count, order, click functions) after `onLoad` must stay identical through a whole game → test `surface_buttons_never_change` (Task 1, extended in Task 2).
- A colour without hand 2 (zone deleted, or a fresh save): Take Gear and Update Time behave as before → test `take_gear_without_second_hand_as_before` (Task 3).
- Face-down cards (Loss of Control gear, used Spare Tire) moved to hand 2 stay face down → test `moved_cards_keep_side` (Task 3).
- Old save state `{"settings":{...}}` without times, or a corrupt `times` field, still loads → test `load_old_and_bad_state` (Task 2).
- TTS hand index order differs from distance order (new zones created after the old ones) → test `hands_sorted_by_distance_not_index` (Task 3).

---

### Task 1: Stable table buttons

**Files:**
- Create: `src/global/table_buttons.lua`
- Modify: `src/global/dice_button.lua`, `src/global/rate_reminder.lua`, `src/global/main.lua` (require before `dice_button`), `tests/tts_mock.lua` (if needed)
- Test: `tests/table_buttons_test.lua`

**Interfaces:**
- Produces (Global functions):
  - `table_button_add(params)` — `createButton` on the surface; `params.click_function` is the key; `params.hidden == true` creates it hidden. Call only from `onLoad` code.
  - `table_button_show(click_function, params)` — `editButton` with `params` (label, position, color, tooltip, width, height, ...) on the button found by `click_function`.
  - `table_button_hide(click_function)` — `editButton` to `label = "", tooltip = "", width = 0, height = 0`.
  - `table_button_find(click_function)` → index or nil (via `getButtons()`).
- `dice_button_show/hide/click` keep their signatures; the button is added hidden at load by `dice_button_onload()` (called from `onLoad`).
- Rate reminder uses click function `rate_reminder_click` (no-op), hidden with `table_button_hide`.

- [ ] **Step 1: Write the failing tests** in `tests/table_buttons_test.lua` (target `Global.-1.lua`):
  - `surface_buttons_never_change`: `mock_table_setup()`, tile + dice as in `flat_out_seconds_test.lua`, `onLoad("")`; snapshot `click_function` list of `T.surface.getButtons()`; then: `onObjectSpawned(tile)` (hides reminder), two Flat Out rolls with `run_waits(1)`, a wrong-colour and a right-colour `dice_button_click`, `onObjectPickUp`, `cleanTable()`; assert `#calls(T.surface, "removeButton") == 0`, no `createButton` calls after the snapshot, and the list equals the snapshot.
  - `hidden_button_is_empty`: after load with no Flat Out, the `dice_button_click` button has `label == ""`, `width == 0`, `height == 0`.
  - `reminder_hidden_not_removed`: after a Track Tile spawns, the `rate_reminder_click` button exists with `label == ""`.
  - Existing tests in `flat_out_seconds_test.lua` that count buttons by label `^Take ` keep passing (a hidden button has an empty label).
- [ ] **Step 2: Run** `node tests/run.js table_buttons` — Expected: FAIL (removeButton called / no `rate_reminder_click`).
- [ ] **Step 3: Implement** `table_buttons.lua`; switch `dice_button.lua` and `rate_reminder.lua` to it; add `dice_button_onload()` to `onLoad` before `rate_reminder_onload()`. Rate reminder is always added at load (hidden if a Track Tile exists).
- [ ] **Step 4: Run** `node tests/run.js` — Expected: all PASS.
- [ ] **Step 5: Commit** `git commit -m "Hide table buttons instead of removing them (multiplayer desync)"`

### Task 2: Update Time on the table, any player, saved

**Files:**
- Modify: `src/global/player_boxes.lua`, `src/global/main.lua` (onSave/onLoad), `src/global/settings.lua` (state split, see below)
- Test: `tests/update_time_test.lua`; extend `surface_buttons_never_change`

**Interfaces:**
- Consumes: `table_button_add`, `table_button_show` (Task 1).
- Produces:
  - Per colour with a `Box` object: two surface buttons added at load, click functions `box_update_time_<Color>` (label "Update\nTime") and `box_time_display_<Color>` (label "-", no-op click). Position: `surface.positionToLocal(box.positionToWorld(L))` with box-local `L` = `{-2.1, 0.2, 0.65}` and `{-2.1, 0.2, -1.5}` (today's positions); rotation `{0, 0, 180}`; scale `0.0206` (= box button scale 2 / surface scale 96.93); width/height/font/colours as today. No buttons on boxes any more.
  - `player_time_update(color, clicker)` / `player_time_clear(color, clicker)`; `player_times_state()` → `{Red = {label=, tooltip=}, ...}`; `player_times_load(t)`.
  - Save state becomes `{"settings": {...}, "times": {...}}`: `settings_state()` returns the settings table, `settings_load_table(t)`; `main.onSave` encodes both; `main.onLoad` decodes once (pcall) and passes each part; non-table parts are ignored. `settings_save_state()`/`settings_load(string)` may stay as thin wrappers if tests use them.
- Counting is unchanged in this task (hand 1 only); Task 3 extends it.

- [ ] **Step 1: Write the failing tests** in `tests/update_time_test.lua`:
  - `update_time_buttons_on_table`: after load, surface has `box_update_time_Red` and `box_time_display_Red`; `calls(box, "createButton")` is empty.
  - `any_player_updates_any_colour`: Red's hand holds a Gear3 card face down (30 s) and a "1 second" token; `box_update_time_Red(T.surface, "Blue", false)` → display label `0:29`, last chat `Blue updated Red's time: 0:29` to all.
  - `right_click_clears`: then `box_update_time_Red(T.surface, "Green", true)` → label `-`, chat `Green cleared Red's time.`.
  - `times_survive_save_load`: update Red, `local s = onSave()`, `mock_reset()`, setup, `onLoad(s)` → display label `0:29`; settings in `s` still restored.
  - `load_old_and_bad_state`: `onLoad('{"settings":{"dice_return":false}}')` → setting OFF, displays `-`; `onLoad('{"times":5}')` and `onLoad("garbage")` → no error, displays `-`.
- [ ] **Step 2: Run** `node tests/run.js update_time` — Expected: FAIL.
- [ ] **Step 3: Implement** in `player_boxes.lua` (keep the counting code, move it into `player_time_update`), `main.lua`, `settings.lua`.
- [ ] **Step 4: Run** `node tests/run.js` — Expected: all PASS.
- [ ] **Step 5: Commit** `git commit -m "Update Time on the table for any player, saved with the game"`

### Task 3: Second hand for earlier Gear cards

**Files:**
- Create: `src/global/hands.lua`
- Modify: `src/global/gear_decks.lua` (`deck_take_card`), `src/global/player_boxes.lua` (count both hands), `src/global/second_tokens.lua` (deal to hand 1 index), `src/global/main.lua` (require), `tests/tts_mock.lua`, `save/rallyman_dirt_dev.json`
- Test: `tests/hands_test.lua`

**Interfaces:**
- Consumes: `player_time_update` (Task 2).
- Produces:
  - `player_hands(color)` → `{first = {index=, position=}, second = {index=, position=} or nil}` or nil (no hand); hands sorted by XZ distance from `{0,0}`, ties by index.
  - `hand_objects(color, which)` → list (`which` = "first"/"second").
  - `is_gear_card(obj)` → type "Card" and a tag `Gear1`..`Gear6`.
- Take Gear flow (`deck_take_card`): colour check as today → if `second` exists: count gear cards in hand 1; ≥2 → chat (Global Constraints text) and return; else move those gear cards and a face-down `Spare Tire Card` from hand 1 to the **right edge of hand 2**: `setPosition({p.x + half - 1, p.y + 2, p.z})`, `p` = hand 2 position, `half` = hand 2 width / 2 (`getHandTransform(i).scale.x / 2`, 7.5 in the save) — the margin of 1 keeps it inside the player's own zone (neighbour zones start ~0.4 further), and TTS orders hand cards by X, so later cards end up right of earlier ones. Several cards moved at once keep their order (left to right, each 0.1 further right, still inside the margin).
  Deal: Deck → remember the top card's GUID (`deck.getObjects()[1].guid`), `deck.deal(1, color, first.index)` (TTS puts it at the right end of hand 1), then `Wait.condition` until `getObjectFromGUID(guid)` exists and is resting → the existing rotation/SISU/messages code on that card (timeout 3 s: message the player, no error). Single Card left (no deck) → `setPosition` to `{h1.x + half - 1, h1.y + 2, h1.z}` as before, then the same code.
- `second_tokens_give` deals with `bag.deal(count, color, first.index)`.
- Update Time counts `hand_objects(color,"first")` + `hand_objects(color,"second")`.
- Mock: `MOCK_HANDS[color]` stays hand 1's objects; add `MOCK_HANDS2[color]` (hand 2 objects) and `MOCK_SECOND_HAND[color] = true` (a zone at z = −43); `MOCK_HAND_ORDER_SWAPPED[color] = true` makes TTS index 1 the z = −43 zone. `getHandCount/getHandTransform(i)/getHandObjects(i)` honour these. `is_face_down` added to `MOCK_PROPERTIES` and settable via `mock_object{is_face_down = true}`.
- Save: add 6 `HandTrigger` objects, each a copy of the existing zone of that colour (same X, Y, rotation, scale, `FogColor`, `ColorDiffuse`) at Z = −43.0 with a new unique 6-hex GUID; JSON otherwise byte-for-byte untouched except the appended objects (write with the same `indent=2`/separators as the file uses — check the file's format first).

- [ ] **Step 1: Write the failing tests** in `tests/hands_test.lua`:
  - `hands_sorted_by_distance_not_index`: with `MOCK_SECOND_HAND.Red` and `MOCK_HAND_ORDER_SWAPPED.Red`, `player_hands("Red").first.position.z == -37`, `.first.index == 2`.
  - `take_gear_moves_previous_gear`: Red hand 1 = one Gear2 card + SISU tile + face-up Spare Tire; click Take Gear3 → the Gear2 card got `setPosition` with z = −43 and x = hand2.x + 6.5; SISU and Spare Tire not moved; the Gear3 deck got `deal(1, "Red", first.index)`; after `run_waits(1)` the dealt card got the usual rotation and chat `Red took a Gear3 card.`
  - `moved_card_stays_in_own_zone`: for every colour with hand 2, the target x is within hand 2's X range and more than 0.4 from the neighbour's zone.
  - `take_gear_refuses_two_gears`: hand 1 = two gear cards → no `takeObject` on the deck, chat to all `Red: You have 2 Gear cards in your current hand. Keep only the current one there (move the others to your second hand), then take a new card.`
  - `used_spare_tire_moves`: hand 1 = Gear1 card + face-down Spare Tire → both moved to hand 2, new card dealt.
  - `moved_cards_keep_side`: moved cards have no `setRotation` calls.
  - `take_gear_without_second_hand_as_before`: no `MOCK_SECOND_HAND` → nothing moved, card dealt to hand 1 with `deal` and the usual message.
  - `update_time_counts_both_hands`: Gear1 face down in hand 1 (50 s) + Gear6 face down in hand 2 (10 s) → `1:00`.
  - `seconds_dealt_to_first_hand`: with swapped order, `deal` called with `(n, "Green", 2)`.
- [ ] **Step 2: Run** `node tests/run.js hands` — Expected: FAIL.
- [ ] **Step 3: Implement** `hands.lua`, the mock extensions, the three call sites.
- [ ] **Step 4: Run** `node tests/run.js` — Expected: all PASS.
- [ ] **Step 5: Edit the save** with a one-off script (not committed); verify: 12 `HandTrigger` objects, 6 new GUIDs unique in the file, `git diff --stat` shows only additions in the save.
- [ ] **Step 6: Commit** `git commit -m "Second hand for earlier Gear cards"`

### Task 4: Rekee tracks on the TTS grid

**Files:**
- Modify: `src/global/rekee_import.lua`, `tests/run.js` (data directive)
- Test: `tests/rekee_grid_test.lua`

**Interfaces:**
- Produces: `rekee_offsets(tiles)` → `{x_column_offset=, y_row_offset=}` (`tiles` = list of `{xcolumn=, yrow=}`); `rekee_tile_position(item, offsets)` → `{x, 0.87, z}`. `loadRekeeTrack`/`input_rekee` use them.
- Rule: `y_row_offset = ymax - 2` when `ymax` is even, `ymax - 1` when odd (whole track one row, 4.7, further from the players). Per-row shift unchanged.
- `tests/run.js`: a test header line `-- data: <repo path>` loads that Lua file as a chunk and stores its return value in global `TEST_DATA` before the test file.

- [ ] **Step 1: Write the failing tests** (`-- target: Global.-1.lua`, `-- data: src/data/wrc_stages.lua`):
  - `all_wrc_stages_on_grid`: for every stage code in `TEST_DATA` (JSON.decode, `Tuiles` X/Y), every position: `row = z / 4.7` is an integer (±1e-6); `col = x / 5.4`: if `row` even, `col` integer; if odd, `col + 0.5` integer.
  - `even_bottom_row_unchanged`: for stages with even `ymax`, positions equal the old formula (computed in the test: `y_row_offset = ymax - 2`, same x formula).
- [ ] **Step 2: Run** `node tests/run.js rekee` — Expected: `all_wrc_stages_on_grid` FAIL for 14 stages.
- [ ] **Step 3: Implement** the extraction and the parity rule.
- [ ] **Step 4: Run** `node tests/run.js` — Expected: all PASS.
- [ ] **Step 5: Commit** `git commit -m "Place Rekee tracks on the TTS grid"`

### Task 5: Cleanup without behaviour change

**Files:** `src/global/*.lua`, `src/objects/table_surface.xml`, others touched only for style.

- [ ] **Step 1:** Before each `global → local` change, `grep -rn "<name>" src` — only names not read in another function/module become `local` (`bag`, `tile`, `pos`, `rot`, `deck_obj`, `newcard`, `handpos`, `color`, `time`, `minutes`, `seconds`, `text`, `hand_object`, `token_count`, `die`, `dicelist`, `value`, `offset`, `tilescan`, `box`, `buttonparam`, ...). Remove: the `found` check in `randomize_decks_onload`, empty `onPlayerConnect`, inactive `DeleteMonsters*` buttons in `table_surface.xml`; set `scandebug = false`. Unify `onload`/`onLoad` naming in object scripts only where TTS does not call it by name (TTS calls `onLoad`).
- [ ] **Step 2: onSave/onLoad audit:** list every Lua global that holds game state between events; for each write one line in the ledger: survives save? (expected: settings, times — done; dice/roll state, rate reminder — derived, no). Anything else that must survive gets a test + fix in this step.
- [ ] **Step 3: Run** `node tests/run.js` — Expected: all PASS (no test changes needed except for renamed internals).
- [ ] **Step 4: Commit** `git commit -m "Cleanup: locals, dead code, debug flags"`

### Task 6: Wrap-up

- [ ] **Step 1:** README module list (`table_buttons.lua`, `hands.lua`); `workshop/updates/DRAFT_settings-and-dice.txt`: add bullets for the multiplayer button fix, Update Time on the table for any player, second hand, Rekee/WRC grid fix.
- [ ] **Step 2: Run** `node tests/run.js` — Expected: all PASS. **Commit** `git commit -m "Document table buttons, hands and grid fix"`
- [ ] **Step 3:** In-game checklist for the user (after copying `save/rallyman_dirt_dev.json` over the local save): two players, host loads, second joins later — Take Gear, Update Time (both directions), Take N seconds, stuck/crooked buttons; hand 2 zones placement; card moves keep side; MCO SS1 and SS2 on the grid.
