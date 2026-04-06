--[[
    Akii Library — UI + Utilitaires pour Roblox
    UI      : Akii.new(title)  → Window  → Window:Tab(name) → tab:Button/Toggle/Slider/Input/Label/Separator
    Notify  : Window:Notify({ Text, Duration })
    Utils   : Akii.SetFly / SetNoClip / SetESP / SetWalkSpeed / SetJumpPower /
              SetInfJump / SetFlySpeed / TeleportTo / SetKillAura / Destroy
    Keybind : Insert pour afficher/masquer le HUD
]]

local Akii = {}
Akii.__index = Akii

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

-- ═══════════════════════════════════════════════════
--  PALETTE
-- ═══════════════════════════════════════════════════
local C = {
    Bg          = Color3.fromRGB(10,  10,  14),
    Panel       = Color3.fromRGB(16,  16,  22),
    Card        = Color3.fromRGB(22,  22,  32),
    CardHover   = Color3.fromRGB(30,  30,  44),
    Accent      = Color3.fromRGB(0,   220, 200),
    AccentDim   = Color3.fromRGB(0,   140, 128),
    Danger      = Color3.fromRGB(255, 60,  90),
    On          = Color3.fromRGB(0,   220, 120),
    Off         = Color3.fromRGB(55,  55,  75),
    Text        = Color3.fromRGB(220, 220, 235),
    Sub         = Color3.fromRGB(110, 110, 140),
    Border      = Color3.fromRGB(40,  40,  60),
    TabInactive = Color3.fromRGB(16,  16,  22),
    White       = Color3.fromRGB(255, 255, 255),
}

local FONT     = Enum.Font.Code
local FONTBOLD = Enum.Font.GothamBold
local SPEED    = 0.18

-- ═══════════════════════════════════════════════════
--  UTILITAIRES UI INTERNES
-- ═══════════════════════════════════════════════════
local function tw(obj, props, t)
    TweenService:Create(obj, TweenInfo.new(t or SPEED, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props):Play()
end

local function uiCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 6)
    c.Parent = parent
    return c
end

local function uiStroke(parent, color, thick)
    local s = Instance.new("UIStroke")
    s.Color     = color or C.Border
    s.Thickness = thick or 1
    s.Parent    = parent
    return s
end

local function uiLabel(parent, text, size, color, font, xa)
    local l = Instance.new("TextLabel")
    l.Text                   = text or ""
    l.TextSize               = size or 13
    l.TextColor3             = color or C.Text
    l.Font                   = font or FONT
    l.BackgroundTransparency = 1
    l.TextXAlignment         = xa or Enum.TextXAlignment.Left
    l.Size                   = UDim2.new(1, 0, 1, 0)
    l.TextTruncate           = Enum.TextTruncate.AtEnd
    l.Parent                 = parent
    return l
end

local function makeDraggable(handle, target)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging  = true
            dragStart = inp.Position
            startPos  = target.Position
            inp.Changed:Connect(function()
                if inp.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            local d = inp.Position - dragStart
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)
end

