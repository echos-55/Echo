# Input API

```lua
echo.input.is_down(0x20)
local jump = echo.input.binding("jump")
echo.input.key(0x20, true)
echo.input.key(0x20, false)
echo.input.tap(0x20)
echo.input.mouse_move(4, -2)
echo.input.mouse_button("primary", true)
echo.input.mouse_button("primary", false)
```

Имена binding: `forward`, `back`, `left`, `right`, `walk`, `duck`, `jump`,
`attack`, `attack2`.

Ввод доходит только до CS2. Нажатие, tap, движение мыши и клик отклоняются, если
открыто меню, игра не принимает ввод, набирается строка чата или окно CS2 не на
переднем плане в этот момент; для клика курсор ещё должен быть над окном игры.
`is_down` возвращает `false`, пока на переднем плане другая программа. Скрипт
может нажимать буквы, цифры, F1-F12, Space, Tab, Shift, Ctrl, стрелки, цифровой
блок и знаки препинания; Windows, Alt, Escape, Enter, клавиша консоли, клавиши
приложений, браузера и медиа и клавиши меню и выхода Echo запрещены. Runtime
отслеживает ownership каждого скрипта и гарантированно отпускает его состояния при
остановке.
