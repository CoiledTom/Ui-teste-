--[[
    CoiledTomLib v1.0
    Modern Compact UI Library for Roblox
    Dark theme · Smooth animations · Premium feel
]]

local CoiledTomLib = {}
CoiledTomLib.__index = CoiledTomLib

local Players        = game:GetService("Players")
local TweenService   = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService     = game:GetService("RunService")
local HttpService    = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local Mouse       = LocalPlayer:GetMouse()

-- ─── Palette ────────────────────────────────────────────────────────────────

local C = {
    BG          = Color3.fromRGB(13,  13,  15),
    SURFACE     = Color3.fromRGB(20,  20,  24),
    PANEL       = Color3.fromRGB(26,  26,  32),
    BORDER      = Color3.fromRGB(40,  40,  50),
    ACCENT      = Color3.fromRGB(99,  102, 241),
    ACCENT_DIM  = Color3.fromRGB(60,  62,  160),
    ACCENT_GLOW = Color3.fromRGB(120, 123, 255),
    TEXT        = Color3.fromRGB(230, 230, 235),
    TEXT_DIM    = Color3.fromRGB(110, 110, 125),
    SUCCESS     = Color3.fromRGB(52,  211, 153),
    DANGER      = Color3.fromRGB(248, 113, 113),
    WARNING     = Color3.fromRGB(251, 191, 36),
    WHITE       = Color3.fromRGB(255, 255, 255),
    BLACK       = Color3.fromRGB(0,   0,   0),
    NOTIF_BG    = Color3.fromRGB(18,  18,  22),
}

-- ─── Tweening Helpers ────────────────────────────────────────────────────────

local function tween(obj, props, t, style, dir)
    local info = TweenInfo.new(t or 0.18, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out)
    TweenService:Create(obj, info, props):Play()
end

local function spring(obj, props, t)
    tween(obj, props, t or 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

-- ─── Instance Factory ────────────────────────────────────────────────────────

local function new(class, props, parent)
    local i = Instance.new(class)
    for k, v in pairs(props or {}) do i[k] = v end
    if parent then i.Parent = parent end
    return i
end

local function frame(props, parent)
    props.BackgroundColor3 = props.BackgroundColor3 or C.PANEL
    return new("Frame", props, parent)
end

local function label(props, parent)
    props.Font              = props.Font         or Enum.Font.GothamMedium
    props.TextColor3        = props.TextColor3   or C.TEXT
    props.BackgroundTransparency = 1
    return new("TextLabel", props, parent)
end

local function button(props, parent)
    props.Font              = props.Font         or Enum.Font.GothamMedium
    props.TextColor3        = props.TextColor3   or C.TEXT
    props.AutoButtonColor   = false
    return new("TextButton", props, parent)
end

local function uicorner(r, parent)
    return new("UICorner", {CornerRadius = UDim.new(0, r)}, parent)
end

local function uistroke(color, thickness, parent)
    return new("UIStroke", {Color = color, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, parent)
end

local function uipad(top, right, bottom, left, parent)
    return new("UIPadding", {
        PaddingTop    = UDim.new(0, top),
        PaddingRight  = UDim.new(0, right),
        PaddingBottom = UDim.new(0, bottom),
        PaddingLeft   = UDim.new(0, left),
    }, parent)
end

local function uilayout(parent, props)
    props = props or {}
    props.SortOrder = props.SortOrder or Enum.SortOrder.LayoutOrder
    return new("UIListLayout", props, parent)
end

-- ─── Drag Utility ────────────────────────────────────────────────────────────

local function makeDraggable(handle, target)
    local dragging, dragStart, startPos = false, nil, nil

    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging  = true
            dragStart = i.Position
            startPos  = target.Position
        end
    end)

    handle.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local delta = i.Position - dragStart
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- ─── Config System ───────────────────────────────────────────────────────────

local ConfigStore = {}

local function saveConfig(key, value)
    ConfigStore[key] = value
    if writefile then
        local ok, data = pcall(HttpService.JSONEncode, HttpService, ConfigStore)
        if ok then pcall(writefile, "CoiledTomLib_config.json", data) end
    end
end

local function loadConfig(key, default)
    if readfile then
        local ok, raw = pcall(readfile, "CoiledTomLib_config.json")
        if ok and raw then
            local ok2, data = pcall(HttpService.JSONDecode, HttpService, raw)
            if ok2 and data then ConfigStore = data end
        end
    end
    return ConfigStore[key] ~= nil and ConfigStore[key] or default
end

-- ─── Notification System ─────────────────────────────────────────────────────

local NotifHolder

local function ensureNotifHolder()
    if NotifHolder and NotifHolder.Parent then return end
    local sg = new("ScreenGui", {
        Name = "CTLib_Notifs",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
    }, gethui and gethui() or LocalPlayer.PlayerGui)

    NotifHolder = new("Frame", {
        Size = UDim2.new(0, 280, 1, 0),
        Position = UDim2.new(1, -296, 0, 0),
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 0),
    }, sg)

    uilayout(NotifHolder, {
        Padding = UDim.new(0, 8),
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
    })

    uipad(8, 8, 16, 8, NotifHolder)
