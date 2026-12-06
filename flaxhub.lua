-- ratman4080 | MM2 Hub v5 | ESP fixed, aimbot removed, feature-packed
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local CONFIG = {
    ESP_ENABLED = true,
    FLY_ENABLED = false,
    INVIS_ENABLED = false,
    AUTO_GUN = true,
    AUTO_FARM = false,
    NOCLIP = false,
    FULLBRIGHT = false,
    GUN_ESP = true,
    COIN_ESP = false,
    SHOW_DISTANCE = true,
    FLY_SPEED = 60,
    WALK_SPEED = 16,
    JUMP_POWER = 50,
    INVIS_POS = Vector3.new(-25.95, 84, 3537.55),
    LANG = "TR",
    THEME = "Dark",
    AC_PROFILE = "Balanced",
}

local AC_PROFILES = {
    Safe       = { espRate = 1.0, gunRate = 1.0 },
    Balanced   = { espRate = 0.5, gunRate = 0.6 },
    Aggressive = { espRate = 0.15, gunRate = 0.25 },
}

local THEMES = {
    Dark   = { bg = Color3.fromRGB(18,18,22),  panel = Color3.fromRGB(28,28,34), accent = Color3.fromRGB(0,170,255), text = Color3.fromRGB(240,240,240), sub = Color3.fromRGB(150,150,160) },
    Purple = { bg = Color3.fromRGB(22,16,32),  panel = Color3.fromRGB(36,26,52),  accent = Color3.fromRGB(155,89,255), text = Color3.fromRGB(245,240,255), sub = Color3.fromRGB(180,160,200) },
    Blood  = { bg = Color3.fromRGB(26,12,12),  panel = Color3.fromRGB(42,18,18),  accent = Color3.fromRGB(231,76,60),  text = Color3.fromRGB(255,240,240), sub = Color3.fromRGB(200,150,150) },
    Mono   = { bg = Color3.fromRGB(10,10,10),  panel = Color3.fromRGB(24,24,24),  accent = Color3.fromRGB(220,220,220), text = Color3.fromRGB(255,255,255), sub = Color3.fromRGB(140,140,140) },
}

local T = {
    TR = { title="MM2 HUB", esp="ESP", fly="UÇ", invis="GÖRÜNMEZ", autogun="OTO SİLAH", autofarm="OTO FARM", noclip="NOCLIP", fullbright="FULLBRIGHT", gunesp="SİLAH ESP", coinesp="COIN ESP", distance="MESAFE", theme="TEMA", ac="AC PROFİL", lang="DİL", murderer="KATİL", sheriff="ŞERİF", innocent="MASUM", move="HAREKET", walk="Yürüme Hızı", world="DÜNYA" },
    EN = { title="MM2 HUB", esp="ESP", fly="FLY", invis="INVIS", autogun="AUTO GUN", autofarm="AUTO FARM", noclip="NOCLIP", fullbright="FULLBRIGHT", gunesp="GUN ESP", coinesp="COIN ESP", distance="DISTANCE", theme="THEME", ac="AC PROFILE", lang="LANG", murderer="MURDERER", sheriff="SHERIFF", innocent="INNOCENT", move="MOVEMENT", walk="Walk Speed", world="WORLD" },
}
local L = T[CONFIG.LANG]
local Theme = THEMES[CONFIG.THEME]

-- ===== ROLE DETECTION (FIXED) =====
local function getRole(plr)
    if not plr.Character then return "Unknown" end
    local char = plr.Character
    local bp = plr:FindFirstChildOfClass("Backpack")

    for _, tool in ipairs(char:GetChildren()) do
        if tool:IsA("Tool") then
            local n = tool.Name:lower()
            if n:find("knife") then return "Murderer" end
            if n:find("gun") or n:find("sheriff") then return "Sheriff" end
        end
    end

    if bp then
        for _, tool in ipairs(bp:GetChildren()) do
            if tool:IsA("Tool") then
                local n = tool.Name:lower()
                if n:find("knife") then return "Murderer" end
                if n:find("gun") or n:find("sheriff") then return "Sheriff" end
            end
        end
    end

    local roleTag = char:FindFirstChild("Role") or char:FindFirstChild("Team")
    if roleTag and roleTag:IsA("StringValue") then
        local v = roleTag.Value:lower()
        if v:find("murder") or v:find("killer") then return "Murderer" end
        if v:find("sheriff") or v:find("hero") then return "Sheriff" end
    end

    return "Innocent"
