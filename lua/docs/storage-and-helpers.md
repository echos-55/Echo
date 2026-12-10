# Storage и modules

```lua
local count = echo.storage.get("count") or 0
echo.storage.set("count", count + 1)
echo.storage.remove("count")
```

Данные атомарно сохраняются в `%TEMP%\echo\lua\data\<script-id>\store.json`:
до 1024 ключей и 1 MiB всего; `set` возвращает `false`, если значение не помещается.

`require` ищет `.lua`-модули сначала в директории активного пакета, затем в общей
`lua/modules`. Это позволяет нескольким скриптам использовать общие модули без
копирования исходников.