end

function CoiledTomLib:Notify(opts)
    opts = opts or {}
    local title    = opts.Title   or "Notification"
    local desc     = opts.Desc    or ""
    local duration = opts.Duration or 3.5
    local ntype    = opts.Type    or "info"

    ensureNotifHolder()

    local typeColor = ({
        info    = C.ACCENT,
        success = C.SUCCESS,
        warning = C.WARNING,
        error   = C.DANGER,
    })[ntype] or C.ACCENT

    local card = frame({
        Size = UDim2.new(1, 0, 0, 64),
        BackgroundColor3 = C.NOTIF_BG,
        ClipsDescendants = true,
    }, NotifHolder)
    uicorner(8, card)
    uistroke(typeColor, 1, card)

    local bar = frame({
        Size = UDim2.new(0, 3, 1, 0),
        BackgroundColor3 = typeColor,
    }, card)
    uicorner(2, bar)

    local inner = frame({ BackgroundTransparency=1, Size=UDim2.new(1,-12,1,0), Position=UDim2.new(0,10,0,0) }, card)
    uilayout(inner, { FillDirection = Enum.FillDirection.Vertical, Padding = UDim.new(0, 2) })
    uipad(10, 8, 10, 4, inner)

    label({ Text = title, TextSize = 13, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left,
            Size = UDim2.new(1, 0, 0, 16), TextColor3 = C.WHITE }, inner)
    label({ Text = desc, TextSize = 11, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
            Size = UDim2.new(1, 0, 0, 14), TextColor3 = C.TEXT_DIM, TextTruncate = Enum.TextTruncate.AtEnd }, inner)

    card.Size = UDim2.new(1, 0, 0, 0)
    card.BackgroundTransparency = 1
    tween(card, { Size = UDim2.new(1, 0, 0, 64), BackgroundTransparency = 0 }, 0.25)

    task.delay(duration, function()
        tween(card, { Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1 }, 0.2)
        task.wait(0.22)
        card:Destroy()
    end)
end

-- ─── Window ──────────────────────────────────────────────────────────────────