end

local function roleColor(r)
    if r == "Murderer" then return Color3.fromRGB(255,40,40) end
    if r == "Sheriff" then return Color3.fromRGB(0,170,255) end
    return Color3.fromRGB(46,204,113)
end

local function roleName(r)
    if r == "Murderer" then return L.murderer end
    if r == "Sheriff" then return L.sheriff end
    return L.innocent
end

-- ===== ESP =====
local espCache = {}
local lastESP = 0

local function clearESP()
    for _, objs in pairs(espCache) do
        for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end
    end
    espCache = {}
end

local function buildESP(plr)
    if plr == LP or not plr.Character then return end
    local char = plr.Character
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end
    local role = getRole(plr)
    local col = roleColor(role)
    local objs = {}

    local hl = Instance.new("Highlight")
    hl.FillColor = col; hl.OutlineColor = Color3.new(1,1,1)
    hl.FillTransparency = 0.55; hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = char; hl.Parent = char
    table.insert(objs, hl)

    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 160, 0, 45); bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true; bb.Adornee = char:FindFirstChild("Head") or hrp; bb.Parent = char
    table.insert(objs, bb)

    local n = Instance.new("TextLabel")
    n.Size = UDim2.new(1,0,0.55,0); n.BackgroundTransparency = 1
    n.Text = plr.Name; n.TextColor3 = col; n.TextStrokeTransparency = 0
    n.Font = Enum.Font.GothamBold; n.TextSize = 13; n.Parent = bb

    local rl = Instance.new("TextLabel")
    rl.Size = UDim2.new(1,0,0.45,0); rl.Position = UDim2.new(0,0,0.55,0)
    rl.BackgroundTransparency = 1; rl.Text = roleName(role)
    rl.TextColor3 = col; rl.TextStrokeTransparency = 0
    rl.Font = Enum.Font.Gotham; rl.TextSize = 11; rl.Parent = bb

    if CONFIG.SHOW_DISTANCE then
        local dl = Instance.new("TextLabel")
        dl.Size = UDim2.new(1,0,0.3,0); dl.Position = UDim2.new(0,0,1,0)
        dl.BackgroundTransparency = 1; dl.Text = ""
        dl.TextColor3 = Color3.fromRGB(200,200,200); dl.TextStrokeTransparency = 0
        dl.Font = Enum.Font.Gotham; dl.TextSize = 10; dl.Parent = bb
        table.insert(objs, dl)
    end

    espCache[plr] = objs
end

local function refreshESP()
    if not CONFIG.ESP_ENABLED then clearESP(); return end
    local now = tick()
    if now - lastESP < AC_PROFILES[CONFIG.AC_PROFILE].espRate then return end
    lastESP = now
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            if not espCache[plr] or (plr.Character and not plr.Character:FindFirstChildOfClass("Highlight")) then
                buildESP(plr)
            else
                local hl = plr.Character and plr.Character:FindFirstChildOfClass("Highlight")
                if hl then
                    local role = getRole(plr)
                    hl.FillColor = roleColor(role)
                    local bb = plr.Character:FindFirstChildOfClass("BillboardGui")
                    if bb then
                        for _, lbl in ipairs(bb:GetChildren()) do
                            if lbl:IsA("TextLabel") then
                                lbl.TextColor3 = roleColor(role)
                                if lbl.Position.Y.Scale > 0.5 and lbl.Position.Y.Scale < 0.7 then
                                    lbl.Text = roleName(role)
                                end
                                if lbl.Position.Y.Scale > 0.9 then
                                    local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                                    if hrp then
                                        lbl.Text = math.floor((hrp.Position - LP.Character.HumanoidRootPart.Position).Magnitude) .. "m"
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end

