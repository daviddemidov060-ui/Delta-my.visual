-- [[ DELTA VISUALS v6 | PART 1 ]] --
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

if getgenv().DV6_Cleanup then pcall(getgenv().DV6_Cleanup) end

getgenv().DV6 = {
    Cfg = {
        Shader = "Закат", Bloom = "Мягкий", Weather = "Искры",
        ThirdPerson = true, CamDist = 12, Hat = true, HatRGB = true,
        Wings = true, JumpVortex = true, Aura = true, Sparks = true,
        Tornado = true, Crystal = false, RGB = false, ESPPlayers = true,
        Blur = true, FOV = true, HUD = true
    },
    State = {
        DefFOV = Camera.FieldOfView, DefMin = LocalPlayer.CameraMinZoomDistance,
        DefMax = LocalPlayer.CameraMaxZoomDistance, DefMode = LocalPlayer.CameraMode,
        BaseFOV = 88, Closing = false, WingPhase = 0, Hue = 0, Saved = {}, Conns = {}
    }
}
local V = getgenv().DV6
local Cfg, State = V.Cfg, V.State
function V.Track(c) table.insert(State.Conns, c) return c end

local WP = Workspace:FindFirstChild("DV6_Weather")
if WP then WP:Destroy() end
WP = Instance.new("Part")
WP.Name, WP.Anchored, WP.CanCollide, WP.Transparency, WP.Size, WP.Parent = "DV6_Weather", true, false, 1, Vector3.new(1, 1, 1), Workspace
local WE = Instance.new("ParticleEmitter")
WE.Name, WE.LockedToPart, WE.Parent = "DV6_Emit", false, WP
State.WeatherPart = WP

function V.ApplyWeather(mode)
    WE.Enabled = (mode ~= "Выкл")
    if mode == "Снег" then
        WE.Texture, WE.LightEmission, WE.Size = "rbxassetid://241685484", 0.35, NumberSequence.new(0.45)
        WE.Color, WE.Rate, WE.Acceleration = ColorSequence.new(Color3.fromRGB(235, 245, 255)), 65, Vector3.new(0, -6, 0)
    elseif mode == "Дождь" then
        WE.Texture, WE.LightEmission = "rbxassetid://243660364", 0.85
        WE.Color, WE.Size, WE.Rate, WE.Acceleration = ColorSequence.new(Color3.fromRGB(110, 220, 255), Color3.fromRGB(210, 110, 255)), NumberSequence.new(0.25), 100, Vector3.new(0, -45, 0)
    elseif mode == "Искры" then
        WE.Texture, WE.LightEmission = "rbxassetid://243660364", 1
        WE.Color, WE.Size, WE.Rate, WE.Acceleration = ColorSequence.new(Color3.fromRGB(0, 235, 255), Color3.fromRGB(255, 95, 210)), NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0)}), 32, Vector3.new(0, 2.5, 0)
    end
end

function V.ApplyShader(mode)
    for _, o in ipairs(Lighting:GetChildren()) do if o.Name:match("^DV6_") then o:Destroy() end end
    if mode == "Выкл" then Lighting.ClockTime, Lighting.Brightness = 14, 2 return end
    local bl, cc, at, sr = Instance.new("BloomEffect", Lighting), Instance.new("ColorCorrectionEffect", Lighting), Instance.new("Atmosphere", Lighting), Instance.new("SunRaysEffect", Lighting)
    bl.Name, cc.Name, at.Name, sr.Name = "DV6_Bloom", "DV6_CC", "DV6_Atmo", "DV6_Rays"
    bl.Intensity = Cfg.Bloom == "Ультра" and 1.05 or Cfg.Bloom == "Яркий" and 0.65 or 0.35
    bl.Size, bl.Threshold = Cfg.Bloom == "Ультра" and 34 or 22, Cfg.Bloom == "Ультра" and 0.8 or 1.25
    cc.Saturation, cc.Contrast, at.Density, at.Haze, sr.Intensity = 0.32, 0.14, 0.28, 1.5, 0.18
    Lighting.GlobalShadows, Lighting.ClockTime, Lighting.Brightness = true, (mode == "Киберпанк" and 0.5 or mode == "Космос" and 23.2 or 17.6), 2.1
end

