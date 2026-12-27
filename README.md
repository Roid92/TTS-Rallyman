# Rallyman: DIRT — Tabletop Simulator mod

Скрипты мода для Tabletop Simulator. Работа ведётся в VS Code с расширением
[Tabletop Simulator Lua](https://marketplace.visualstudio.com/items?itemName=rolandostar.tabletopsimulator-lua) (rolandostar, v1.1.3).

## Структура

```
src/
  global/                 Global-скрипт, разбитый на модули
    main.lua              точка входа: onLoad, настройки, require остальных модулей
    settings.lua          настройки ON/OFF (список, чтение/запись, сохранение в сейв)
    setup_panel.lua       панель: ввод номера тайла, Clean Table, поле импорта Rekee
    gear_decks.lua        колоды Gear1..Gear6, кнопки Take
    track_builder.lua     cleanTable, GetTile, input_func
    rekee_import.lua      импорт трассы из Rekee.net (input_rekee, loadRekeeTrack)
    hotkeys_dice.lua      хоткеи, кнопки 1-10 (numpad), броски и возврат кубиков
    dice_return.lua       бросок группы кубиков и возврат на исходные места
    table_buttons.lua     кнопки на поверхности стола: создаются при загрузке, потом только прячутся/показываются
    hands.lua             рука 1 / рука 2 игрока, перенос прошлых передач во вторую руку
    auto_time.lua         автообновление времени: раз в секунду сверяет руки, пишет в чат (настройка Auto time update)
    roof_gear.lua         номер текущей передачи на крыше раскрашенных машин на тайлах трассы (тег Painted Car, настройка Gear on roof)
    soft_tires.lua        маркер износа мягкой резины на карточке машины по числу карт передач в обеих руках (настройка Soft tires wear marker)
    dice_button.lua       кнопка на столе над кубиками (одна на всех, кликает только владелец)
    second_tokens.lua     подсчёт секунд Flat Out, выдача жетонов 5/3/1 в руку
    rate_reminder.lua     надпись «оцените мод» в центре стола до первого тайла
    player_boxes.lua      кнопки Update Time (постоянные места на столе над коробками), подсчёт времени по обеим рукам
    stage_times.lua       панель «Times» на экране: времена всех цветов по местам и поле для копирования в таблицу чемпионата
    tile_bags.lua         фильтр мешков тайлов, сортировка
    utils.lua             ray_scan, dashboard_snapsetup, nulfunc
    ui.xml                XML UI Global (кнопка и панель «Times»)
  objects/                скрипты объектов
    tile_bags/            мешки тайлов (Core, 110%, RX, Copilot, The Climb)
    track_presets/        доски с готовыми трассами (Rally 1/7, The Climb, Auto Tour, ISGOYTRA)
    wrc_stage_selector.lua   Mini-WRC Stage Selector by Roid
    settings_panel.lua       панель настроек (объект Settings), строит UI по списку из Global
    super_swapper.lua/.xml, table_surface.lua/.xml, damage_tokens.lua
  lib/                    общий код для объектов
  data/                   данные (трассы WRC в формате Rekee)
tts-stubs/                заглушки для временной папки расширения (имя файла = объект в игре)
save/                     копия сейва игры (.json), см. ниже
workshop/                 тексты для Steam Workshop: описание и заметки к обновлениям
```

## Как это работает

Расширение отправляет в игру только файлы из своей временной папки
(`%TEMP%\TabletopSimulator\Tabletop Simulator Lua`). В ней лежат однострочные заглушки
вида `require("src/global/main")`. При **Save And Play** (`Ctrl+Alt+S`) расширение
склеивает заглушку со всеми `require`-модулями из этого репозитория и отправляет в TTS.
При **Get Lua Scripts** (`Ctrl+Alt+L`) склейка разбирается обратно, и в temp снова
оказывается заглушка.

`require` ищется (по порядку): `~/Documents/Tabletop Simulator`, пути из настройки
`TTSLua.includeOtherFilesPaths`, папки, открытые в workspace VS Code. Поэтому
**папка репозитория должна быть открыта в workspace**, а имена модулей начинаются с `src/`.

XML подключается так: `<Include src="src/objects/super_swapper.xml"/>`.

Надёжнее всего прописать путь к **корню репозитория** (папке, где лежат `src/` и `README.md`)
в настройках VS Code — тогда поиск не зависит от того, как открыт workspace:

```json
"TTSLua.includeOtherFilesPaths": ["D:\\path\\to\\TTS-Rallyman"]
```

Если путь указывает выше или ниже корня, сборка падает с `Could not resolve module 'src/...'`
/ `Could not catalog <Include />`, расширение всё равно отправляет в игру несклеенные заглушки,
и в TTS появляются ошибки `attempt to call a nil value` в строке 1 каждого скрипта.

## Первичная настройка

1. В TTS открыть мод. В VS Code: File → Open Folder → этот репозиторий.
2. `Ctrl+Alt+L` — во workspace появится папка `Tabletop Simulator Lua`.
3. Скопировать содержимое `tts-stubs/` во временную папку с заменой файлов.
4. File → Save Workspace As… — чтобы репозиторий и temp-папка открывались вместе.
5. `Ctrl+Alt+S`, затем сохранить игру в TTS и скопировать сейв в `save/`.

Правки делаются только в `src/`. Если в игре появляется новый объект со скриптом —
создать модуль в `src/objects/`, а в temp-файле объекта написать заглушку
(и добавить её в `tts-stubs/`).

## Тесты

Код мода можно проверить без TTS: тесты запускают склеенные скрипты в Lua-машине
[fengari](https://github.com/fengari-lua/fengari) с имитацией TTS API (`tests/tts_mock.lua`).

```
cd tests
pnpm install
pnpm test            # все тесты
node run.js settings # только файлы, в имени которых есть "settings"
```

Каждый файл `tests/*_test.lua` начинается со строки `-- target: <файл из tts-stubs>` —
этот скрипт склеивается так же, как при Save & Play, и тест вызывает его функции.