-- ===== GUN ESP =====
local gunCache = {}
local function refreshGunESP()
    if not CONFIG.GUN_ESP then
        for obj, data in pairs(gunCache) do
            for _, o in ipairs(data) do pcall(function() o:Destroy() end) end
            gunCache[obj] = nil
        end
        return
    end
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name == "GunDrop" or (obj:IsA("Model") and obj.Name:lower():find("gun")) then
            if not gunCache[obj] then
                local objs = {}
                local hl = Instance.new("Highlight")
                hl.FillColor = Color3.fromRGB(255,215,0); hl.OutlineColor = Color3.new(1,1,1)
                hl.FillTransparency = 0.3; hl.Adornee = obj; hl.Parent = obj
                table.insert(objs, hl)
                local bb = Instance.new("BillboardGui")
                bb.Size = UDim2.new(0, 80, 0, 25); bb.StudsOffset = Vector3.new(0, 2, 0)
                bb.AlwaysOnTop = true; bb.Adornee = obj; bb.Parent = obj
                table.insert(objs, bb)
                local t = Instance.new("TextLabel")
                t.Size = UDim2.new(1,0,1,0); t.BackgroundTransparency = 1
                t.Text = "SİLAH"; t.TextColor3 = Color3.fromRGB(255,215,0)
                t.TextStrokeTransparency = 0; t.Font = Enum.Font.GothamBold
                t.TextSize = 12; t.Parent = bb
                gunCache[obj] = objs
            end
        end
    end
end

-- ===== AUTO GUN =====
local lastGun = 0
local function autoGunCheck()
    local now = tick()
    if now - lastGun < AC_PROFILES[CONFIG.AC_PROFILE].gunRate then return end
    lastGun = now
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name == "GunDrop" or (obj:IsA("Model") and obj.Name:lower():find("gun")) then
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local d = (obj:GetPivot().Position - hrp.Position).Magnitude
                if d < 30 then
                    local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
                    if prompt then
                        pcall(function() prompt:InputHoldBegin() end)
                        task.wait(0.1)
                        pcall(function() prompt:InputHoldEnd() end)
                    end
                end
            end
        end
    end
end

-- ===== AUTO FARM =====
local lastFarm = 0
local function autoFarmCheck()
    local now = tick()
    if now - lastFarm < 0.3 then return end
    lastFarm = now
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local best, bestD = nil, math.huge
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower():find("coin") then
            local d = (obj.Position - hrp.Position).Magnitude
            if d < bestD and d < 200 then bestD = d; best = obj end
        end
    end
    if best then
        hrp.CFrame = CFrame.new(best.Position + Vector3.new(0, 3, 0))
    end
end

-- ===== INVIS =====
local invisActive = false
local function toggleInvis()
    if not LP.Character then return end
    invisActive = not invisActive
    if invisActive then
        local hrp = LP.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local saved = hrp.CFrame
        LP.Character:MoveTo(CONFIG.INVIS_POS)
        task.wait(0.15)
        local seat = Instance.new("Seat")
        seat.Name = "rat_invischair"; seat.Anchored = false
        seat.CanCollide = false; seat.Transparency = 1
        seat.Position = CONFIG.INVIS_POS; seat.Parent = workspace
        local torso = LP.Character:FindFirstChild("Torso") or LP.Character:FindFirstChild("UpperTorso")
        if torso then
            local w = Instance.new("Weld"); w.Part0 = seat; w.Part1 = torso; w.Parent = seat
        end
        task.wait(); seat.CFrame = saved
        for _, d in ipairs(LP.Character:GetDescendants()) do
            if d:IsA("BasePart") or d:IsA("Decal") then d.Transparency = 0.5 end
        end
    else
        local c = workspace:FindFirstChild("rat_invischair")
        if c then c:Destroy() end
        if LP.Character then
            for _, d in ipairs(LP.Character:GetDescendants()) do
                if d:IsA("BasePart") or d:IsA("Decal") then d.Transparency = 0 end
            end
        end
    end
end

-- ===== FLY =====
local flyBV, flyBG
local function toggleFly()
    CONFIG.FLY_ENABLED = not CONFIG.FLY_ENABLED
    local char = LP.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end
    if CONFIG.FLY_ENABLED then
        flyBV = Instance.new("BodyVelocity"); flyBV.MaxForce = Vector3.new(9e4,9e4,9e4); flyBV.Parent = hrp
        flyBG = Instance.new("BodyGyro"); flyBG.MaxTorque = Vector3.new(9e4,9e4,9e4); flyBG.P = 9e4; flyBG.Parent = hrp
        hum.PlatformStand = true
    else
        if flyBV then flyBV:Destroy() end
        if flyBG then flyBG:Destroy() end
        hum.PlatformStand = false
    end
end

