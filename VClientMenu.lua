-- ============================================================================
-- V-Client Mod Menu UI (Open Source - Single File Edition)
-- Blockman GO / Lord Engine CEGUI (Lua 5.3)
-- ============================================================================

_G.VC = _G.VC or {}
-- 1. CORE ENGINE HELPERS (VERIFIED LORD ENGINE CEGUI APIS)
-- ============================================================================
local function EvName(key, fallback)
    local v = nil
    pcall(function() if GUIEvent then v = GUIEvent[key] end end)
    if v == nil then v = fallback end
    return v
end
local EV_DOWN   = EvName('TouchDown',   'WindowTouchDown')
local EV_MOVE   = EvName('TouchMove',   'WindowTouchMove')
local EV_UP     = EvName('TouchUp',     'WindowTouchUp')
local EV_CANCEL = EvName('TouchCancel', 'WindowTouchCancel')

local function GetUIRoot()
    local root = nil
    pcall(function()
        if GUISystem and GUISystem.Instance then
            root = GUISystem.Instance():GetRootWindow()
        end
    end)
    if not root then
        pcall(function()
            if GUIManager and GUIManager.getMainControl then
                root = GUIManager:getMainControl()
            end
        end)
    end
    return root
end

local function GetScreenSize()
    local sw, sh = 1280, 720
    pcall(function()
        local r = GetUIRoot()
        if r and r.GetPixelSize then
            local sz = r:GetPixelSize()
            if sz and sz.x and sz.y and sz.x > 0 and sz.y > 0 then
                sw, sh = sz.x, sz.y
            end
        end
    end)
    return sw, sh
end

local function DestroyWin(w)
    if not w then return end
    pcall(function()
        local p = w:GetParent()
        if p and p.RemoveChildWindow then p:RemoveChildWindow(w) end
    end)
    pcall(function()
        if GUIManager and GUIManager.destroyGUIWindow then
            GUIManager:destroyGUIWindow(w)
        end
    end)
end

local _uid = 0
local function NextName(prefix)
    _uid = _uid + 1
    return (prefix or 'VC_') .. tostring(_uid)
end

local function CreateBox(parent, x, y, w, h, bg, name)
    local win = nil
    pcall(function()
        win = GUIManager:createGUIWindow(GUIType.StaticText, name or NextName('VCB_'))
        win:SetHorizontalAlignment(HorizontalAlignment.Left)
        win:SetVerticalAlignment(VerticalAlignment.Top)
        win:SetXPosition({ 0, x or 0 })
        win:SetYPosition({ 0, y or 0 })
        win:SetWidth({ 0, w or 10 })
        win:SetHeight({ 0, h or 10 })
        win:SetBackgroundColor(bg or { 0, 0, 0, 0 })
        win:SetText('')
        win:SetTouchable(false)
        if parent and parent.AddChildWindow then
            parent:AddChildWindow(win)
        end
    end)
    return win
end

local function CreateLabel(parent, x, y, w, h, text, color, scale, hAlign, vAlign, name)
    local lbl = CreateBox(parent, x, y, w, h, { 0, 0, 0, 0 }, name or NextName('VCL_'))
    if not lbl then return nil end
    pcall(function()
        lbl:SetText(text or '')
        lbl:SetTextColor(color or { 1, 1, 1, 1 })
        lbl:SetTextScale(scale or 0.85)
        lbl:SetTextHorzAlign(hAlign or HorizontalAlignment.Left)
        lbl:SetTextVertAlign(vAlign or VerticalAlignment.Center)
    end)
    return lbl
end

local function C(hex, a)
    hex = hex:gsub('#', '')
    local r = tonumber(hex:sub(1, 2), 16) or 0
    local g = tonumber(hex:sub(3, 4), 16) or 0
    local b = tonumber(hex:sub(5, 6), 16) or 0
    return { r / 255, g / 255, b / 255, a or 1 }
end

local function LerpCol(c1, c2, t, a)
    return {
        c1[1] + (c2[1] - c1[1]) * t,
        c1[2] + (c2[2] - c1[2]) * t,
        c1[3] + (c2[3] - c1[3]) * t,
        a or 1
    }
end

local function HSVtoRGB(h, s, v)
    h = (h % 1 + 1) % 1
    local i = math.floor(h * 6)
    local f = h * 6 - i
    local p = v * (1 - s)
    local q = v * (1 - f * s)
    local t = v * (1 - (1 - f) * s)
    local m = i % 6
    if m == 0 then return v, t, p
    elseif m == 1 then return q, v, p
    elseif m == 2 then return p, v, t
    elseif m == 3 then return p, q, v
    elseif m == 4 then return t, p, v
    else return v, p, q end
end

local function RGBtoHex(r, g, b)
    local ri = math.max(0, math.min(255, math.floor(r * 255 + 0.5)))
    local gi = math.max(0, math.min(255, math.floor(g * 255 + 0.5)))
    local bi = math.max(0, math.min(255, math.floor(b * 255 + 0.5)))
    return string.format('#%02X%02X%02X', ri, gi, bi)
end

-- ============================================================================
-- 2. EXACT 7 THEMES (MEASURED PIXEL-FOR-PIXEL FROM VIDEO 2)
-- ============================================================================
local THEMES = {
    {
        name = 'Red', logo = 'V',
        border = C('#8B1218'), glow = C('#C30B1A', 0.35),
        sidebar = C('#060005'), sidebarBot = C('#0B0007'),
        topbar = C('#3B080F'), topbarGrad = C('#1C0307'),
        content = C('#0D0B0E'), card = C('#09080B'), cardBdr = C('#221E25'),
        accent = C('#C30B1A'), accentHi = C('#E61626'), accentDark = C('#6E0610'),
        btn = C('#16151E'), btnBdr = C('#282633'),
    },
    {
        name = 'GTA 6', logo = 'VI',
        border = C('#8E2650'), glow = C('#E0407B', 0.38),
        sidebar = C('#1D0524'), sidebarBot = C('#330C2E'),
        topbar = C('#12041D'), topbarGrad = C('#2A0826'),
        content = C('#0B0712'), card = C('#08090B'), cardBdr = C('#2D1833'),
        accent = C('#C92A63'), accentHi = C('#F06A4B'), accentDark = C('#7A1A48'),
        btn = C('#15141F'), btnBdr = C('#32203A'),
    },
    {
        name = 'Ocean', logo = 'V',
        border = C('#164A82'), glow = C('#0B6FE0', 0.35),
        sidebar = C('#010308'), sidebarBot = C('#030814'),
        topbar = C('#0A233D'), topbarGrad = C('#051224'),
        content = C('#0A0C10'), card = C('#08090C'), cardBdr = C('#1A2636'),
        accent = C('#0B5FBE'), accentHi = C('#1E82F0'), accentDark = C('#07366E'),
        btn = C('#151720'), btnBdr = C('#232C3B'),
    },
    {
        name = 'Emerald', logo = 'V',
        border = C('#19783C'), glow = C('#0BBE5D', 0.35),
        sidebar = C('#010402'), sidebarBot = C('#020C06'),
        topbar = C('#0B3A20'), topbarGrad = C('#051E10'),
        content = C('#0A0D0B'), card = C('#080A09'), cardBdr = C('#182E22'),
        accent = C('#0BBE5D'), accentHi = C('#1CE076'), accentDark = C('#086E37'),
        btn = C('#151918'), btnBdr = C('#213029'),
    },
    {
        name = 'Purple', logo = 'V',
        border = C('#4E1A80'), glow = C('#8414E6', 0.35),
        sidebar = C('#030007'), sidebarBot = C('#0A0214'),
        topbar = C('#26083D'), topbarGrad = C('#130322'),
        content = C('#0C0A10'), card = C('#08080C'), cardBdr = C('#261A36'),
        accent = C('#710BC7'), accentHi = C('#9628F0'), accentDark = C('#430678'),
        btn = C('#16141F'), btnBdr = C('#2B223B'),
    },
    {
        name = 'Gold', logo = 'V',
        border = C('#856516'), glow = C('#D69C18', 0.35),
        sidebar = C('#040300'), sidebarBot = C('#0D0902'),
        topbar = C('#3D290A'), topbarGrad = C('#1F1404'),
        content = C('#0D0C0A'), card = C('#090807'), cardBdr = C('#2E2618'),
        accent = C('#C28B14'), accentHi = C('#E6AC24'), accentDark = C('#73510A'),
        btn = C('#191714'), btnBdr = C('#302A1E'),
    },
    {
        name = 'Sakura', logo = 'V',
        border = C('#7A124E'), glow = C('#D6106B', 0.35),
        sidebar = C('#080007'), sidebarBot = C('#140210'),
        topbar = C('#3C0925'), topbarGrad = C('#1F0413'),
        content = C('#0E0A0D'), card = C('#09080B'), cardBdr = C('#301928'),
        accent = C('#B40451'), accentHi = C('#E01972'), accentDark = C('#6B0330'),
        btn = C('#18141B'), btnBdr = C('#30212D'),
    },
}

local TEXT_COLORS = {
    { name = 'White', col = C('#FFFFFF') },
    { name = 'Soft',  col = C('#D6D8E0') },
    { name = 'Mint',  col = C('#A8F5D0') },
    { name = 'Cyan',  col = C('#A6E8FF') },
    { name = 'Gold',  col = C('#FFE299') },
    { name = 'Rose',  col = C('#FFB3CF') },
}

-- ============================================================================
-- 3. GLOBAL MENU STATE (ALL TOGGLES, SLIDERS, CYCLES, PICKER, SKINS)
-- ============================================================================
VClient_State = VClient_State or {
    open = false,
    themeIdx = 1,
    activeTab = 'Main',
    activeSub = {},
    toggles = {
        Overlay = true,
        ShowIcon = true,
        LeftPanel = true,
        RightPanel = true,
        NoLag = false,
        UnlockFPS = false,
    },
    sliders = {
        MaxFPS = 120,
        RenderDist = 8,
        Opacity = 100,
        Border = 3,
        TextScale = 100,
        IconSize = 64,
        IconAlpha = 100,
        PanelAlpha = 100,
        HitboxSize = 2,
        ReachDist = 5,
        FlySpeed = 3,
        JumpHeight = 3,
        XRayAlpha = 60,
        GiveAmount = 16,
    },
    cycles = {
        WorldTime = 1,
        TextColor = 1,
        Align = 1,
        NameColor = 1,
        VIPTag = 1,
        Actor = 1,
    },
    skinCat = 'Wings',
    activeWing = nil,
    chatH = 0.90,
    chatS = 0.55,
    chatV = 1.0,
    chatA = 1.0,
    panelX = nil,
    panelY = nil,
    iconX = 16,
    iconY = 168,
}

local S = VClient_State
local function CurTheme() return THEMES[S.themeIdx] or THEMES[1] end
local function CurTextCol() return (TEXT_COLORS[S.cycles.TextColor] or TEXT_COLORS[1]).col end
local function TScale(base)
    local mul = (S.sliders.TextScale or 100) / 100
    if S.toggles.BoldTitles then mul = mul * 1.04 end
    return (base or 0.82) * mul
end

-- ============================================================================
-- 4. TOAST NOTIFICATION (CLEAN BOTTOM-CENTER POPUP LIKE VIDEO 1 & 3)
-- ============================================================================
local _toastWin = nil
local _toastSeq = 0
local function ShowToast(msg)
    _toastSeq = _toastSeq + 1
    local mySeq = _toastSeq
    pcall(function()
        if _toastWin then DestroyWin(_toastWin); _toastWin = nil end
        local root = GetUIRoot()
        if not root then return end
        local sw, sh = GetScreenSize()
        local sc = math.min(sw / 1280, sh / 720)
        local tw = math.floor(240 * sc)
        local th = math.floor(28 * sc)
        local thm = CurTheme()
        local box = CreateBox(root, math.floor((sw - tw) / 2), math.floor(sh - 122 * sc), tw, th, { 0.05, 0.04, 0.06, 0.90 }, NextName('VCT_'))
        CreateBox(box, 0, 0, tw, 2, thm.accent)
        CreateBox(box, 0, th - 2, tw, 2, thm.accent)
        CreateLabel(box, 6, 0, tw - 12, th, msg, thm.accentHi, 0.82 * sc, HorizontalAlignment.Center, VerticalAlignment.Center)
        pcall(function() box:SetVisible(true); box:SetLevel(1); box:SetAlwaysOnTop(true) end)
        _toastWin = box
        if LuaTimer and LuaTimer.scheduleTimer then
            LuaTimer:scheduleTimer(function()
                if _toastSeq == mySeq and _toastWin then
                    DestroyWin(_toastWin)
                    _toastWin = nil
                end
            end, 1600, 1)
        end
    end)