function V.ApplyBlur()
    local old = Lighting:FindFirstChild("DV6_DOF") if old then old:Destroy() end
    if Cfg.Blur then
        local d = Instance.new("DepthOfFieldEffect", Lighting)
        d.Name, d.FarIntensity, d.FocusDistance, d.InFocusRadius = "DV6_DOF", 0.12, 48, 62
    end
end

function V.ApplyCamera()
    if Cfg.ThirdPerson then
        LocalPlayer.CameraMode, LocalPlayer.CameraMinZoomDistance = Enum.CameraMode.Classic, Cfg.CamDist
        LocalPlayer.CameraMaxZoomDistance = math.max(Cfg.CamDist + 8, 25)
    else
        LocalPlayer.CameraMode, LocalPlayer.CameraMinZoomDistance, LocalPlayer.CameraMaxZoomDistance = State.DefMode, State.DefMin, State.DefMax
    end
end

function V.ApplyHat(char)
    if not char then return end
    local old = char:FindFirstChild("DV6_Hat") if old then old:Destroy() end
    if not Cfg.Hat then return end
    local head = char:WaitForChild("Head", 5) if not head then return end
    local hat = Instance.new("Part", char)
    hat.Name, hat.Size, hat.CanCollide, hat.Massless, hat.Material, hat.Color = "DV6_Hat", Vector3.new(1, 1, 1), false, true, Enum.Material.Wood, Color3.fromRGB(225, 190, 125)
    local mesh = Instance.new("SpecialMesh", hat) mesh.MeshType, mesh.MeshId, mesh.Scale = Enum.MeshType.FileMesh, "rbxassetid://1033714", Vector3.new(2.2, 0.9, 2.2)
    local weld = Instance.new("Weld", hat) weld.Part0, weld.Part1, weld.C0 = head, hat, CFrame.new(0, 0.82, 0)
    local rim = Instance.new("Part", hat) rim.Name, rim.Shape, rim.Size, rim.CanCollide, rim.Massless, rim.Material, rim.Color = "DV6_HatRim", Enum.PartType.Cylinder, Vector3.new(0.08, 3.8, 3.8), false, true, Enum.Material.Neon, Color3.fromRGB(0, 225, 255)
    local rw = Instance.new("Weld", rim) rw.Part0, rw.Part1, rw.C0 = hat, rim, CFrame.new(0, -0.32, 0) * CFrame.Angles(0, 0, math.rad(90))
end
-- [[ DELTA VISUALS v6 | PART 2 ]] --
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local V = getgenv().DV6
local Cfg, State = V.Cfg, V.State

local WingLayers = {
    { name = "Main",  dx = 1.9,  dy = 0.9,  dz = 0.78, sz = Vector3.new(3.8, 1.35, 0.14), yaw = -24, roll = 28,  tr = 0.22, col = Color3.fromRGB(0, 225, 255) },
    { name = "Mid",   dx = 1.55, dy = 0.35, dz = 0.86, sz = Vector3.new(3.0, 1.0,  0.12), yaw = -16, roll = 10,  tr = 0.32, col = Color3.fromRGB(155, 85, 255) },
    { name = "Inner", dx = 1.15, dy = -0.2, dz = 0.94, sz = Vector3.new(2.1, 0.72, 0.10), yaw = -8,  roll = -10, tr = 0.42, col = Color3.fromRGB(255, 105, 215) },
    { name = "Tip",   dx = 3.55, dy = 1.85, dz = 0.72, sz = Vector3.new(1.35, 0.42, 0.10), yaw = -32, roll = 46,  tr = 0.08, col = Color3.fromRGB(210, 250, 255) },
}