-- ===== NOCLIP =====
local noclipConns = {}
local function toggleNoclip()
    CONFIG.NOCLIP = not CONFIG.NOCLIP
    if CONFIG.NOCLIP then
        local conn = RunService.Stepped:Connect(function()
            if LP.Character then
                for _, part in ipairs(LP.Character:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end)
        table.insert(noclipConns, conn)
    else
        for _, conn in ipairs(noclipConns) do conn:Disconnect() end
        noclipConns = {}
    end
end

-- ===== FULLBRIGHT =====
local function toggleFullbright()
    CONFIG.FULLBRIGHT = not CONFIG.FULLBRIGHT
    local lighting = game:GetService("Lighting")
    if CONFIG.FULLBRIGHT then
        lighting.Ambient = Color3.fromRGB(255,255,255)
        lighting.OutdoorAmbient = Color3.fromRGB(255,255,255)
        lighting.Brightness = 2
    else
        lighting.Ambient = Color3.fromRGB(0,0,0)
        lighting.OutdoorAmbient = Color3.fromRGB(70,70,70)
        lighting.Brightness = 1
    end
end

local function notify(t, x)
    pcall(function() StarterGui:SetCore("SendNotification", {Title=t, Text=x, Duration=3}) end)
end

-- ===== ANA LOOP =====
RunService.RenderStepped:Connect(function()
    refreshESP()
    refreshGunESP()

    if CONFIG.FLY_ENABLED and flyBV and flyBG then
        local char = LP.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local mv = Vector3.zero
            local cam = workspace.CurrentCamera
            if UIS:IsKeyDown(Enum.KeyCode.W) then mv = mv + cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then mv = mv - cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then mv = mv - cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then mv = mv + cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then mv = mv + Vector3.new(0,1,0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then mv = mv - Vector3.new(0,1,0) end
            flyBV.Velocity = mv.Magnitude > 0 and mv.Unit * CONFIG.FLY_SPEED or Vector3.zero
            flyBG.CFrame = cam.CFrame
        end
    end

    if CONFIG.AUTO_GUN then autoGunCheck() end
    if CONFIG.AUTO_FARM then autoFarmCheck() end

    local char = LP.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = CONFIG.WALK_SPEED
            if hum.UseJumpPower then hum.JumpPower = CONFIG.JUMP_POWER else hum.JumpHeight = CONFIG.JUMP_POWER / 10 end
        end
    end
end)

-- ===== GUI =====
local sg = Instance.new("ScreenGui")
sg.Name = "rat_HUB_v5"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.Parent = LP:WaitForChild("PlayerGui")

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 50, 0, 50)
openBtn.Position = UDim2.new(0, 20, 0, 20)
openBtn.BackgroundColor3 = Theme.accent
openBtn.Text = "R"
openBtn.TextColor3 = Color3.new(1,1,1)
openBtn.Font = Enum.Font.GothamBlack
openBtn.TextSize = 20
openBtn.BorderSizePixel = 0
openBtn.ZIndex = 10
openBtn.Parent = sg
local obc = Instance.new("UICorner"); obc.CornerRadius = UDim.new(1,0); obc.Parent = openBtn

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 340, 0, 480)
main.Position = UDim2.new(0.5, -170, 0.5, -240)
main.BackgroundColor3 = Theme.bg
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Visible = true
main.ZIndex = 5
main.Parent = sg
local mc = Instance.new("UICorner"); mc.CornerRadius = UDim.new(0,14); mc.Parent = main
local ms = Instance.new("UIStroke"); ms.Color = Theme.panel; ms.Thickness = 2; ms.Parent = main

local top = Instance.new("Frame")
top.Size = UDim2.new(1, -20, 0, 40)
top.Position = UDim2.new(0, 10, 0, 10)
top.BackgroundColor3 = Theme.panel
top.BorderSizePixel = 0
top.ZIndex = 6
top.Parent = main
local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(0,10); tc.Parent = top

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -80, 1, 0)
titleLbl.Position = UDim2.new(0, 12, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "◉ " .. L.title
titleLbl.TextColor3 = Theme.accent
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 14
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.ZIndex = 7
titleLbl.Parent = top

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -34, 0, 6)
closeBtn.Text = "×"
closeBtn.BackgroundColor3 = Color3.fromRGB(231,76,60)
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.BorderSizePixel = 0
closeBtn.ZIndex = 7
closeBtn.Parent = top
local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0,8); cc.Parent = closeBtn

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 1, -70)
scroll.Position = UDim2.new(0, 10, 0, 58)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.ScrollBarImageColor3 = Theme.accent
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ZIndex = 6
scroll.Parent = main

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 8)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = scroll

