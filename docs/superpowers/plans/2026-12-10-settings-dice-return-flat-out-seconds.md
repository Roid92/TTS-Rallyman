# Settings panel, dice return, Flat Out seconds button — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a Settings object with ON/OFF switches, return rolled dice to their spots, and offer a "Take N seconds" button after a Flat Out roll.

**Architecture:** Lua modules for the TTS mod, bundled by the VS Code extension through `require`. All feature state lives in the Global script (`src/global/*.lua`, plain global functions, as in the rest of the mod). The Settings object only draws its UI and calls Global. Tests run the bundled Lua in fengari (Lua VM for Node) against a mocked TTS API.

**Tech Stack:** Tabletop Simulator Lua (MoonSharp), luabundle 1.6 (same bundler as the extension), fengari, Node 24.

**Specs:**
- `docs/superpowers/specs/2026-12-10-settings-panel-design.md`
- `docs/superpowers/specs/2026-12-10-dice-return-after-roll-design.md`
- `docs/superpowers/specs/2026-12-10-flat-out-seconds-button-design.md`

## Global Constraints

- Existing behaviour must not change except where a spec says so (same dice rolled, same chat messages).
- Settings object: name `Settings`, GUID `3a22c8`. Temp-folder stubs `Settings.3a22c8.lua` / `Settings.3a22c8.xml`.
- Setting keys/labels/defaults: `dice_return` — "Return dice after roll" — ON; `flat_out_seconds` — "Flat Out seconds button" — ON.
- Chat on setting change: `<Color> turned "<label>" ON` / `OFF`.
- Dice return: wait at most 5 s for rest; do not move a die held by a player (`held_by_color`); move with `setPositionSmooth`; restore face with `getValue()`/`setValue()`.
- Seconds: count dice with GM Notes 1–12 (Gear 1–6, Coast 7–9, Leader 10–12); Brake 13–15 and Boost 16 do not count. N = 0 → no button.
- Seconds button: on table surface `c86088`; world Y = surface Y + 1.1; above (+Z) the top-most rolled die; colour = roller's colour; label `Take N seconds`; only the roller can click; chat `<Color> took N seconds.`
- Token bags: 5 s `50bf9b`, 3 s `39ccc6`, 1 s `e331d0`; fewest tokens first.
- Button removed on: click, any `Dice` picked up, Keypad dice placement, new `i`/`o` roll, Clean Table. Only one button at a time.
- Commits are local only; push when the user asks.

## Review Focus

- Two Flat Out rolls in quick succession: the first roll's "all dice rested" callback must not show a button after the second roll started → test `flat_out_stale_roll_shows_no_button` (Task 5).
- A die picked up while the group is settling: it is not moved back, and the group still finishes → test `held_die_not_moved_group_finishes` (Task 4).
- Setting switched OFF between the roll and the rest: the button does not appear → test `seconds_setting_off_after_roll_no_button` (Task 5).
- Roller without a hand (Grey/Black/spectator): no error, private message instead of tokens → test `seconds_give_without_hand_messages_player` (Task 5).
- Missing or corrupt saved settings state on load: defaults apply → test `settings_load_bad_state_uses_defaults` (Task 2).

---

### Task 1: Test harness in the repo

**Files:**
- Create: `tests/package.json` (devDependencies `luabundle@^1.6.0`, `fengari@^0.1.4`; script `"test": "node run.js"`)
- Create: `tests/run.js`
- Create: `tests/tts_mock.lua`
- Create: `tests/smoke_test.lua`
- Modify: `.gitignore` (add `tests/node_modules/`)
- Modify: `README.md` (section "Тесты": `cd tests && pnpm install && pnpm test`)