end

-- ============================================================================
-- 5. COMPLETE TAB & SUBTAB SCHEMA (100% COVERAGE OF ALL 4 VIDEOS)
-- ============================================================================
local SIDEBAR_GROUPS = {
    {
        header = 'Core',
        tabs = { { id = 'Main', label = 'Main', icon = 'home' } }
    },
    {
        header = 'Combat',
        tabs = { { id = 'Combat', label = 'Combat', icon = 'combat' } }
    },
    {
        header = 'Player',
        tabs = {
            { id = 'Movement',  label = 'Movement',  icon = 'move' },
            { id = 'Survival',  label = 'Survival',  icon = 'shield' },
            { id = 'Character', label = 'Character', icon = 'user' },
        }
    },
    {
        header = 'Render',
        tabs = { { id = 'Visuals', label = 'Visuals', icon = 'eye' } }
    },
    {
        header = 'World',
        tabs = {
            { id = 'Building', label = 'Building', icon = 'home' },
            { id = 'Teleport', label = 'Teleport', icon = 'pin' },
            { id = 'Items',    label = 'Items',    icon = 'bag' },
        }
    },
    {
        header = 'Interface',
        tabs = { { id = 'Settings', label = 'Settings', icon = 'gear' } }
    },
}

local CYCLE_OPTS = {
    WorldTime = { 'Day', 'Sunset', 'Night', 'Noon' },
    TextColor = { 'White', 'Soft', 'Mint', 'Cyan', 'Gold', 'Rose' },
    Align     = { 'Center', 'Left', 'Right' },
    NameColor = { 'White', 'Red', 'Cyan', 'Gold', 'Green', 'Pink' },
    VIPTag    = { 'VIP 1', 'VIP 2', 'VIP 3', 'VIP 4', 'VIP 5', 'MVP' },
    Actor     = { 'Girl', 'Boy' },
}

local TAB_CONTENT = {
    Main = {
        subs = { 'System' },
        pages = {
            System = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'NoLag',       label = 'No Lag' },
                    { type = 'toggle', key = 'UnlockFPS',   label = 'Unlock FPS' },
                    { type = 'toggle', key = 'HidePanel',   label = 'Hide Panel' },
                    { type = 'toggle', key = 'MoveIcon',    label = 'Move Icon' },
                    { type = 'toggle', key = 'Transparent', label = 'Transparent', rebuild = true },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'btn',    label = 'Run File' },
                    { type = 'btn',    label = 'Run Code' },
                    { type = 'btn',    label = 'Scene Edit' },
                    { type = 'btn',    label = 'Reset' },
                    { type = 'btn',    label = 'Re-Enter' },
                    { type = 'btn',    label = 'Exit' },
                    { type = 'slider', key = 'MaxFPS',     label = 'Max FPS',     min = 30, max = 240, step = 5, suffix = '' },
                    { type = 'slider', key = 'RenderDist', label = 'Render Dist', min = 2,  max = 32,  step = 1, suffix = '' },
                }
            }
        }
    },
    Combat = {
        subs = { 'Aura', 'Aim', 'Hitbox', 'Reach', 'Weapons' },
        pages = {
            Aura = {
                leftTitle = 'Players',
                left = {
                    { type = 'toggle', key = 'KillAura', label = 'Kill Aura' },
                    { type = 'toggle', key = 'InfAura',  label = 'Inf Aura' },
                    { type = 'toggle', key = 'AntiAura', label = 'Anti Aura' },
                },
                rightTitle = 'Mobs',
                right = {
                    { type = 'toggle', key = 'MobAura',     label = 'Mob Aura' },
                    { type = 'toggle', key = 'InfMobAura',  label = 'Inf Mob Aura' },
                    { type = 'toggle', key = 'AutoMobKill', label = 'Auto Mob Kill' },
                }
            },
            Aim = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'AimBot',     label = 'AimBot' },
                    { type = 'toggle', key = 'BowAim',     label = 'Bow Aim' },
                    { type = 'toggle', key = 'Collimator', label = 'Collimator' },
                    { type = 'toggle', key = 'AutoClick',  label = 'Auto Click' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'btn',    label = 'Aim Range' },
                    { type = 'toggle', key = 'NoClickCD', label = 'No Click CD' },
                    { type = 'toggle', key = 'SilentAim', label = 'Silent Aim' },
                }
            },
            Hitbox = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'ExpandHitbox', label = 'Expand Hitbox' },
                    { type = 'toggle', key = 'HeadOnly',     label = 'Head Only' },
                    { type = 'toggle', key = 'WallHit',      label = 'Through Walls' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'slider', key = 'HitboxSize', label = 'Hitbox Size', min = 1, max = 10, step = 1, suffix = 'x' },
                    { type = 'btn',    label = 'Reset Hitbox' },
                }
            },
            Reach = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'AttackReach', label = 'Attack Reach' },
                    { type = 'toggle', key = 'BlockReach',  label = 'Block Reach' },
                    { type = 'toggle', key = 'LongArm',     label = 'Long Arm' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'slider', key = 'ReachDist', label = 'Reach Dist', min = 3, max = 16, step = 1, suffix = 'm' },
                    { type = 'btn',    label = 'Reset Reach' },
                }
            },
            Weapons = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'FastBow',      label = 'Fast Bow' },
                    { type = 'toggle', key = 'GunReload',    label = 'Gun Reload' },
                    { type = 'toggle', key = 'BulletReload', label = 'Bullet Reload' },
                    { type = 'toggle', key = 'FastThrow',    label = 'Fast Throw' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'toggle', key = 'NoRecoil',  label = 'No Recoil' },
                    { type = 'toggle', key = 'RapidFire', label = 'Rapid Fire' },
                    { type = 'btn',    label = 'Reset Weapons' },
                }
            },
        }
    },
    Movement = {
        subs = { 'Speed', 'Flight', 'Jump' },
        pages = {
            Speed = {
                leftTitle = 'Speed',
                left = {
                    { type = 'toggle', key = 'Speed',   label = 'Speed' },
                    { type = 'toggle', key = 'SBSpeed', label = 'SB Speed' },
                    { type = 'toggle', key = 'NoClip',  label = 'NoClip' },
                    { type = 'toggle', key = 'Strafe',  label = 'Strafe' },
                },
                rightTitle = 'Options',
                right = {
                    { type = 'btn',    label = 'Set Speed' },
                    { type = 'toggle', key = 'NoWaterPush', label = 'No Water Push' },
                    { type = 'btn',    label = 'Reset Values' },
                }
            },
            Flight = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'Fly',       label = 'Fly' },
                    { type = 'toggle', key = 'ParaFly',   label = 'Para Fly' },
                    { type = 'toggle', key = 'RocketFly', label = 'Rocket Fly' },
                    { type = 'toggle', key = 'Glide',     label = 'Glide' },
                },
                rightTitle = 'Options',
                right = {
                    { type = 'slider', key = 'FlySpeed', label = 'Fly Speed', min = 1, max = 10, step = 1, suffix = 'x' },
                    { type = 'btn',    label = 'Reset Flight' },
                }
            },
            Jump = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'DoubleJump', label = 'Double Jump' },
                    { type = 'toggle', key = 'FastJump',   label = 'Fast Jump' },
                    { type = 'toggle', key = 'HighJump',   label = 'High Jump' },
                    { type = 'toggle', key = 'LongJump',   label = 'Long Jump' },
                    { type = 'toggle', key = 'NinjaJump',  label = 'Ninja Jump' },
                    { type = 'toggle', key = 'NoFall',     label = 'No Fall' },
                },
                rightTitle = 'Options',
                right = {
                    { type = 'btn',    label = 'Set Jump' },
                    { type = 'slider', key = 'JumpHeight', label = 'Jump Height', min = 1, max = 10, step = 1, suffix = 'x' },
                    { type = 'btn',    label = 'Reset Jump' },
                }
            },
        }
    },
    Survival = {
        subs = { 'Safety', 'Auto', 'Buffs', 'Debuffs', 'Poses' },
        pages = {
            Safety = {
                leftTitle = 'Protection',
                left = {
                    { type = 'toggle', key = 'Immortal', label = 'Immortal' },
                    { type = 'toggle', key = 'Undeath',  label = 'Undeath' },
                    { type = 'toggle', key = 'AntiVoid', label = 'Anti Void' },
                },
                rightTitle = 'Respawn',
                right = {
                    { type = 'toggle', key = 'RespawnHere', label = 'Respawn Here' },
                    { type = 'toggle', key = 'AutoRespawn', label = 'Auto Respawn' },
                    { type = 'toggle', key = 'FreezeAnim',  label = 'Freeze Anim' },
                    { type = 'btn',    label = 'Respawn Screen' },
                }
            },
            Auto = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'AutoEat',   label = 'Auto Eat' },
                    { type = 'toggle', key = 'AutoArmor', label = 'Auto Armor' },
                    { type = 'toggle', key = 'AutoHeal',  label = 'Auto Heal' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'toggle', key = 'AutoTotem',  label = 'Auto Totem' },
                    { type = 'toggle', key = 'AutoClutch', label = 'Auto Clutch' },
                }
            },
            Buffs = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'BuffRegen', label = 'Regeneration' },
                    { type = 'toggle', key = 'BuffHaste', label = 'Haste' },
                    { type = 'toggle', key = 'BuffStr',   label = 'Strength' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'btn', label = 'Apply All Buffs' },
                    { type = 'btn', label = 'Clear Buffs' },
                }
            },
            Debuffs = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'NoSlow',   label = 'No Slow' },
                    { type = 'toggle', key = 'NoBlind',  label = 'No Blind' },
                    { type = 'toggle', key = 'AntiKB',   label = 'Anti Knockback' },
                    { type = 'toggle', key = 'NoFire',   label = 'No Fire' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'btn', label = 'Clear Debuffs' },
                }
            },
            Poses = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'PoseSit',   label = 'Sit' },
                    { type = 'toggle', key = 'PoseWave',  label = 'Wave' },
                    { type = 'toggle', key = 'PoseDance', label = 'Dance' },
                    { type = 'toggle', key = 'PoseSpin',  label = 'Spin' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'btn', label = 'Reset Pose' },
                }
            },
        }
    },
    Character = {
        subs = { 'Profile', 'Cosmetics' },
        pages = {
            Profile = {
                leftTitle = 'Features',
                left = {
                    { type = 'btn', label = 'Copy Skin' },
                    { type = 'btn', label = 'Custom Actor' },
                    { type = 'btn', label = 'Mario' },
                    { type = 'btn', label = 'Spider-Man' },
                    { type = 'btn', label = 'Iron Man' },
                    { type = 'btn', label = 'Hulk' },
                    { type = 'btn', label = 'Para Wing' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'btn',   label = 'Nickname' },
                    { type = 'cycle', key = 'NameColor', label = 'Name Color' },
                    { type = 'btn',   label = 'Rainbow Name' },
                    { type = 'cycle', key = 'VIPTag',    label = 'VIP Tag' },
                    { type = 'cycle', key = 'Actor',     label = 'Actor' },
                }
            },
            Cosmetics = {
                leftTitle = 'Parts',
                left = {
                    { type = 'btn', label = 'Hair' },
                    { type = 'btn', label = 'Face' },
                    { type = 'btn', label = 'Tops' },
                    { type = 'btn', label = 'Pants' },
                    { type = 'btn', label = 'Shoes' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'btn', label = 'Reset Skin' },
                    { type = 'btn', label = 'Save Preset' },
                }
            }
        }
    },
    Visuals = {
        subs = { 'ESP', 'X-Ray', 'Skins' },
        pages = {
            ESP = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'BoxESP',     label = 'Box ESP' },
                    { type = 'toggle', key = 'LineESP',    label = 'Line ESP' },
                    { type = 'toggle', key = 'BoneESP',    label = 'Bone ESP' },
                    { type = 'toggle', key = 'Tracers',    label = 'Tracers' },
                    { type = 'toggle', key = 'EnemyHP',    label = 'Enemy HP' },
                    { type = 'toggle', key = 'DamageText', label = 'Damage Text' },
                    { type = 'toggle', key = 'CrossHair',  label = 'CrossHair' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'toggle', key = 'Camera',     label = 'Camera' },
                    { type = 'toggle', key = 'FreeCamera', label = 'Free Camera' },
                    { type = 'toggle', key = 'FullBright', label = 'FullBright' },
                    { type = 'toggle', key = 'NoClouds',   label = 'No Clouds' },
                    { type = 'toggle', key = 'HideChat',   label = 'Hide Chat' },
                    { type = 'toggle', key = 'HideArmor',  label = 'Hide Armor' },
                    { type = 'toggle', key = 'HideItem',   label = 'Hide Item' },
                    { type = 'toggle', key = 'HideNames',  label = 'Hide Names' },
                    { type = 'toggle', key = 'HideHUD',    label = 'Hide HUD' },
                    { type = 'toggle', key = 'JumpButton', label = 'Jump Button' },
                }
            },
            ['X-Ray'] = {
                leftTitle = 'Ores',
                left = {
                    { type = 'toggle', key = 'XRayDiamond', label = 'Diamond' },
                    { type = 'toggle', key = 'XRayEmerald', label = 'Emerald' },
                    { type = 'toggle', key = 'XRayGold',    label = 'Gold' },
                    { type = 'toggle', key = 'XRayIron',    label = 'Iron' },
                    { type = 'toggle', key = 'XRayChest',   label = 'Chests' },
                    { type = 'toggle', key = 'XRayBed',     label = 'Beds' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'slider', key = 'XRayAlpha', label = 'Opacity', min = 10, max = 100, step = 5, suffix = '%' },
                    { type = 'btn',    label = 'Reload Chunks' },
                }
            },
            Skins = { special = 'skins' }
        }
    },
    Building = {
        subs = { 'World', 'Entities' },
        pages = {
            World = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'BedBreaker',   label = 'Bed Breaker' },
                    { type = 'toggle', key = 'Nuker',        label = 'Nuker' },
                    { type = 'toggle', key = 'FastBreak',    label = 'Fast Break' },
                    { type = 'toggle', key = 'SBBreak',      label = 'SB Break' },
                    { type = 'toggle', key = 'InstantBreak', label = 'Instant Break' },
                    { type = 'toggle', key = 'ClickDestroy', label = 'Click Destroy' },
                    { type = 'toggle', key = 'FastPlace',    label = 'Fast Place' },
                    { type = 'toggle', key = 'Bridge',       label = 'Bridge' },
                    { type = 'toggle', key = 'CoverBed',     label = 'Cover Bed' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'cycle',  key = 'WorldTime', label = 'World Time' },
                    { type = 'btn',    label = 'Block To Air' },
                    { type = 'btn',    label = 'Place Block' },
                    { type = 'btn',    label = 'Add Arrow' },
                    { type = 'btn',    label = 'Del Arrows' },
                    { type = 'btn',    label = 'Spawn NPC' },
                    { type = 'btn',    label = 'Spawn Car' },
                    { type = 'toggle', key = 'CarSpeed', label = 'Car Speed' },
                    { type = 'toggle', key = 'Cannon',   label = 'Cannon' },
                }
            },
            Entities = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'FreezeMobs', label = 'Freeze Mobs' },
                    { type = 'toggle', key = 'PullItems',  label = 'Pull Items' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'btn', label = 'Clear Drops' },
                    { type = 'btn', label = 'Clear Arrows' },
                }
            }
        }
    },
    Teleport = {
        subs = { 'Players', 'Waypoints' },
        pages = {
            Players = {
                leftTitle = 'Features',
                left = {
                    { type = 'btn',    label = 'TP To Player' },
                    { type = 'btn',    label = 'TP Behind' },
                    { type = 'btn',    label = 'Spectate' },
                    { type = 'toggle', key = 'ClickTP', label = 'Click TP' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'btn', label = 'TP Up +10' },
                    { type = 'btn', label = 'TP Forward' },
                    { type = 'btn', label = 'Return Back' },
                }
            },
            Waypoints = {
                leftTitle = 'Features',
                left = {
                    { type = 'btn', label = 'Save Pos' },
                    { type = 'btn', label = 'Load Pos' },
                    { type = 'btn', label = 'Spawn Point' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'btn', label = 'Clear All' },
                }
            }
        }
    },
    Items = {
        subs = { 'Give', 'Loot', 'Chat' },
        pages = {
            Give = {
                leftTitle = 'Items',
                left = {
                    { type = 'btn', label = 'Diamond Sword' },
                    { type = 'btn', label = 'Bow' },
                    { type = 'btn', label = 'Golden Apple' },
                    { type = 'btn', label = 'Ender Pearl' },
                    { type = 'btn', label = 'TNT' },
                    { type = 'btn', label = 'Blocks x64' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'btn',    label = 'Custom Item ID' },
                    { type = 'slider', key = 'GiveAmount', label = 'Amount', min = 1, max = 64, step = 1, suffix = '' },
                    { type = 'btn',    label = 'Give Selected' },
                }
            },
            Loot = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'ChestStealer', label = 'Chest Stealer' },
                    { type = 'toggle', key = 'AutoPickup',   label = 'Auto Pickup' },
                    { type = 'toggle', key = 'ItemMagnet',   label = 'Item Magnet' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'btn', label = 'Drop All' },
                    { type = 'btn', label = 'Sort Inventory' },
                }
            },
            Chat = { special = 'chat_picker' }
        }
    },
    Settings = {
        subs = { 'Themes', 'Theme', 'Layout' },
        pages = {
            Themes = {
                leftTitle = 'Features',
                left = {
                    { type = 'theme', idx = 1, label = 'Red' },
                    { type = 'theme', idx = 2, label = 'GTA 6' },
                    { type = 'theme', idx = 3, label = 'Ocean' },
                    { type = 'theme', idx = 4, label = 'Emerald' },
                    { type = 'theme', idx = 5, label = 'Purple' },
                    { type = 'theme', idx = 6, label = 'Gold' },
                    { type = 'theme', idx = 7, label = 'Sakura' },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'theme_cur',  label = 'Theme' },
                    { type = 'theme_next', label = 'Next Theme' },
                    { type = 'theme_prev', label = 'Prev Theme' },
                    { type = 'theme_rand', label = 'Random Theme' },
                }
            },
            Theme = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'Overlay',    label = 'Overlay',     rebuild = true },
                    { type = 'toggle', key = 'SoftEdges',  label = 'Soft Edges',  rebuild = true },
                    { type = 'toggle', key = 'GlowBorder', label = 'Glow Border', rebuild = true },
                    { type = 'toggle', key = 'BoldTitles', label = 'Bold Titles', rebuild = true },
                    { type = 'toggle', key = 'TextShadow', label = 'Text Shadow', rebuild = true },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'slider',    key = 'Opacity',   label = 'Opacity',    min = 30, max = 100, step = 5, suffix = '%', rebuild = true },
                    { type = 'slider',    key = 'Border',    label = 'Border',     min = 1,  max = 6,   step = 1, suffix = 'px', rebuild = true },
                    { type = 'theme_cur', label = 'Accent' },
                    { type = 'slider',    key = 'TextScale', label = 'Text Scale', min = 75, max = 125, step = 5, suffix = '%', rebuild = true },
                    { type = 'cycle',     key = 'TextColor', label = 'Text Color', rebuild = true },
                }
            },
            Layout = {
                leftTitle = 'Features',
                left = {
                    { type = 'toggle', key = 'LockMenu',   label = 'Lock Menu' },
                    { type = 'toggle', key = 'ShowIcon',   label = 'Show Icon',   rebuildIcon = true },
                    { type = 'toggle', key = 'LeftPanel',  label = 'Left Panel',  rebuild = true },
                    { type = 'toggle', key = 'RightPanel', label = 'Right Panel', rebuild = true },
                },
                rightTitle = 'Controls',
                right = {
                    { type = 'slider', key = 'IconSize',   label = 'Icon Size',   min = 40, max = 110, step = 4, suffix = 'px', rebuildIcon = true },
                    { type = 'slider', key = 'IconAlpha',  label = 'Icon Alpha',  min = 25, max = 100, step = 5, suffix = '%',  rebuildIcon = true },
                    { type = 'slider', key = 'PanelAlpha', label = 'Panel Alpha', min = 30, max = 100, step = 5, suffix = '%',  rebuild = true },
                    { type = 'cycle',  key = 'Align',      label = 'Align',       applyAlign = true },
                }
            }
        }
    }
}

