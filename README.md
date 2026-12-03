# ErinzHub

**Custom Aether UI Library • Built from scratch**

A clean, modern Roblox script hub powered by a custom UI library called **Aether** (not Rayfield).

---

## 🚀 Loadstring

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/NotAmnesia/ErinzHub/main/ErinzHub.lua"))()
```

> **Note:** The repository is currently private.  
> For the loadstring to work for others, either make the repo public or host the files elsewhere.

---

## ✨ Features

### Aether UI Library
- Modern dark theme with purple accent
- Smooth animations & tweens
- Draggable window
- Tabs with sidebar navigation
- Buttons, Toggles, Sliders, Dropdowns
- Notification system
- Clean and lightweight

### ErinzHub Tabs
- **Main** – Quick actions & info
- **Player** – WalkSpeed, JumpPower, Infinite Jump
- **Visuals** – ESP placeholders (ready for expansion)
- **Misc** – Rejoin, Server Hop, Theme selector

---

## 📁 Files

| File          | Description                     |
|---------------|---------------------------------|
| `Aether.lua`  | Custom UI library               |
| `ErinzHub.lua`| Main hub script (loads Aether)  |
| `README.md`   | This file                       |

---

## 🛠️ How to expand

You can easily add more features inside `ErinzHub.lua` using the Aether API:

```lua
local Tab = Window:CreateTab("New Tab")

Tab:CreateSection("My Section")
Tab:CreateButton({ Name = "Click Me", Callback = function() end })
Tab:CreateToggle({ Name = "My Toggle", CurrentValue = false, Callback = function(v) end })
Tab:CreateSlider({ Name = "My Slider", Min = 0, Max = 100, CurrentValue = 50, Callback = function(v) end })
```

---

**ErinzHub × Aether**  
Made with ❤️