**Interfaces:**
- Produces: `node tests/run.js [filter]` runs every `tests/*_test.lua`. Each test file starts with a header line `-- target: <stub file in tts-stubs>`; the runner bundles that stub with luabundle (paths `<repo>/?.lua`, `isolate: true`, `rootModuleName` = stub name), loads `tts_mock.lua`, then the bundle, then the test file. Test file API (from `tts_mock.lua`): `test(name, fn)`, `eq(actual, expected, msg)`, `ok(cond, msg)`.
- Produces mock API used by all later tasks (globals in `tts_mock.lua`):
  - `mock_object{guid=, name=, tags=, position={x,y,z}, gm_notes=, value=, resting=true, type=}` → object with `getGUID, getName, getGMNotes, hasTag, getPosition, setPosition, setPositionSmooth, getRotation, setRotation, getValue, setValue, randomize, createButton, getButtons, removeButton, editButton, positionToLocal (identity), takeObject, putObject, held_by_color, resting, UI (setXml/getXml/setAttribute recorded)`; it is registered so `getObjectFromGUID`, `getObjects`, `getObjectsWithTag`, `getObjectsWithAllTags` find it.
  - `Wait.condition(fn, cond, timeout, timeout_fn)`, `Wait.frames(fn, n)`, `Wait.time(fn, s)` queue work; `run_waits(seconds)` advances fake time and runs due/satisfied entries.
  - `Player[color]` with `getHandTransform()` (returns nil for colours in `MOCK_NO_HAND`), `getHandObjects()`, `color`, `steam_name`.
  - `CHAT` array of `{fn=, text=, color=}` for `print`, `printToAll`, `broadcastToAll`, `broadcastToColor`.
  - `JSON.encode/JSON.decode` (simple implementation sufficient for flat tables), `Color.fromString(name)` → `{name=name}`, `stringColorToRGB`.
  - `mock_reset()` clears registry, waits, chat.

- [ ] **Step 1: Write `tests/smoke_test.lua`** — target `Global.-1.lua`; test `global_onload_runs`: create surface `c86088`, call `onLoad("")`, `ok(#CHAT > 0)` (the "Rallyman: DIRT" banner).
- [ ] **Step 2: Implement `tests/tts_mock.lua` and `tests/run.js`** as specified above; runner exits non-zero on any failure and prints `PASS/FAIL <file>::<test>`.
- [ ] **Step 3: Run** `cd tests && pnpm install && pnpm test` — Expected: `PASS smoke_test.lua::global_onload_runs`, exit 0.
- [ ] **Step 4: Commit** `git add tests .gitignore README.md && git commit -m "Add Lua test harness with mocked TTS API"`

---

### Task 2: Settings store in Global

**Files:**
- Create: `src/global/settings.lua`
- Modify: `src/global/main.lua` (require it; `function onLoad(save_state)` calls `settings_load(save_state)` first; add `function onSave() return settings_save_state() end`)
- Test: `tests/settings_test.lua` (target `Global.-1.lua`)

**Interfaces:**
- Produces (Global functions, callable via `Global.call`):
  - `SETTINGS_DEFS` — ordered array `{ {key="dice_return", label="Return dice after roll", default=true}, {key="flat_out_seconds", label="Flat Out seconds button", default=true} }`
  - `settings_get(key) -> boolean` (unknown key → `nil`)
  - `settings_set(params) -> boolean` where `params = {key=string, value=boolean, color=string|nil}`; returns false for unknown key; broadcasts `<color> turned "<label>" ON|OFF` (uses `"Someone"` when color is nil) only when the value changes.
  - `settings_list() -> array of {key, label, value}` in `SETTINGS_DEFS` order.
  - `settings_load(save_state: string|nil)`, `settings_save_state() -> string` (JSON `{"settings":{key:bool,...}}`).