function V.ApplyWings(char)
    if not char then return end
    local old = char:FindFirstChild("DV6_Wings") if old then old:Destroy() end
    if not Cfg.Wings then return end
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
    if not torso then return end
    local folder = Instance.new("Folder", char) folder.Name = "DV6_Wings"
    for _, side in ipairs({-1, 1}) do
        local pivot = Instance.new("Part", folder)
        pivot.Name, pivot.Size, pivot.Transparency, pivot.CanCollide, pivot.Massless = side == -1 and "DV6_WingPivotL" or "DV6_WingPivotR", Vector3.new(0.2, 0.2, 0.2), 1, false, true
        local rootWeld = Instance.new("Weld", pivot) rootWeld.Part0, rootWeld.Part1, rootWeld.C0 = torso, pivot, CFrame.new(side * 0.45, 0.45, 0.58)
        for _, layer in ipairs(WingLayers) do
            local feather = Instance.new("Part", pivot)
            feather.Name = (side == -1 and "DV6_WingL_" or "DV6_WingR_") .. layer.name
            feather.Size, feather.Color, feather.Transparency = layer.sz, layer.col, layer.tr
            feather.Material = layer.name == "Tip" and Enum.Material.Neon or Enum.Material.ForceField
            feather.CanCollide, feather.Massless, feather.CastShadow = false, true, false
            local mesh = Instance.new("SpecialMesh", feather) mesh.MeshType = Enum.MeshType.Wedge
            local w = Instance.new("Weld", feather) w.Part0, w.Part1 = pivot, feather
            w.C0 = CFrame.new(side * layer.dx, layer.dy, layer.dz - 0.58) * CFrame.Angles(0, math.rad(side * layer.yaw), math.rad(side * layer.roll))
        end
    end
end

local lastJumpTime = 0
function V.SpawnJumpVortex(char)
    if not Cfg.JumpVortex or not char then return end
    local now = os.clock() if now - lastJumpTime < 0.25 then return end
    lastJumpTime = now
    local root = char:FindFirstChild("HumanoidRootPart") if not root then return end
    local basePos = root.Position - Vector3.new(0, 2.75, 0)
    local anchor = Instance.new("Part", Workspace)
    anchor.Name, anchor.Anchored, anchor.CanCollide, anchor.Transparency, anchor.Size, anchor.CFrame = "DV6_VortexAnchor", true, false, 1, Vector3.new(1, 1, 1), CFrame.new(basePos)
    local swirl = Instance.new("ParticleEmitter", Instance.new("Attachment", anchor))
    swirl.Texture, swirl.LightEmission = "rbxassetid://243098098", 1
    swirl.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 235, 255)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(185, 80, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 100, 210))})
    swirl.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.5, 3.8), NumberSequenceKeypoint.new(1, 0)})
    swirl.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1)})
    swirl.Lifetime, swirl.Speed, swirl.RotSpeed = NumberRange.new(0.45, 0.7), NumberRange.new(1, 3), NumberRange.new(420, 680)
    swirl.Rotation, swirl.SpreadAngle, swirl.EmissionDirection = NumberRange.new(0, 360), Vector2.new(25, 25), Enum.NormalId.Top
    swirl:Emit(26)
    for i = 1, 2 do
        local ring = Instance.new("Part", Workspace)
        ring.Name, ring.Anchored, ring.CanCollide, ring.Shape, ring.Material = "DV6_VortexRing", true, false, Enum.PartType.Cylinder, Enum.Material.Neon
        ring.Color, ring.Transparency, ring.Size = i == 1 and Color3.fromRGB(0, 230, 255) or Color3.fromRGB(205, 95, 255), 0.25, Vector3.new(0.14, 2.0, 2.0)
        ring.CFrame = CFrame.new(basePos + Vector3.new(0, (i - 1) * 0.45, 0)) * CFrame.Angles(0, 0, math.rad(90))
        local dur, target = 0.35 + i * 0.12, i == 1 and 12.5 or 8.5
        TweenService:Create(ring, TweenInfo.new(dur, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {Size = Vector3.new(0.03, target, target), Transparency = 1}):Play()
        Debris:AddItem(ring, dur + 0.08)
    end
    Debris:AddItem(anchor, 1.0)
end

function V.ApplyCrystal(char, enabled)
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and not p.Name:match("^DV6_") then
            if enabled then
                State.Saved[p] = State.Saved[p] or {p.Material, p.Transparency}
                p.Material, p.Transparency = Enum.Material.Glass, math.clamp(State.Saved[p][2] + 0.2, 0.2, 0.7)
            elseif State.Saved[p] then
                p.Material, p.Transparency = State.Saved[p][1], State.Saved[p][2]
            end
        end
    end
end

function V.ApplyCharacter(char)
    local hrp = char and char:WaitForChild("HumanoidRootPart", 5) if not hrp then return end
    for _, o in ipairs(char:GetDescendants()) do if o.Name:match("^DV6_FX_") then o:Destroy() end end
    if Cfg.Aura then
        local a0, a1 = Instance.new("Attachment", hrp), Instance.new("Attachment", hrp)
        a0.Name, a0.Position, a1.Name, a1.Position = "DV6_FX_A0", Vector3.new(0, 1.5, 0), "DV6_FX_A1", Vector3.new(0, -1.5, 0)
        local tr = Instance.new("Trail", hrp)
        tr.Name, tr.Attachment0, tr.Attachment1, tr.Lifetime, tr.FaceCamera, tr.LightEmission = "DV6_FX_Trail", a0, a1, 0.65, true, 1
        tr.Color = ColorSequence.new(Color3.fromRGB(0, 225, 255), Color3.fromRGB(190, 70, 255))
        local pl = Instance.new("PointLight", hrp) pl.Name, pl.Color, pl.Brightness, pl.Range = "DV6_FX_Light", Color3.fromRGB(120, 200, 255), 2.2, 14
    end
    if Cfg.Sparks then
        local pe = Instance.new("ParticleEmitter", hrp)
        pe.Name, pe.Texture, pe.LightEmission, pe.Rate = "DV6_FX_Sparks", "rbxassetid://243660364", 1, 18
        pe.Size, pe.Speed, pe.SpreadAngle = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)}), NumberRange.new(2, 5), Vector2.new(360, 360)
    end
    if Cfg.Tornado then
        local ring = Instance.new("Part", char)
        ring.Name, ring.Size, ring.Transparency, ring.CanCollide, ring.Massless, ring.CFrame = "DV6_FX_Ring", Vector3.new(6, 0.15, 6), 1, false, true, hrp.CFrame * CFrame.new(0, -2.5, 0)
        local w = Instance.new("WeldConstraint", ring) w.Part0, w.Part1 = hrp, ring
        local vx = Instance.new("ParticleEmitter", Instance.new("Attachment", ring))
        vx.Texture, vx.LightEmission, vx.Rate, vx.Size = "rbxassetid://243098098", 1, 24, NumberSequence.new({NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 2.2)})
    end
    V.ApplyCrystal(char, Cfg.Crystal) V.ApplyHat(char) V.ApplyWings(char)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        local lastState = hum:GetState()
        V.Track(hum.StateChanged:Connect(function(_, newState)
            if newState == Enum.HumanoidStateType.Jumping or (lastState == Enum.HumanoidStateType.Running and newState == Enum.HumanoidStateType.Freefall) then
                V.SpawnJumpVortex(char)
            end
            lastState = newState
        end))
    end
