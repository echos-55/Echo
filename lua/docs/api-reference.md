# API reference 1.0

## Core

- `echo.api.major`, `echo.api.minor`
- `echo.api.script_dir` — absolute directory of the active package
- `echo.api.data_dir` — absolute private writable data directory of the active package
- `echo.log(text)`
- `echo.events.on(name, callback) -> token`
- `echo.events.off(name [, token]) -> bool`

## Game

- `echo.game.snapshot()`
- `echo.game.radar_snapshot()`
- `echo.game.world_to_screen(vec3)`
- `echo.game.trace_ray(start, finish)`
- `echo.game.bomb_damage(position [, site, eye_angles, ducked])`
- `echo.game.predict_grenade(origin, velocity, kind [, remaining_lifetime])`
- `echo.game.radar_overview(map_name)`
- `echo.game.penetration_damage(start, finish [, target_handle])`

## Config and storage

- `echo.config.get(path)`
- `echo.config.set(path, value)`
- `echo.config.patch(table)`
- `echo.config.snapshot()`
- `echo.config.schema()`
- `echo.storage.get/set/remove(key [, value])`

## UI

- `echo.ui.text(id, label, value)`
- `echo.ui.button(id, label [, action_text])`
- `echo.ui.toggle(id, label, default)`
- `echo.ui.slider(id, label, default, min, max, step)`
- `echo.ui.select(id, label, options, default_index)`
- `echo.ui.input(id, label, default_text)`
- `echo.ui.color(id, label, {r,g,b,a})`
- `echo.ui.keybind(id, label, default_vk)`
- `echo.ui.separator(id, label)`
- `echo.ui.get(id)`, `echo.ui.consume(id)`

## External helpers

- `echo.helpers.start(relative_ps1, args) -> bool [, error]`
- `echo.helpers.copy_text(text) -> bool`

Only the built-in web radar sees `echo.helpers` (see the sandbox section of the README); for every other script
the table is absent. `start` accepts only a `.ps1` file inside the active package directory and returns immediately
after creating the external process.

## Bundled assets

- `echo.assets.weapon_font() -> string`

Возвращает байты того же TTF, который Echo использует для штатных иконок
оружия и гранат. Скрипт может сохранить строку в бинарном режиме и использовать
font в локальном UI/Web UI без системных шрифтов и внешней загрузки.

## Draw

- `line(x1,y1,x2,y2,r,g,b,a[,thickness])`
- `rect/filled_rect(x,y,w,h,r,g,b,a[,thickness])`
- `circle/filled_circle(x,y,radius,r,g,b,a[,thickness])`
- `text(x,y,text,r,g,b,a)`
- `world_line(vec3,vec3,r,g,b,a[,thickness])`
- `world_text(vec3,text,r,g,b,a)`
- `load_texture(relative_path) -> texture_id | nil,error`
- `image(texture_id,x,y,w,h[,r,g,b,a])`
- `panel(x,y,w,h,title[,accent_r,g,b,a])`

## Input

- `is_down(vk)`, `binding(action)`, `key(vk,down)`, `tap(vk)`
- `mouse_move(dx,dy)`, `mouse_button("primary"|"secondary",down)`