- [ ] **Step 1: Write tests**
  - `settings_defaults_on`: after `onLoad("")`, `eq(settings_get("dice_return"), true)`, `eq(settings_get("flat_out_seconds"), true)`.
  - `settings_set_broadcasts_change`: `settings_set{key="dice_return", value=false, color="Red"}` → `eq(settings_get("dice_return"), false)`; last CHAT text `Red turned "Return dice after roll" OFF`.
  - `settings_set_same_value_silent`: setting the current value adds no CHAT entry.
  - `settings_set_unknown_key_false`: returns false.
  - `settings_roundtrip_save_load`: set `flat_out_seconds` false, `s = onSave()`, `mock_reset()`, `onLoad(s)` → `eq(settings_get("flat_out_seconds"), false)`, `dice_return` still true.
  - `settings_load_bad_state_uses_defaults`: `onLoad("not json")` and `onLoad('{"settings":{"dice_return":"x"}}')` → both settings true, no error.
- [ ] **Step 2: Run** `node tests/run.js settings` — Expected: FAIL (`settings_get` nil).
- [ ] **Step 3: Implement `src/global/settings.lua` and wire `main.lua`.** Non-boolean saved values are ignored (default kept); `JSON.decode` wrapped in `pcall`.
- [ ] **Step 4: Run** `node tests/run.js` — Expected: all PASS.
- [ ] **Step 5: Commit** `git commit -m "Add Global settings store with save/load"`

---

### Task 3: Settings panel object

**Files:**
- Create: `src/objects/settings_panel.lua`
- Create: `tts-stubs/Settings.3a22c8.lua` (`require("src/objects/settings_panel")`) and `tts-stubs/Settings.3a22c8.xml` (`<!-- UI is built by src/objects/settings_panel.lua -->`)
- Modify: `README.md` (structure list: `settings_panel.lua`)
- Test: `tests/settings_panel_test.lua` (target `Settings.3a22c8.lua`; the test defines a mock `Global` whose `call(name, params)` dispatches to a small fake settings store)

**Interfaces:**
- Consumes: Global `settings_list()`, `settings_set(params)` from Task 2 (via `Global.call`).
- Produces (object functions): `onLoad()` builds the UI; `settings_panel_toggle(player, value, id)` — XML `onClick` handler, `id` is `"setting_<key>"`; `settings_panel_refresh()` redraws.
- UI: style of `src/objects/super_swapper.xml` (same `Panel` scale `0.144,0.357`, position `0,0,-51`, black background, white title "Settings" font 56); one row per setting: label text + button `id="setting_<key>"` with text `ON` (colour `#31b32b`) or `OFF` (colour `#606060`). Panel height = 110 + 110 × rows.

- [ ] **Step 1: Write tests**
  - `panel_builds_row_per_setting`: after `onLoad()`, the XML passed to `self.UI.setXml` contains `id="setting_dice_return"` and `id="setting_flat_out_seconds"` and `Return dice after roll`.
  - `panel_toggle_calls_global_and_redraws`: `settings_panel_toggle({color="Blue"}, nil, "setting_dice_return")` → fake Global received `settings_set{key="dice_return", value=false, color="Blue"}`; button `setting_dice_return` now shows `OFF`.
  - `panel_ignores_unknown_id`: toggling `"setting_nope"` makes no Global call.
- [ ] **Step 2: Run** `node tests/run.js settings_panel` — Expected: FAIL.
- [ ] **Step 3: Implement `src/objects/settings_panel.lua` and the two stubs.**
- [ ] **Step 4: Run** `node tests/run.js` — Expected: all PASS.
- [ ] **Step 5: Commit** `git commit -m "Add Settings panel object"`

---

### Task 4: Dice return after roll

**Files:**
- Create: `src/global/dice_return.lua`
- Modify: `src/global/hotkeys_dice.lua` (`KBS_roll_die`: replace `object.randomize()` with `dice_roll_group({object}, 1, nil)`; `KBS_roll_flat_out`: collect the dice it rolls today, then one `dice_roll_group(flat_out_Dicelist, 2, on_rest)` instead of the two `randomize()` calls; counting and chat messages unchanged)
- Modify: `src/global/main.lua` (require before `hotkeys_dice`)
- Test: `tests/dice_return_test.lua` (target `Global.-1.lua`)

