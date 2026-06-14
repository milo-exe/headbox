local function safeCloneref(svc)
    if cloneref then return cloneref(svc) end
    return svc
end

local Players = safeCloneref(game:GetService("Players"))
local RS      = safeCloneref(game:GetService("RunService"))
local UIS     = safeCloneref(game:GetService("UserInputService"))
local Client  = Players.LocalPlayer

local cfg = {
    active      = false,
    size        = 4.5,
    transparent = true,
    boxAlpha    = 0.35,
}

local originals = {}

local function restoreCharacter(char)
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp and originals[hrp] then
        hrp.Size         = originals[hrp].Size
        hrp.Color        = originals[hrp].Color
        hrp.Material     = originals[hrp].Material
        hrp.Transparency = originals[hrp].Transparency
        hrp.CanCollide   = originals[hrp].CanCollide
    end
    local head = char:FindFirstChild("Head")
    if head and originals[head] then
        head.Size         = originals[head].Size
        head.Color        = originals[head].Color
        head.Material     = originals[head].Material
        head.Transparency = originals[head].Transparency
        head.CanCollide   = originals[head].CanCollide
    end
end

local function restoreAll()
    for hrp, props in pairs(originals) do
        if hrp and hrp.Parent then
            hrp.Size         = props.Size
            hrp.Color        = props.Color
            hrp.Material     = props.Material
            hrp.Transparency = props.Transparency
            hrp.CanCollide   = props.CanCollide
        end
    end
    originals = {}
end

local function hookCharacterRemoving(player)
    player.CharacterRemoving:Connect(function(char)
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then originals[hrp] = nil end
        local head = char:FindFirstChild("Head")
        if head then originals[head] = nil end
    end)
end

Players.PlayerRemoving:Connect(function(player)
    local char = player.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local props = originals[hrp]
            if props and hrp.Parent then
                hrp.Size         = props.Size
                hrp.Color        = props.Color
                hrp.Material     = props.Material
                hrp.Transparency = props.Transparency
                hrp.CanCollide   = props.CanCollide
            end
            originals[hrp] = nil
        end
        local head = char:FindFirstChild("Head")
        if head then
            local props = originals[head]
            if props and head.Parent then
                head.Size         = props.Size
                head.Color        = props.Color
                head.Material     = props.Material
                head.Transparency = props.Transparency
                head.CanCollide   = props.CanCollide
            end
            originals[head] = nil
        end
    end
end)

Players.PlayerAdded:Connect(hookCharacterRemoving)
for _, player in pairs(Players:GetPlayers()) do
    if player ~= Client then hookCharacterRemoving(player) end
end

local renderConnection
renderConnection = RS.RenderStepped:Connect(function()
    if not cfg.active then return end

    for _, Player in pairs(Players:GetPlayers()) do
        if Player == Client then continue end
        local char = Player.Character
        if not char then continue end

        local isKnocked = false
        local humanoid = char:FindFirstChild("Humanoid")

        if humanoid and humanoid.Health <= 0 then
            isKnocked = true
        end

        local bodyEffects = char:FindFirstChild("BodyEffects")
        if bodyEffects then
            local ko = bodyEffects:FindFirstChild("K.O")
            local dead = bodyEffects:FindFirstChild("Dead")
            if (ko and ko.Value) or (dead and dead.Value) then
                isKnocked = true
            end
        end

        if isKnocked then
            restoreCharacter(char)
            continue
        end

        local HRP = char:FindFirstChild("HumanoidRootPart")
        if not HRP then continue end

        if not originals[HRP] then
            originals[HRP] = {
                Size         = HRP.Size,
                Color        = HRP.Color,
                Material     = HRP.Material,
                Transparency = HRP.Transparency,
                CanCollide   = HRP.CanCollide,
            }
        end

        HRP.Size         = Vector3.new(cfg.size, cfg.size + 2, cfg.size)
        HRP.CanCollide   = false
        HRP.Color        = Color3.fromRGB(255, 105, 180)
        HRP.Material     = Enum.Material.Neon
        HRP.Transparency = cfg.transparent and 1 or cfg.boxAlpha

        local Head = char:FindFirstChild("Head")
        if Head then
            if not originals[Head] then
                originals[Head] = {
                    Size         = Head.Size,
                    Color        = Head.Color,
                    Material     = Head.Material,
                    Transparency = Head.Transparency,
                    CanCollide   = Head.CanCollide,
                }
            end

            Head.Size         = Vector3.new(cfg.size, cfg.size, cfg.size)
            Head.CanCollide   = false
            Head.Transparency = 1
        end
    end
end)

local gui = Instance.new("ScreenGui")
gui.Name           = "HBE"
gui.ResetOnSpawn   = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder   = 999

local ok = pcall(function() gui.Parent = game:GetService("CoreGui") end)
if not ok then gui.Parent = Client:WaitForChild("PlayerGui") end

gui.Destroying:Connect(function()
    restoreAll()
    renderConnection:Disconnect()
end)

