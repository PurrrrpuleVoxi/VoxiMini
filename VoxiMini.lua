--==================================================================
-- VoxiMini · V0.1 Unreleased
-- Crimson multi-menu · mobile-first · VoxiExecutor core
--==================================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")

local LP = Players.LocalPlayer
local PGui = LP:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera
local IS_MOBILE = UserInputService.TouchEnabled
local MESSAGE = "VoxiMini, V0.1 Unreleased"

-- Prefer the executor environment, but keep UI startup safe without getgenv.
local ENV = _G
if type(getgenv) == "function" then
    local ok, value = pcall(getgenv)
    if ok and type(value) == "table" then ENV = value end
end

local function wipe(name)
    if PGui:FindFirstChild(name) then PGui[name]:Destroy() end
end
wipe("VoxiMini")

local Theme = {
    Bg = Color3.fromRGB(12, 5, 7), Panel = Color3.fromRGB(21, 9, 12),
    Panel2 = Color3.fromRGB(29, 12, 16), Stroke = Color3.fromRGB(62, 20, 30),
    Accent = Color3.fromRGB(196, 28, 48), Accent2 = Color3.fromRGB(255, 62, 82),
    Text = Color3.fromRGB(242, 228, 230), Sub = Color3.fromRGB(148, 118, 124),
    Good = Color3.fromRGB(74, 198, 122), Bad = Color3.fromRGB(232, 74, 74),
    Font = Enum.Font.GothamMedium, Bold = Enum.Font.GothamBold,
}

local function new(class, props, parent)
    local i = Instance.new(class)
    for k, v in next, props do i[k] = v end
    i.Parent = parent
    return i
end
local function tw(obj, props, time, style, dir)
    local t = TweenService:Create(obj, TweenInfo.new(time or 0.22, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end
local function corner(o, r) return new("UICorner", {CornerRadius = UDim.new(0, r or 6)}, o) end
local function stroke(o, c, t)
    return new("UIStroke", {Color = c or Theme.Stroke, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
end
local function pad(o, p)
    return new("UIPadding", {PaddingTop = UDim.new(0,p), PaddingBottom = UDim.new(0,p), PaddingLeft = UDim.new(0,p), PaddingRight = UDim.new(0,p)}, o)
end

local Root = new("ScreenGui", {Name = "VoxiMini", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, PGui)

-- Remove a stale blur left behind by an interrupted previous injection.
for _, effect in next, Lighting:GetChildren() do
    if effect:IsA("BlurEffect") and effect.Name == "VoxiBlur" then
        effect:Destroy()
    end
end
local BlurEnabled = true
local Blur = new("BlurEffect", {Size = 0, Name = "VoxiBlur"}, Lighting)
Root.Destroying:Connect(function()
    if Blur and Blur.Parent then Blur:Destroy() end
end)

local BASE_W, BASE_H = 648, 424
local Window = new("Frame", {
    Name = "Window",
    Size = IS_MOBILE and UDim2.fromScale(0.97, 0.93) or UDim2.fromOffset(BASE_W, BASE_H),
    Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, ClipsDescendants = true, Visible = false,
}, Root)
corner(Window, 26)
stroke(Window, Theme.Stroke, 1.5)
Window.ClipsDescendants = true
pad(Window, 0)

local Scale = new("UIScale", {Scale = IS_MOBILE and 1 or 0.7}, Window)
local function fit()
    if IS_MOBILE then Scale.Scale = 1 return end
    local vp = Camera.ViewportSize
    Scale.Scale = math.clamp(math.min(1, (vp.X - 40) / BASE_W, (vp.Y - 40) / BASE_H), 0.5, 1)
end
fit()
Camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)

local ToastHolder = new("Frame", {Name = "Toasts", Size = UDim2.fromOffset(240, 300), Position = UDim2.new(1, -14, 1, -14), AnchorPoint = Vector2.new(1, 1), BackgroundTransparency = 1}, Root)
new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 8)}, ToastHolder)
local function notify(title, body, kind)
    local tint = kind == "bad" and Theme.Bad or (kind == "good" and Theme.Good or Theme.Accent)
    local card = new("Frame", {Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = Theme.Panel2, BorderSizePixel = 0, BackgroundTransparency = 1, Position = UDim2.fromOffset(50, 0)}, ToastHolder)
    corner(card, 8)
    local s = stroke(card, tint, 1)
    local bar = new("Frame", {Size = UDim2.new(0, 3, 1, -14), Position = UDim2.fromOffset(9, 7), BackgroundColor3 = tint, BorderSizePixel = 0}, card)
    corner(bar, 3)
    new("TextLabel", {Size = UDim2.new(1, -24, 0, 16), Position = UDim2.fromOffset(20, 8), BackgroundTransparency = 1, Font = Theme.Bold, TextSize = 12, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = title}, card)
    new("TextLabel", {Size = UDim2.new(1, -24, 0, 22), Position = UDim2.fromOffset(20, 25), BackgroundTransparency = 1, Font = Theme.Font, TextSize = 11, TextColor3 = Theme.Sub, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Text = body or ""}, card)
    tw(card, {BackgroundTransparency = 0, Position = UDim2.fromOffset(0, 0)}, 0.3)
    task.delay(3.4, function()
        if not card.Parent then return end
        tw(card, {BackgroundTransparency = 1, Position = UDim2.fromOffset(50, 0)}, 0.28)
        tw(s, {Transparency = 1}, 0.28)
        task.wait(0.3)
        card:Destroy()
    end)
end

-- VoxiExecutor
local VoxiExecutor = {Message = MESSAGE, Methods = {}, LastResult = "idle"}
local picked = {}

local function findChatBox()
    local chat = PGui:FindFirstChild("Chat")
    if not chat then return nil end
    for _, d in next, chat:GetDescendants() do
        if d:IsA("TextBox") and d.Name == "ChatBar" then return d end
    end
    return nil
end

local KEYMAP = {}
for c = string.byte("a"), string.byte("z") do
    KEYMAP[string.char(c)] = Enum.KeyCode[string.upper(string.char(c))]
end
local DIGITS = {"Zero","One","Two","Three","Four","Five","Six","Seven","Eight","Nine"}
for i = 0, 9 do KEYMAP[tostring(i)] = Enum.KeyCode[DIGITS[i + 1]] end
KEYMAP[" "] = Enum.KeyCode.Space
KEYMAP[","] = Enum.KeyCode.Comma
KEYMAP["."] = Enum.KeyCode.Period
KEYMAP["-"] = Enum.KeyCode.Minus
KEYMAP["_"] = Enum.KeyCode.Minus -- underscore is Shift + Minus on standard keyboards
KEYMAP["!"] = Enum.KeyCode.One
KEYMAP["?"] = Enum.KeyCode.Slash

local function typeString(str)
    for i = 1, #str do
        local ch = str:sub(i, i)
        local lower = ch:lower()
        local key = KEYMAP[lower]
        if key then
            local shift = (ch ~= lower) or ch == "_" or ch == "!"
            VirtualInputManager:SendKeyEvent(true, key, shift, game)
            task.wait(0.012)
            VirtualInputManager:SendKeyEvent(false, key, shift, game)
            task.wait(0.012)
        end
    end
end

function VoxiExecutor.Legacy(msg)
    local ev = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
    if not ev then return false, "no legacy chat" end
    local say = ev:FindFirstChild("SayMessageRequest")
    if not say then return false, "no SayMessageRequest" end
    local ok, err = pcall(function() say:FireServer(msg, "All") end)
    return ok, err
end
function VoxiExecutor.TextChat(msg)
    local chans = TextChatService:FindFirstChild("TextChannels")
    if not chans then return false, "no TextChannels" end
    local chan = chans:FindFirstChild("RBXGeneral") or chans:FindFirstChildWhichIsA("TextChannel")
    if not chan then return false, "no channel" end
    local ok, err = pcall(function() chan:SendAsync(msg) end)
    return ok, err
end
function VoxiExecutor.Virtual(msg)
    local ok, err = pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Slash, false, game)
        task.wait(0.06)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Slash, false, game)
        task.wait(0.18)
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Backspace, false, game)
        task.wait(0.04)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Backspace, false, game)
        task.wait(0.1)
        typeString(msg)
        task.wait(0.1)
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Return, false, game)
        task.wait(0.03)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Return, false, game)
    end)
    return ok, err