-- ═══════════════════════════════════════════════════
--  FENÊTRE PRINCIPALE
-- ═══════════════════════════════════════════════════
function Akii.new(title)
    local self    = setmetatable({}, Akii)
    self._tabs    = {}
    self._sg      = nil
    self._main    = nil

    local sg = Instance.new("ScreenGui")
    sg.Name           = "AkiiHub"
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.ResetOnSpawn   = false
    sg.Parent         = LocalPlayer:WaitForChild("PlayerGui")
    self._sg = sg

    local main = Instance.new("Frame")
    main.Name                = "Main"
    main.BackgroundColor3    = C.Bg
    main.Size                = UDim2.new(0, 380, 0, 420)
    main.Position            = UDim2.new(0.5, -190, 0.5, -210)
    main.ClipsDescendants    = false
    main.Parent              = sg
    uiCorner(main, 8)
    uiStroke(main, C.Accent, 1).Transparency = 0.55
    self._main = main

    -- Barre de titre
    local titleBar = Instance.new("Frame")
    titleBar.Name             = "TitleBar"
    titleBar.BackgroundColor3 = C.Panel
    titleBar.Size             = UDim2.new(1, 0, 0, 34)
    titleBar.Parent           = main
    uiCorner(titleBar, 8)

    local accentLine = Instance.new("Frame")
    accentLine.BackgroundColor3 = C.Accent
    accentLine.Size             = UDim2.new(0, 3, 1, -8)
    accentLine.Position         = UDim2.new(0, 0, 0, 4)
    accentLine.BorderSizePixel  = 0
    accentLine.Parent           = titleBar
    uiCorner(accentLine, 2)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Text                    = (title or "Akii"):upper()
    titleLbl.TextColor3              = C.Accent
    titleLbl.Font                    = FONTBOLD
    titleLbl.TextSize                = 13
    titleLbl.BackgroundTransparency  = 1
    titleLbl.Size                    = UDim2.new(1, -80, 1, 0)
    titleLbl.Position                = UDim2.new(0, 14, 0, 0)
    titleLbl.TextXAlignment          = Enum.TextXAlignment.Left
    titleLbl.TextStrokeColor3        = C.Accent
    titleLbl.TextStrokeTransparency  = 0.85
    titleLbl.Parent                  = titleBar

    -- Bouton fermer
    local closeBtn = Instance.new("TextButton")
    closeBtn.Text                = "✕"
    closeBtn.Font                = FONTBOLD
    closeBtn.TextSize            = 13
    closeBtn.TextColor3          = C.Sub
    closeBtn.BackgroundTransparency = 1
    closeBtn.Size                = UDim2.new(0, 30, 1, 0)
    closeBtn.Position            = UDim2.new(1, -30, 0, 0)
    closeBtn.Parent              = titleBar
    closeBtn.MouseButton1Click:Connect(function()
        tw(main, {Size = UDim2.new(0, 380, 0, 0)}, 0.25)
        task.wait(0.28)
        sg:Destroy()
    end)
    closeBtn.MouseEnter:Connect(function() tw(closeBtn, {TextColor3 = C.Danger}, 0.12) end)
    closeBtn.MouseLeave:Connect(function() tw(closeBtn, {TextColor3 = C.Sub},    0.12) end)

    -- Bouton minimiser
    local minBtn = Instance.new("TextButton")
    minBtn.Text                 = "–"
    minBtn.Font                 = FONTBOLD
    minBtn.TextSize             = 15
    minBtn.TextColor3           = C.Sub
    minBtn.BackgroundTransparency = 1
    minBtn.Size                 = UDim2.new(0, 30, 1, 0)
    minBtn.Position             = UDim2.new(1, -60, 0, 0)
    minBtn.Parent               = titleBar

    self._minimized = false
    self._fullSize  = main.Size
    minBtn.MouseButton1Click:Connect(function()
        if self._minimized then
            tw(main, {Size = self._fullSize}, 0.25)
        else
            self._fullSize = main.Size
            tw(main, {Size = UDim2.new(0, 380, 0, 34)}, 0.25)
        end
        self._minimized = not self._minimized
    end)
    minBtn.MouseEnter:Connect(function() tw(minBtn, {TextColor3 = C.Accent}, 0.12) end)
    minBtn.MouseLeave:Connect(function() tw(minBtn, {TextColor3 = C.Sub},    0.12) end)

    makeDraggable(titleBar, main)

    -- Barre d'onglets
    local tabBar = Instance.new("Frame")
    tabBar.Name                   = "TabBar"
    tabBar.BackgroundColor3       = C.Panel
    tabBar.BackgroundTransparency = 0.2
    tabBar.Size                   = UDim2.new(1, 0, 0, 30)
    tabBar.Position               = UDim2.new(0, 0, 0, 34)
    tabBar.ClipsDescendants       = true
    tabBar.Parent                 = main
    self._tabBar = tabBar

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.SortOrder     = Enum.SortOrder.LayoutOrder
    tabLayout.Padding       = UDim.new(0, 1)
    tabLayout.Parent        = tabBar

    -- Zone de contenu
    local content = Instance.new("Frame")
    content.Name                  = "Content"
    content.BackgroundTransparency = 1
    content.Size                  = UDim2.new(1, 0, 1, -68)
    content.Position              = UDim2.new(0, 0, 0, 66)
    content.ClipsDescendants      = true
    content.Parent                = main
    self._content = content

    -- Keybind Insert
    UserInputService.InputBegan:Connect(function(inp, proc)
        if proc then return end
        if inp.KeyCode == Enum.KeyCode.Insert then
            sg.Enabled = not sg.Enabled
        end
    end)

    -- Animation d'ouverture
    main.Size = UDim2.new(0, 380, 0, 0)
    task.defer(function()
        task.wait(0.05)
        tw(main, {Size = UDim2.new(0, 380, 0, 420)}, 0.35)
    end)

    return self