end

function V.ApplyESP()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hl = plr.Character:FindFirstChild("DV6_HL")
            if Cfg.ESPPlayers and not hl then hl = Instance.new("Highlight", plr.Character) hl.Name, hl.FillTransparency, hl.OutlineTransparency = "DV6_HL", 0.85, 0.2
            elseif not Cfg.ESPPlayers and hl then hl:Destroy() end
        end
    end
end
-- [[ DELTA VISUALS v6 | PART 3 ]] --
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Camera, LocalPlayer = Workspace.CurrentCamera, Players.LocalPlayer

local V = getgenv().DV6
local Cfg, State = V.Cfg, V.State

local pg = LocalPlayer:WaitForChild("PlayerGui")
if pg:FindFirstChild("DV6_UI") then pg.DV6_UI:Destroy() end

local Gui = Instance.new("ScreenGui", pg) Gui.Name, Gui.ResetOnSpawn, Gui.IgnoreGuiInset = "DV6_UI", false, true
local Hud = Instance.new("TextLabel", Gui)
Hud.Size, Hud.Position, Hud.BackgroundColor3, Hud.BackgroundTransparency = UDim2.new(0, 195, 0, 30), UDim2.new(0, 16, 0, 16), Color3.fromRGB(16, 14, 28), 0.25
Hud.TextColor3, Hud.Font, Hud.TextSize, Hud.TextXAlignment, Hud.Text = Color3.fromRGB(220, 240, 255), Enum.Font.GothamBold, 12, Enum.TextXAlignment.Left, "  FPS: 60 | Закат"
Instance.new("UICorner", Hud).CornerRadius = UDim.new(0, 10)