local PINK      = Color3.fromRGB(255, 105, 180)
local PINK_DIM  = Color3.fromRGB(180,  50, 120)
local BG        = Color3.fromRGB(22,  18,  26)
local BAR_BG    = Color3.fromRGB(15,  12,  20)
local SLOT      = Color3.fromRGB(42,  34,  52)
local TEXT_DIM  = Color3.fromRGB(190, 170, 200)

local panel = Instance.new("Frame")
panel.Name             = "Panel"
panel.Size             = UDim2.new(0, 260, 0, 0)
panel.AutomaticSize    = Enum.AutomaticSize.Y
panel.Position         = UDim2.new(0.5, -130, 0.5, -115)
panel.BackgroundColor3 = BG
panel.BorderSizePixel  = 0
panel.Active           = true
panel.Parent           = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)

do
    local s = Instance.new("UIStroke")
    s.Color        = PINK
    s.Thickness    = 1.5
    s.Transparency = 0.4
    s.Parent       = panel
end

local titleBar = Instance.new("Frame")
titleBar.Size             = UDim2.new(1, 0, 0, 46)
titleBar.BackgroundColor3 = BAR_BG
titleBar.BorderSizePixel  = 0
titleBar.ZIndex           = 2
titleBar.Active           = true
titleBar.Parent           = panel
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 14)

local cover = Instance.new("Frame")
cover.Size             = UDim2.new(1, 0, 0.5, 0)
cover.Position         = UDim2.new(0, 0, 0.5, 0)
cover.BackgroundColor3 = BAR_BG
cover.BorderSizePixel  = 0
cover.ZIndex           = 2
cover.Parent           = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size                   = UDim2.new(1, 0, 1, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text                   = "HBE"
titleLabel.TextColor3             = PINK
titleLabel.TextSize               = 14
titleLabel.Font                   = Enum.Font.GothamBold
titleLabel.ZIndex                 = 3
titleLabel.Parent                 = titleBar

local accent = Instance.new("Frame")
accent.Size             = UDim2.new(0.6, 0, 0, 2)
accent.Position         = UDim2.new(0.2, 0, 1, -1)
accent.BackgroundColor3 = PINK
accent.BorderSizePixel  = 0
accent.ZIndex           = 4
accent.Parent           = titleBar
Instance.new("UICorner", accent).CornerRadius = UDim.new(1, 0)

do
    local dragging, dragStart, frameStart = false, nil, nil
    titleBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging   = true
            dragStart  = i.Position
            frameStart = panel.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            local d = i.Position - dragStart
            panel.Position = UDim2.new(
                frameStart.X.Scale, frameStart.X.Offset + d.X,
                frameStart.Y.Scale, frameStart.Y.Offset + d.Y
            )
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
end

local hideKey    = Enum.KeyCode.Insert
local guiVisible = true
local bindingMode = false

UIS.InputBegan:Connect(function(i, gameProcessed)
    if bindingMode then
        if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if i.KeyCode == Enum.KeyCode.Escape then
            bindingMode = false
            return
        end
        hideKey     = i.KeyCode
        bindingMode = false
        return
    end
    if gameProcessed then return end
    if i.KeyCode == hideKey then
        guiVisible    = not guiVisible
        panel.Visible = guiVisible
    end
end)

local list = Instance.new("Frame")
list.Size                   = UDim2.new(1, -24, 0, 0)
list.Position               = UDim2.new(0, 12, 0, 54)
list.BackgroundTransparency = 1
list.AutomaticSize          = Enum.AutomaticSize.Y
list.Parent                 = panel

local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding   = UDim.new(0, 10)
layout.Parent    = list

local padding = Instance.new("UIPadding")
padding.PaddingBottom = UDim.new(0, 14)
padding.Parent        = list

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size             = UDim2.new(1, 0, 0, 40)
toggleBtn.BackgroundColor3 = SLOT
toggleBtn.BorderSizePixel  = 0
toggleBtn.Text             = "INACTIVE"
toggleBtn.TextColor3       = Color3.fromRGB(220, 200, 230)
toggleBtn.TextSize         = 14
toggleBtn.Font             = Enum.Font.GothamBold
toggleBtn.LayoutOrder      = 1
toggleBtn.Parent           = list
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 8)

toggleBtn.MouseButton1Click:Connect(function()
    cfg.active = not cfg.active
    if cfg.active then
        toggleBtn.BackgroundColor3 = PINK_DIM
        toggleBtn.Text             = "ACTIVE  ✓"
        toggleBtn.TextColor3       = Color3.fromRGB(255, 255, 255)
    else
        restoreAll()
        toggleBtn.BackgroundColor3 = SLOT
        toggleBtn.Text             = "INACTIVE"
        toggleBtn.TextColor3       = Color3.fromRGB(220, 200, 230)
    end
end)

local function makeDivider(order)
    local d = Instance.new("Frame")
    d.Size             = UDim2.new(1, 0, 0, 1)
    d.BackgroundColor3 = Color3.fromRGB(60, 45, 70)
    d.BorderSizePixel  = 0
    d.LayoutOrder      = order
    d.Parent           = list
    Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
end
makeDivider(2)