-- ============================================================================

VC.EV_DOWN = EV_DOWN
VC.EV_MOVE = EV_MOVE
VC.EV_UP = EV_UP
VC.EV_CANCEL = EV_CANCEL
VC.GetUIRoot = GetUIRoot
VC.GetScreenSize = GetScreenSize
VC.DestroyWin = DestroyWin
VC.NextName = NextName
VC.CreateBox = CreateBox
VC.CreateLabel = CreateLabel
VC.C = C
VC.LerpCol = LerpCol
VC.HSVtoRGB = HSVtoRGB
VC.RGBtoHex = RGBtoHex
VC.THEMES = THEMES
VC.TEXT_COLORS = TEXT_COLORS
VC.S = S
VC.CurTheme = CurTheme
VC.CurTextCol = CurTextCol
VC.TScale = TScale
VC.ShowToast = ShowToast
VC.SIDEBAR_GROUPS = SIDEBAR_GROUPS
VC.CYCLE_OPTS = CYCLE_OPTS
VC.TAB_CONTENT = TAB_CONTENT

-- ============================================================================
-- GMHelper_vgfx.lua - Ultra Pixel-Accurate Vector/Pixel-Art Graphics Engine
-- Rounded boxes, smooth H/V gradients, crisp pixel checkmarks, 12x12 icons,
-- tapered V / VI brand logo, and high-res Rainbow & LavaWing pixel sprites.
-- ============================================================================
local VC = _G.VC or {}
local CreateBox = VC.CreateBox
local C = VC.C
local LerpCol = VC.LerpCol

-- True rounded-corner rectangle built from scanline strips (radius r)
local function DrawRoundedBox(parent, x, y, w, h, r, col)
    r = math.max(0, math.min(r or 0, math.floor(math.min(w, h) / 2)))
    if r <= 1 then
        return CreateBox(parent, x, y, w, h, col)
    end
    local holder = CreateBox(parent, x, y, w, h, { 0, 0, 0, 0 })
    -- Center solid body
    CreateBox(holder, 0, r, w, h - r * 2, col)
    -- Top & bottom rounded scanlines (1px precision!)
    for i = 0, r - 1 do
        local dy = r - i - 0.5
        local dx = math.floor(r - math.sqrt(math.max(0, r * r - dy * dy)) + 0.5)
        local sw = w - dx * 2
        if sw > 0 then
            CreateBox(holder, dx, i, sw, 1, col)
            CreateBox(holder, dx, h - 1 - i, sw, 1, col)
        end
    end
    return holder
end

-- Rounded card with 1px border (outer rounded + inner rounded)
local function DrawRoundedCard(parent, x, y, w, h, r, bgCol, bdrCol)
    local outer = DrawRoundedBox(parent, x, y, w, h, r, bdrCol)
    DrawRoundedBox(outer, 1, 1, w - 2, h - 2, math.max(1, r - 1), bgCol)
    return outer
end

