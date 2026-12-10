-- Deliberately exceeds the callback execution budget.
echo.events.on("tick", function()
    while true do end
end)