end

-- ═══════════════════════════════════════════════════
--  ONGLETS
-- ═══════════════════════════════════════════════════
local TabElement = {}
TabElement.__index = TabElement

function Akii:Tab(name)
    local tabCount = #self._tabs + 1

    local btn = Instance.new("TextButton")
    btn.Name                    = name
    btn.Text                    = name
    btn.Font                    = FONT
    btn.TextSize                = 12
    btn.TextColor3              = C.Sub
    btn.BackgroundColor3        = C.TabInactive
    btn.BackgroundTransparency  = 0
    btn.AutoButtonColor         = false
    btn.Size                    = UDim2.new(0, 90, 1, 0)
    btn.LayoutOrder             = tabCount
    btn.Parent                  = self._tabBar

    local underline = Instance.new("Frame")
    underline.BackgroundColor3       = C.Accent
    underline.Size                   = UDim2.new(1, 0, 0, 2)
    underline.Position               = UDim2.new(0, 0, 1, -2)
    underline.BorderSizePixel        = 0
    underline.BackgroundTransparency = 1
    underline.Parent                 = btn

    local scroll = Instance.new("ScrollingFrame")
    scroll.Name                   = "Tab_" .. name
    scroll.BackgroundTransparency = 1
    scroll.Size                   = UDim2.new(1, 0, 1, 0)
    scroll.CanvasSize             = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize    = Enum.AutomaticSize.Y
    scroll.ScrollBarThickness     = 2
    scroll.ScrollBarImageColor3   = C.Accent
    scroll.ScrollBarImageTransparency = 0.3
    scroll.Visible                = false
    scroll.Parent                 = self._content

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding   = UDim.new(0, 5)
    layout.Parent    = scroll

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft   = UDim.new(0, 10)
    pad.PaddingRight  = UDim.new(0, 10)
    pad.PaddingTop    = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 10)
    pad.Parent        = scroll

    local tabObj = setmetatable({ _scroll = scroll, _btn = btn, _under = underline, _order = 0, _win = self }, TabElement)

    btn.MouseButton1Click:Connect(function() self:_showTab(tabObj) end)
    table.insert(self._tabs, tabObj)
    if tabCount == 1 then task.defer(function() self:_showTab(tabObj) end) end

    return tabObj
end

function Akii:_showTab(tabObj)
    for _, t in ipairs(self._tabs) do
        t._scroll.Visible = false
        tw(t._btn,   {TextColor3 = C.Sub,    BackgroundColor3 = C.TabInactive}, 0.15)
        tw(t._under, {BackgroundTransparency = 1}, 0.15)
    end
    tabObj._scroll.Visible = true
    tw(tabObj._btn,   {TextColor3 = C.Accent, BackgroundColor3 = C.Card}, 0.15)
    tw(tabObj._under, {BackgroundTransparency = 0}, 0.15)
end

local function newCard(parent, height, order)
    local f = Instance.new("Frame")
    f.BackgroundColor3 = C.Card
    f.Size             = UDim2.new(1, 0, 0, height)
    f.BorderSizePixel  = 0
    f.LayoutOrder      = order
    f.Parent           = parent
    uiCorner(f, 5)
    return f
end