local function makeSlider(labelText, order, minV, maxV, defaultV, fmt, onChange)
    local lbl = Instance.new("TextLabel")
    lbl.Size                   = UDim2.new(1, 0, 0, 16)
    lbl.BackgroundTransparency = 1
    lbl.Text                   = labelText
    lbl.TextColor3             = TEXT_DIM
    lbl.TextSize               = 13
    lbl.Font                   = Enum.Font.Gotham
    lbl.TextXAlignment         = Enum.TextXAlignment.Left
    lbl.LayoutOrder            = order
    lbl.Parent                 = list

    local track = Instance.new("Frame")
    track.Size             = UDim2.new(1, 0, 0, 8)
    track.BackgroundColor3 = SLOT
    track.BorderSizePixel  = 0
    track.LayoutOrder      = order + 1
    track.Parent           = list
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size             = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = PINK
    fill.BorderSizePixel  = 0
    fill.Parent           = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size             = UDim2.new(0, 18, 0, 18)
    knob.BackgroundColor3 = PINK
    knob.BorderSizePixel  = 0
    knob.ZIndex           = 4
    knob.Parent           = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    do
        local s = Instance.new("UIStroke")
        s.Color        = Color3.fromRGB(255, 255, 255)
        s.Thickness    = 1.5
        s.Transparency = 0.5
        s.Parent       = knob
    end

    local dragging = false

    local function applyPct(pct)
        pct = math.clamp(pct, 0, 1)
        local v = math.round((minV + pct * (maxV - minV)) * 10) / 10
        fill.Size     = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -9, 0.5, -9)
        lbl.Text      = fmt(v)
        onChange(v)
    end

    local function pctFromPos(pos)
        return (pos.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
    end

    task.defer(function() applyPct((defaultV - minV) / (maxV - minV)) end)

    knob.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
    end)

    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            applyPct(pctFromPos(i.Position))
        end
    end)

    UIS.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            applyPct(pctFromPos(i.Position))
        end
    end)

    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
end

makeSlider("Size: 4.5", 3, 1, 20, 4.5,
    function(v) return "Size: " .. v end,
    function(v) cfg.size = v end
)
makeDivider(6)

local visBtn = Instance.new("TextButton")
visBtn.Size             = UDim2.new(1, 0, 0, 36)
visBtn.BackgroundColor3 = SLOT
visBtn.BorderSizePixel  = 0
visBtn.Text             = "Show Hitboxes  [ OFF ]"
visBtn.TextColor3       = TEXT_DIM
visBtn.TextSize         = 13
visBtn.Font             = Enum.Font.GothamBold
visBtn.LayoutOrder      = 7
visBtn.Parent           = list
Instance.new("UICorner", visBtn).CornerRadius = UDim.new(0, 8)

visBtn.MouseButton1Click:Connect(function()
    cfg.transparent = not cfg.transparent
    if not cfg.transparent then
        visBtn.BackgroundColor3 = PINK_DIM
        visBtn.Text             = "Show Hitboxes  [ ON ]"
        visBtn.TextColor3       = Color3.fromRGB(255, 220, 240)
    else
        visBtn.BackgroundColor3 = SLOT
        visBtn.Text             = "Show Hitboxes  [ OFF ]"
        visBtn.TextColor3       = TEXT_DIM
    end
end)
makeDivider(8)

makeSlider("Opacity: 65%", 9, 0, 1, 0.35,
    function(v)
        local opacity = math.round((1 - v) * 100)
        return "Opacity: " .. opacity .. "%"
    end,
    function(v) cfg.boxAlpha = v end
)
makeDivider(12)

local keybindBtn = Instance.new("TextButton")
keybindBtn.Size             = UDim2.new(1, 0, 0, 36)
keybindBtn.BackgroundColor3 = SLOT
keybindBtn.BorderSizePixel  = 0
keybindBtn.Text             = "Hide Key: [ Insert ]"
keybindBtn.TextColor3       = TEXT_DIM
keybindBtn.TextSize         = 13
keybindBtn.Font             = Enum.Font.GothamBold
keybindBtn.LayoutOrder      = 13
keybindBtn.Parent           = list
Instance.new("UICorner", keybindBtn).CornerRadius = UDim.new(0, 8)

local function updateKeybindLabel()
    if bindingMode then
        keybindBtn.Text             = "Press any key..."
        keybindBtn.BackgroundColor3 = PINK_DIM
        keybindBtn.TextColor3       = Color3.fromRGB(255, 255, 255)
    else
        keybindBtn.Text             = "Hide Key: [ " .. tostring(hideKey.Name) .. " ]"
        keybindBtn.BackgroundColor3 = SLOT
        keybindBtn.TextColor3       = TEXT_DIM
    end
end

keybindBtn.MouseButton1Click:Connect(function()
    bindingMode = not bindingMode
    updateKeybindLabel()
end)

UIS.InputBegan:Connect(function(i)
    if not bindingMode and i.UserInputType == Enum.UserInputType.Keyboard then
        task.defer(updateKeybindLabel)
    end
end)