local Main = Instance.new("Frame", Gui)
Main.Size, Main.Position, Main.BackgroundColor3, Main.BackgroundTransparency, Main.Active, Main.Draggable = UDim2.new(0, 280, 0, 420), UDim2.new(1, -296, 0.5, -210), Color3.fromRGB(16, 14, 28), 0.14, true, true
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 16)
local Stroke = Instance.new("UIStroke", Main) Stroke.Thickness, Stroke.Color = 2, Color3.fromRGB(0, 225, 255)
local Title = Instance.new("TextLabel", Main) Title.Size, Title.Position, Title.BackgroundTransparency, Title.Text, Title.TextColor3, Title.Font, Title.TextSize, Title.TextXAlignment = UDim2.new(1, -70, 0, 40), UDim2.new(0, 14, 0, 6), 1, "DELTA v6", Color3.fromRGB(255, 255, 255), Enum.Font.GothamBlack, 16, Enum.TextXAlignment.Left
local Scroll = Instance.new("ScrollingFrame", Main) Scroll.Size, Scroll.Position, Scroll.BackgroundTransparency, Scroll.ScrollBarThickness, Scroll.AutomaticCanvasSize = UDim2.new(1, -20, 1, -62), UDim2.new(0, 10, 0, 52), 1, 3, Enum.AutomaticSize.Y
Instance.new("UIListLayout", Scroll).Padding = UDim.new(0, 6)