function TabElement:Button(cfg)
    cfg = cfg or {}
    self._order = self._order + 1
    local card  = newCard(self._scroll, 34, self._order)

    local btn = Instance.new("TextButton")
    btn.Text                = cfg.Text or "Button"
    btn.Font                = FONT
    btn.TextSize            = 13
    btn.TextColor3          = C.Text
    btn.BackgroundTransparency = 1
    btn.Size                = UDim2.new(1, 0, 1, 0)
    btn.AutoButtonColor     = false
    btn.Parent              = card

    local bar = Instance.new("Frame")
    bar.BackgroundColor3 = C.Accent
    bar.Size             = UDim2.new(0, 3, 0, 18)
    bar.Position         = UDim2.new(0, 0, 0.5, -9)
    bar.BorderSizePixel  = 0
    bar.Parent           = card
    uiCorner(bar, 2)

    btn.MouseEnter:Connect(function()    tw(card, {BackgroundColor3 = C.CardHover}, 0.12) end)
    btn.MouseLeave:Connect(function()    tw(card, {BackgroundColor3 = C.Card},      0.12) end)
    btn.MouseButton1Click:Connect(function()
        tw(card, {BackgroundColor3 = C.AccentDim}, 0.07)
        task.wait(0.07)
        tw(card, {BackgroundColor3 = C.Card}, 0.12)
        if cfg.Callback then cfg.Callback() end
    end)
end

function TabElement:Toggle(cfg)
    cfg = cfg or {}
    self._order = self._order + 1
    local state = cfg.Default or false
    local card  = newCard(self._scroll, 34, self._order)

    local lbl = Instance.new("TextLabel")
    lbl.Text                = cfg.Text or "Toggle"
    lbl.Font                = FONT
    lbl.TextSize            = 13
    lbl.TextColor3          = C.Text
    lbl.BackgroundTransparency = 1
    lbl.Size                = UDim2.new(1, -54, 1, 0)
    lbl.Position            = UDim2.new(0, 12, 0, 0)
    lbl.TextXAlignment      = Enum.TextXAlignment.Left
    lbl.Parent              = card

    local track = Instance.new("Frame")
    track.Size             = UDim2.new(0, 34, 0, 16)
    track.Position         = UDim2.new(1, -44, 0.5, -8)
    track.BackgroundColor3 = state and C.On or C.Off
    track.BorderSizePixel  = 0
    track.Parent           = card
    uiCorner(track, 8)

    local knob = Instance.new("Frame")
    knob.Size             = UDim2.new(0, 12, 0, 12)
    knob.Position         = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
    knob.BackgroundColor3 = C.White
    knob.BorderSizePixel  = 0
    knob.Parent           = track
    uiCorner(knob, 6)

    local function update(val)
        state = val
        tw(track, {BackgroundColor3 = state and C.On or C.Off}, 0.15)
        tw(knob,  {Position = state and UDim2.new(1,-14,0.5,-6) or UDim2.new(0,2,0.5,-6)}, 0.15)
        if cfg.Callback then cfg.Callback(state) end
    end

    local hit = Instance.new("TextButton")
    hit.Text               = ""
    hit.BackgroundTransparency = 1
    hit.Size               = UDim2.new(1, 0, 1, 0)
    hit.ZIndex             = 5
    hit.Parent             = card
    hit.MouseButton1Click:Connect(function() update(not state) end)

    return {
        Set = function(_, v) if v ~= state then update(v) end end,
        Get = function() return state end,
    }
end