**Interfaces:**
- Consumes: `settings_get("dice_return")` (Task 2).
- Produces: `dice_roll_group(dice: array of objects, times: integer, on_all_rest: function(roll_id, dice) | nil) -> roll_id: integer`. Remembers each die's position, calls `randomize()` `times` times, waits per die (`Wait.condition`, 5 s timeout) for `resting`; when the setting is ON and the die is not `held_by_color`, reads `getValue()`, `setPositionSmooth(saved, false, true)`, `setValue(value)`. Calls `on_all_rest(roll_id, dice)` once every die has rested, timed out or been skipped. `DICE_ROLL_ID` (global integer) increments on every call; later tasks compare it to detect stale rolls.

- [ ] **Step 1: Write tests**
  - `die_returns_to_spot_with_rolled_face`: die at `{1,1.2,2}`; `dice_roll_group({die},1)`; mock `randomize` moves it to `{4,1.2,7}` and sets value 5; `run_waits(1)` → `setPositionSmooth` called with `{1,1.2,2}`; `eq(die.getValue(), 5)`.
  - `setting_off_die_stays`: `settings_set{key="dice_return", value=false}` → after rest the die stays at the rolled spot; `on_all_rest` still called once.
  - `held_die_not_moved_group_finishes`: two dice, one gets `held_by_color="Red"` before rest → that die not moved, the other is; `on_all_rest` called once.
  - `timeout_leaves_die`: die never rests; `run_waits(6)` → not moved; `on_all_rest` called.
  - `flat_out_rolls_twice_and_messages_unchanged`: three dice on a tile (mock `Physics.cast` returns a `Tile` hit) incl. one Brake (GM 13); `KBS_roll_flat_out("Red", die, nil, false)` → each die `randomize` count 2; CHAT text `Red rolled 2 [flat out] dice.(+ 1 Brake dice)`.
- [ ] **Step 2: Run** `node tests/run.js dice_return` — Expected: FAIL.
- [ ] **Step 3: Implement `src/global/dice_return.lua` and the two call-site changes.**
- [ ] **Step 4: Run** `node tests/run.js` — Expected: all PASS.
- [ ] **Step 5: Commit** `git commit -m "Return rolled dice to their spots"`
- [ ] **Step 6: In-game check by the user (stop here and ask):** `Ctrl+Alt+S`; place dice on a track, roll one with `i`, then all with `o`; dice end on their spots with the rolled face; switch "Return dice after roll" OFF on the Settings panel and roll again — dice stay where they land.

---

### Task 5: "Take N seconds" button after Flat Out

**Files:**
- Create: `src/global/dice_button.lua` (button near the dice: show/hide/click, removal events)
- Create: `src/global/second_tokens.lua` (split and give Second tokens)
- Modify: `src/global/hotkeys_dice.lua` (`KBS_roll_die`, `KBS_roll_flat_out`, `onScriptingButtonDown`: call `dice_button_hide()` first; Flat Out passes an `on_all_rest` that shows the button)
- Modify: `src/global/track_builder.lua` (`cleanTable`: call `dice_button_hide()`)
- Modify: `src/global/main.lua` (require both modules)
- Test: `tests/flat_out_seconds_test.lua` (target `Global.-1.lua`)

**Interfaces:**
- Consumes: `dice_roll_group`, `DICE_ROLL_ID` (Task 4); `settings_get("flat_out_seconds")` (Task 2).
- Produces:
  - `second_tokens_split(n: integer) -> {five=int, three=int, one=int}` (greedy 5 → 3 → 1).
  - `second_tokens_give(color: string, n: integer) -> boolean` — takes tokens from bags `50bf9b`, `39ccc6`, `e331d0` (`takeObject` to the hand position from `Player[color].getHandTransform()`); returns false and sends `broadcastToColor("You have no hand to take Second tokens into.", color)` when there is no hand.
  - `seconds_count(dice) -> integer` — dice whose `tonumber(getGMNotes())` is 1–12.
  - `dice_button_show(params)` with `params = {label=string, owner=string, dice=array of objects, on_click=function(color)}`; `dice_button_hide()`; click handler global `dice_button_click(obj, color, alt_click)`.
  - Removal: global `onObjectPickUp(color, obj)` hides when `obj.hasTag("Dice")`.