-- Smooth horizontal gradient bar (with optional 1px corner bevel)
local function DrawGradH(parent, x, y, w, h, c1, c2, steps, alpha, bevel)
    steps = steps or 10
    local holder = CreateBox(parent, x, y, w, h, { 0, 0, 0, 0 })
    for i = 0, steps - 1 do
        local t = (steps > 1) and (i / (steps - 1)) or 0
        local sx = math.floor(i * w / steps)
        local sw = math.ceil(w / steps)
        local col = LerpCol(c1, c2, t, alpha or 1)
        local topCut = (bevel and (i == 0 or i == steps - 1)) and 1 or 0
        CreateBox(holder, sx, topCut, sw, h - topCut * 2, col)
    end
    return holder
end

-- Smooth vertical gradient bar
local function DrawGradV(parent, x, y, w, h, c1, c2, steps, alpha)
    steps = steps or 10
    local holder = CreateBox(parent, x, y, w, h, { 0, 0, 0, 0 })
    for i = 0, steps - 1 do
        local t = (steps > 1) and (i / (steps - 1)) or 0
        local sy = math.floor(i * h / steps)
        local sh = math.ceil(h / steps)
        CreateBox(holder, 0, sy, w, sh, LerpCol(c1, c2, t, alpha or 1))
    end
    return holder
end

-- True smooth circle (1px scanlines for ultra crisp edge)
local function DrawCircle(parent, cx, cy, R, col)
    local y = -R
    while y < R do
        local ym = y + 0.5
        if math.abs(ym) < R then
            local hw = math.floor(math.sqrt(R * R - ym * ym) + 0.5)
            if hw > 0 then
                CreateBox(parent, cx - hw, cy + y, hw * 2, 1, col)
            end
        end
        y = y + 1
    end
end

-- Crisp pixel-art white checkmark inside checkbox (no ugly letter 'v')
local function DrawCheckmark(parent, sz, col)
    local holder = CreateBox(parent, 0, 0, sz, sz, { 0, 0, 0, 0 })
    local p = math.max(1, math.floor(sz / 10))
    local ox = math.floor(sz * 0.22)
    local oy = math.floor(sz * 0.50)
    -- Short left down-stroke
    for i = 0, 2 do
        CreateBox(holder, ox + i * p, oy + i * p, p + 1, p + 1, col)
    end
    -- Long right up-stroke
    local vx = ox + 2 * p
    local vy = oy + 2 * p
    for i = 1, 5 do
        CreateBox(holder, vx + i * p, vy - i * p, p + 1, p + 1, col)
    end
    return holder
end

-- Crisp pixel-art '>' chevron for action buttons
local function DrawChevron(parent, x, y, h, col, sc)
    local p = math.max(1, math.floor(1.4 * sc + 0.5))
    local cy = y + math.floor(h / 2)
    for i = 0, 3 do
        CreateBox(parent, x + i * p, cy - (3 - i) * p, p + 1, p, col)
        CreateBox(parent, x + i * p, cy + (3 - i) * p, p + 1, p, col)
    end
end

-- Crisp pixel-art 'X' close icon
local function DrawCloseX(parent, sz, col)
    local p = math.max(1, math.floor(sz / 14))
    local m = math.floor(sz * 0.28)
    local span = sz - m * 2
    local steps = math.max(5, math.floor(span / p))
    for i = 0, steps - 1 do
        local t = i / math.max(1, steps - 1)
        local dx = math.floor(m + t * (span - p))
        local dy = math.floor(m + t * (span - p))
        local dy2 = math.floor(m + (1 - t) * (span - p))
        CreateBox(parent, dx, dy, p + 1, p + 1, col)
        CreateBox(parent, dx, dy2, p + 1, p + 1, col)
    end
end

-- High-detail 10x10 bitmap micro-icons matching Video 1-4 sidebar
local ICON_BITS = {
    home = {
        '....##....',
        '...####...',
        '..######..',
        '.########.',
        '##########',
        '.##....##.',
        '.##.##.##.',
        '.##.##.##.',
        '.########.',
    },
    combat = {
        '....##....',
        '...####...',
        '...####...',
        '....##....',
        '..######..',
        '.########.',
        '.##.##.##.',
        '.##.##.##.',
        '..##..##..',
    },
    move = {
        '.....##...',
        '....####..',
        '..######..',
        '.##.##.##.',
        '....##....',
        '...####...',
        '..##..##..',
        '.##....##.',
        '##......##',
    },
    shield = {
        '.########.',
        '##########',
        '##..##..##',
        '##..##..##',
        '.########.',
        '.##.##.##.',
        '..######..',
        '...####...',
        '....##....',
    },
    user = {
        '...####...',
        '..######..',
        '..######..',
        '...####...',
        '..........',
        '.########.',
        '##########',
        '##########',
        '##......##',
    },
    eye = {
        '.########.',
        '##########',
        '##......##',
        '##.####.##',
        '##.####.##',
        '##......##',
        '##########',
        '....##....',
        '..######..',
    },
    pin = {
        '...####...',
        '..######..',
        '..##..##..',
        '..######..',
        '...####...',
        '....##....',
        '....##....',
        '..######..',
        '.########.',
    },
    bag = {
        '...####...',
        '..##..##..',
        '.########.',
        '##########',
        '##..##..##',
        '##########',
        '##########',
        '##########',
        '.########.',
    },
    gear = {
        '...####...',
        '.#.####.#.',
        '##########',
        '###....###',
        '###....###',
        '###....###',
        '##########',
        '.#.####.#.',
        '...####...',
    },
}

local function DrawMicroIcon(parent, kind, x, y, col, sc)
    local rows = ICON_BITS[kind] or ICON_BITS.home
    local p = math.max(1, math.floor(1.25 * sc + 0.4))
    for ry, line in ipairs(rows) do
        local runStart = nil
        for rx = 1, #line + 1 do
            local ch = line:sub(rx, rx)
            if ch == '#' and not runStart then
                runStart = rx
            elseif ch ~= '#' and runStart then
                CreateBox(parent, x + (runStart - 1) * p, y + (ry - 1) * p, (rx - runStart) * p, p, col)
                runStart = nil
            end
        end
    end
end

-- Ultra-crisp tapered geometric Brand Logo ('V' or GTA 6 'VI')
local function DrawBrandLogo(parent, cx, cy, thm, sc)
    local isVI = (thm.logo == 'VI')
    local c1 = thm.accentHi
    local c2 = thm.accent
    local c3 = thm.accentDark
    if not isVI then
        local h = math.floor(28 * sc)
        local steps = 22
        local topHalf = math.floor(14 * sc)
        local strokeTop = math.max(4, math.floor(6.5 * sc))
        local strokeBot = math.max(3, math.floor(4.5 * sc))
        for i = 0, steps - 1 do
            local t = i / (steps - 1)
            local yy = cy + math.floor(t * (h - 2))
            local sh = math.ceil(h / steps) + 1
            local dx = math.floor((1 - t) * topHalf)
            local st = math.floor(strokeTop + (strokeBot - strokeTop) * t)
            local col = (t < 0.65) and LerpCol(c1, c2, t / 0.65, 1) or LerpCol(c2, c3, (t - 0.65) / 0.35, 1)
            CreateBox(parent, cx - dx - math.floor(st / 2), yy, st, sh, col)
            CreateBox(parent, cx + dx - math.floor(st / 2), yy, st, sh, col)
        end
        -- Crisp top bevel highlight
        CreateBox(parent, cx - topHalf - math.floor(strokeTop / 2), cy, strokeTop, 1, C('#FFFFFF', 0.35))
        CreateBox(parent, cx + topHalf - math.floor(strokeTop / 2), cy, strokeTop, 1, C('#FFFFFF', 0.35))
    else
        -- GTA 6 'VI' logo: sunset orange -> hot pink -> deep magenta
        local h = math.floor(26 * sc)
        local steps = 18
        local vx = cx - math.floor(7 * sc)
        local topHalf = math.floor(9.5 * sc)
        local st = math.max(3, math.floor(4.8 * sc))
        for i = 0, steps - 1 do
            local t = i / (steps - 1)
            local yy = cy + math.floor(t * (h - 2))
            local sh = math.ceil(h / steps) + 1
            local dx = math.floor((1 - t) * topHalf)
            local col = LerpCol(C('#FF9A44'), C('#E02B78'), t, 1)
            CreateBox(parent, vx - dx - math.floor(st / 2), yy, st, sh, col)
            CreateBox(parent, vx + dx - math.floor(st / 2), yy, st, sh, col)
        end
        local ix = cx + math.floor(8 * sc)
        for i = 0, 12 do
            local t = i / 12
            local yy = cy + math.floor(t * (h - 3))
            local sh = math.ceil(h / 12) + 1
            local col = LerpCol(C('#FF9A44'), C('#E02B78'), t, 1)
            CreateBox(parent, ix, yy, st, sh, col)
        end
    end
end

-- High-Resolution Symmetric Pixel-Art Wing Sprites (Rainbow ID 27 & LavaWing ID 159)
local WING_MAP = {
    '111.............',
    '11221...........',
    '.122321.........',
    '..1233421.......',
    '...12344521.....',
    '.11123455621....',
    '..12234566321...',
    '...12345654321..',
    '....1234543211..',
    '.....1234321....',
    '....1223321.....',
    '...1233221......',
    '..123211........',
    '..121...........',
}

local function DrawWingPreview(parent, x, y, w, h, kind)
    local pal = (kind == 'rainbow') and {
        ['1'] = C('#45F0FF'),
        ['2'] = C('#2CE6A8'),
        ['3'] = C('#7D6BFF'),
        ['4'] = C('#E645FF'),
        ['5'] = C('#FF458C'),
        ['6'] = C('#FFE055'),
    } or {
        ['1'] = C('#5C0500'),
        ['2'] = C('#B81400'),
        ['3'] = C('#FF4400'),
        ['4'] = C('#FF8800'),
        ['5'] = C('#FFCC22'),
        ['6'] = C('#FFF8B0'),
    }
    local rows = #WING_MAP
    local cols = #WING_MAP[1]
    local px = math.max(1, math.floor(w / (cols * 2)))
    local py = math.max(1, math.floor(h / rows))
    local ox = x + math.floor((w - cols * 2 * px) / 2)
    local oy = y + math.floor((h - rows * py) / 2)
    -- Subtle glow behind wing
    local glowCol = (kind == 'rainbow') and C('#38D8FF', 0.14) or C('#FF4800', 0.16)
    DrawRoundedBox(parent, x + 4, y + 4, w - 8, h - 8, 8, glowCol)
    for ry = 1, rows do
        local line = WING_MAP[ry]
        for rx = 1, cols do
            local ch = line:sub(rx, rx)
            local col = pal[ch]
            if col then
                -- Left half
                CreateBox(parent, ox + (rx - 1) * px, oy + (ry - 1) * py, px, py, col)
                -- Mirrored right half
                CreateBox(parent, ox + (cols * 2 - rx) * px, oy + (ry - 1) * py, px, py, col)
            end
        end
    end
end

VC.DrawRoundedBox  = DrawRoundedBox
VC.DrawRoundedCard = DrawRoundedCard
VC.DrawGradH       = DrawGradH
VC.DrawGradV       = DrawGradV
VC.DrawCircle      = DrawCircle
VC.DrawCheckmark   = DrawCheckmark
VC.DrawChevron     = DrawChevron
VC.DrawCloseX      = DrawCloseX
VC.DrawMicroIcon   = DrawMicroIcon
VC.DrawBrandLogo   = DrawBrandLogo
VC.DrawWingPreview = DrawWingPreview