local function sectionLabel(text)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -10, 0, 22)
    f.BackgroundTransparency = 1
    f.LayoutOrder = #scroll:GetChildren()
    f.ZIndex = 6
    f.Parent = scroll
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1,0,1,0)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Theme.sub
    l.Font = Enum.Font.GothamBold
    l.TextSize = 10
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.ZIndex = 7
    l.Parent = f
    return f
end

local function makeToggle(label, getState, setState, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -10, 0, 38)
    b.BackgroundColor3 = Theme.panel
    b.Text = ""
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.ZIndex = 6
    b.Parent = scroll
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,8); c.Parent = b

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -80, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Theme.text
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 7
    lbl.Parent = b

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 44, 0, 22)
    indicator.Position = UDim2.new(1, -56, 0.5, -11)
    indicator.BackgroundColor3 = Color3.fromRGB(60,60,70)
    indicator.BorderSizePixel = 0
    indicator.ZIndex = 7
    indicator.Parent = b
    local ic = Instance.new("UICorner"); ic.CornerRadius = UDim.new(1,0); ic.Parent = indicator

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = UDim2.new(0, 2, 0.5, -9)
    knob.BackgroundColor3 = Color3.new(1,1,1)
    knob.BorderSizePixel = 0
    knob.ZIndex = 8
    knob.Parent = indicator
    local kc = Instance.new("UICorner"); kc.CornerRadius = UDim.new(1,0); kc.Parent = knob

    local function update()
        local on = getState()
        TweenService:Create(indicator, TweenInfo.new(0.2), {
            BackgroundColor3 = on and (color or Theme.accent) or Color3.fromRGB(60,60,70)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.2), {
            Position = on and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
        }):Play()
    end

    b.MouseButton1Click:Connect(function()
        setState(not getState())
        update()
    end)
    update()
    return b, update
end

sectionLabel("ESP")
makeToggle(L.esp, function() return CONFIG.ESP_ENABLED end, function(v) CONFIG.ESP_ENABLED = v end, Color3.fromRGB(0,170,255))
makeToggle(L.gunesp, function() return CONFIG.GUN_ESP end, function(v) CONFIG.GUN_ESP = v end, Color3.fromRGB(255,215,0))
makeToggle(L.distance, function() return CONFIG.SHOW_DISTANCE end, function(v) CONFIG.SHOW_DISTANCE = v end, Color3.fromRGB(200,200,200))

sectionLabel("CORE")
makeToggle(L.fly, function() return CONFIG.FLY_ENABLED end, function(v) toggleFly() end, Color3.fromRGB(46,204,113))
makeToggle(L.invis, function() return invisActive end, function(v) toggleInvis() end, Color3.fromRGB(155,89,255))
makeToggle(L.noclip, function() return CONFIG.NOCLIP end, function(v) toggleNoclip() end, Color3.fromRGB(255,165,0))
makeToggle(L.autogun, function() return CONFIG.AUTO_GUN end, function(v) CONFIG.AUTO_GUN = v end, Color3.fromRGB(0,170,255))
makeToggle(L.autofarm, function() return CONFIG.AUTO_FARM end, function(v) CONFIG.AUTO_FARM = v end, Color3.fromRGB(255,215,0))
makeToggle(L.fullbright, function() return CONFIG.FULLBRIGHT end, function(v) toggleFullbright() end, Color3.fromRGB(255,255,100))

sectionLabel(L.move)
local sliderFrame = Instance.new("Frame")
sliderFrame.Size = UDim2.new(1, -10, 0, 60)
sliderFrame.BackgroundColor3 = Theme.panel
sliderFrame.BorderSizePixel = 0
sliderFrame.ZIndex = 6
sliderFrame.Parent = scroll
local sfc = Instance.new("UICorner"); sfc.CornerRadius = UDim.new(0,8); sfc.Parent = sliderFrame