function CoiledTomLib:CreateWindow(opts)
    opts = opts or {}
    local title     = opts.Title    or "CoiledTom Hub"
    local subtitle  = opts.Subtitle or ""
    local size      = opts.Size     or UDim2.new(0, 480, 0, 420)
    local pos       = opts.Position or UDim2.new(0.5, -240, 0.5, -210)
    local toggleKey = opts.ToggleKey or Enum.KeyCode.RightShift

    local gui = new("ScreenGui", {
        Name            = "CoiledTomLib_" .. title,
        ResetOnSpawn    = false,
        ZIndexBehavior  = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset  = true,
    }, gethui and gethui() or LocalPlayer.PlayerGui)

    -- Shadow
    local shadow = frame({
        Size = UDim2.new(1, 24, 1, 24),
        Position = UDim2.new(0, -12, 0, -12),
        BackgroundColor3 = C.BLACK,
        BackgroundTransparency = 0.55,
        ZIndex = 0,
    })
    uicorner(14, shadow)

    -- Main window
    local win = frame({
        Size     = size,
        Position = pos,
        BackgroundColor3 = C.BG,
        ClipsDescendants = false,
        ZIndex   = 1,
    }, gui)
    uicorner(10, win)
    uistroke(C.BORDER, 1, win)

    shadow.Parent = win

    -- Title bar
    local titleBar = frame({
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = C.SURFACE,
    }, win)
    uicorner(10, titleBar)

    -- Square bottom corners on title bar
    frame({
        Size = UDim2.new(1, 0, 0, 10),
        Position = UDim2.new(0, 0, 1, -10),
        BackgroundColor3 = C.SURFACE,
    }, titleBar)

    -- Accent line under title bar
    frame({
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = C.BORDER,
    }, titleBar)

    -- Logo dot
    local dot = frame({
        Size = UDim2.new(0, 8, 0, 8),
        Position = UDim2.new(0, 14, 0.5, -4),
        BackgroundColor3 = C.ACCENT,
    }, titleBar)
    uicorner(99, dot)

    label({
        Text = title,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextColor3 = C.WHITE,
        Position = UDim2.new(0, 28, 0, 0),
        Size = UDim2.new(0.6, 0, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
    }, titleBar)

    if subtitle ~= "" then
        label({
            Text = subtitle,
            TextSize = 10,
            Font = Enum.Font.Gotham,
            TextColor3 = C.TEXT_DIM,
            Position = UDim2.new(0, 28, 0, 22),
            Size = UDim2.new(0.5, 0, 0, 14),
            TextXAlignment = Enum.TextXAlignment.Left,
        }, titleBar)
    end

    -- Minimize button
    local minBtn = button({
        Size = UDim2.new(0, 28, 0, 28),
        Position = UDim2.new(1, -36, 0.5, -14),
        BackgroundColor3 = C.PANEL,
        Text = "–",
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        TextColor3 = C.TEXT_DIM,
    }, titleBar)
    uicorner(6, minBtn)

    makeDraggable(titleBar, win)

    -- Content area
    local content = frame({
        Size = UDim2.new(1, 0, 1, -40),
        Position = UDim2.new(0, 0, 0, 40),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, win)

    -- Tab bar (left sidebar)
    local tabBar = frame({
        Size = UDim2.new(0, 110, 1, 0),
        BackgroundColor3 = C.SURFACE,
    }, content)

    -- Bottom round corners on tab bar
    uicorner(10, tabBar)
    frame({
        Size = UDim2.new(0, 10, 1, 0),
        Position = UDim2.new(1, -10, 0, 0),
        BackgroundColor3 = C.SURFACE,
    }, tabBar)

    local tabList = frame({
        Size = UDim2.new(1, 0, 1, -8),
        Position = UDim2.new(0, 0, 0, 8),
        BackgroundTransparency = 1,
    }, tabBar)
    uilayout(tabList, { Padding = UDim.new(0, 2) })
    uipad(4, 6, 4, 6, tabList)

    -- Tab content area
    local tabContent = frame({
        Size = UDim2.new(1, -118, 1, -8),
        Position = UDim2.new(0, 118, 0, 4),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, content)

    -- Minimized floating pill
    local minimized = false
    local minPill = button({
        Size = UDim2.new(0, 110, 0, 32),
        Position = win.Position,
        BackgroundColor3 = C.SURFACE,
        Text = title,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextColor3 = C.TEXT,
        Visible = false,
    }, gui)
    uicorner(99, minPill)
    uistroke(C.BORDER, 1, minPill)
    makeDraggable(minPill, minPill)

    local function setMinimized(state)
        minimized = state
        if state then
            minPill.Position = win.Position
            tween(win, { Size = UDim2.new(0, win.AbsoluteSize.X, 0, 0), BackgroundTransparency = 1 }, 0.22)
            task.wait(0.1)
            win.Visible = false
            minPill.Visible = true
            spring(minPill, { Size = UDim2.new(0, 110, 0, 32) }, 0.25)
        else
            win.Position = minPill.Position
            win.Visible = true
            win.BackgroundTransparency = 1
            win.Size = UDim2.new(0, size.X.Offset, 0, 0)
            minPill.Visible = false
            tween(win, { Size = size, BackgroundTransparency = 0 }, 0.25)
        end
    end

    minBtn.MouseButton1Click:Connect(function() setMinimized(true) end)
    minPill.MouseButton1Click:Connect(function() setMinimized(false) end)

    -- Hover on minimize button
    minBtn.MouseEnter:Connect(function() tween(minBtn, { BackgroundColor3 = C.ACCENT_DIM }, 0.12) end)
    minBtn.MouseLeave:Connect(function() tween(minBtn, { BackgroundColor3 = C.PANEL }, 0.12) end)

    -- Toggle keybind
    UserInputService.InputBegan:Connect(function(i, gp)
        if not gp and i.KeyCode == toggleKey then
            if minimized then setMinimized(false) else setMinimized(true) end
        end
    end)

    -- Entrance animation
    win.Size = UDim2.new(0, size.X.Offset, 0, 0)
    win.BackgroundTransparency = 1
    tween(win, { Size = size, BackgroundTransparency = 0 }, 0.28)

    -- ─── Window Object ────────────────────────────────────────────────────────

    local Window = {}
    Window._tabs        = {}
    Window._activeTab   = nil
    Window._tabButtons  = {}

    local function activateTab(tabObj)
        for _, t in ipairs(Window._tabs) do
            t.Frame.Visible = (t == tabObj)
        end
        for _, b in ipairs(Window._tabButtons) do
            local isActive = (b._tab == tabObj)
            tween(b, { BackgroundColor3 = isActive and C.ACCENT or Color3.fromRGB(0,0,0), BackgroundTransparency = isActive and 0 or 1 }, 0.15)
            tween(b, { TextColor3 = isActive and C.WHITE or C.TEXT_DIM }, 0.15)
        end
        Window._activeTab = tabObj
    end

    function Window:AddTab(opts)
        opts = opts or {}
        local name = opts.Name or ("Tab " .. #self._tabs + 1)
        local icon = opts.Icon or ""

        local tabFrame = frame({
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Visible = false,
            ClipsDescendants = true,
        }, tabContent)

        local scroll = new("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = C.ACCENT,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
        }, tabFrame)
        uilayout(scroll, { Padding = UDim.new(0, 6) })
        uipad(6, 8, 6, 0, scroll)

        local tabBtn = button({
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundColor3 = C.BLACK,
            BackgroundTransparency = 1,
            Text = (icon ~= "" and icon .. "  " or "") .. name,
            TextSize = 11,
            Font = Enum.Font.GothamMedium,
            TextColor3 = C.TEXT_DIM,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, tabList)
        uicorner(6, tabBtn)
        uipad(0, 0, 0, 10, tabBtn)
        tabBtn._tab = { Frame = tabFrame, Scroll = scroll }

        table.insert(Window._tabs, tabBtn._tab)
        table.insert(Window._tabButtons, tabBtn)

        tabBtn.MouseButton1Click:Connect(function()
            activateTab(tabBtn._tab)
        end)
        tabBtn.MouseEnter:Connect(function()
            if Window._activeTab ~= tabBtn._tab then
                tween(tabBtn, { TextColor3 = C.TEXT }, 0.1)
            end
        end)
        tabBtn.MouseLeave:Connect(function()
            if Window._activeTab ~= tabBtn._tab then
                tween(tabBtn, { TextColor3 = C.TEXT_DIM }, 0.1)
            end
        end)

        if #self._tabs == 1 then activateTab(tabBtn._tab) end

        -- ─── Tab Object ──────────────────────────────────────────────────────

        local Tab = {}

        local function addSection(sName)
            local sec = frame({
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = C.PANEL,
            }, scroll)
            uicorner(8, sec)
            uistroke(C.BORDER, 1, sec)

            local inner = frame({
                Size = UDim2.new(1, -16, 0, 0),
                Position = UDim2.new(0, 8, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
            }, sec)
            uilayout(inner, { Padding = UDim.new(0, 4) })
            uipad(8, 0, 8, 0, inner)

            if sName and sName ~= "" then
                local hdr = frame({
                    Size = UDim2.new(1, 0, 0, 22),
                    BackgroundTransparency = 1,
                }, inner)
                local hl = frame({Size=UDim2.new(0,3,0,14), Position=UDim2.new(0,0,0.5,-7), BackgroundColor3=C.ACCENT}, hdr)
                uicorner(2, hl)
                label({
                    Text = sName:upper(),
                    TextSize = 10,
                    Font = Enum.Font.GothamBold,
                    TextColor3 = C.TEXT_DIM,
                    Position = UDim2.new(0, 10, 0, 0),
                    Size = UDim2.new(1, -10, 1, 0),
                    TextXAlignment = Enum.TextXAlignment.Left,
                }, hdr)
            end

            local Section = {}

            -- ── Button ──────────────────────────────────────────────────────

            function Section:AddButton(o)
                o = o or {}
                local btn = button({
                    Size = UDim2.new(1, 0, 0, 32),
                    BackgroundColor3 = C.SURFACE,
                    Text = o.Name or "Button",
                    TextSize = 12,
                    Font = Enum.Font.GothamMedium,
                    TextColor3 = C.TEXT,
                }, inner)
                uicorner(6, btn)

                btn.MouseEnter:Connect(function() tween(btn, {BackgroundColor3 = C.ACCENT_DIM}, 0.12) end)
                btn.MouseLeave:Connect(function() tween(btn, {BackgroundColor3 = C.SURFACE}, 0.12) end)
                btn.MouseButton1Down:Connect(function() tween(btn, {BackgroundColor3 = C.ACCENT}, 0.06) end)
                btn.MouseButton1Up:Connect(function()
                    tween(btn, {BackgroundColor3 = C.ACCENT_DIM}, 0.12)
                    if o.Callback then o.Callback() end
                end)
                btn.MouseButton1Click:Connect(function()
                    if o.Callback then o.Callback() end
                end)

                local B = {}
                function B:SetText(t) btn.Text = t end
                return B
            end

            -- ── Toggle ──────────────────────────────────────────────────────

            function Section:AddToggle(o)
                o = o or {}
                local key     = o.Key or o.Name or "toggle_" .. tostring(math.random(1e6))
                local default = loadConfig(key, o.Default or false)
                local state   = default

                local row = frame({Size=UDim2.new(1,0,0,32), BackgroundTransparency=1}, inner)

                label({
                    Text = o.Name or "Toggle",
                    TextSize = 12, Font = Enum.Font.GothamMedium,
                    TextColor3 = C.TEXT,
                    Size = UDim2.new(1, -52, 1, 0),
                    TextXAlignment = Enum.TextXAlignment.Left,
                }, row)

                local track = frame({
                    Size = UDim2.new(0, 40, 0, 20),
                    Position = UDim2.new(1, -44, 0.5, -10),
                    BackgroundColor3 = state and C.ACCENT or C.BORDER,
                }, row)
                uicorner(99, track)

                local knob = frame({
                    Size = UDim2.new(0, 14, 0, 14),
                    Position = state and UDim2.new(1,-17,0.5,-7) or UDim2.new(0,3,0.5,-7),
                    BackgroundColor3 = C.WHITE,
                }, track)
                uicorner(99, knob)

                local hitbox = button({Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""}, row)

                local function setState(v)
                    state = v
                    saveConfig(key, state)
                    tween(track, {BackgroundColor3 = state and C.ACCENT or C.BORDER}, 0.18)
                    tween(knob, {Position = state and UDim2.new(1,-17,0.5,-7) or UDim2.new(0,3,0.5,-7)}, 0.18)
                    if o.Callback then o.Callback(state) end
                end

                hitbox.MouseButton1Click:Connect(function() setState(not state) end)

                local T = {}
                function T:Set(v) setState(v) end
                function T:Get() return state end
                return T
            end

            -- ── Slider ──────────────────────────────────────────────────────

            function Section:AddSlider(o)
                o = o or {}
                local key  = o.Key or o.Name or "slider_" .. math.random(1e6)
                local min  = o.Min or 0
                local max  = o.Max or 100
                local step = o.Step or 1
                local val  = loadConfig(key, o.Default or min)

                local wrap = frame({Size=UDim2.new(1,0,0,46), BackgroundTransparency=1}, inner)

                local topRow = frame({Size=UDim2.new(1,0,0,18), BackgroundTransparency=1}, wrap)
                label({Text=o.Name or "Slider", TextSize=12, Font=Enum.Font.GothamMedium,
                    TextColor3=C.TEXT, Size=UDim2.new(1,-50,1,0), TextXAlignment=Enum.TextXAlignment.Left}, topRow)
                local valLbl = label({Text=tostring(val)..(o.Suffix or ""), TextSize=11, Font=Enum.Font.GothamMedium,
                    TextColor3=C.ACCENT, Size=UDim2.new(0,48,1,0), Position=UDim2.new(1,-48,0,0),
                    TextXAlignment=Enum.TextXAlignment.Right}, topRow)

                local track = frame({
                    Size=UDim2.new(1,0,0,6), Position=UDim2.new(0,0,0,28),
                    BackgroundColor3=C.BORDER
                }, wrap)
                uicorner(99, track)

                local fill = frame({
                    Size=UDim2.new((val-min)/(max-min),0,1,0),
                    BackgroundColor3=C.ACCENT
                }, track)
                uicorner(99, fill)

                local knob = frame({
                    Size=UDim2.new(0,12,0,12), Position=UDim2.new((val-min)/(max-min),0,0.5,-6),
                    BackgroundColor3=C.WHITE
                }, track)
                uicorner(99, knob)

                local dragging = false

                local function setVal(v)
                    v = math.clamp(math.round(v / step) * step, min, max)
                    val = v
                    saveConfig(key, val)
                    local pct = (val - min) / (max - min)
                    tween(fill, {Size=UDim2.new(pct,0,1,0)}, 0.08)
                    tween(knob, {Position=UDim2.new(pct,0,0.5,-6)}, 0.08)
                    valLbl.Text = tostring(val) .. (o.Suffix or "")
                    if o.Callback then o.Callback(val) end
                end

                track.InputBegan:Connect(function(i)
                    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                    end
                end)
                track.InputEnded:Connect(function(i)
                    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                    end
                end)
                UserInputService.InputChanged:Connect(function(i)
                    if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
                        local rel = (Mouse.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
                        setVal(min + (max - min) * math.clamp(rel, 0, 1))
                    end
                end)
                track.InputBegan:Connect(function(i)
                    if i.UserInputType == Enum.UserInputType.MouseButton1 then
                        local rel = (Mouse.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
                        setVal(min + (max - min) * math.clamp(rel, 0, 1))
                    end
                end)

                local S = {}
                function S:Set(v) setVal(v) end
                function S:Get() return val end
                return S
            end

            -- ── Dropdown ────────────────────────────────────────────────────

            function Section:AddDropdown(o)
                o = o or {}
                local key    = o.Key or o.Name or "drop_" .. math.random(1e6)
                local items  = o.Items or {}
                local selected = loadConfig(key, o.Default or (items[1] or ""))
                local open   = false

                local wrap = frame({Size=UDim2.new(1,0,0,32), BackgroundTransparency=1}, inner)

                local header = frame({Size=UDim2.new(1,0,0,32), BackgroundColor3=C.SURFACE}, wrap)
                uicorner(6, header)
                uistroke(C.BORDER, 1, header)

                label({Text=o.Name or "Dropdown", TextSize=11, Font=Enum.Font.GothamMedium,
                    TextColor3=C.TEXT_DIM, Position=UDim2.new(0,10,0,0), Size=UDim2.new(0.5,0,1,0),
                    TextXAlignment=Enum.TextXAlignment.Left}, header)

                local selLbl = label({Text=tostring(selected), TextSize=12, Font=Enum.Font.GothamMedium,
                    TextColor3=C.TEXT, Position=UDim2.new(0.5,0,0,0), Size=UDim2.new(0.4,0,1,0),
                    TextXAlignment=Enum.TextXAlignment.Right}, header)

                local arrow = label({Text="▾", TextSize=11, TextColor3=C.TEXT_DIM,
                    Position=UDim2.new(1,-22,0,0), Size=UDim2.new(0,20,1,0)}, header)

                local dropdown = frame({
                    Size=UDim2.new(1,0,0,0), Position=UDim2.new(0,0,1,4),
                    BackgroundColor3=C.PANEL, ClipsDescendants=true, ZIndex=10, Visible=false,
                }, wrap)
                uicorner(6, dropdown)
                uistroke(C.BORDER,1,dropdown)

                local itemList = frame({Size=UDim2.new(1,0,0,0), AutomaticSize=Enum.AutomaticSize.Y,
                    BackgroundTransparency=1}, dropdown)
                uilayout(itemList, {Padding=UDim.new(0,2)})
                uipad(4,4,4,4,itemList)

                local function setSelected(v)
                    selected = v
                    saveConfig(key, v)
                    selLbl.Text = tostring(v)
                    if o.Callback then o.Callback(v) end
                end

                local function toggleOpen()
                    open = not open
                    dropdown.Visible = open
                    local h = open and (#items * 28 + 8) or 0
                    tween(dropdown, {Size=UDim2.new(1,0,0,h)}, 0.18)
                    tween(wrap, {Size=UDim2.new(1,0,0, open and (32 + h + 6) or 32)}, 0.18)
                end

                for _, item in ipairs(items) do
                    local ib = button({
                        Size=UDim2.new(1,0,0,26), BackgroundColor3=C.PANEL,
                        Text=tostring(item), TextSize=12, Font=Enum.Font.GothamMedium,
                        TextColor3=C.TEXT, TextXAlignment=Enum.TextXAlignment.Left,
                    }, itemList)
                    uicorner(5, ib)
                    uipad(0,0,0,8,ib)
                    ib.MouseEnter:Connect(function() tween(ib,{BackgroundColor3=C.SURFACE},0.1) end)
                    ib.MouseLeave:Connect(function() tween(ib,{BackgroundColor3=C.PANEL},0.1) end)
                    ib.MouseButton1Click:Connect(function()
                        setSelected(item)
                        toggleOpen()
                    end)
                end

                local hb = button({Size=UDim2.new(1,0,0,32), BackgroundTransparency=1, Text=""}, header)
                hb.MouseButton1Click:Connect(toggleOpen)
                header.MouseEnter:Connect(function() tween(header,{BackgroundColor3=C.PANEL},0.1) end)
                header.MouseLeave:Connect(function() tween(header,{BackgroundColor3=C.SURFACE},0.1) end)

                local D = {}
                function D:Set(v) setSelected(v) end
                function D:Get() return selected end
                function D:Refresh(newItems)
                    items = newItems
                    for _, c in ipairs(itemList:GetChildren()) do
                        if c:IsA("TextButton") then c:Destroy() end
                    end
                    for _, item in ipairs(items) do
                        local ib = button({
                            Size=UDim2.new(1,0,0,26), BackgroundColor3=C.PANEL,
                            Text=tostring(item), TextSize=12, Font=Enum.Font.GothamMedium,
                            TextColor3=C.TEXT, TextXAlignment=Enum.TextXAlignment.Left,
                        }, itemList)
                        uicorner(5,ib)
                        uipad(0,0,0,8,ib)
                        ib.MouseButton1Click:Connect(function() setSelected(item) if open then toggleOpen() end end)
                    end
                end
                return D
            end

            -- ── Textbox ─────────────────────────────────────────────────────

            function Section:AddTextbox(o)
                o = o or {}
                local key = o.Key or o.Name or "tb_" .. math.random(1e6)
                local val = loadConfig(key, o.Default or "")

                local wrap = frame({Size=UDim2.new(1,0,0,32), BackgroundTransparency=1}, inner)

                if o.Name and o.Name ~= "" then
                    wrap.Size = UDim2.new(1,0,0,50)
                    label({Text=o.Name, TextSize=11, Font=Enum.Font.GothamMedium,
                        TextColor3=C.TEXT_DIM, Size=UDim2.new(1,0,0,18),
                        TextXAlignment=Enum.TextXAlignment.Left}, wrap)
                end

                local box = new("TextBox", {
                    Size = UDim2.new(1,0,0,30),
                    Position = o.Name and o.Name ~= "" and UDim2.new(0,0,0,20) or UDim2.new(0,0,0,0),
                    BackgroundColor3 = C.SURFACE,
                    Text = val,
                    PlaceholderText = o.Placeholder or "Enter text...",
                    TextSize = 12,
                    Font = Enum.Font.GothamMedium,
                    TextColor3 = C.TEXT,
                    PlaceholderColor3 = C.TEXT_DIM,
                    ClearTextOnFocus = o.ClearOnFocus or false,
                    TextXAlignment = Enum.TextXAlignment.Left,
                }, wrap)
                uicorner(6, box)
                uistroke(C.BORDER, 1, box)
                uipad(0,0,0,10, box)

                box.Focused:Connect(function() tween(box, {}, 0.12) uistroke(C.ACCENT,1,box) end)
                box.FocusLost:Connect(function(enter)
                    uistroke(C.BORDER,1,box)
                    saveConfig(key, box.Text)
                    if o.Callback then o.Callback(box.Text, enter) end
                end)

                local Tx = {}
                function Tx:Set(v) box.Text = v end
                function Tx:Get() return box.Text end
                return Tx
            end

            -- ── Keybind ─────────────────────────────────────────────────────

            function Section:AddKeybind(o)
                o = o or {}
                local key    = o.Key or o.Name or "kb_" .. math.random(1e6)
                local stored = loadConfig(key, o.Default or Enum.KeyCode.Unknown)
                local bound  = typeof(stored) == "EnumItem" and stored or Enum.KeyCode[stored] or Enum.KeyCode.Unknown
                local listening = false

                local row = frame({Size=UDim2.new(1,0,0,32), BackgroundTransparency=1}, inner)
                label({Text=o.Name or "Keybind", TextSize=12, Font=Enum.Font.GothamMedium,
                    TextColor3=C.TEXT, Size=UDim2.new(1,-90,1,0),
                    TextXAlignment=Enum.TextXAlignment.Left}, row)

                local kbBtn = button({
                    Size=UDim2.new(0,84,0,24), Position=UDim2.new(1,-84,0.5,-12),
                    BackgroundColor3=C.SURFACE, Text=bound.Name,
                    TextSize=11, Font=Enum.Font.GothamMedium, TextColor3=C.ACCENT,
                }, row)
                uicorner(6, kbBtn)
                uistroke(C.BORDER,1,kbBtn)

                kbBtn.MouseButton1Click:Connect(function()
                    listening = true
                    kbBtn.Text = "..."
                    tween(kbBtn, {TextColor3=C.WARNING}, 0.1)
                end)

                UserInputService.InputBegan:Connect(function(i, gp)
                    if not gp and listening then
                        listening = false
                        bound = i.KeyCode
                        kbBtn.Text = bound.Name
                        saveConfig(key, bound.Name)
                        tween(kbBtn, {TextColor3=C.ACCENT}, 0.1)
                        if o.Callback then o.Callback(bound) end
                    end
                end)

                local K = {}
                function K:Get() return bound end
                return K
            end

            -- ── Label ────────────────────────────────────────────────────────

            function Section:AddLabel(o)
                o = o or {}
                local lbl = label({
                    Text = o.Text or "",
                    TextSize = o.Size or 11,
                    Font = Enum.Font.Gotham,
                    TextColor3 = o.Color or C.TEXT_DIM,
                    Size = UDim2.new(1,0,0,20),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextWrapped = true,
                }, inner)
                local L = {}
                function L:Set(t) lbl.Text = t end
                return L
            end

            -- ── Separator ───────────────────────────────────────────────────

            function Section:AddSeparator()
                frame({Size=UDim2.new(1,0,0,1), BackgroundColor3=C.BORDER}, inner)
            end

            return Section
        end

        function Tab:AddSection(name)
            return addSection(name)
        end

        return Tab
    end

    return Window
end

return CoiledTomLib