end
function VoxiExecutor.ChatBar(msg)
    local box = findChatBox()
    if not box then return false, "chat bar not found" end
    local ok, err = pcall(function()
        box:CaptureFocus()
        task.wait(0.05)
        box.Text = msg
        task.wait(0.05)
        if getconnections then
            for _, c in next, getconnections(box.FocusLost) do
                pcall(function() c:Fire(false, box.Text) end)
            end
        end
        box:ReleaseFocus()
    end)
    return ok, err
end
function VoxiExecutor.SetCore(msg)
    local ok, err = pcall(function()
        StarterGui:SetCore("ChatMakeSystemMessage", {Text = ""})
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Slash, false, game)
        task.wait(0.05)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Slash, false, game)
        task.wait(0.2)
        typeString(msg)
        task.wait(0.1)
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Return, false, game)
        task.wait(0.03)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Return, false, game)
    end)
    return ok, err
end
function VoxiExecutor.Hook(msg)
    local box = findChatBox()
    if not box then return false, "no hook target" end
    local ok, err = pcall(function()
        if hookfunction and getconnections then
            local fired = false
            for _, c in next, getconnections(box.FocusLost) do
                if not fired then c:Fire(true, box.Text); fired = true end
            end
        end
        box.Text = msg
        box:ReleaseFocus()
    end)
    return ok, err
end

VoxiExecutor.All = {
    {"Legacy", VoxiExecutor.Legacy}, {"TextChat", VoxiExecutor.TextChat},
    {"Virtual", VoxiExecutor.Virtual}, {"ChatBar", VoxiExecutor.ChatBar},
    {"SetCore", VoxiExecutor.SetCore}, {"Hook", VoxiExecutor.Hook},
}
function VoxiExecutor:Run(msg, stagger)
    msg = msg or self.Message
    stagger = stagger or 0.16
    local hits, miss = 0, 0
    for _, pair in next, self.All do
        if picked[pair[1]] ~= false then
            local ok = pair[2](msg)
            if ok then hits += 1 else miss += 1 end
            task.wait(stagger)
        end
    end
    self.LastResult = ("%d sent / %d skipped"):format(hits, miss)
    return hits
end

-- Window chrome
local TitleBar = new("Frame", {Size = UDim2.new(1, 0, 0, IS_MOBILE and 52 or 42), BackgroundColor3 = Theme.Panel, BorderSizePixel = 0}, Window)
corner(TitleBar,24)
-- Square off only the lower edge of the title bar; the upper corners stay rounded.
new("Frame",{Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,1,-14),BackgroundColor3=Theme.Panel,BorderSizePixel=0},TitleBar)
new("UIGradient", {Color = ColorSequence.new(Theme.Panel2, Theme.Panel), Rotation = 90}, TitleBar)
local glow = new("Frame", {Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0}, TitleBar)
new("UIGradient", {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Theme.Accent), ColorSequenceKeypoint.new(0.5, Theme.Accent2), ColorSequenceKeypoint.new(1, Theme.Accent)})}, glow)
local dot = new("Frame", {Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(14, IS_MOBILE and 26 or 21), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Theme.Accent2, BorderSizePixel = 0}, TitleBar)
corner(dot, 4)
-- Explicit positions keep title and close controls stable on narrow phones.
new("TextLabel", {Size = UDim2.fromOffset(100, 20), Position = UDim2.fromOffset(30, IS_MOBILE and 26 or 21), AnchorPoint = Vector2.new(0, 0.5), BackgroundTransparency = 1, Font = Theme.Bold, TextSize = 14, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = "VoxiMini"}, TitleBar)
new("TextLabel", {Size = UDim2.fromOffset(IS_MOBILE and 112 or 140, 18), Position = UDim2.fromOffset(136, IS_MOBILE and 26 or 21), AnchorPoint = Vector2.new(0, 0.5), BackgroundTransparency = 1, Font = Theme.Font, TextSize = 10, TextColor3 = Theme.Sub, TextXAlignment = Enum.TextXAlignment.Left, Text = "V0.1 Unreleased"}, TitleBar)
local CloseBtn = new("TextButton", {Size = UDim2.fromOffset(IS_MOBILE and 40 or 28, IS_MOBILE and 40 or 28), Position = UDim2.new(1, -8, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = Theme.Panel2, BorderSizePixel = 0, Font = Theme.Bold, TextSize = 15, TextColor3 = Theme.Text, Text = "×", AutoButtonColor = false}, TitleBar)
corner(CloseBtn, 12)
local OpenBtn = new("TextButton", {
    Name = "VoxiMiniReopen", Size = UDim2.fromOffset(54,54),
    Position = UDim2.new(1,-22,1,-90), AnchorPoint = Vector2.new(1,1),
    BackgroundColor3 = Theme.Accent, BorderSizePixel = 0,
    Font = Theme.Bold, TextSize = 19, TextColor3 = Color3.new(1,1,1),
    Text = "V", Visible = false, AutoButtonColor = false,
}, Root)
corner(OpenBtn,27)
stroke(OpenBtn,Theme.Accent2,2)
local openDragStart, openStartPos, openDragging, openMoved
OpenBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        openDragStart, openStartPos, openDragging, openMoved = input.Position, OpenBtn.Position, true, false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if openDragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - openDragStart
        if delta.Magnitude > 7 then openMoved = true end
        if openMoved then
            OpenBtn.Position = UDim2.new(openStartPos.X.Scale,openStartPos.X.Offset+delta.X,openStartPos.Y.Scale,openStartPos.Y.Offset+delta.Y)
        end
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if openDragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
        openDragging = false
        if openMoved then
            task.delay(0.08,function() openMoved = false end)
        end
    end
end)
OpenBtn.Activated:Connect(function()
    if openMoved then return end
    Window.Visible = true
    OpenBtn.Visible = false
    tw(Blur,{Size = 0},0.01)
    tw(Blur,{Size = BlurEnabled and 18 or 0},0.25)
end)
CloseBtn.MouseEnter:Connect(function() tw(CloseBtn, {BackgroundColor3 = Theme.Accent}, 0.15) end)
CloseBtn.MouseLeave:Connect(function() tw(CloseBtn, {BackgroundColor3 = Theme.Panel2}, 0.15) end)