function TabElement:Slider(cfg)
    cfg = cfg or {}
    self._order = self._order + 1
    local min   = cfg.Min     or 0
    local max   = cfg.Max     or 100
    local val   = cfg.Default or min
    local card  = newCard(self._scroll, 50, self._order)

    local topRow = Instance.new("Frame")
    topRow.BackgroundTransparency = 1
    topRow.Size     = UDim2.new(1, -16, 0, 20)
    topRow.Position = UDim2.new(0, 8, 0, 6)
    topRow.Parent   = card

    uiLabel(topRow, cfg.Text or "Slider", 12, C.Sub).Size = UDim2.new(1, -40, 1, 0)

    local valLbl = Instance.new("TextLabel")
    valLbl.Text                 = tostring(val)
    valLbl.Font                 = FONTBOLD
    valLbl.TextSize             = 12
    valLbl.TextColor3           = C.Accent
    valLbl.BackgroundTransparency = 1
    valLbl.Size                 = UDim2.new(0, 38, 1, 0)
    valLbl.Position             = UDim2.new(1, -38, 0, 0)
    valLbl.TextXAlignment       = Enum.TextXAlignment.Right
    valLbl.Parent               = topRow

    local rail = Instance.new("Frame")
    rail.BackgroundColor3 = C.Off
    rail.Size             = UDim2.new(1, -16, 0, 4)
    rail.Position         = UDim2.new(0, 8, 0, 34)
    rail.BorderSizePixel  = 0
    rail.Parent           = card
    uiCorner(rail, 2)

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = C.Accent
    fill.Size             = UDim2.new((val - min) / (max - min), 0, 1, 0)
    fill.BorderSizePixel  = 0
    fill.Parent           = rail
    uiCorner(fill, 2)

    local knob = Instance.new("Frame")
    knob.BackgroundColor3 = C.White
    knob.Size             = UDim2.new(0, 10, 0, 10)
    knob.Position         = UDim2.new((val - min) / (max - min), -5, 0.5, -5)
    knob.ZIndex           = 3
    knob.Parent           = rail
    uiCorner(knob, 5)
    uiStroke(knob, C.Accent, 1).Transparency = 0.3

    local function setVal(px)
        local rel  = math.clamp((px - rail.AbsolutePosition.X) / rail.AbsoluteSize.X, 0, 1)
        local step = cfg.Step or 1
        val = math.floor((min + rel * (max - min)) / step + 0.5) * step
        val = math.clamp(val, min, max)
        local pct = (val - min) / (max - min)
        fill.Size     = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -5, 0.5, -5)
        valLbl.Text   = tostring(val)
        if cfg.Callback then cfg.Callback(val) end
    end

    local sliding = false
    local hitBox  = Instance.new("TextButton")
    hitBox.Text                = ""
    hitBox.BackgroundTransparency = 1
    hitBox.Size                = UDim2.new(1, 0, 1, 0)
    hitBox.ZIndex              = 5
    hitBox.Parent              = rail
    hitBox.MouseButton1Down:Connect(function(x) sliding = true; setVal(x) end)
    UserInputService.InputChanged:Connect(function(inp)
        if sliding and inp.UserInputType == Enum.UserInputType.MouseMovement then setVal(inp.Position.X) end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end
    end)

    return {
        Set = function(_, v)
            val = math.clamp(v, min, max)
            local pct = (val - min) / (max - min)
            fill.Size     = UDim2.new(pct, 0, 1, 0)
            knob.Position = UDim2.new(pct, -5, 0.5, -5)
            valLbl.Text   = tostring(val)
        end,
        Get = function() return val end,
    }
end

function TabElement:Input(cfg)
    cfg = cfg or {}
    self._order = self._order + 1
    local card  = newCard(self._scroll, 34, self._order)

    local box = Instance.new("TextBox")
    box.PlaceholderText         = cfg.Placeholder or "Entrer une valeur..."
    box.PlaceholderColor3       = C.Sub
    box.Text                    = cfg.Default or ""
    box.Font                    = FONT
    box.TextSize                = 13
    box.TextColor3              = C.Text
    box.BackgroundTransparency  = 1
    box.Size                    = UDim2.new(1, -16, 1, 0)
    box.Position                = UDim2.new(0, 8, 0, 0)
    box.ClearTextOnFocus        = false
    box.Parent                  = card

    local s = uiStroke(card, C.Border, 1)
    box.Focused:Connect(function()         tw(s, {Color = C.Accent}, 0.15) end)
    box.FocusLost:Connect(function(enter)
        tw(s, {Color = C.Border}, 0.15)
        if enter and cfg.Callback then cfg.Callback(box.Text) end
    end)

    return box
