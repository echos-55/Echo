-- This file is also used by the repository's manual runtime smoke test.
assert(echo.api.major == 1)
assert(debug == nil)

echo.ui.toggle("enabled", "Smoke overlay", true)
echo.ui.slider("x", "X", 30, 0, 400, 1)
echo.ui.select("style", "Style", {"Text", "Circle"}, 0)
echo.ui.input("label", "Label", "Lua smoke")
echo.ui.color("accent", "Accent", {r=120, g=200, b=255, a=255})
echo.ui.keybind("key", "Test key", 0)
echo.ui.separator("test_section", "Runtime test")
echo.ui.button("reset", "Reset counter")

local unused = echo.events.on("unused_test_event", function() end)
assert(echo.events.off("unused_test_event", unused))
assert(echo.config.schema() ~= nil)

local ticks = echo.storage.get("ticks") or 0

echo.events.on("load", function()
    echo.storage.set("loaded", true)
    echo.storage.set("loads", (echo.storage.get("loads") or 0) + 1)
end)

echo.events.on("tick", function()
    ticks = ticks + 1
    if ticks % 60 == 0 then echo.storage.set("ticks", ticks) end
    if echo.ui.consume("reset") then ticks = 0 end
end)

echo.events.on("frame", function(frame)
    assert(frame.sequence ~= nil)
    if not echo.ui.get("enabled") then return end
    local x = echo.ui.get("x")
    if echo.ui.get("style") == 0 then
        local color = echo.ui.get("accent")
        echo.draw.text(x, 120, echo.ui.get("label") .. ": " .. #frame.players,
            color.r, color.g, color.b, color.a)
    else
        echo.draw.circle(x, 120, 10, 120, 200, 255, 255, 2)
    end
end)