-- ============================================================================
-- GMHelper_vui.lua - Ultra Pixel-Accurate V-Client Menu Renderer
-- Uses GMHelper_vgfx.lua primitives for 100% pixel fidelity to Videos 1-4
-- ============================================================================
local VC = _G.VC or {}
local EV_DOWN = VC.EV_DOWN
local EV_MOVE = VC.EV_MOVE
local EV_UP = VC.EV_UP
local EV_CANCEL = VC.EV_CANCEL
local GetUIRoot = VC.GetUIRoot
local GetScreenSize = VC.GetScreenSize
local DestroyWin = VC.DestroyWin
local NextName = VC.NextName
local CreateBox = VC.CreateBox
local CreateLabel = VC.CreateLabel
local C = VC.C
local LerpCol = VC.LerpCol
local HSVtoRGB = VC.HSVtoRGB
local RGBtoHex = VC.RGBtoHex
local THEMES = VC.THEMES
local S = VC.S
local CurTheme = VC.CurTheme
local CurTextCol = VC.CurTextCol
local TScale = VC.TScale
local ShowToast = VC.ShowToast
local SIDEBAR_GROUPS = VC.SIDEBAR_GROUPS
local CYCLE_OPTS = VC.CYCLE_OPTS
local TAB_CONTENT = VC.TAB_CONTENT

local DrawRoundedBox  = VC.DrawRoundedBox
local DrawRoundedCard = VC.DrawRoundedCard
local DrawGradH       = VC.DrawGradH
local DrawGradV       = VC.DrawGradV
local DrawCircle      = VC.DrawCircle
local DrawCheckmark   = VC.DrawCheckmark
local DrawChevron     = VC.DrawChevron
local DrawCloseX      = VC.DrawCloseX
local DrawMicroIcon   = VC.DrawMicroIcon
local DrawBrandLogo   = VC.DrawBrandLogo
local DrawWingPreview = VC.DrawWingPreview

-- Optional Text Shadow helper (respects Settings -> Theme -> Text Shadow!)
local function MakeText(parent, x, y, w, h, text, color, scale, hAlign, vAlign)
    if S.toggles.TextShadow then
        CreateLabel(parent, x + 1, y + 1, w, h, text, { 0, 0, 0, 0.78 }, scale, hAlign, vAlign)
    end
    return CreateLabel(parent, x, y, w, h, text, color, scale, hAlign, vAlign)
end

-- ============================================================================
-- INTERACTIVE TOUCH / DRAG / TAP HELPERS
-- ============================================================================
local function BindTap(win, onTap)
    if not win then return end
    local sx, sy, moved = 0, 0, 0
    pcall(function()
        win:SetTouchable(true)
        win:registerEvent(EV_DOWN, function(args)
            local pos = args and args.position
            if pos then sx, sy = pos.x or 0, pos.y or 0 end
            moved = 0
        end)
        win:registerEvent(EV_MOVE, function(args)
            local pos = args and args.position
            if pos then
                local d = math.abs((pos.x or 0) - sx) + math.abs((pos.y or 0) - sy)
                if d > moved then moved = d end
            end
        end)
        win:registerEvent(EV_UP, function()
            if moved < 16 and onTap then pcall(onTap) end
        end)
    end)
end

local function BindDrag(handle, target, canDragFn, onMoveDone, onTap)
    if not handle or not target then return end
    local dragging = false
    local sx, sy, px0, py0, moved = 0, 0, 0, 0, 0
    pcall(function()
        handle:SetTouchable(true)
        handle:registerEvent(EV_DOWN, function(args)
            local pos = args and args.position
            if not pos then return end
            sx, sy = pos.x or 0, pos.y or 0
            px0, py0 = 0, 0
            pcall(function() local p = target:GetXPosition(); if p then px0 = p[2] or 0 end end)
            pcall(function() local p = target:GetYPosition(); if p then py0 = p[2] or 0 end end)
            moved = 0
            dragging = true
        end)
        handle:registerEvent(EV_MOVE, function(args)
            if not dragging then return end
            local pos = args and args.position
            if not pos then return end
            local dx = (pos.x or 0) - sx
            local dy = (pos.y or 0) - sy
            local d = math.abs(dx) + math.abs(dy)
            if d > moved then moved = d end
            if moved >= 6 and (not canDragFn or canDragFn()) then
                local nx, ny = px0 + dx, py0 + dy
                pcall(function()
                    target:SetXPosition({ 0, nx })
                    target:SetYPosition({ 0, ny })
                end)
                if onMoveDone then pcall(onMoveDone, nx, ny) end
            end
        end)
        local function finish()
            if not dragging then return end
            dragging = false
            if moved < 14 and onTap then pcall(onTap) end
        end
        handle:registerEvent(EV_UP, finish)
        handle:registerEvent(EV_CANCEL, finish)
    end)
end

-- ============================================================================
-- MAIN MENU BUILDER (ULTRA PIXEL-ACCURATE 628x400 @ 1280x720)
-- ============================================================================
local _rootOverlay = nil
local _rootPanel   = nil
local _rootIcon    = nil

local function RebuildAll()
    VClient_RebuildIcon()
    VClient_RebuildPanel()
end

local function ApplyAlignment()
    local sw, sh = GetScreenSize()
    local sc = math.min(sw / 1280, sh / 720)
    local pw = math.floor(628 * sc)
    local ph = math.floor(400 * sc)
    local al = S.cycles.Align or 1
    if al == 1 then
        S.panelX = math.floor((sw - pw) / 2)
    elseif al == 2 then
        S.panelX = math.floor(24 * sc)
    else
        S.panelX = math.floor(sw - pw - 24 * sc)
    end
    S.panelY = math.floor((sh - ph) / 2)
    if _rootPanel then
        pcall(function()
            _rootPanel:SetXPosition({ 0, S.panelX })
            _rootPanel:SetYPosition({ 0, S.panelY })
        end)
    end
end

-- 1. Floating Circular V / VI Icon Button (1px scanline smooth circle + glow ring!)
function VClient_RebuildIcon()
    if _rootIcon then DestroyWin(_rootIcon); _rootIcon = nil end
    if S.toggles.ShowIcon == false then return end
    local root = GetUIRoot()
    if not root then return end
    local sw, sh = GetScreenSize()
    local sc = math.min(sw / 1280, sh / 720)
    local thm = CurTheme()
    local sz = math.floor((S.sliders.IconSize or 64) * sc)
    local alpha = (S.sliders.IconAlpha or 100) / 100
    local ix = S.iconX or math.floor(14 * sc)
    local iy = S.iconY or math.floor(166 * sc)

    local btn = CreateBox(root, ix, iy, sz, sz, { 0, 0, 0, 0 }, NextName('VC_ICON_'))
    if not btn then return end
    local r0 = math.floor(sz / 2)
    -- Soft outer aura ring
    DrawCircle(btn, r0, r0, r0, { thm.accentDark[1], thm.accentDark[2], thm.accentDark[3], 0.55 * alpha })
    -- Crisp bright accent ring
    DrawCircle(btn, r0, r0, math.max(10, r0 - 2), { thm.accentHi[1], thm.accentHi[2], thm.accentHi[3], 0.96 * alpha })
    -- Deep obsidian circle fill
    local rimW = math.max(3, math.floor(sz * 0.08))
    DrawCircle(btn, r0, r0, math.max(8, r0 - rimW), { 0.025, 0.015, 0.025, 0.98 * alpha })
    -- Subtle inner highlight rim
    DrawBrandLogo(btn, r0, math.floor(sz * 0.25), thm, sc * (sz / (60 * sc)))

    pcall(function() btn:SetVisible(true); btn:SetLevel(1); btn:SetAlwaysOnTop(true) end)
    BindDrag(btn, btn,
        function() return true end,
        function(nx, ny) S.iconX, S.iconY = nx, ny end,
        function()
            S.open = not S.open
            VClient_RebuildPanel()
        end
    )
    _rootIcon = btn
end