end

function TabElement:Label(text)
    self._order = self._order + 1
    local f = Instance.new("Frame")
    f.BackgroundTransparency = 1
    f.Size        = UDim2.new(1, 0, 0, 22)
    f.LayoutOrder = self._order
    f.Parent      = self._scroll

    local l = Instance.new("TextLabel")
    l.Text                   = text or ""
    l.Font                   = FONTBOLD
    l.TextSize               = 11
    l.TextColor3             = C.Accent
    l.BackgroundTransparency = 1
    l.Size                   = UDim2.new(1, 0, 1, 0)
    l.Position               = UDim2.new(0, 4, 0, 0)
    l.TextXAlignment         = Enum.TextXAlignment.Left
    l.Parent                 = f
    return l
end

function TabElement:Separator()
    self._order = self._order + 1
    local f = Instance.new("Frame")
    f.BackgroundColor3 = C.Border
    f.BorderSizePixel  = 0
    f.Size             = UDim2.new(1, 0, 0, 1)
    f.LayoutOrder      = self._order
    f.Parent           = self._scroll
end

-- ═══════════════════════════════════════════════════
--  NOTIFICATION
-- ═══════════════════════════════════════════════════
function Akii:Notify(cfg)
    cfg = cfg or {}
    local dur = cfg.Duration or 3

    local notif = Instance.new("Frame")
    notif.BackgroundColor3 = C.Panel
    notif.Size             = UDim2.new(0, 260, 0, 46)
    notif.Position         = UDim2.new(1, 20, 1, -56)
    notif.AnchorPoint      = Vector2.new(1, 1)
    notif.Parent           = self._sg
    uiCorner(notif, 6)
    uiStroke(notif, C.Accent, 1).Transparency = 0.5

    local bar = Instance.new("Frame")
    bar.BackgroundColor3 = C.Accent
    bar.Size             = UDim2.new(0, 3, 1, -10)
    bar.Position         = UDim2.new(0, 0, 0, 5)
    bar.BorderSizePixel  = 0
    bar.Parent           = notif
    uiCorner(bar, 2)

    local txt = Instance.new("TextLabel")
    txt.Text                   = cfg.Text or ""
    txt.Font                   = FONT
    txt.TextSize               = 12
    txt.TextColor3             = C.Text
    txt.BackgroundTransparency = 1
    txt.Size                   = UDim2.new(1, -18, 1, 0)
    txt.Position               = UDim2.new(0, 14, 0, 0)
    txt.TextXAlignment         = Enum.TextXAlignment.Left
    txt.TextWrapped            = true
    txt.Parent                 = notif

    local prog = Instance.new("Frame")
    prog.BackgroundColor3       = C.Accent
    prog.BackgroundTransparency = 0.5
    prog.Size                   = UDim2.new(1, 0, 0, 2)
    prog.Position               = UDim2.new(0, 0, 1, -2)
    prog.BorderSizePixel        = 0
    prog.Parent                 = notif
    uiCorner(prog, 1)

    tw(notif, {Position = UDim2.new(1, -16, 1, -56)}, 0.25)
    TweenService:Create(prog, TweenInfo.new(dur, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 0, 2)}):Play()
    task.delay(dur, function()
        tw(notif, {Position = UDim2.new(1, 20, 1, -56)}, 0.2)
        task.wait(0.22)
        notif:Destroy()
    end)
end

-- ═══════════════════════════════════════════════════
--  UTILITAIRES GAMEPLAY (internes)
-- ═══════════════════════════════════════════════════
local connections = {}

local function getCharacter()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end

local function getHumanoid()
    local char = getCharacter()
    return char:WaitForChild("Humanoid")
end

local function getRootPart()
    local char = getCharacter()
    return char:WaitForChild("HumanoidRootPart")
end

local function disconnect(key)
    if connections[key] then
        connections[key]:Disconnect()
        connections[key] = nil
    end
end

-- ═══════════════════════════════════════════════════
--  WALKSPEED
-- ═══════════════════════════════════════════════════
function Akii.SetWalkSpeed(speed)
    local hum = getHumanoid()
    if hum then
        hum.WalkSpeed = speed or 16
    end
