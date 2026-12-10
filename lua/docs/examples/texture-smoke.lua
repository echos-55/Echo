local texture, error_message = echo.draw.load_texture("ct.png")
echo.storage.set("texture_loaded", texture ~= nil)
echo.storage.set("texture_error", error_message)

echo.events.on("frame", function()
    if texture then
        echo.draw.image(texture, 20, 20, 48, 48, 255, 255, 255, 255)
    end
end)
