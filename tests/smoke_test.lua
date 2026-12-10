-- target: Global.-1.lua

test("global_onload_runs", function()
    mock_table_setup()
    onLoad("")
    local banner = false
    for _, m in ipairs(CHAT) do
        if m.text:find("Rallyman: DIRT", 1, true) then banner = true end
    end
    ok(banner, "banner printed on load")
end)