-- 2. Scrollable Column Card (Rounded corners + theme accent underline + pixel checkmarks!)
local function BuildScrollColumn(parent, x, y, w, h, title, items, thm, sc)
    local rad = S.toggles.SoftEdges and math.floor(8 * sc) or math.floor(5 * sc)
    local card = DrawRoundedCard(parent, x, y, w, h, rad, thm.card, thm.cardBdr)

    local hdrH = math.floor(28 * sc)
    MakeText(card, math.floor(11 * sc), math.floor(4 * sc), w - math.floor(22 * sc), hdrH - 4,
        title or '', C('#B0B4BE'), TScale(0.76 * sc), HorizontalAlignment.Left, VerticalAlignment.Center)
    -- Signature red/accent gradient divider line under column title (exact Video 4 detail!)
    DrawGradH(card, math.floor(10 * sc), hdrH, w - math.floor(20 * sc), 1, thm.accent, thm.cardBdr, 8, 0.85, false)

    local vpY = hdrH + math.floor(6 * sc)
    local vpH = h - vpY - math.floor(6 * sc)
    local vp = CreateBox(card, 2, vpY, w - 4, vpH, { 0, 0, 0, 0 })
    pcall(function() vp:SetClipChild(true) end)

    local inner = CreateBox(vp, 0, 0, w - 4, math.max(vpH, #items * math.floor(40 * sc)), { 0, 0, 0, 0 })
    local curY = 0
    local padX = math.floor(10 * sc)
    local rowW = w - 4 - padX * 2
    local txtCol = CurTextCol()

    for _, it in ipairs(items) do
        if it.type == 'toggle' then
            local rh = math.floor(26 * sc)
            local row = CreateBox(inner, padX, curY, rowW, rh, { 0, 0, 0, 0 })
            local cbSz = math.floor(15 * sc)
            local cbY = math.floor((rh - cbSz) / 2)
            local isOn = (S.toggles[it.key] == true)
            local cbHolder = CreateBox(row, 0, cbY, cbSz, cbSz, { 0, 0, 0, 0 })

            local function renderCb(on)
                -- Cleanly draw rounded checkbox + crisp pixel-art checkmark
                local bg = on and thm.accent or C('#0B0A0F')
                local bdr = on and thm.accentHi or C('#3E3B4A')
                DrawRoundedCard(cbHolder, 0, 0, cbSz, cbSz, 2, bg, bdr)
                if on then
                    DrawGradV(cbHolder, 1, 1, cbSz - 2, cbSz - 2, thm.accentHi, thm.accentDark, 5, 0.95)
                    DrawCheckmark(cbHolder, cbSz, C('#FFFFFF'))
                end
            end
            renderCb(isOn)

            MakeText(row, cbSz + math.floor(9 * sc), 0, rowW - cbSz - math.floor(10 * sc), rh,
                it.label, txtCol, TScale(0.76 * sc), HorizontalAlignment.Left, VerticalAlignment.Center)
            BindTap(row, function()
                S.toggles[it.key] = not (S.toggles[it.key] == true)
                local on = S.toggles[it.key]
                if it.rebuildIcon then VClient_RebuildIcon() end
                VClient_RebuildPanel()
                ShowToast(it.label .. (on and ': ON' or ': OFF'))
            end)
            curY = curY + rh + math.floor(2 * sc)

        elseif it.type == 'btn' or it.type == 'theme' or it.type == 'theme_next' or it.type == 'theme_prev' or it.type == 'theme_rand' then
            local rh = math.floor(24 * sc)
            local isSelTheme = (it.type == 'theme' and S.themeIdx == it.idx)
            local bg = isSelTheme and thm.accentDark or thm.btn
            local bdr = isSelTheme and thm.accentHi or thm.btnBdr
            local row = DrawRoundedCard(inner, padX, curY, rowW, rh, 3, bg, bdr)
            if isSelTheme then
                DrawGradH(row, 1, 1, rowW - 2, rh - 2, thm.accent, thm.accentDark, 6, 0.90, false)
            end
            MakeText(row, math.floor(9 * sc), 0, rowW - math.floor(26 * sc), rh,
                it.label, txtCol, TScale(0.76 * sc), HorizontalAlignment.Left, VerticalAlignment.Center)
            DrawChevron(row, rowW - math.floor(15 * sc), 0, rh, thm.accentHi, sc)
            BindTap(row, function()
                if it.type == 'theme' then
                    S.themeIdx = it.idx
                    RebuildAll()
                    ShowToast('Theme: ' .. CurTheme().name)
                elseif it.type == 'theme_next' then
                    S.themeIdx = (S.themeIdx % #THEMES) + 1
                    RebuildAll()
                    ShowToast('Theme: ' .. CurTheme().name)
                elseif it.type == 'theme_prev' then
                    S.themeIdx = ((S.themeIdx - 2) % #THEMES) + 1
                    RebuildAll()
                    ShowToast('Theme: ' .. CurTheme().name)
                elseif it.type == 'theme_rand' then
                    local ni = math.random(1, #THEMES)
                    if ni == S.themeIdx then ni = (ni % #THEMES) + 1 end
                    S.themeIdx = ni
                    RebuildAll()
                    ShowToast('Theme: ' .. CurTheme().name)
                else
                    ShowToast(it.label)
                end
            end)
            curY = curY + rh + math.floor(4 * sc)

        elseif it.type == 'cycle' or it.type == 'theme_cur' then
            local rh = math.floor(25 * sc)
            local row = CreateBox(inner, padX, curY, rowW, rh, { 0, 0, 0, 0 })
            MakeText(row, 0, 0, math.floor(rowW * 0.56), rh,
                it.label, txtCol, TScale(0.76 * sc), HorizontalAlignment.Left, VerticalAlignment.Center)
            local valText = ''
            if it.type == 'theme_cur' then
                valText = CurTheme().name
            else
                local opts = CYCLE_OPTS[it.key] or { 'Default' }
                valText = opts[S.cycles[it.key] or 1] or opts[1]
            end
            MakeText(row, math.floor(rowW * 0.50), 0, math.floor(rowW * 0.50), rh,
                valText, thm.accentHi, TScale(0.76 * sc), HorizontalAlignment.Right, VerticalAlignment.Center)
            BindTap(row, function()
                if it.type == 'theme_cur' then
                    S.themeIdx = (S.themeIdx % #THEMES) + 1
                    RebuildAll()
                    ShowToast('Theme: ' .. CurTheme().name)
                else
                    local opts = CYCLE_OPTS[it.key] or { 'Default' }
                    local ni = ((S.cycles[it.key] or 1) % #opts) + 1
                    S.cycles[it.key] = ni
                    if it.applyAlign then ApplyAlignment() end
                    VClient_RebuildPanel()
                    ShowToast(it.label .. ': ' .. opts[ni])
                end
            end)
            curY = curY + rh + math.floor(3 * sc)

        elseif it.type == 'slider' then
            local rh = math.floor(39 * sc)
            local row = CreateBox(inner, padX, curY, rowW, rh, { 0, 0, 0, 0 })
            local curV = S.sliders[it.key] or it.min
            MakeText(row, 0, 0, math.floor(rowW * 0.65), math.floor(18 * sc),
                it.label, txtCol, TScale(0.76 * sc), HorizontalAlignment.Left, VerticalAlignment.Center)
            local valLbl = MakeText(row, math.floor(rowW * 0.65), 0, math.floor(rowW * 0.35), math.floor(18 * sc),
                tostring(curV) .. (it.suffix or ''), C('#B4B8C2'), TScale(0.74 * sc), HorizontalAlignment.Right, VerticalAlignment.Center)

            local trkY = math.floor(22 * sc)
            local trkH = math.max(7, math.floor(8 * sc))
            local trk = DrawRoundedCard(row, 0, trkY, rowW, trkH, 3, C('#1F1D27'), C('#2D2A38'))
            local frac = math.max(0, math.min(1, (curV - it.min) / math.max(1, it.max - it.min)))
            local fw = math.max(4, math.floor((rowW - 2) * frac))
            local fill = CreateBox(trk, 1, 1, fw, trkH - 2, thm.accentHi)
            -- Bright thumb cap at tip of slider fill
            local knobSz = trkH + 2
            local knob = DrawRoundedBox(row, math.max(0, math.min(rowW - knobSz, fw - math.floor(knobSz / 2))), trkY - 1, knobSz, knobSz, 2, C('#FFFFFF', 0.92))

            local hit = CreateBox(row, 0, math.floor(13 * sc), rowW, math.floor(26 * sc), { 0, 0, 0, 0 })
            local draggingSl = false
            local function updateSliderAt(tx)
                local leftX = 0
                local rw = rowW
                pcall(function()
                    local ra = trk:GetRenderArea()
                    if ra then
                        leftX = ra.left or ra[1] or 0
                        local rr = ra.right or ra[3] or (leftX + rowW)
                        if rr > leftX then rw = rr - leftX end
                    end
                end)
                local f = math.max(0, math.min(1, (tx - leftX) / math.max(1, rw)))
                local raw = it.min + f * (it.max - it.min)
                local stepped = math.floor((raw - it.min) / (it.step or 1) + 0.5) * (it.step or 1) + it.min
                stepped = math.max(it.min, math.min(it.max, stepped))
                S.sliders[it.key] = stepped
                local nf = (stepped - it.min) / math.max(1, it.max - it.min)
                local nfw = math.max(4, math.floor((rowW - 2) * nf))
                pcall(function()
                    fill:SetWidth({ 0, nfw })
                    knob:SetXPosition({ 0, math.max(0, math.min(rowW - knobSz, nfw - math.floor(knobSz / 2))) })
                    valLbl:SetText(tostring(stepped) .. (it.suffix or ''))
                end)
            end
            pcall(function()
                hit:SetTouchable(true)
                hit:registerEvent(EV_DOWN, function(args)
                    draggingSl = true
                    local pos = args and args.position
                    if pos then updateSliderAt(pos.x or 0) end
                end)
                hit:registerEvent(EV_MOVE, function(args)
                    if not draggingSl then return end
                    local pos = args and args.position
                    if pos then updateSliderAt(pos.x or 0) end
                end)
                local function endSl()
                    if not draggingSl then return end
                    draggingSl = false
                    if it.rebuildIcon then VClient_RebuildIcon() end
                    if it.rebuild then VClient_RebuildPanel() end
                end
                hit:registerEvent(EV_UP, endSl)
                hit:registerEvent(EV_CANCEL, endSl)
            end)
            curY = curY + rh + math.floor(4 * sc)
        end
    end

    local maxScroll = math.max(0, curY - vpH + math.floor(8 * sc))
    if maxScroll > 0 then
        local scrollY, startTY, startSY, isScr = 0, 0, 0, false
        pcall(function()
            vp:SetTouchable(true)
            vp:registerEvent(EV_DOWN, function(args)
                local pos = args and args.position
                if pos then startTY = pos.y or 0; startSY = scrollY; isScr = true end
            end)
            vp:registerEvent(EV_MOVE, function(args)
                if not isScr then return end
                local pos = args and args.position
                if not pos then return end
                local ny = startSY + ((pos.y or 0) - startTY)
                if ny > 0 then ny = 0 end
                if ny < -maxScroll then ny = -maxScroll end
                scrollY = ny
                pcall(function() inner:SetYPosition({ 0, scrollY }) end)
            end)
            vp:registerEvent(EV_UP, function() isScr = false end)
            vp:registerEvent(EV_CANCEL, function() isScr = false end)
        end)
    end
end

-- 3. Special Screen 1: Visuals -> Skins Grid (Video 3 Ultra Pixel-Art!)
local function BuildSkinsPage(parent, cw, ch, thm, sc)
    local pad = math.floor(10 * sc)
    local cats = { 'Wings', 'Hats', 'Crowns', 'Hair', 'Face', 'Glasses', 'Tops', 'Pants', 'Shoes' }
    local pillY = pad
    local pillH = math.floor(21 * sc)
    local gap = math.floor(3 * sc)
    local pillW = math.floor((cw - pad * 2 - gap * (#cats - 1)) / #cats)

    for i, cname in ipairs(cats) do
        local isAct = (S.skinCat == cname)
        local px = pad + (i - 1) * (pillW + gap)
        local pbtn = DrawRoundedCard(parent, px, pillY, pillW, pillH, 3, isAct and thm.accent or C('#18171F'), isAct and thm.accentHi or C('#2A2835'))
        if isAct then
            DrawGradH(pbtn, 1, 1, pillW - 2, pillH - 2, thm.accentHi, thm.accentDark, 4, 0.95, false)
        end
        MakeText(pbtn, 0, 0, pillW, pillH, cname, isAct and C('#FFFFFF') or C('#A5AAB4'), 0.60 * sc, HorizontalAlignment.Center, VerticalAlignment.Center)
        BindTap(pbtn, function()
            S.skinCat = cname
            VClient_RebuildPanel()
        end)
    end

    local gridY = pillY + pillH + math.floor(8 * sc)
    local profH = math.floor(62 * sc)
    local gridH = ch - gridY - profH - math.floor(14 * sc)
    local grid = DrawRoundedCard(parent, pad, gridY, cw - pad * 2, gridH, 5, thm.card, thm.cardBdr)

    if S.skinCat == 'Wings' then
        local wings = {
            { id = '27',  name = 'Rainbow',  kind = 'rainbow' },
            { id = '159', name = 'LavaWing', kind = 'lava' },
        }
        local cardW = math.floor(88 * sc)
        local cardH = math.floor(104 * sc)
        for i, wg in ipairs(wings) do
            local cx = math.floor(12 * sc) + (i - 1) * (cardW + math.floor(10 * sc))
            local cy = math.floor(12 * sc)
            local isSel = (S.activeWing == wg.id)
            local wc = DrawRoundedCard(grid, cx, cy, cardW, cardH, 4, C('#111017'), isSel and thm.accentHi or C('#2E2B38'))
            DrawWingPreview(wc, math.floor(6 * sc), math.floor(8 * sc), cardW - math.floor(12 * sc), math.floor(56 * sc), wg.kind)
            MakeText(wc, 2, math.floor(68 * sc), cardW - 4, math.floor(16 * sc), wg.name,
                isSel and thm.accentHi or C('#FFFFFF'), 0.70 * sc, HorizontalAlignment.Center, VerticalAlignment.Center)
            MakeText(wc, 2, math.floor(83 * sc), cardW - 4, math.floor(14 * sc), 'ID ' .. wg.id,
                C('#8C909C'), 0.58 * sc, HorizontalAlignment.Center, VerticalAlignment.Center)
            BindTap(wc, function()
                S.activeWing = wg.id
                VClient_RebuildPanel()
                ShowToast(wg.name .. ' Activated')
            end)
        end
    else
        MakeText(grid, 0, 0, cw - pad * 2, gridH, 'Coming Soon', C('#7C808D'), 0.80 * sc, HorizontalAlignment.Center, VerticalAlignment.Center)
    end

    local profY = gridY + gridH + math.floor(8 * sc)
    local prof = DrawRoundedCard(parent, pad, profY, cw - pad * 2, profH, 5, thm.card, thm.cardBdr)
    MakeText(prof, math.floor(11 * sc), math.floor(4 * sc), cw - pad * 2 - 22, math.floor(20 * sc),
        'Profile', C('#B0B4BE'), 0.74 * sc, HorizontalAlignment.Left, VerticalAlignment.Center)
    DrawGradH(prof, math.floor(10 * sc), math.floor(26 * sc), cw - pad * 2 - math.floor(20 * sc), 1, thm.accent, thm.cardBdr, 8, 0.85, false)
    local aRow = CreateBox(prof, math.floor(10 * sc), math.floor(30 * sc), cw - pad * 2 - math.floor(20 * sc), math.floor(26 * sc), { 0, 0, 0, 0 })
    MakeText(aRow, 0, 0, math.floor(120 * sc), math.floor(26 * sc), 'Actor', CurTextCol(), 0.78 * sc, HorizontalAlignment.Left, VerticalAlignment.Center)
    local opts = CYCLE_OPTS.Actor
    MakeText(aRow, math.floor(120 * sc), 0, cw - pad * 2 - math.floor(140 * sc), math.floor(26 * sc),
        opts[S.cycles.Actor or 1], thm.accentHi, 0.78 * sc, HorizontalAlignment.Right, VerticalAlignment.Center)
    BindTap(aRow, function()
        S.cycles.Actor = ((S.cycles.Actor or 1) % #opts) + 1
        VClient_RebuildPanel()
        ShowToast('Actor: ' .. opts[S.cycles.Actor])
    end)
end

-- 4. Special Screen 2: Items -> Chat Ultra-Smooth 20x16 HSV Color Picker (Video 4!)
local function BuildChatPickerPage(parent, cw, ch, thm, sc)
    local pad = math.floor(12 * sc)
    local gap = math.floor(10 * sc)
    local colW = math.floor((cw - pad * 2 - gap) / 2)
    local colH = ch - pad * 2

    local r, g, b = HSVtoRGB(S.chatH, S.chatS, S.chatV)
    local hexStr = RGBtoHex(r, g, b)
    local curCol = { r, g, b, S.chatA or 1 }

    -- LEFT COLUMN: Chat Color Picker
    local lc = DrawRoundedCard(parent, pad, pad, colW, colH, 5, thm.card, thm.cardBdr)
    local inX = math.floor(10 * sc)
    local inW = colW - inX * 2
    MakeText(lc, inX, math.floor(4 * sc), inW, math.floor(22 * sc), 'Chat Color', C('#B0B4BE'), 0.76 * sc, HorizontalAlignment.Left, VerticalAlignment.Center)
    DrawGradH(lc, inX, math.floor(26 * sc), inW, 1, thm.accent, thm.cardBdr, 8, 0.85, false)

    -- 10 Framed Preset Color Swatches
    local presets = {
        { 0.00, 0.85, 1.0 }, { 0.08, 0.90, 1.0 }, { 0.16, 0.90, 1.0 }, { 0.34, 0.80, 0.90 }, { 0.54, 0.75, 1.0 },
        { 0.62, 0.85, 1.0 }, { 0.77, 0.70, 0.95 }, { 0.92, 0.65, 1.0 }, { 0.00, 0.00, 1.0 }, { 0.00, 0.00, 0.05 },
    }
    local swY = math.floor(32 * sc)
    local swGap = math.floor(3 * sc)
    local swSz = math.floor((inW - swGap * (#presets - 1)) / #presets)
    for i, pr in ipairs(presets) do
        local prr, prg, prb = HSVtoRGB(pr[1], pr[2], pr[3])
        local sx = inX + (i - 1) * (swSz + swGap)
        local swb = DrawRoundedCard(lc, sx, swY, swSz, swSz, 2, { prr, prg, prb, 1 }, C('#FFFFFF', 0.65))
        BindTap(swb, function()
            S.chatH, S.chatS, S.chatV = pr[1], pr[2], pr[3]
            VClient_RebuildPanel()
        end)
    end

    -- Ultra-Smooth 18x14 (252-tile!) 2D SV Gradient Square
    local svY = swY + swSz + math.floor(8 * sc)
    local svH = math.floor(136 * sc)
    local svBox = CreateBox(lc, inX, svY, inW, svH, C('#000000'))
    local nx, ny = 18, 14
    local tw = math.ceil(inW / nx)
    local th = math.ceil(svH / ny)
    for iy = 0, ny - 1 do
        local vVal = 1 - (iy / (ny - 1))
        for ix = 0, nx - 1 do
            local sVal = ix / (nx - 1)
            local cr, cg, cb = HSVtoRGB(S.chatH, sVal, vVal)
            CreateBox(svBox, math.floor(ix * inW / nx), math.floor(iy * svH / ny), tw, th, { cr, cg, cb, 1 })
        end
    end
    -- Double-ring crisp SV cursor
    local curX = math.max(0, math.min(inW - 10, math.floor(S.chatS * inW) - 5))
    local curY = math.max(0, math.min(svH - 10, math.floor((1 - S.chatV) * svH) - 5))
    local svCur = DrawRoundedCard(svBox, curX, curY, 10, 10, 2, C('#000000'), C('#FFFFFF'))
    CreateBox(svCur, 2, 2, 6, 6, { r, g, b, 1 })

    local svHit = CreateBox(lc, inX, svY, inW, svH, { 0, 0, 0, 0 })
    pcall(function()
        svHit:SetTouchable(true)
        local function pickSV(args)
            local pos = args and args.position
            local ra = svBox:GetRenderArea()
            if not pos or not ra then return end
            local lx = ra.left or ra[1] or 0
            local ty = ra.top or ra[2] or 0
            local rr = ra.right or ra[3] or (lx + inW)
            local bb = ra.bottom or ra[4] or (ty + svH)
            S.chatS = math.max(0, math.min(1, ((pos.x or 0) - lx) / math.max(1, rr - lx)))
            S.chatV = math.max(0, math.min(1, 1 - ((pos.y or 0) - ty) / math.max(1, bb - ty)))
        end
        svHit:registerEvent(EV_DOWN, pickSV)
        svHit:registerEvent(EV_UP, function(args) pickSV(args); VClient_RebuildPanel() end)
    end)

    -- Ultra-Smooth 32-segment Rainbow Hue Bar
    local hueY = svY + svH + math.floor(8 * sc)
    local hueH = math.floor(14 * sc)
    local hueBox = CreateBox(lc, inX, hueY, inW, hueH, C('#000000'))
    local hSegs = 32
    local hw = math.ceil(inW / hSegs)
    for i = 0, hSegs - 1 do
        local hr, hg, hb = HSVtoRGB(i / hSegs, 1, 1)
        CreateBox(hueBox, math.floor(i * inW / hSegs), 0, hw, hueH, { hr, hg, hb, 1 })
    end
    local hCurX = math.max(0, math.min(inW - 8, math.floor(S.chatH * inW) - 4))
    DrawRoundedCard(hueBox, hCurX, 0, 8, hueH, 2, { r, g, b, 1 }, C('#FFFFFF'))
    local hueHit = CreateBox(lc, inX, hueY - 4, inW, hueH + 8, { 0, 0, 0, 0 })
    pcall(function()
        hueHit:SetTouchable(true)
        hueHit:registerEvent(EV_UP, function(args)
            local pos = args and args.position
            local ra = hueBox:GetRenderArea()
            if pos and ra then
                local lx = ra.left or ra[1] or 0
                local rr = ra.right or ra[3] or (lx + inW)
                S.chatH = math.max(0, math.min(0.99, ((pos.x or 0) - lx) / math.max(1, rr - lx)))
                VClient_RebuildPanel()
            end
        end)
    end)

    -- True 2-Row Checkerboard Alpha Bar (24 columns x 2 rows!)
    local alpY = hueY + hueH + math.floor(6 * sc)
    local alpH = math.floor(12 * sc)
    local alpBox = CreateBox(lc, inX, alpY, inW, alpH, C('#CCCCCC'))
    local aSegs = 24
    local halfH = math.floor(alpH / 2)
    for i = 0, aSegs - 1 do
        local ax = math.floor(i * inW / aSegs)
        local aw = math.ceil(inW / aSegs)
        local cTop = (i % 2 == 0) and C('#8E8E98') or C('#DCDCE4')
        local cBot = (i % 2 == 1) and C('#8E8E98') or C('#DCDCE4')
        CreateBox(alpBox, ax, 0, aw, halfH, cTop)
        CreateBox(alpBox, ax, halfH, aw, alpH - halfH, cBot)
        CreateBox(alpBox, ax, 0, aw, alpH, { r, g, b, i / (aSegs - 1) })
    end
    local aCurX = math.max(0, math.min(inW - 8, math.floor((S.chatA or 1) * inW) - 4))
    DrawRoundedCard(alpBox, aCurX, 0, 8, alpH, 2, curCol, C('#FFFFFF'))
    local alpHit = CreateBox(lc, inX, alpY - 3, inW, alpH + 6, { 0, 0, 0, 0 })
    pcall(function()
        alpHit:SetTouchable(true)
        alpHit:registerEvent(EV_UP, function(args)
            local pos = args and args.position
            local ra = alpBox:GetRenderArea()
            if pos and ra then
                local lx = ra.left or ra[1] or 0
                local rr = ra.right or ra[3] or (lx + inW)
                S.chatA = math.max(0.05, math.min(1, ((pos.x or 0) - lx) / math.max(1, rr - lx)))
                VClient_RebuildPanel()
            end
        end)
    end)

    -- Framed Hex Display Row
    local hexY = alpY + alpH + math.floor(8 * sc)
    local hexH = math.floor(22 * sc)
    local hexBar = DrawRoundedCard(lc, inX, hexY, inW, hexH, 3, C('#14131B'), C('#262430'))
    MakeText(hexBar, math.floor(8 * sc), 0, math.floor(50 * sc), hexH, 'Hex', C('#A6AAB4'), 0.72 * sc, HorizontalAlignment.Left, VerticalAlignment.Center)
    MakeText(hexBar, math.floor(56 * sc), 0, inW - math.floor(64 * sc), hexH, hexStr, { r, g, b, 1 }, 0.74 * sc, HorizontalAlignment.Right, VerticalAlignment.Center)

    -- Reset Button
    local rstY = hexY + hexH + math.floor(6 * sc)
    local rstH = math.floor(24 * sc)
    local rst = DrawRoundedCard(lc, inX, rstY, inW, rstH, 3, thm.btn, thm.btnBdr)
    MakeText(rst, math.floor(8 * sc), 0, inW - 24, rstH, 'Reset', CurTextCol(), 0.76 * sc, HorizontalAlignment.Left, VerticalAlignment.Center)
    DrawChevron(rst, inW - math.floor(15 * sc), 0, rstH, thm.accentHi, sc)
    BindTap(rst, function()
        S.chatH, S.chatS, S.chatV, S.chatA = 0.90, 0.55, 1.0, 1.0
        VClient_RebuildPanel()
        ShowToast('Chat Color Reset')
    end)

    -- RIGHT COLUMN: Preview + Chat Tools
    local rc = DrawRoundedCard(parent, pad + colW + gap, pad, colW, colH, 5, thm.card, thm.cardBdr)
    MakeText(rc, inX, math.floor(4 * sc), inW, math.floor(22 * sc), 'Preview', C('#B0B4BE'), 0.76 * sc, HorizontalAlignment.Left, VerticalAlignment.Center)
    DrawGradH(rc, inX, math.floor(26 * sc), inW, 1, thm.accent, thm.cardBdr, 8, 0.85, false)
    DrawRoundedCard(rc, inX, math.floor(34 * sc), inW, math.floor(24 * sc), 3, curCol, C('#FFFFFF', 0.25))
    MakeText(rc, inX, math.floor(64 * sc), inW, math.floor(22 * sc), 'Player: Hello!', { r, g, b, 1 }, 0.78 * sc, HorizontalAlignment.Left, VerticalAlignment.Center)
    CreateBox(rc, inX, math.floor(92 * sc), inW, 1, thm.cardBdr)

    MakeText(rc, inX, math.floor(100 * sc), inW, math.floor(22 * sc), 'Chat Tools', C('#B0B4BE'), 0.76 * sc, HorizontalAlignment.Left, VerticalAlignment.Center)
    DrawGradH(rc, inX, math.floor(122 * sc), inW, 1, thm.accent, thm.cardBdr, 8, 0.85, false)

    local spY = math.floor(130 * sc)
    local spH = math.floor(24 * sc)
    local spBtn = DrawRoundedCard(rc, inX, spY, inW, spH, 3, thm.btn, thm.btnBdr)
    MakeText(spBtn, math.floor(8 * sc), 0, inW - 24, spH, 'Chat Spam', CurTextCol(), 0.76 * sc, HorizontalAlignment.Left, VerticalAlignment.Center)
    DrawChevron(spBtn, inW - math.floor(15 * sc), 0, spH, thm.accentHi, sc)
    BindTap(spBtn, function() ShowToast('Chat Spam') end)

    local tsY = spY + spH + math.floor(8 * sc)
    local tsRow = CreateBox(rc, inX, tsY, inW, math.floor(24 * sc), { 0, 0, 0, 0 })
    local cbSz = math.floor(15 * sc)
    local tsOn = (S.toggles.TradeSpam == true)
    local tsCb = DrawRoundedCard(tsRow, 0, math.floor(4 * sc), cbSz, cbSz, 2, tsOn and thm.accent or C('#0B0A0F'), tsOn and thm.accentHi or C('#3E3B4A'))
    if tsOn then DrawCheckmark(tsCb, cbSz, C('#FFFFFF')) end
    MakeText(tsRow, cbSz + math.floor(8 * sc), 0, inW - cbSz - 10, math.floor(24 * sc), 'Trade Spam', CurTextCol(), 0.76 * sc, HorizontalAlignment.Left, VerticalAlignment.Center)
    BindTap(tsRow, function()
        S.toggles.TradeSpam = not (S.toggles.TradeSpam == true)
        VClient_RebuildPanel()
        ShowToast('Trade Spam' .. (S.toggles.TradeSpam and ': ON' or ': OFF'))
    end)
end

-- 5. Build Full Ultra-Detailed Menu Panel
function VClient_RebuildPanel()
    if _rootOverlay then DestroyWin(_rootOverlay); _rootOverlay = nil end
    if _rootPanel then DestroyWin(_rootPanel); _rootPanel = nil end
    if not S.open then return end

    local root = GetUIRoot()
    if not root then return end
    local sw, sh = GetScreenSize()
    local sc = math.min(sw / 1280, sh / 720)
    local thm = CurTheme()

    local pw = math.floor(628 * sc)
    local ph = math.floor(400 * sc)
    local bdr = math.max(1, math.floor((S.sliders.Border or 3) * sc))
    local sideW = math.floor(155 * sc)
    local topH = math.floor(40 * sc)

    if S.panelX == nil or S.panelY == nil then
        S.panelX = math.floor((sw - pw) / 2)
        S.panelY = math.floor((sh - ph) / 2)
    end

    if S.toggles.Overlay then
        _rootOverlay = CreateBox(root, 0, 0, sw, sh, { 0, 0, 0, 0.36 }, NextName('VC_OVR_'))
        pcall(function() _rootOverlay:SetVisible(true); _rootOverlay:SetLevel(2) end)
    end

    local pAlpha = ((S.sliders.Opacity or 100) / 100) * ((S.sliders.PanelAlpha or 100) / 100)
    if S.toggles.Transparent then pAlpha = pAlpha * 0.65 end

    local panel = CreateBox(root, S.panelX, S.panelY, pw, ph, { 0, 0, 0, 0 }, NextName('VC_PNL_'))
    if not panel then return end
    pcall(function() panel:SetVisible(true); panel:SetLevel(1); panel:SetAlwaysOnTop(true) end)

    -- Soft multi-layer outer glow halo (when Glow Border is ON)
    if S.toggles.GlowBorder then
        for g = 3, 1, -1 do
            local ga = 0.10 * (4 - g)
            DrawRoundedBox(panel, -g * 2, -g * 2, pw + g * 4, ph + g * 4, 8, { thm.accentHi[1], thm.accentHi[2], thm.accentHi[3], ga })
        end
    end

    -- Outer Rounded Theme Border Frame
    local outerRad = S.toggles.SoftEdges and math.floor(10 * sc) or math.floor(6 * sc)
    DrawRoundedBox(panel, 0, 0, pw, ph, outerRad, { thm.border[1], thm.border[2], thm.border[3], pAlpha })
    -- Subtle inner bright red/accent edge glow (1px)
    DrawRoundedBox(panel, 1, 1, pw - 2, ph - 2, math.max(1, outerRad - 1), { thm.accent[1], thm.accent[2], thm.accent[3], pAlpha * 0.45 })

    -- Inner Body
    local inW = pw - bdr * 2
    local inH = ph - bdr * 2
    local body = DrawRoundedBox(panel, bdr, bdr, inW, inH, math.max(2, outerRad - bdr), { thm.content[1], thm.content[2], thm.content[3], pAlpha })

    -- LEFT SIDEBAR (Smooth 12-band vertical gradient!)
    local sidebar = DrawGradV(body, 0, 0, sideW, inH, thm.sidebar, thm.sidebarBot, 12, pAlpha)
    CreateBox(body, sideW, 0, 1, inH, thm.cardBdr)

    -- Logo Area at Top of Sidebar (Draggable Handle)
    local logoH = math.floor(46 * sc)
    local logoBox = CreateBox(sidebar, 0, 0, sideW, logoH, { 0, 0, 0, 0 })
    DrawBrandLogo(logoBox, math.floor(sideW / 2), math.floor(9 * sc), thm, sc)
    BindDrag(logoBox, panel,
        function() return not S.toggles.LockMenu end,
        function(nx, ny) S.panelX, S.panelY = nx, ny end
    )

    -- Sidebar Navigation Items
    local navVp = CreateBox(sidebar, 0, logoH, sideW, inH - logoH - 4, { 0, 0, 0, 0 })
    pcall(function() navVp:SetClipChild(true) end)
    local navInner = CreateBox(navVp, 0, 0, sideW, math.floor(460 * sc), { 0, 0, 0, 0 })
    local ny = math.floor(2 * sc)
    local txtCol = CurTextCol()

    for _, grp in ipairs(SIDEBAR_GROUPS) do
        local gh = math.floor(16 * sc)
        MakeText(navInner, math.floor(11 * sc), ny, sideW - math.floor(18 * sc), gh,
            grp.header, C('#8C909C'), 0.68 * sc, HorizontalAlignment.Left, VerticalAlignment.Center)
        ny = ny + gh + math.floor(2 * sc)
        for _, tb in ipairs(grp.tabs) do
            local th = math.floor(24 * sc)
            local isAct = (S.activeTab == tb.id)
            local rw = sideW - math.floor(16 * sc)
            local row = CreateBox(navInner, math.floor(8 * sc), ny, rw, th, { 0, 0, 0, 0 })
            if isAct then
                -- Smooth 10-band horizontal gradient rounded active tab pill!
                DrawGradH(row, 0, 0, rw, th, thm.accentHi, thm.accentDark, 10, 0.96, true)
                CreateBox(row, 2, 0, rw - 4, 1, C('#FFFFFF', 0.22))
            end
            local icoCol = isAct and C('#FFFFFF') or C('#C2C6D0')
            DrawMicroIcon(row, tb.icon, math.floor(8 * sc), math.floor(6 * sc), icoCol, sc)
            MakeText(row, math.floor(26 * sc), 0, rw - math.floor(30 * sc), th,
                tb.label, isAct and C('#FFFFFF') or txtCol, TScale(0.76 * sc), HorizontalAlignment.Left, VerticalAlignment.Center)
            BindTap(row, function()
                S.activeTab = tb.id
                VClient_RebuildPanel()
            end)
            ny = ny + th + math.floor(3 * sc)
        end
        ny = ny + math.floor(2 * sc)
    end

    local navMaxScr = math.max(0, ny - (inH - logoH - 4))
    if navMaxScr > 0 then
        local nSY, nTY, nS0, nDr = 0, 0, 0, false
        pcall(function()
            navVp:SetTouchable(true)
            navVp:registerEvent(EV_DOWN, function(a)
                local p = a and a.position
                if p then nTY = p.y or 0; nS0 = nSY; nDr = true end
            end)
            navVp:registerEvent(EV_MOVE, function(a)
                if not nDr then return end
                local p = a and a.position
                if not p then return end
                local v = nS0 + ((p.y or 0) - nTY)
                if v > 0 then v = 0 end
                if v < -navMaxScr then v = -navMaxScr end
                nSY = v
                pcall(function() navInner:SetYPosition({ 0, nSY }) end)
            end)
            navVp:registerEvent(EV_UP, function() nDr = false end)
            navVp:registerEvent(EV_CANCEL, function() nDr = false end)
        end)
    end

    -- RIGHT AREA: Top Subtab Bar (Smooth 10-band vertical theme gradient!)
    local rightX = sideW + 1
    local rightW = inW - rightX
    local topBar = DrawGradV(body, rightX, 0, rightW, topH, thm.topbar, thm.topbarGrad, 10, pAlpha)
    CreateBox(body, rightX, topH, rightW, 1, thm.cardBdr)

    BindDrag(topBar, panel,
        function() return not S.toggles.LockMenu end,
        function(nx, ny) S.panelX, S.panelY = nx, ny end
    )

    local tabDef = TAB_CONTENT[S.activeTab] or TAB_CONTENT.Main
    local subs = tabDef.subs or { 'System' }
    local curSub = S.activeSub[S.activeTab]
    if not curSub or not tabDef.pages[curSub] then
        curSub = subs[1]
        S.activeSub[S.activeTab] = curSub
    end

    local closeSz = math.floor(24 * sc)
    local availSubW = rightW - closeSz - math.floor(26 * sc)
    local pillW = math.min(math.floor(92 * sc), math.floor(availSubW / math.max(1, #subs)) - math.floor(4 * sc))
    local pillH = math.floor(24 * sc)
    local pillY = math.floor((topH - pillH) / 2)
    for i, sname in ipairs(subs) do
        local isAct = (sname == curSub)
        local px = math.floor(10 * sc) + (i - 1) * (pillW + math.floor(4 * sc))
        local sb = CreateBox(topBar, px, pillY, pillW, pillH, { 0, 0, 0, 0 })
        if isAct then
            if thm.logo == 'VI' then
                DrawGradH(sb, 0, 0, pillW, pillH, C('#E02B78'), C('#F07840'), 10, 0.98, true)
            else
                DrawGradH(sb, 0, 0, pillW, pillH, thm.accentHi, thm.accent, 8, 0.98, true)
            end
            CreateBox(sb, 2, 0, pillW - 4, 1, C('#FFFFFF', 0.25))
        end
        MakeText(sb, 0, 0, pillW, pillH, sname, isAct and C('#FFFFFF') or C('#A5AAB4'), TScale(0.76 * sc), HorizontalAlignment.Center, VerticalAlignment.Center)
        BindTap(sb, function()
            S.activeSub[S.activeTab] = sname
            VClient_RebuildPanel()
        end)
    end

    -- Close 'X' Button with pixel-drawn X
    local xBtn = DrawRoundedCard(topBar, rightW - closeSz - math.floor(8 * sc), math.floor((topH - closeSz) / 2), closeSz, closeSz, 3, C('#14131A'), thm.cardBdr)
    DrawCloseX(xBtn, closeSz, C('#E2E4EC'))
    BindTap(xBtn, function()
        S.open = false
        VClient_RebuildPanel()
    end)

    -- MAIN CONTENT AREA
    local contentY = topH + 1
    local contentH = inH - contentY
    local content = CreateBox(body, rightX, contentY, rightW, contentH, { 0, 0, 0, 0 })

    local pageDef = tabDef.pages[curSub]
    if pageDef then
        if pageDef.special == 'skins' then
            BuildSkinsPage(content, rightW, contentH, thm, sc)
        elseif pageDef.special == 'chat_picker' then
            BuildChatPickerPage(content, rightW, contentH, thm, sc)
        else
            local pad = math.floor(12 * sc)
            local gap = math.floor(10 * sc)
            local showL = (S.toggles.LeftPanel ~= false)
            local showR = (S.toggles.RightPanel ~= false)
            local colH = contentH - pad * 2
            if showL and showR then
                local colW = math.floor((rightW - pad * 2 - gap) / 2)
                BuildScrollColumn(content, pad, pad, colW, colH, pageDef.leftTitle, pageDef.left or {}, thm, sc)
                BuildScrollColumn(content, pad + colW + gap, pad, colW, colH, pageDef.rightTitle, pageDef.right or {}, thm, sc)
            elseif showL then
                BuildScrollColumn(content, pad, pad, rightW - pad * 2, colH, pageDef.leftTitle, pageDef.left or {}, thm, sc)
            elseif showR then
                BuildScrollColumn(content, pad, pad, rightW - pad * 2, colH, pageDef.rightTitle, pageDef.right or {}, thm, sc)
            end
        end
    end

    _rootPanel = panel
end

function VClient_EnsureUI(force)
    if force or not _rootIcon then
        VClient_RebuildIcon()
    end
    if S.open and not _rootPanel then
        VClient_RebuildPanel()
    end
end
_G.EnsureMenuUI = VClient_EnsureUI

-- Auto-init UI
pcall(function()
    if LuaTimer and LuaTimer.scheduleTimer then
        LuaTimer:scheduleTimer(function() pcall(VClient_EnsureUI, true) end, 250, 1)
    else
        pcall(VClient_EnsureUI, true)
    end
end)
