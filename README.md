# V-Client Menu

Open-source mod menu UI framework for **Blockman GO** (Lord Engine / CEGUI, Lua 5.3).

Single file, zero dependencies, no game logic inside — it is a **UI layer**: window manager, tabs, toggles, sliders, cycles, color picker, 7 themes, toast notifications, rounded-box / gradient / icon drawing helpers. You wire your own features to the state table.

```
VClientMenu.lua   -- the whole thing (2.1k lines, MIT)
```

## Features

- Floating draggable icon → opens the panel
- 5 sidebar tabs with subtabs: **Main · Combat · Player · World · Settings**
- Widgets: toggle, button, slider, cycle, color picker, key bind, text input
- 7 pixel-measured themes + configurable text color, opacity, border, text scale
- Toast popups, brand logo, wing preview, checkmark / chevron / micro-icon vector drawing
- Everything guarded with `pcall` — a missing engine call never kills the menu
- Auto-init on load (`LuaTimer:scheduleTimer`, 250 ms)

## Usage

**Roblox-style one-liner** (works in executors that provide `game:HttpGet` / `HttpGet`):

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mimimi123no/VClientMenu/main/VClientMenu.lua"))()
```

Mirror if raw.githubusercontent.com is blocked:

```lua
loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/mimimi123no/VClientMenu@main/VClientMenu.lua"))()
```

**No `HttpGet` in your executor?** Download the raw file and run the text yourself, or paste the file contents straight into your injector. The script is self-contained — no `require`, no external assets.

## API

```lua
VC.S                      -- global state: toggles / sliders / cycles tables
VC.THEMES                 -- theme list, index = state.themeIdx
VC.ShowToast(text)        -- bottom-center popup
VC.SIDEBAR_GROUPS         -- tab schema
VC.TAB_CONTENT            -- page/widget schema (add your own widgets here)
VClient_EnsureUI(true)    -- rebuild icon + panel (also exported as _G.EnsureMenuUI)
```

Read a toggle: `if VC.S.toggles.KillAura then ... end`
Read a slider: `local fps = VC.S.sliders.MaxFPS`

The toggles in `TAB_CONTENT` are **UI state only**. Nothing in this file touches
`LocalPlayer`, movement speed, hitboxes or networking — implement that in your own
script and read `VC.S` from a timer loop.

## Engine notes

Written against the CEGUI layer of Lord Engine:

- Windows are created with `GUIManager:createGUIWindow(GUIType.*, name)` and positioned in absolute pixels via `SetXPosition({0, x})` / `SetWidth({0, w})`.
- Touch events resolve through `GUIEvent.TouchDown / TouchMove / TouchUp / TouchCancel` with string fallbacks (`WindowTouchDown`, …) so it survives event-name drift between builds.
- Screen size is read from `GUISystem.Instance():GetRootWindow():GetPixelSize()`, falling back to `GUIManager:getMainControl()` and then 1280×720.
- `pcall` everywhere: the C++ binding throws on unknown keys instead of returning `nil`, so probing must be wrapped.

## Quick start (Tiếng Việt)

Dán 1 dòng vào executor có `HttpGet` là menu tự dựng sau 250 ms:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mimimi123no/VClientMenu/main/VClientMenu.lua"))()
```

Script chỉ là **giao diện** — bật/tắt công tắc chỉ đổi state, chưa có logic bay/speed/aura. Muốn thêm tính năng thì đọc `VC.S.toggles.*` trong vòng lặp riêng của bạn.

## License

MIT — xem [LICENSE](LICENSE). Dùng, sửa, bán, fork thoải mái, giữ nguyên copyright.