- [ ] **Step 1: Write tests**
  - `split_fewest_tokens`: `second_tokens_split(7)` → `{five=1, three=0, one=2}`; `(9)` → `{five=1, three=1, one=1}`; `(3)` → `{five=0, three=1, one=0}`.
  - `count_excludes_brake_and_boost`: dice GM 1, 7, 10, 13, 16 → `eq(seconds_count(dice), 3)`.
  - `flat_out_shows_colored_button_above_top_die`: Red rolls `o` with dice at z = 2 and z = 6; `run_waits(1)` → exactly one surface button, label `Take 2 seconds`, `color` = `Color.fromString("Red")`, position z > 6, y = surface Y + 1.1.
  - `only_roller_can_click`: `dice_button_click(surface, "Blue", false)` → private CHAT to Blue, button still present; `dice_button_click(surface, "Red", false)` → tokens taken (one 1 s bag `takeObject` ×2), CHAT `Red took 2 seconds.`, button removed.
  - `button_hidden_on_dice_pickup_keypad_roll_clean`: four cases — `onObjectPickUp("Red", die)`, `onScriptingButtonDown(1, "Red")`, `KBS_roll_die(...)`, `cleanTable()` — each leaves no seconds button.
  - `flat_out_stale_roll_shows_no_button`: Red rolls `o`, Blue rolls `o` before `run_waits` → after `run_waits(1)` exactly one button, owner Blue.
  - `seconds_setting_off_after_roll_no_button`: roll, then `settings_set{key="flat_out_seconds", value=false}`, `run_waits(1)` → no button.
  - `seconds_give_without_hand_messages_player`: `MOCK_NO_HAND = {Black=true}`; Black rolls and clicks → no `takeObject`, private message, no error.
  - `zero_seconds_no_button`: only Brake/Boost dice rolled → no button.
- [ ] **Step 2: Run** `node tests/run.js flat_out_seconds` — Expected: FAIL.
- [ ] **Step 3: Implement `second_tokens.lua`, `dice_button.lua` and the call-site changes.** The button is created on surface `c86088` with `positionToLocal`, `rotation {0,0,180}` and `function_owner = Global` (same as the rate reminder); show only if the roll's `roll_id == DICE_ROLL_ID` and the setting is ON at rest time.
- [ ] **Step 4: Run** `node tests/run.js` — Expected: all PASS.
- [ ] **Step 5: Commit** `git commit -m "Add Take N seconds button after Flat Out"`
- [ ] **Step 6: In-game check by the user:** roll `o` with Gear + Brake dice → coloured button above the top die with the right N; another colour clicking gets a message; roller clicking gets the tokens in hand; touching a die removes the button; turning the setting OFF hides future buttons.

---

### Task 6: Wrap-up

**Files:**
- Modify: `README.md` (new modules in the structure list)
- Create: `workshop/updates/<publish-date>_settings-and-dice.txt` — written with the user when the update is published (not now).

- [ ] **Step 1: Run** `node tests/run.js` — Expected: all PASS.
- [ ] **Step 2: Update README structure list; commit** `git commit -m "Document new modules"`

---

## After this plan (separate step, agreed with the user)

Code cleanup without behaviour change, planned separately once these features are checked in game:
temporary globals → `local` (`bag`, `tile`, `pos`, `deck_obj`, `color`, ...), `scandebug = true`,
the never-true `found` check, empty `onPlayerConnect`, inactive `DeleteMonsters` buttons in the
table surface XML, style consistency (`onload`/`onLoad`, quotes, indentation).