local walkLbl = Instance.new("TextLabel")
walkLbl.Size = UDim2.new(1, -20, 0, 20)
walkLbl.Position = UDim2.new(0, 10, 0, 5)
walkLbl.BackgroundTransparency = 1
walkLbl.Text = L.walk .. ": " .. CONFIG.WALK_SPEED
walkLbl.TextColor3 = Theme.text
walkLbl.Font = Enum.Font.GothamBold
walkLbl.TextSize = 11
walkLbl.TextXAlignment = Enum.TextXAlignment.Left
walkLbl.ZIndex = 7
walkLbl.Parent = sliderFrame

local walkBar = Instance.new("Frame")
walkBar.Size = UDim2.new(1, -20, 0, 8)
walkBar.Position = UDim2.new(0, 10, 0, 30)
walkBar.BackgroundColor3 = Color3.fromRGB(60,60,70)
walkBar.BorderSizePixel = 0
walkBar.ZIndex = 7
walkBar.Parent = sliderFrame
local wbc = Instance.new("UICorner"); wbc.CornerRadius = UDim.new(1,0); wbc.Parent = walkBar

local walkFill = Instance.new("Frame")
walkFill.Size = UDim2.new((CONFIG.WALK_SPEED - 16) / 84, 0, 1, 0)
walkFill.BackgroundColor3 = Theme.accent
walkFill.BorderSizePixel = 0
walkFill.ZIndex = 8
walkFill.Parent = walkBar
local wfc = Instance.new("UICorner"); wfc.CornerRadius = UDim.new(1,0); wfc.Parent = walkFill

local dragging = false
walkBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local rel = math.clamp((input.Position.X - walkBar.AbsolutePosition.X) / walkBar.AbsoluteSize.X, 0, 1)
        CONFIG.WALK_SPEED = math.floor(16 + rel * 84)
        walkLbl.Text = L.walk .. ": " .. CONFIG.WALK_SPEED
        walkFill.Size = UDim2.new(rel, 0, 1, 0)
    end
end)

sectionLabel(L.ac)
local acFrame = Instance.new("Frame")
acFrame.Size = UDim2.new(1, -10, 0, 38)
acFrame.BackgroundColor3 = Theme.panel
acFrame.BorderSizePixel = 0
acFrame.ZIndex = 6
acFrame.Parent = scroll
local acC = Instance.new("UICorner"); acC.CornerRadius = UDim.new(0,8); acC.Parent = acFrame

local acLabel = Instance.new("TextLabel")
acLabel.Size = UDim2.new(1, -110, 1, 0)
acLabel.Position = UDim2.new(0, 14, 0, 0)
acLabel.BackgroundTransparency = 1
acLabel.Text = L.ac .. ": " .. CONFIG.AC_PROFILE
acLabel.TextColor3 = Theme.text
acLabel.Font = Enum.Font.GothamBold
acLabel.TextSize = 12
acLabel.TextXAlignment = Enum.TextXAlignment.Left
acLabel.ZIndex = 7
acLabel.Parent = acFrame

local acBtn = Instance.new("TextButton")
acBtn.Size = UDim2.new(0, 80, 0, 28)
acBtn.Position = UDim2.new(1, -88, 0.5, -14)
acBtn.BackgroundColor3 = Theme.accent
acBtn.Text = "▶"
acBtn.TextColor3 = Color3.new(1,1,1)
acBtn.Font = Enum.Font.GothamBold
acBtn.TextSize = 12
acBtn.BorderSizePixel = 0
acBtn.ZIndex = 7
acBtn.Parent = acFrame
local acb = Instance.new("UICorner"); acb.CornerRadius = UDim.new(0,6); acb.Parent = acBtn