local dragging, dragStart, startPos
TitleBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, i.Position, Window.Position
        tw(Window, {BackgroundColor3 = Theme.Panel}, 0.2)
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        Window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function()
    if dragging then dragging = false; tw(Window, {BackgroundColor3 = Theme.Bg}, 0.25) end
end)

local Sidebar = new("Frame", {Size = IS_MOBILE and UDim2.new(1, 0, 0, 46) or UDim2.fromOffset(146, BASE_H - 42), Position = IS_MOBILE and UDim2.fromOffset(0, 52) or UDim2.fromOffset(0, 42), BackgroundColor3 = Theme.Panel, BorderSizePixel = 0}, Window)
new("UIListLayout", {FillDirection = IS_MOBILE and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical, Padding = UDim.new(0, IS_MOBILE and 6 or 4), HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Top}, Sidebar)
pad(Sidebar, IS_MOBILE and 5 or 9)
local Content = new("Frame", {Size = IS_MOBILE and UDim2.new(1, -12, 1, -112) or UDim2.new(1, -158, 1, -54), Position = IS_MOBILE and UDim2.fromOffset(6, 106) or UDim2.fromOffset(152, 46), BackgroundTransparency = 1}, Window)
local Pages, NavButtons, ActivePage = {}, {}, nil
local function setPage(name)
    for pname, frame in next, Pages do
        local on = pname == name
        if on and not frame.Visible then
            frame.Visible = true
            frame.Position = UDim2.fromOffset(10, 0)
            tw(frame, {Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 1}, 0.28)
        elseif not on and frame.Visible then frame.Visible = false end
    end
    for bname, btn in next, NavButtons do
        local on = bname == name
        tw(btn, {BackgroundColor3 = on and Theme.Accent or Theme.Panel2}, 0.2)
        tw(btn, {TextColor3 = on and Color3.new(1,1,1) or Theme.Sub}, 0.2)
    end
    ActivePage = name
end
local function addNav(name, label, order)
    local btn = new("TextButton", {Size = IS_MOBILE and UDim2.new(1/6, -8, 1, 0) or UDim2.new(1, 0, 0, 34), LayoutOrder = order, BackgroundColor3 = Theme.Panel2, BorderSizePixel = 0, Font = Theme.Bold, TextSize = IS_MOBILE and 10 or 12, TextColor3 = Theme.Sub, Text = label, AutoButtonColor = false}, Sidebar)
    corner(btn, 14)
    btn.MouseButton1Click:Connect(function() setPage(name) end)
    NavButtons[name] = btn
    return btn