end

function Akii.ResetWalkSpeed()
    Akii.SetWalkSpeed(16)
end

-- ═══════════════════════════════════════════════════
--  JUMPPOWER
-- ═══════════════════════════════════════════════════
function Akii.SetJumpPower(power)
    local hum = getHumanoid()
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = power or 50
    end
end

function Akii.ResetJumpPower()
    Akii.SetJumpPower(50)
end

-- ═══════════════════════════════════════════════════
--  INFINITE JUMP
-- ═══════════════════════════════════════════════════
local infJumpEnabled = false

function Akii.SetInfJump(state)
    infJumpEnabled = state
    disconnect("infJump")
    if state then
        connections["infJump"] = UserInputService.JumpRequest:Connect(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end
end

-- ═══════════════════════════════════════════════════
--  FLY
-- ═══════════════════════════════════════════════════
local flyEnabled  = false
local FLY_SPEED   = 60

function Akii.SetFlySpeed(speed)
    FLY_SPEED = speed or 60
end

function Akii.SetFly(state)
    flyEnabled = state
    disconnect("fly")

    local char = LocalPlayer.Character
    if not char then return end

    local root  = char:FindFirstChild("HumanoidRootPart")
    local hum   = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end

    if state then
        hum.PlatformStand = true

        local bodyVel = Instance.new("BodyVelocity")
        bodyVel.Name          = "AkiiFlyVelocity"
        bodyVel.Velocity      = Vector3.zero
        bodyVel.MaxForce      = Vector3.new(1e5, 1e5, 1e5)
        bodyVel.Parent        = root

        local bodyGyro = Instance.new("BodyGyro")
        bodyGyro.Name       = "AkiiFlyGyro"
        bodyGyro.MaxTorque  = Vector3.new(1e5, 1e5, 1e5)
        bodyGyro.D          = 100
        bodyGyro.Parent     = root

        connections["fly"] = RunService.RenderStepped:Connect(function()
            if not flyEnabled then return end

            local cam   = workspace.CurrentCamera
            local dir   = Vector3.zero

            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector     end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector     end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector    end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector    end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0)   end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0,1,0) end

            if dir.Magnitude > 0 then
                dir = dir.Unit
            end

            bodyVel.Velocity = dir * FLY_SPEED
            bodyGyro.CFrame  = cam.CFrame
        end)
    else
        hum.PlatformStand = false

        local root2 = char:FindFirstChild("HumanoidRootPart")
        if root2 then
            local bv = root2:FindFirstChild("AkiiFlyVelocity")
            local bg = root2:FindFirstChild("AkiiFlyGyro")
            if bv then bv:Destroy() end
            if bg then bg:Destroy() end
        end
    end
end

-- ═══════════════════════════════════════════════════
--  NOCLIP
-- ═══════════════════════════════════════════════════
local noclipEnabled = false

function Akii.SetNoClip(state)
    noclipEnabled = state
    disconnect("noclip")

    if state then
        connections["noclip"] = RunService.Stepped:Connect(function()
            local char = LocalPlayer.Character
            if not char then return end
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end)
    else
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end
end

-- ═══════════════════════════════════════════════════
--  ESP
-- ═══════════════════════════════════════════════════
local espEnabled  = false
local espBoxes    = {}
local ESP_COLOR   = Color3.fromRGB(255, 50, 50)

local function makeESPBillboard(player)
    local char = player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local bb = Instance.new("BillboardGui")
    bb.Name            = "AkiiESP"
    bb.Size            = UDim2.new(0, 60, 0, 20)
    bb.StudsOffset     = Vector3.new(0, 3.5, 0)
    bb.AlwaysOnTop     = true
    bb.Parent          = root

    local label = Instance.new("TextLabel")
    label.Text              = player.Name
    label.TextColor3        = ESP_COLOR
    label.BackgroundTransparency = 1
    label.Font              = Enum.Font.GothamBold
    label.TextSize          = 13
    label.Size              = UDim2.new(1, 0, 1, 0)
    label.TextStrokeTransparency = 0.4
    label.Parent            = bb

    espBoxes[player.UserId] = bb
