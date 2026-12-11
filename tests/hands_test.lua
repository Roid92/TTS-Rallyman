-- target: Global.-1.lua
-- Hand 1 (current gear, SISU, Spare Tire, Second tokens) and hand 2 (earlier gear cards).

local T

local function setup()
    T = mock_table_setup()
    onLoad("")
    CHAT = {}
end

local function gear(tag, face_down)
    return mock_object({type = "Card", tags = {tag}, is_face_down = face_down})
end

-- A Gear3 deck under the Take button whose top card is `card`.
local function gear3_deck(card)
    local deck = mock_object({type = "Deck", tags = {"Gear3"}, contents = {{guid = card.guid}}})
    MOCK_CAST = function() return {{hit_object = deck}} end
    return deck
end

local function moved_to(o)
    local list = calls(o, "setPosition")
    return list[#list] and list[#list][1]
end

test("hands_sorted_by_distance_not_index", function()
    setup()
    MOCK_SECOND_HAND.Red = true
    MOCK_HAND_ORDER_SWAPPED.Red = true
    local h = player_hands("Red")
    eq(h.first.position.z, -37)
    eq(h.first.index, 2)
    eq(h.second.position.z, -43)
    eq(h.second.index, 1)
end)

test("take_gear_moves_previous_gear", function()
    setup()
    MOCK_SECOND_HAND.Red = true
    local old = gear("Gear2", false)
    local sisu = mock_object({type = "Tile", name = "SISU"})
    local tire = mock_object({type = "Card", tags = {"Spare Tire Card"}, is_face_down = false})
    MOCK_HANDS.Red = {old, sisu, tire}
    local new_card = mock_object({type = "Card", tags = {"Gear3"}})
    local deck = gear3_deck(new_card)
    deck_take_card(T.surface, "Red", false, "Gear3")
    local p = moved_to(old)
    ok(p, "old gear moved")
    eq(p.z, -43); ok(math.abs(p.x - (-38.8 + 6.5)) < 1e-6, "right edge of hand 2")
    eq(moved_to(sisu), nil, "SISU stays")
    eq(moved_to(tire), nil, "unused tire stays")
    eq(#calls(deck, "takeObject"), 0, "never flown across the table (other hands catch it)")
    local d = calls(deck, "deal")
    eq(#d, 1); eq(d[1][1], 1); eq(d[1][2], "Red"); eq(d[1][3], 1)
    run_waits(1)
    ok(#calls(new_card, "setRotation") > 0, "dealt card turned as before")
    eq(last_chat().text, "Red took a Gear3 card.")
end)

test("take_gear_refuses_two_gears", function()
    setup()
    MOCK_SECOND_HAND.Red = true
    MOCK_HANDS.Red = {gear("Gear2", false), gear("Gear4", true)}
    local deck = gear3_deck(mock_object({type = "Card", tags = {"Gear3"}}))
    deck_take_card(T.surface, "Red", false, "Gear3")
    eq(#calls(deck, "deal"), 0)
    eq(last_chat().text, "Red: You have 2 Gear cards in your current hand. Keep only the current one there (move the others to your second hand), then take a new card.")
    eq(last_chat().to, nil, "to all players")
end)

test("used_spare_tire_moves", function()
    setup()
    MOCK_SECOND_HAND.Red = true
    local old = gear("Gear1", false)
    local tire = mock_object({type = "Card", tags = {"Spare Tire Card"}, is_face_down = true})
    MOCK_HANDS.Red = {old, tire}
    local deck = gear3_deck(mock_object({type = "Card", tags = {"Gear3"}}))
    deck_take_card(T.surface, "Red", false, "Gear3")
    eq(moved_to(old).z, -43); eq(moved_to(tire).z, -43)
    ok(moved_to(tire).x > moved_to(old).x, "kept in order, later one further right")
    ok(moved_to(tire).x <= -38.8 + 7.5 - 0.4, "inside the own zone")
    eq(#calls(deck, "deal"), 1)
end)

test("moved_cards_keep_side", function()
    setup()
    MOCK_SECOND_HAND.Red = true
    local old = gear("Gear1", true)
    local tire = mock_object({type = "Card", tags = {"Spare Tire Card"}, is_face_down = true})
    MOCK_HANDS.Red = {old, tire}
    gear3_deck(mock_object({type = "Card", tags = {"Gear3"}}))
    deck_take_card(T.surface, "Red", false, "Gear3")
    eq(#calls(old, "setRotation"), 0)
    eq(#calls(tire, "setRotation"), 0)
end)

test("moved_card_stays_in_own_zone", function()
    setup()
    local xs = {-38.8, -23.4, -7.9, 7.4, 22.8, 38.1}
    for i, color in ipairs({"Red", "Yellow", "Blue", "Green", "Orange", "Purple"}) do
        MOCK_SECOND_HAND[color] = true
        local x = hand_right_edge_x(player_hands(color).second)
        ok(x < xs[i] + 7.5, color .. " inside own zone")
        if xs[i + 1] then ok(x < xs[i + 1] - 7.5 - 0.4, color .. " clear of the neighbour") end
    end
end)

test("take_gear_without_second_hand_as_before", function()
    setup()
    local old = gear("Gear2", false)
    MOCK_HANDS.Red = {old, gear("Gear5", false)}
    local deck = gear3_deck(mock_object({type = "Card", tags = {"Gear3"}}))
    deck_take_card(T.surface, "Red", false, "Gear3")
    eq(moved_to(old), nil, "nothing moved")
    eq(#calls(deck, "deal"), 1, "no 2-gear check without hand 2")
    run_waits(1)
    eq(last_chat().text, "Red took a Gear3 card.")
end)

test("update_time_counts_both_hands", function()
    mock_reset()
    T = mock_table_setup()
    mock_object({name = "Red box", tags = {"Box", "Red"}, position = {-40.2, 0.9, -27.5}})
    onLoad("")
    MOCK_SECOND_HAND.Red = true
    MOCK_HANDS.Red = {gear("Gear1", true)}
    MOCK_HANDS2.Red = {gear("Gear6", true)}
    box_update_time_Red(T.surface, "Red", false)
    eq(last_chat().text, "Red updated Red's time: 1:00")
end)

test("seconds_dealt_to_first_hand", function()
    setup()
    MOCK_SECOND_HAND.Green = true
    MOCK_HAND_ORDER_SWAPPED.Green = true
    second_tokens_give("Green", 6)
    eq(calls(T.five, "deal")[1][3], 2)
    eq(calls(T.one, "deal")[1][3], 2)
end)

test("two_quick_takes_each_card_turned", function()
    -- two clicks on the same deck before TTS updates the deck contents
    setup()
    local a = mock_object({type = "Card", tags = {"Gear3"}})
    local b = mock_object({type = "Card", tags = {"Gear3"}})
    local deck = mock_object({type = "Deck", tags = {"Gear3"}, contents = {{guid = a.guid}, {guid = b.guid}}})
    MOCK_CAST = function() return {{hit_object = deck}} end
    deck_take_card(T.surface, "Red", true, "Gear3")   -- Loss of Control
    deck_take_card(T.surface, "Blue", false, "Gear3")
    run_waits(4)
    local texts = {}
    for _, m in ipairs(CHAT) do texts[#texts + 1] = m.text end
    local all = table.concat(texts, "|")
    ok(all:find("Red took a Gear3 card. (LOC)", 1, true), "Red's card announced")
    ok(all:find("Blue took a Gear3 card.", 1, true), "Blue's card announced")
    ok(not all:find("did not arrive", 1, true), "no lost card")
    local turned = 0
    for _, o in ipairs(MOCK_OBJECTS) do
        if o.hasTag("Gear3") and o.type == "Card" and #calls(o, "setRotation") > 0 then
            eq(#calls(o, "setRotation"), 1, "each card turned once")
            turned = turned + 1
        end
    end
    eq(turned, 2, "both taken cards turned")
end)

test("dealt_to_first_hand_index", function()
    -- TTS hand index 2 is hand 1 here: the card must be dealt to index 2
    setup()
    MOCK_SECOND_HAND.Red = true
    MOCK_HAND_ORDER_SWAPPED.Red = true
    local deck = gear3_deck(mock_object({type = "Card", tags = {"Gear3"}}))
    deck_take_card(T.surface, "Red", false, "Gear3")
    eq(calls(deck, "deal")[1][3], 2)
end)

test("quick_second_take_waits_for_cards", function()
    setup()
    MOCK_SECOND_HAND.Red = true
    local old = gear("Gear2", false)
    MOCK_HANDS.Red = {old}
    local c1 = mock_object({type = "Card", tags = {"Gear3"}})
    local c2 = mock_object({type = "Card", tags = {"Gear3"}})
    local deck = mock_object({type = "Deck", tags = {"Gear3"}, contents = {{guid = c1.guid}, {guid = c2.guid}}})
    MOCK_CAST = function() return {{hit_object = deck}} end

    deck_take_card(T.surface, "Red", false, "Gear3")
    run_waits(0.1)
    deck_take_card(T.surface, "Red", false, "Gear3")      -- cards still moving
    eq(#calls(deck, "deal"), 1, "second click refused")
    eq(last_chat().text, "Wait: your previous Gear card is still on its way.")
    eq(last_chat().to, "Red")

    deck_take_card(T.surface, "Blue", false, "Gear3")     -- other players are not blocked
    eq(#calls(deck, "deal"), 2)

    -- TTS finishes: the old card is in hand 2, the new one in hand 1
    MOCK_HANDS.Red = {c1}
    MOCK_HANDS2.Red = {old}
    run_waits(0.2)
    deck.contents = {{guid = mock_object({type = "Card", tags = {"Gear3"}}).guid}}
    deck_take_card(T.surface, "Red", false, "Gear3")
    eq(#calls(deck, "deal"), 3, "allowed again once the cards arrived")
end)

test("take_lock_released_after_timeout", function()
    setup()
    MOCK_SECOND_HAND.Red = true
    MOCK_HANDS.Red = {gear("Gear2", false)}      -- never updates in this test
    local deck = gear3_deck(mock_object({type = "Card", tags = {"Gear3"}}))
    deck_take_card(T.surface, "Red", false, "Gear3")
    run_waits(3.5)
    deck.contents = {{guid = mock_object({type = "Card", tags = {"Gear3"}}).guid}}
    MOCK_HANDS.Red = {}
    deck_take_card(T.surface, "Red", false, "Gear3")
    eq(#calls(deck, "deal"), 2, "unlocked after 3 s even if TTS never reports the move")
end)