local acOrder = {"Safe","Balanced","Aggressive"}
acBtn.MouseButton1Click:Connect(function()
    local i = table.find(acOrder, CONFIG.AC_PROFILE) or 1
    CONFIG.AC_PROFILE = acOrder[(i % #acOrder) + 1]
    acLabel.Text = L.ac .. ": " .. CONFIG.AC_PROFILE
end)

sectionLabel(L.theme)
local themeFrame = Instance.new("Frame")
themeFrame.Size = UDim2.new(1, -10, 0, 50)
themeFrame.BackgroundColor3 = Theme.panel
themeFrame.BorderSizePixel = 0
themeFrame.ZIndex = 6
themeFrame.Parent = scroll
local thc = Instance.new("UICorner"); thc.CornerRadius = UDim.new(0,8); thc.Parent = themeFrame

local themeName = {"Dark","Purple","Blood","Mono"}
local x = 8
for _, t in ipairs(themeName) do
    local sw = Instance.new("TextButton")
    sw.Size = UDim2.new(0, 42, 0, 34)
    sw.Position = UDim2.new(0, x, 0.5, -17)
    sw.BackgroundColor3 = THEMES[t].accent
    sw.Text = ""
    sw.BorderSizePixel = 0
    sw.ZIndex = 7
    sw.Parent = themeFrame
    local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(0,6); sc.Parent = sw
    sw.MouseButton1Click:Connect(function()
        CONFIG.THEME = t
        Theme = THEMES[t]
        main.BackgroundColor3 = Theme.bg
        top.BackgroundColor3 = Theme.panel
        ms.Color = Theme.panel
        titleLbl.TextColor3 = Theme.accent
        openBtn.BackgroundColor3 = Theme.accent
        scroll.ScrollBarImageColor3 = Theme.accent
        walkFill.BackgroundColor3 = Theme.accent
        for _, ch in ipairs(scroll:GetChildren()) do
            if ch:IsA("TextButton") then
                ch.BackgroundColor3 = Theme.panel
                for _, sub in ipairs(ch:GetChildren()) do
                    if sub:IsA("TextLabel") then sub.TextColor3 = Theme.text end
                end
            elseif ch:IsA("Frame") and ch.BackgroundTransparency == 0 then
                ch.BackgroundColor3 = Theme.panel
            end
        end
    end)
    x = x + 48
end

sectionLabel(L.lang)
local langFrame = Instance.new("Frame")
langFrame.Size = UDim2.new(1, -10, 0, 38)
langFrame.BackgroundColor3 = Theme.panel
langFrame.BorderSizePixel = 0
langFrame.ZIndex = 6
langFrame.Parent = scroll
local lfc = Instance.new("UICorner"); lfc.CornerRadius = UDim.new(0,8); lfc.Parent = langFrame

local langLbl = Instance.new("TextLabel")
langLbl.Size = UDim2.new(1, -110, 1, 0)
langLbl.Position = UDim2.new(0, 14, 0, 0)
langLbl.BackgroundTransparency = 1
langLbl.Text = "Dil / Language: " .. CONFIG.LANG
langLbl.TextColor3 = Theme.text
langLbl.Font = Enum.Font.GothamBold
langLbl.TextSize = 12
langLbl.TextXAlignment = Enum.TextXAlignment.Left
langLbl.ZIndex = 7
langLbl.Parent = langFrame

local langBtn = Instance.new("TextButton")
langBtn.Size = UDim2.new(0, 80, 0, 28)
langBtn.Position = UDim2.new(1, -88, 0.5, -14)
langBtn.BackgroundColor3 = Theme.accent
langBtn.Text = CONFIG.LANG
langBtn.TextColor3 = Color3.new(1,1,1)
langBtn.Font = Enum.Font.GothamBold
langBtn.TextSize = 12
langBtn.BorderSizePixel = 0
langBtn.ZIndex = 7
langBtn.Parent = langFrame
local lbc = Instance.new("UICorner"); lbc.CornerRadius = UDim.new(0,6); lbc.Parent = langBtn

langBtn.MouseButton1Click:Connect(function()
    CONFIG.LANG = CONFIG.LANG == "TR" and "EN" or "TR"
    L = T[CONFIG.LANG]
    langBtn.Text = CONFIG.LANG
    langLbl.Text = "Dil / Language: " .. CONFIG.LANG
    titleLbl.Text = "◉ " .. L.title
end)

openBtn.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
    openBtn.Text = main.Visible and "×" or "R"
end)
closeBtn.MouseButton1Click:Connect(function()
    main.Visible = false
    openBtn.Text = "R"
end)

UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
        openBtn.Text = main.Visible and "×" or "R"
    end
    if input.KeyCode == Enum.KeyCode.X then toggleInvis() end
    if input.KeyCode == Enum.KeyCode.F then toggleFly() end
    if input.KeyCode == Enum.KeyCode.N then toggleNoclip() end
end)

notify("ratman4080", "MM2 Hub v5 — ready")
print("[ratman4080] Hub v5 ready")