end

local function removeESP(player)
    if espBoxes[player.UserId] then
        espBoxes[player.UserId]:Destroy()
        espBoxes[player.UserId] = nil
    end
end

function Akii.SetESPColor(color)
    ESP_COLOR = color
    for _, bb in pairs(espBoxes) do
        local lbl = bb:FindFirstChildOfClass("TextLabel")
        if lbl then lbl.TextColor3 = color end
    end
end

function Akii.SetESP(state)
    espEnabled = state
    disconnect("espAdded")
    disconnect("espRemoving")

    if state then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                makeESPBillboard(player)

                disconnect("espChar_" .. player.UserId)
                connections["espChar_" .. player.UserId] = player.CharacterAdded:Connect(function()
                    task.wait(0.1)
                    if espEnabled then makeESPBillboard(player) end
                end)
            end
        end

        connections["espAdded"] = Players.PlayerAdded:Connect(function(player)
            if espEnabled then
                connections["espChar_" .. player.UserId] = player.CharacterAdded:Connect(function()
                    task.wait(0.1)
                    if espEnabled then makeESPBillboard(player) end
                end)
            end
        end)

        connections["espRemoving"] = Players.PlayerRemoving:Connect(function(player)
            removeESP(player)
            disconnect("espChar_" .. player.UserId)
        end)
    else
        for _, player in ipairs(Players:GetPlayers()) do
            removeESP(player)
            disconnect("espChar_" .. player.UserId)
        end
    end
end

-- ═══════════════════════════════════════════════════
--  TELEPORT
-- ═══════════════════════════════════════════════════
function Akii.TeleportTo(target)
    local root = getRootPart()
    if not root then return end

    if typeof(target) == "Vector3" then
        root.CFrame = CFrame.new(target + Vector3.new(0, 3, 0))
    elseif typeof(target) == "CFrame" then
        root.CFrame = target
    elseif typeof(target) == "Instance" and target:IsA("BasePart") then
        root.CFrame = target.CFrame + Vector3.new(0, 3, 0)
    elseif type(target) == "string" then
        local player = Players:FindFirstChild(target)
        if player and player.Character then
            local targetRoot = player.Character:FindFirstChild("HumanoidRootPart")
            if targetRoot then
                root.CFrame = targetRoot.CFrame + Vector3.new(0, 3, 0)
            end
        end
    end
end

-- ═══════════════════════════════════════════════════
--  KILL AURA  (méthode RP classique : brise les joints)
-- ═══════════════════════════════════════════════════
local killAuraEnabled = false
local KILL_RANGE      = 20

function Akii.SetKillAuraRange(range)
    KILL_RANGE = range or 20
end

function Akii.SetKillAura(state)
    killAuraEnabled = state
    disconnect("killAura")

    if state then
        connections["killAura"] = RunService.Heartbeat:Connect(function()
            if not killAuraEnabled then return end
            local char = LocalPlayer.Character
            if not char then return end
            local root = char:FindFirstChild("HumanoidRootPart")
            if not root then return end

            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    local enemyRoot = player.Character:FindFirstChild("HumanoidRootPart")
                    if enemyRoot then
                        local dist = (root.Position - enemyRoot.Position).Magnitude
                        if dist <= KILL_RANGE then
                            player.Character:BreakJoints()
                        end
                    end
                end
            end
        end)
    end
end

-- ═══════════════════════════════════════════════════
--  CLEANUP GLOBAL
-- ═══════════════════════════════════════════════════
function Akii.Destroy()
    Akii.SetFly(false)
    Akii.SetNoClip(false)
    Akii.SetESP(false)
    Akii.SetInfJump(false)
    Akii.SetKillAura(false)
    Akii.ResetWalkSpeed()
    Akii.ResetJumpPower()

    for key, conn in pairs(connections) do
        conn:Disconnect()
        connections[key] = nil
    end
end

return Akii