end
local function addPage(name)
    -- Scroll vertically on compact phones and in landscape orientation.
    local f = new("ScrollingFrame", {
        Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, BorderSizePixel = 0,
        Visible = false, CanvasSize = UDim2.new(0,0,0,0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarThickness = IS_MOBILE and 3 or 5,
    }, Content)
    new("UIListLayout", {Padding = UDim.new(0,8), SortOrder = Enum.SortOrder.LayoutOrder}, f)
    new("UIPadding", {PaddingRight = UDim.new(0,6), PaddingBottom = UDim.new(0,8)}, f)
    Pages[name] = f
    return f
end
local function header(parent, title, sub)
    local h = new("Frame", {Size = UDim2.new(1,0,0,38), BackgroundTransparency = 1}, parent)
    new("TextLabel", {Size = UDim2.new(1,0,0,18), BackgroundTransparency = 1, Font = Theme.Bold, TextSize = 15, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = title}, h)
    new("TextLabel", {Size = UDim2.new(1,0,0,14), Position = UDim2.fromOffset(0,18), BackgroundTransparency = 1, Font = Theme.Font, TextSize = 10, TextColor3 = Theme.Sub, TextXAlignment = Enum.TextXAlignment.Left, Text = sub}, h)
    return h
end
local function button(parent, text, primary, height)
    local b = new("TextButton", {Size = UDim2.new(1,0,0,height or (IS_MOBILE and 44 or 34)), BackgroundColor3 = primary and Theme.Accent or Theme.Panel2, BorderSizePixel = 0, Font = Theme.Bold, TextSize = 12, TextColor3 = primary and Color3.new(1,1,1) or Theme.Text, Text = text, AutoButtonColor = false}, parent)
    corner(b, 14)
    stroke(b, primary and Theme.Accent2 or Theme.Stroke)
    local base = b.BackgroundColor3
    b.MouseEnter:Connect(function() tw(b, {BackgroundColor3 = primary and Theme.Accent2 or Theme.Panel}, 0.14) end)
    b.MouseLeave:Connect(function() tw(b, {BackgroundColor3 = base}, 0.14) end)
    b.MouseButton1Down:Connect(function() tw(b, {Size = UDim2.new(0.97,0,0,b.AbsoluteSize.Y)}, 0.08) end)
    b.MouseButton1Up:Connect(function() tw(b, {Size = UDim2.new(1,0,0,b.AbsoluteSize.Y)}, 0.12) end)
    return b
end
local function toggle(parent, text, default, callback)
    local row = new("Frame", {Size = UDim2.new(1,0,0,IS_MOBILE and 42 or 32), BackgroundTransparency = 1}, parent)
    new("TextLabel", {Size = UDim2.new(1,-56,1,0), BackgroundTransparency = 1, Font = Theme.Font, TextSize = 12, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = text}, row)
    local track = new("Frame", {Size = UDim2.fromOffset(44,23), Position = UDim2.new(1,-44,0.5,0), AnchorPoint = Vector2.new(0,0.5), BackgroundColor3 = default and Theme.Accent or Theme.Stroke, BorderSizePixel = 0}, row)
    corner(track, 12)
    local knob = new("Frame", {Size = UDim2.fromOffset(17,17), Position = UDim2.fromOffset(default and 23 or 3,3), BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0}, track)
    corner(knob, 9)
    local state = default
    local hit = new("TextButton", {Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, Text = ""}, row)
    hit.MouseButton1Click:Connect(function()
        state = not state
        tw(knob, {Position = UDim2.fromOffset(state and 23 or 3,3)}, 0.2, Enum.EasingStyle.Back)
        tw(track, {BackgroundColor3 = state and Theme.Accent or Theme.Stroke}, 0.2)
        if callback then callback(state) end
    end)
    return row
end

-- Home
local Home = addPage("home")
header(Home, "VoxiMini", "V0.1 Unreleased · crimson build")
local Card = new("Frame", {Size = UDim2.new(1,0,0,96), BackgroundColor3 = Theme.Panel2, BorderSizePixel = 0}, Home)
corner(Card, 17); stroke(Card, Theme.Stroke); pad(Card, 10)
new("TextLabel", {Size = UDim2.new(1,0,0,16), BackgroundTransparency = 1, Font = Theme.Bold, TextSize = 12, TextColor3 = Theme.Accent2, TextXAlignment = Enum.TextXAlignment.Left, Text = "ANNOUNCE STRING"}, Card)
new("TextLabel", {Size = UDim2.new(1,0,0,34), Position = UDim2.fromOffset(0,18), BackgroundTransparency = 1, Font = Theme.Font, TextSize = 11, TextColor3 = Theme.Sub, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Text = MESSAGE}, Card)
local AnnounceBtn = button(Card, "SEND ANNOUNCEMENT", true, IS_MOBILE and 34 or 26)
AnnounceBtn.Position = UDim2.fromOffset(0,56)
AnnounceBtn.Size = UDim2.new(1,0,0,IS_MOBILE and 34 or 26)
AnnounceBtn.MouseButton1Click:Connect(function()
    task.spawn(function()
        local n = VoxiExecutor:Run()
        notify("VoxiExecutor", n > 0 and ("dispatched · " .. VoxiExecutor.LastResult) or "all channels blocked", n > 0 and "good" or "bad")
    end)
end)
local StatusCard = new("Frame", {Size = UDim2.new(1,0,0,84), BackgroundColor3 = Theme.Panel2, BorderSizePixel = 0}, Home)
corner(StatusCard, 17); stroke(StatusCard, Theme.Stroke); pad(StatusCard, 10)
local statusRows = {
    {"environment", IS_MOBILE and "mobile / touch" or "desktop / mouse"},
    {"executor", ENV.VoxiMini and "voxi self" or (loadstring and "loadstring ok" or "no loadstring")},
    {"chat system", ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents") and "legacy" or "textchatservice"},
}
for idx, pair in next, statusRows do
    local row = new("Frame", {Size = UDim2.new(1,0,0,20), Position = UDim2.fromOffset(0,(idx-1)*21), BackgroundTransparency = 1}, StatusCard)
    new("TextLabel", {Size = UDim2.fromOffset(100,20), BackgroundTransparency = 1, Font = Theme.Font, TextSize = 11, TextColor3 = Theme.Sub, TextXAlignment = Enum.TextXAlignment.Left, Text = pair[1]}, row)
    new("TextLabel", {Size = UDim2.new(1,-100,0,20), Position = UDim2.fromOffset(100,0), BackgroundTransparency = 1, Font = Theme.Bold, TextSize = 11, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Right, Text = pair[2]}, row)
end
toggle(Home, "Force chat on inject", true, function(v) ENV.VoxiAutoInject = v end)
ENV.VoxiAutoInject = true

-- Executor
local Exec = addPage("exec")
header(Exec, "VoxiExecutor", "run Luau · local executor")
local Editor = new("TextBox", {Size = UDim2.new(1,0,0,IS_MOBILE and 180 or 190), BackgroundColor3 = Theme.Panel, BorderSizePixel = 0, ClipsDescendants = true, Font = Enum.Font.Code, TextSize = 12, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, ClearTextOnFocus = false, MultiLine = true, PlaceholderText = '-- print("hello from voxi")', PlaceholderColor3 = Theme.Sub, Text = ""}, Exec)
corner(Editor,14); stroke(Editor,Theme.Stroke); pad(Editor,8)
local Log = new("Frame", {Size = UDim2.new(1,0,0,60), BackgroundColor3 = Theme.Panel, BorderSizePixel = 0}, Exec)
corner(Log,14); stroke(Log,Theme.Stroke)
local LogText = new("TextLabel", {Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, Font = Enum.Font.Code, TextSize = 11, TextColor3 = Theme.Sub, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, Text = "> ready"}, Log)
pad(LogText,7)
local function log(s, kind)
    LogText.Text = "> " .. s
    LogText.TextColor3 = kind == "bad" and Theme.Bad or (kind == "good" and Theme.Good or Theme.Sub)
end
local Row = new("Frame", {Size = UDim2.new(1,0,0,IS_MOBILE and 44 or 34), BackgroundTransparency = 1}, Exec)
new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0,6)}, Row)
local RunBtn = new("TextButton", {Size = UDim2.new(0.5,-3,1,0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Font = Theme.Bold, TextSize = 12, TextColor3 = Color3.new(1,1,1), Text = "EXECUTE", AutoButtonColor = false}, Row)
corner(RunBtn,14)
local ClearBtn = new("TextButton", {Size = UDim2.new(0.25,-3,1,0), BackgroundColor3 = Theme.Panel2, BorderSizePixel = 0, Font = Theme.Bold, TextSize = 12, TextColor3 = Theme.Text, Text = "CLEAR", AutoButtonColor = false}, Row)
corner(ClearBtn,14)
local CopyBtn = new("TextButton", {Size = UDim2.new(0.25,-3,1,0), BackgroundColor3 = Theme.Panel2, BorderSizePixel = 0, Font = Theme.Bold, TextSize = 12, TextColor3 = Theme.Text, Text = "COPY", AutoButtonColor = false}, Row)
corner(CopyBtn,14)
RunBtn.MouseButton1Click:Connect(function()
    local code = Editor.Text
    if code == "" then log("editor empty","bad") return end
    if not loadstring then log("loadstring unavailable","bad") return end
    log("executing…")
    local fn, cerr = loadstring(code, "=VoxiExecutor")
    if not fn then log(cerr or "compile error","bad") return end
    setfenv(fn, getfenv and getfenv() or _G)
    local ok, res = pcall(fn)
    if ok then log("ok · " .. tostring(res),"good"); notify("VoxiExecutor","script finished cleanly","good")
    else log(tostring(res),"bad"); notify("VoxiExecutor","runtime error","bad") end
end)
ClearBtn.MouseButton1Click:Connect(function() Editor.Text = ""; log("cleared") end)
CopyBtn.MouseButton1Click:Connect(function()
    if setclipboard then setclipboard(Editor.Text); log("copied","good") else log("no clipboard","bad") end
end)

-- Chat Driver (single-send only; no repeat-send control)
local Chat = addPage("chat")
header(Chat, "Chat Driver", "choose channels · send once")
local MsgBox = new("TextBox", {Size = UDim2.new(1,0,0,IS_MOBILE and 42 or 34), BackgroundColor3 = Theme.Panel, BorderSizePixel = 0, Font = Enum.Font.Code, TextSize = 12, TextColor3 = Theme.Text, ClearTextOnFocus = false, Text = MESSAGE, TextXAlignment = Enum.TextXAlignment.Left}, Chat)
corner(MsgBox,14); stroke(MsgBox,Theme.Stroke); pad(MsgBox,8)
local methodsList = {"Legacy","TextChat","Virtual","ChatBar","SetCore","Hook"}
for _, name in next, methodsList do
    picked[name] = true
    toggle(Chat, name, true, function(v) picked[name] = v end)
end
local SendBtn = button(Chat, "SEND", true, IS_MOBILE and 44 or 34)
SendBtn.MouseButton1Click:Connect(function()
    notify("Chat Driver", "sending announcement", "good")
    task.spawn(function()
        local n = VoxiExecutor:Run(MsgBox.Text)
        notify("Chat Driver", n > 0 and VoxiExecutor.LastResult or "no enabled channel succeeded", n > 0 and "good" or "bad")
    end)
end)

-- ScriptBlox discovery (browse, inspect and copy only; never auto-run community uploads)
local HttpService = game:GetService("HttpService")
local function encodeQuery(value)
    return (value:gsub("([^%w%-_%.~])", function(ch)
        return string.format("%%%02X", string.byte(ch))
    end))
end
local function httpGet(url)
    local req = request or http_request or (syn and syn.request)
    if type(req) == "function" then
        local ok, response = pcall(req, {
            Url = url, Method = "GET",
            Headers = {Accept = "application/json", ["User-Agent"] = "VoxiMini/0.2"},
        })
        if not ok then error("request failed: " .. tostring(response)) end
        if type(response) == "table" then
            local status = tonumber(response.StatusCode or response.Status or 200)
            local body = response.Body or response.body
            if status and status >= 400 then error("HTTP " .. tostring(status)) end
            if type(body) == "string" and body ~= "" then return body end
        end
        error("Executor HTTP request returned no response body")
    end
    local ok, raw = pcall(function() return game:HttpGet(url) end)
    if not ok then error("game:HttpGet failed: " .. tostring(raw)) end
    if type(raw) ~= "string" or raw == "" then error("empty HTTP response") end
    return raw
end
local function decodeApi(url)
    local raw = httpGet(url)
    local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not ok then error("invalid JSON response: " .. tostring(data)) end
    return data
end

local ScriptsPage = addPage("scripts")
header(ScriptsPage, "ScriptBlox", "Search the community catalogue · Powered by ScriptBlox.com")
local SearchInput = new("TextBox", {
    Size = UDim2.new(1,0,0,IS_MOBILE and 44 or 36), BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0, Font = Theme.Font, TextSize = 13, TextColor3 = Theme.Text,
    PlaceholderText = "Search scripts or games...", PlaceholderColor3 = Theme.Sub,
    ClearTextOnFocus = false, Text = "",
}, ScriptsPage)
corner(SearchInput,15); stroke(SearchInput,Theme.Stroke); pad(SearchInput,10)
local SearchBtn = button(ScriptsPage,"SEARCH SCRIPTS",true,IS_MOBILE and 44 or 36)
local SearchStatus = new("TextLabel", {
    Size = UDim2.new(1,0,0,24), BackgroundTransparency = 1, Font = Theme.Font,
    TextSize = 11, TextColor3 = Theme.Sub, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Search ScriptBlox to browse community uploads.",
}, ScriptsPage)
local PreviewCard = new("Frame", {
    Size = UDim2.new(1,0,0,0), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundColor3 = Theme.Panel2, BorderSizePixel = 0, Visible = false,
}, ScriptsPage)
corner(PreviewCard,17); stroke(PreviewCard,Theme.Stroke); pad(PreviewCard,10)
new("UIListLayout",{FillDirection=Enum.FillDirection.Vertical,Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder},PreviewCard)
new("TextLabel", {
    Size = UDim2.new(1,0,0,20), BackgroundTransparency = 1, Font = Theme.Bold,
    TextSize = 12, TextColor3 = Theme.Accent2, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "SCRIPT PREVIEW",
}, PreviewCard)
local PreviewText = new("TextBox", {
    Size = UDim2.new(1,0,0,IS_MOBILE and 150 or 180), BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0, Font = Enum.Font.Code, TextSize = 10, TextColor3 = Theme.Text,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = false, ClearTextOnFocus = false, MultiLine = true,
    TextEditable = false, Text = "",
}, PreviewCard)
corner(PreviewText,9); pad(PreviewText,8)
local SearchResults = new("Frame", {
    Size = UDim2.new(1,0,0,0), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
}, ScriptsPage)
new("UIListLayout", {Padding = UDim.new(0,8), SortOrder = Enum.SortOrder.LayoutOrder}, SearchResults)
local currentPreview = ""
local currentPreviewTitle = ""
local currentPreviewSlug = ""
local favourites = type(ENV.VoxiFavorites) == "table" and ENV.VoxiFavorites or {}
ENV.VoxiFavorites = favourites
local showingFavourites = false
local latestResults = {}
local function clearResults()
    for _, child in next, SearchResults:GetChildren() do
        if not child:IsA("UIListLayout") then child:Destroy() end
    end
end
local function showPreview(slug, title)
    SearchStatus.Text = "Loading source for " .. title .. "..."
    currentPreview, currentPreviewTitle, currentPreviewSlug = "", title, slug
    PreviewText.Text = "Loading script source..."
    PreviewCard.Visible = true
    task.spawn(function()
        local ok, data = pcall(function()
            return decodeApi("https://scriptblox.com/api/script/" .. encodeQuery(slug))
        end)
        if ok then
            local item = type(data) == "table" and data.script
            if type(item) == "table" and type(item.script) == "string" and item.script ~= "" then
                currentPreview = item.script
            end
        end
        -- Some API responses omit source from details; use the documented raw endpoint.
        if currentPreview == "" then
            local rawOk, raw = pcall(function()
                return httpGet("https://scriptblox.com/api/script/raw/" .. encodeQuery(slug))
            end)
            if rawOk and type(raw) == "string" and raw ~= "" then
                local decodedOk, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
                if decodedOk and type(decoded) == "table" then
                    local value = decoded.script or decoded.raw or decoded.source
                    if type(value) == "table" then value = value.script end
                    if type(value) == "string" then raw = value end
                end
                currentPreview = raw
            end
        end
        if currentPreview == "" then
            PreviewText.Text = ""
            SearchStatus.Text = "Preview failed: API returned no source. Check executor HTTP support."
            return
        end
        PreviewText.Text = currentPreview
        SearchStatus.Text = "Preview ready · inspect the source before executing."
    end)
end
local function addScriptResult(item, index)
    local title = tostring(item.title or "Untitled script")
    local gameName = item.game and tostring(item.game.name or "Unknown game") or "Universal / unknown game"
    local tags = {}
    if item.verified then table.insert(tags,"Verified") end
    if item.key then table.insert(tags,"Key system") end
    if item.isPatched then table.insert(tags,"Possibly patched") end
    if item.isUniversal then table.insert(tags,"Universal") end
    local meta = gameName .. "  ·  " .. tostring(item.views or 0) .. " views"
    if #tags > 0 then meta = meta .. "  ·  " .. table.concat(tags," / ") end
    local card = new("Frame", {
        Size = UDim2.new(1,0,0,IS_MOBILE and 126 or 116),
        BackgroundColor3 = Theme.Panel2, BorderSizePixel = 0, LayoutOrder = index,
    }, SearchResults)
    corner(card,17); stroke(card,Theme.Stroke); pad(card,9)
    new("TextLabel", {
        Size = UDim2.new(1,0,0,22), BackgroundTransparency = 1,
        Font = Theme.Bold, TextSize = 12, TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = title,
    }, card)
    new("TextLabel", {
        Size = UDim2.new(1,0,0,28), Position = UDim2.fromOffset(0,23),
        BackgroundTransparency = 1, Font = Theme.Font, TextSize = 10,
        TextColor3 = Theme.Sub, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left, Text = meta,
    }, card)
    local slug = tostring(item.slug or item._id or "")
    local favKey = tostring(item._id or slug)
    local favBtn = button(card, favourites[favKey] and "★ SAVED" or "☆ SAVE", false, IS_MOBILE and 36 or 30)
    favBtn.Position = UDim2.new(0,0,1,-(IS_MOBILE and 36 or 30))
    favBtn.Size = UDim2.new(0.34,-4,0,IS_MOBILE and 36 or 30)
    local previewBtn = button(card,"PREVIEW",true,IS_MOBILE and 36 or 30)
    previewBtn.Position = UDim2.new(0.34,4,1,-(IS_MOBILE and 36 or 30))
    previewBtn.Size = UDim2.new(0.66,-4,0,IS_MOBILE and 36 or 30)
    favBtn.Activated:Connect(function()
        if favourites[favKey] then favourites[favKey] = nil else favourites[favKey] = item end
        favBtn.Text = favourites[favKey] and "★ SAVED" or "☆ SAVE"
        SearchStatus.Text = favourites[favKey] and "Added to favourites." or "Removed from favourites."
    end)
    previewBtn.Activated:Connect(function()
        if slug == "" then SearchStatus.Text = "This result has no script identifier."; return end
        showPreview(slug,title)
    end)
end
local FilterRow = new("Frame",{Size=UDim2.new(1,0,0,IS_MOBILE and 40 or 34),BackgroundTransparency=1},ScriptsPage)
local FilterLayout = new("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6)},FilterRow)
local AllBtn = button(FilterRow,"ALL RESULTS",true,IS_MOBILE and 40 or 34)
AllBtn.Size = UDim2.new(0.5,-3,1,0)
local FavFilterBtn = button(FilterRow,"★ FAVOURITES",false,IS_MOBILE and 40 or 34)
FavFilterBtn.Size = UDim2.new(0.5,-3,1,0)
FavFilterBtn.Activated:Connect(function()
    showingFavourites = not showingFavourites
    FavFilterBtn.Text = showingFavourites and "★ SHOWING SAVED" or "★ FAVOURITES"
    AllBtn.Text = showingFavourites and "SHOW ALL" or "ALL RESULTS"
    clearResults()
    local shown = 0
    if showingFavourites then
        for _, item in pairs(favourites) do
            shown += 1
            addScriptResult(item,shown)
        end
        SearchStatus.Text = tostring(shown) .. " saved scripts"
        if shown == 0 then SearchStatus.Text = "No favourites yet. Save scripts from search results." end
    else
        for index, item in ipairs(latestResults) do addScriptResult(item,index) end
        SearchStatus.Text = tostring(#latestResults) .. " search results"
    end
end)
AllBtn.Activated:Connect(function()
    showingFavourites = false
    FavFilterBtn.Text = "★ FAVOURITES"
    AllBtn.Text = "ALL RESULTS"
    clearResults()
    for index, item in ipairs(latestResults) do addScriptResult(item,index) end
    SearchStatus.Text = tostring(#latestResults) .. " search results"
end)
local function searchScripts()
    local query = SearchInput.Text:gsub("^%s+",""):gsub("%s+$","")
    if query == "" then SearchStatus.Text = "Enter a script or game name first."; return end
    SearchBtn.Text = "SEARCHING..."
    SearchStatus.Text = "Finding the closest matches..."
    PreviewCard.Visible = false
    currentPreview = ""
    latestResults = {}
    clearResults()
    showingFavourites = false
    FavFilterBtn.Text = "★ FAVOURITES"
    AllBtn.Text = "ALL RESULTS"
    task.spawn(function()
        -- Accuracy ranking and strict matching prevent unrelated high-view scripts dominating results.
        local url = "https://scriptblox.com/api/script/search?q=" .. encodeQuery(query)
            .. "&page=1&max=20&sortBy=accuracy&order=desc&strict=true"
        local ok, data = pcall(function() return decodeApi(url) end)
        SearchBtn.Text = "SEARCH SCRIPTS"
        if not ok then
            SearchStatus.Text = "Search failed: " .. tostring(data)
            notify("ScriptBlox","Could not reach the API","bad")
            return
        end
        local results = data and data.result and data.result.scripts
        if type(results) ~= "table" then
            SearchStatus.Text = tostring(data and data.message or "Unexpected ScriptBlox response.")
            return
        end
        -- If strict search has no matches, retry fuzzy matching instead of showing unrelated popular uploads.
        if #results == 0 then
            local fallbackUrl = "https://scriptblox.com/api/script/search?q=" .. encodeQuery(query)
                .. "&page=1&max=20&sortBy=accuracy&order=desc&strict=false"
            local fallbackOk, fallbackData = pcall(function() return decodeApi(fallbackUrl) end)
            if fallbackOk and fallbackData and fallbackData.result and type(fallbackData.result.scripts) == "table" then
                results = fallbackData.result.scripts
                SearchStatus.Text = "Showing broader matches for: " .. query
            end
        end
        latestResults = results
        for index, item in ipairs(results) do addScriptResult(item,index) end
        if #results == 0 then SearchStatus.Text = "No relevant scripts found. Try a shorter or different search." 
        else SearchStatus.Text = tostring(#results) .. " relevance-ranked results · Powered by ScriptBlox.com" end
    end)
end
SearchBtn.Activated:Connect(searchScripts)
SearchInput.FocusLost:Connect(function(enterPressed) if enterPressed then searchScripts() end end)
local PreviewActions = new("Frame",{Size=UDim2.new(1,0,0,IS_MOBILE and 44 or 36),BackgroundTransparency=1},PreviewCard)
new("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,6)},PreviewActions)
local CopyScriptBtn = button(PreviewActions,"COPY",false,IS_MOBILE and 44 or 36)
CopyScriptBtn.Size=UDim2.new(0.34,-4,1,0)
local LoadScriptBtn = button(PreviewActions,"LOAD TO EDITOR",false,IS_MOBILE and 44 or 36)
LoadScriptBtn.Size=UDim2.new(0.33,-4,1,0)
local ExecuteScriptBtn = button(PreviewActions,"EXECUTE",true,IS_MOBILE and 44 or 36)
ExecuteScriptBtn.Size=UDim2.new(0.33,-4,1,0)
local executeArmed = false
CopyScriptBtn.Activated:Connect(function()
    if currentPreview == "" then SearchStatus.Text = "Nothing to copy."; return end
    if type(setclipboard) ~= "function" then
        SearchStatus.Text = "Clipboard is unavailable in this executor."
        return
    end
    local ok = pcall(setclipboard,currentPreview)
    SearchStatus.Text = ok and "Script source copied." or "Clipboard copy failed."
end)
LoadScriptBtn.Activated:Connect(function()
    if currentPreview == "" then SearchStatus.Text = "Preview source is empty."; return end
    Editor.Text = currentPreview
    setPage("exec")
    log("Loaded ScriptBlox source into editor. Review before running.","good")
end)
ExecuteScriptBtn.Activated:Connect(function()
    if currentPreview == "" then SearchStatus.Text = "Preview source is empty."; return end
    if not executeArmed then
        executeArmed = true
        ExecuteScriptBtn.Text = "TAP AGAIN TO RUN"
        SearchStatus.Text = "Warning: this is untrusted community code. Tap again only if you have inspected it."
        task.delay(5,function()
            executeArmed = false
            if ExecuteScriptBtn and ExecuteScriptBtn.Parent then ExecuteScriptBtn.Text = "EXECUTE" end
        end)
        return
    end
    executeArmed = false
    ExecuteScriptBtn.Text = "EXECUTE"
    if type(loadstring) ~= "function" then SearchStatus.Text = "Executor loadstring is unavailable."; return end
    local fn, compileErr = loadstring(currentPreview,"=ScriptBlox:" .. tostring(currentPreviewSlug))
    if not fn then SearchStatus.Text = "Compile error: " .. tostring(compileErr); return end
    local ok, result = pcall(fn)
    SearchStatus.Text = ok and ("Execution finished: " .. tostring(result)) or ("Runtime error: " .. tostring(result))
end)
local ScriptWarning = new("TextLabel", {
    Size = UDim2.new(1,0,0,42), BackgroundTransparency = 1, Font = Theme.Font,
    TextSize = 10, TextColor3 = Theme.Sub, TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Safety: community uploads are untrusted. Preview and inspect code before deciding what to do with it.",
}, ScriptsPage)

-- Local profile and current experience detection
local ProfilePage = addPage("profile")
header(ProfilePage,"Profile & Game","Live information from this Roblox session")
local ProfileCard = new("Frame", {
    Size = UDim2.new(1,0,0,IS_MOBILE and 112 or 104),
    BackgroundColor3 = Theme.Panel2, BorderSizePixel = 0,
}, ProfilePage)
corner(ProfileCard,17); stroke(ProfileCard,Theme.Stroke); pad(ProfileCard,10)
local Avatar = new("ImageLabel", {
    Size = UDim2.fromOffset(68,68), Position = UDim2.fromOffset(0,7),
    BackgroundColor3 = Theme.Panel, BorderSizePixel = 0, Image = "",
}, ProfileCard)
corner(Avatar,34); stroke(Avatar,Theme.Accent,1.5)
new("TextLabel", {
    Size = UDim2.new(1,-82,0,24), Position = UDim2.fromOffset(80,8),
    BackgroundTransparency = 1, Font = Theme.Bold, TextSize = 14,
    TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, Text = LP.DisplayName,
}, ProfileCard)
new("TextLabel", {
    Size = UDim2.new(1,-82,0,20), Position = UDim2.fromOffset(80,33),
    BackgroundTransparency = 1, Font = Theme.Font, TextSize = 11,
    TextColor3 = Theme.Sub, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, Text = "@" .. LP.Name,
}, ProfileCard)
new("TextLabel", {
    Size = UDim2.new(1,-82,0,20), Position = UDim2.fromOffset(80,55),
    BackgroundTransparency = 1, Font = Theme.Font, TextSize = 10,
    TextColor3 = Theme.Sub, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "User ID: " .. tostring(LP.UserId) .. "  ·  " .. tostring(LP.AccountAge) .. " days",
}, ProfileCard)
local GameCard = new("Frame", {
    Size = UDim2.new(1,0,0,IS_MOBILE and 116 or 108),
    BackgroundColor3 = Theme.Panel2, BorderSizePixel = 0,
}, ProfilePage)
corner(GameCard,17); stroke(GameCard,Theme.Stroke); pad(GameCard,10)
new("TextLabel", {
    Size = UDim2.new(1,0,0,20), BackgroundTransparency = 1,
    Font = Theme.Bold, TextSize = 12, TextColor3 = Theme.Accent2,
    TextXAlignment = Enum.TextXAlignment.Left, Text = "CURRENT EXPERIENCE",
}, GameCard)
new("TextLabel", {
    Size = UDim2.new(1,0,0,24), Position = UDim2.fromOffset(0,24),
    BackgroundTransparency = 1, Font = Theme.Bold, TextSize = 13,
    TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, Text = game.Name,
}, GameCard)
new("TextLabel", {
    Size = UDim2.new(1,0,0,38), Position = UDim2.fromOffset(0,51),
    BackgroundTransparency = 1, Font = Theme.Font, TextSize = 10,
    TextColor3 = Theme.Sub, TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Place ID: " .. tostring(game.PlaceId) .. "\nUniverse ID: " .. tostring(game.GameId),
}, GameCard)
local RefreshProfileBtn = button(ProfilePage,"REFRESH PROFILE",false,IS_MOBILE and 42 or 34)
local function refreshProfile()
    local ok, image = pcall(function()
        return Players:GetUserThumbnailAsync(LP.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150)
    end)
    if ok then Avatar.Image = image end
    notify("Profile","Player and experience information refreshed","good")
end
RefreshProfileBtn.Activated:Connect(refreshProfile)
task.spawn(refreshProfile)

-- Settings
local Settings = addPage("set")
header(Settings, "Settings", "cosmetics & lifecycle")
toggle(Settings, "Blur backdrop", true, function(v)
    BlurEnabled = v
    tw(Blur, {Size = (v and Window.Visible) and 18 or 0}, 0.3)
end)
toggle(Settings, "UI scale lock", false, function(v)
    ENV.VoxiScaleLock = v
    if v then Scale.Scale = 1 else fit() end
end)
local KillBtn = button(Settings, "DESTROY VOXIMINI", false)
KillBtn.MouseButton1Click:Connect(function()
    notify("VoxiMini","unloading","bad")
    tw(Window,{Size = UDim2.fromOffset(0,0),BackgroundTransparency = 1},0.3)
    tw(Blur,{Size = 0},0.3)
    task.wait(0.35)
    Root:Destroy()
    Blur:Destroy()
end)

addNav("home","Home",1)
addNav("scripts","Scripts",2)
addNav("profile","Profile",3)
addNav("exec","Executor",4)
addNav("chat","Chat",5)
addNav("set","Settings",6)
setPage("home")
-- Keep the interface comfortably inside phone safe space while using nearly all available screen area.
Window.Size = IS_MOBILE and UDim2.fromScale(0.94,0.86) or UDim2.fromOffset(BASE_W,BASE_H)
Window.BackgroundTransparency = 1
Window.Visible = true
tw(Window,{Size = IS_MOBILE and UDim2.fromScale(0.97,0.90) or UDim2.fromOffset(BASE_W,BASE_H),BackgroundTransparency = 0},0.32,Enum.EasingStyle.Quint)
CloseBtn.Activated:Connect(function()
    Window.Visible = false
    OpenBtn.Visible = true
    tw(Blur, {Size = 0}, 0.25)
end)
UserInputService.InputBegan:Connect(function(i,gpe)
    if gpe then return end
    if i.KeyCode == Enum.KeyCode.RightShift then
        Window.Visible = not Window.Visible
        OpenBtn.Visible = not Window.Visible
        tw(Blur, {Size = (Window.Visible and BlurEnabled) and 18 or 0}, 0.25)
    end
end)
ENV.VoxiMini = {Version = "V0.1 Unreleased", Executor = VoxiExecutor, Root = Root}

-- One-time auto-announcement on injection
task.spawn(function()
    task.wait(0.55)
    if ENV.VoxiAutoInject then
        local n = VoxiExecutor:Run()
        notify("VoxiExecutor", n > 0 and ("auto-announce · " .. VoxiExecutor.LastResult) or "no chat channel found", n > 0 and "good" or "bad")
    end
end)
notify("VoxiMini","V0.1 Unreleased loaded","good")
-- Apply blur only after the interface has finished building successfully.
tw(Blur, {Size = (Window.Visible and BlurEnabled) and 18 or 0}, 0.4)