local function AddCycle(txt, opts, key, fn)
    local b = Instance.new("TextButton", Scroll) b.Size, b.BackgroundColor3, b.TextColor3, b.Font, b.TextSize = UDim2.new(1, -6, 0, 32), Color3.fromRGB(32, 26, 56), Color3.fromRGB(240, 240, 255), Enum.Font.GothamBold, 12
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    local idx = table.find(opts, Cfg[key]) or 1
    local function Sync() b.Text = txt .. ": " .. tostring(opts[idx]) end Sync()
    b.MouseButton1Click:Connect(function() idx = (idx % #opts) + 1 Cfg[key] = opts[idx] Sync() if fn then fn(opts[idx]) end end)
end
local function AddToggle(txt, key, fn)
    local b = Instance.new("TextButton", Scroll) b.Size, b.BackgroundColor3, b.TextColor3, b.Font, b.TextSize = UDim2.new(1, -6, 0, 32), Color3.fromRGB(28, 24, 48), Color3.fromRGB(240, 240, 255), Enum.Font.GothamMedium, 12
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    local function Sync() b.Text = txt .. ": " .. (Cfg[key] and "ON" or "OFF") end Sync()
    b.MouseButton1Click:Connect(function() Cfg[key] = not Cfg[key] Sync() if fn then fn(Cfg[key]) end end)
end

AddCycle("Небо", {"Закат", "Киберпанк", "Космос", "Выкл"}, "Shader", V.ApplyShader)
AddCycle("Bloom", {"Мягкий", "Яркий", "Ультра"}, "Bloom", function() V.ApplyShader(Cfg.Shader) end)
AddCycle("Погода", {"Искры", "Снег", "Дождь", "Выкл"}, "Weather", V.ApplyWeather)
AddToggle("3-е лицо", "ThirdPerson", V.ApplyCamera)
AddCycle("Дистанция", {8, 12, 16, 22}, "CamDist", V.ApplyCamera)
AddToggle("Китайская шляпа", "Hat", function() V.ApplyHat(LocalPlayer.Character) end)
AddToggle("RGB шляпы", "HatRGB")
AddToggle("Крылья", "Wings", function() V.ApplyWings(LocalPlayer.Character) end)
AddToggle("Вихрь прыжка", "JumpVortex")
AddToggle("Шлейф и свет", "Aura", function() V.ApplyCharacter(LocalPlayer.Character) end)
AddToggle("Искры", "Sparks", function() V.ApplyCharacter(LocalPlayer.Character) end)
AddToggle("Торнадо", "Tornado", function() V.ApplyCharacter(LocalPlayer.Character) end)
AddToggle("Кристалл", "Crystal", function(v) V.ApplyCrystal(LocalPlayer.Character, v) end)
AddToggle("RGB всего", "RGB")
AddToggle("ESP игроков", "ESPPlayers", V.ApplyESP)
AddToggle("Blur", "Blur", V.ApplyBlur)
AddToggle("Динамик FOV", "FOV", function(v) if not v then Camera.FieldOfView = State.DefFOV end end)
AddToggle("HUD FPS", "HUD", function(v) Hud.Visible = v end)

local Close = Instance.new("TextButton", Main) Close.Size, Close.Position, Close.BackgroundTransparency, Close.Text, Close.TextColor3, Close.TextSize = UDim2.new(0, 28, 0, 28), UDim2.new(1, -36, 0, 10), 1, "x", Color3.fromRGB(255, 175, 230), 20
local function Cleanup()
    if State.Closing then return end State.Closing = true
    for _, c in ipairs(State.Conns) do pcall(function() c:Disconnect() end) end
    Camera.FieldOfView, LocalPlayer.CameraMode = State.DefFOV, State.DefMode
    LocalPlayer.CameraMinZoomDistance, LocalPlayer.CameraMaxZoomDistance = State.DefMin, State.DefMax
    if State.WeatherPart then State.WeatherPart:Destroy() end
    if Gui then Gui:Destroy() end
    for _, o in ipairs(Lighting:GetChildren()) do if o.Name:match("^DV6_") then o:Destroy() end end
end
getgenv().DV6_Cleanup = Cleanup
Close.MouseButton1Click:Connect(Cleanup)

local acc, frames = 0, 0
V.Track(RunService.RenderStepped:Connect(function(dt)
    if State.Closing then return end
    if State.WeatherPart then State.WeatherPart.Position = Camera.CFrame.Position + Vector3.new(0, 14, 0) end
    acc += dt frames += 1
    if acc >= 0.4 then Hud.Text = string.format("  FPS: %d | %s", math.round(frames / acc), Cfg.Shader) acc, frames = 0, 0 end
    local char = LocalPlayer.Character
    if Cfg.FOV and char and char:FindFirstChild("HumanoidRootPart") then
        local target = math.clamp(State.BaseFOV + char.HumanoidRootPart.AssemblyLinearVelocity.Magnitude * 0.2, State.BaseFOV, 110)
        Camera.FieldOfView += (target - Camera.FieldOfView) * math.clamp(dt * 7, 0, 1)
    end
    State.Hue = (State.Hue + dt * 0.25) % 1
    local col = Color3.fromHSV(State.Hue, 0.85, 1)
    Stroke.Color = col
    if char then
        if Cfg.Wings then
            State.WingPhase += dt * 3.6
            local flap = math.sin(State.WingPhase) * 0.16
            local lp, rp = char:FindFirstChild("DV6_WingPivotL"), char:FindFirstChild("DV6_WingPivotR")
            if lp and lp:FindFirstChild("Weld") then lp.Weld.C0 = CFrame.new(-0.45, 0.45, 0.58) * CFrame.Angles(0, math.rad(flap * 55), math.rad(flap * 22)) end
            if rp and rp:FindFirstChild("Weld") then rp.Weld.C0 = CFrame.new(0.45, 0.45, 0.58) * CFrame.Angles(0, math.rad(-flap * 55), math.rad(-flap * 22)) end
        end
        if Cfg.HatRGB then local rim = char:FindFirstChild("DV6_HatRim", true) if rim then rim.Color = col end end
        if Cfg.RGB then
            local idx = 0
            for _, p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") and p.Name:match("^DV6_Wing[LR]_") then idx += 1 p.Color = Color3.fromHSV((State.Hue + idx * 0.06) % 1, 0.85, 1) end end
            local pl = char:FindFirstChild("DV6_FX_Light", true) if pl then pl.Color = col end
        end
    end
end))

V.ApplyShader(Cfg.Shader) V.ApplyBlur() V.ApplyWeather(Cfg.Weather) V.ApplyCamera() V.ApplyCharacter(LocalPlayer.Character) V.ApplyESP()
V.Track(LocalPlayer.CharacterAdded:Connect(function(c) task.wait(0.8) V.ApplyCamera() V.ApplyCharacter(c) end))
V.Track(Players.PlayerAdded:Connect(function(p) V.Track(p.CharacterAdded:Connect(function() task.wait(0.8) V.ApplyESP() end)) end))
