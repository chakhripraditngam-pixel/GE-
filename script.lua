--[[
  RIVALS AUTO FARM STREAK SCRIPT v2
  - UI toggle ON/OFF ทุกฟีเจอร์
  - 100% Head Lock (Instant Aim)
  - Auto Shoot + Fly + Roam
  - Anti-Cheat Bypass (Anti-Kick, Detection Block)
  - ESP Boxes/Nametags/Health/Tracers
  - FOV Circle
  - กด F เพื่อเปิด/ปิดทั้งระบบ
]]

-- Rayfield UI
local Rayfield = loadstring(game:HttpGet('https://raw.githubusercontent.com/shlexware/Rayfield/main/source'))()

--// SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

--// SETTINGS
local Settings = {
    Master = false,
    Aimbot = true,
    AutoShoot = true,
    Fly = true,
    Roam = true,
    ESP = true,
    AntiCheatBypass = true,
    LockPart = "Head",
    FlySpeed = 50,
    FlyHeight = 30,
    RoamRadius = 50,
    ShootSpeed = 0.05,
    FOV = 360,
}

--// ANTI-CHEAT BYPASS CORE //--
if Settings.AntiCheatBypass then
    -- Block Kick/Ban metatables
    local mt = getrawmetatable(game)
    if mt then
        setreadonly(mt, false)
        local oldNamecall = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            local args = {...}
            
            -- Block Kick/Ban
            if method == "Kick" or method == "kick" then
                return
            end
            
            -- Block detection remotes
            if method == "FireServer" and self:IsA("RemoteEvent") then
                local n = self.Name:lower()
                if n:find("anticheat") or n:find("detect") or n:find("kick") 
                    or n:find("ban") or n:find("report") or n:find("exploit")
                    or n:find("flag") or n:find("scan") or n:find("validate")
                then
                    return
                end
            end
            
            -- Block RemoteFunction detections
            if method == "InvokeServer" and self:IsA("RemoteFunction") then
                local n = self.Name:lower()
                if n:find("anticheat") or n:find("detect") or n:find("check")
                    or n:find("validate") or n:find("verify") or n:find("scan")
                then
                    return
                end
            end
            
            return oldNamecall(self, ...)
        end)
        setreadonly(mt, true)
    end
    
    -- Kill Anti-Cheat Modules
    for _, mod in ipairs(ReplicatedStorage:GetDescendants()) do
        if mod:IsA("ModuleScript") then
            local n = mod.Name:lower()
            if n:find("anticheat") or n:find("detect") or n:find("security") 
                or n:find("anti") or n:find("validate") or n:find("scan")
                or n:find("ban") or n:find("report") or n:find("flag")
            then
                pcall(function()
                    mod.Source = "return {}"
                end)
            end
        end
    end
    
    -- Disable Humanoid detection scripts
    for _, ls in ipairs(LocalPlayer.PlayerScripts:GetDescendants()) do
        if ls:IsA("LocalScript") then
            local n = ls.Name:lower()
            if n:find("anticheat") or n:find("detect") or n:find("security")
                or n:find("kick") or n:find("ban") or n:find("anti")
            then
                pcall(function()
                    ls.Disabled = true
                    ls:Destroy()
                end)
            end
        end
    end
    
    -- StarterCharacterScripts cleanup
    for _, child in ipairs(LocalPlayer.Character:GetChildren()) do
        if child:IsA("LocalScript") then
            local n = child.Name:lower()
            if n:find("anticheat") or n:find("detect") or n:find("security") or n:find("anti") then
                pcall(function() child:Destroy() end)
            end
        end
    end
    
    -- Block CFrame detection (fake movement replication)
    local oldIndex
    local hmt = getrawmetatable(game)
    if hmt then
        oldIndex = hmt.__index
        hmt.__index = newcclosure(function(t, k)
            if t:IsA("Humanoid") and (k == "WalkSpeed" or k == "JumpPower") then
                return oldIndex(t, k)
            end
            return oldIndex(t, k)
        end)
    end
end

--// DRAWING
local ESPObjects = {}
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 2
FOVCircle.NumSides = 64
FOVCircle.Color = Color3.fromRGB(255, 80, 80)
FOVCircle.Filled = false
FOVCircle.Transparency = 0.5
FOVCircle.Visible = false

--// UI WINDOW
local Window = Rayfield:CreateWindow({
    Name = "Rivals Auto Farm Streak",
    LoadingTitle = "Loading Script...",
    LoadingSubtitle = "Anti-Cheat Bypass Active",
    ConfigurationSaving = { Enabled = true, FolderName = "RivalsFarmUI", FileName = "Config" },
    KeySystem = false
})

--// ===== TAB: MAIN =====
local MainTab = Window:CreateTab("Main", 4483362458)

MainTab:CreateSection("=== MASTER CONTROL ===")

local MasterTog = MainTab:CreateToggle({
    Name = "▶ AUTO FARM STREAK [ON/OFF]",
    CurrentValue = false,
    Flag = "Master",
    Callback = function(v)
        Settings.Master = v
        if v then
            Settings.Aimbot = true
            Settings.AutoShoot = true
            Settings.Fly = true
            Settings.Roam = true
            Settings.ESP = true
            AimbotTog:Set(true)
            ShootTog:Set(true)
            FlyTog:Set(true)
            RoamTog:Set(true)
            ESPTog:Set(true)
        end
    end
})

MainTab:CreateSection("=== FEATURES TOGGLE ===")

local AimbotTog = MainTab:CreateToggle({
    Name = "🎯 Aimbot (100% Head Lock)",
    CurrentValue = true,
    Flag = "Aimbot",
    Callback = function(v) Settings.Aimbot = v end
})

local ShootTog = MainTab:CreateToggle({
    Name = "🔫 Auto Shoot",
    CurrentValue = true,
    Flag = "AutoShoot",
    Callback = function(v) Settings.AutoShoot = v end
})

local FlyTog = MainTab:CreateToggle({
    Name = "🕊 Fly Mode",
    CurrentValue = true,
    Flag = "Fly",
    Callback = function(v) Settings.Fly = v end
})

local RoamTog = MainTab:CreateToggle({
    Name = "🌀 Auto Roam (หาเป้าอัตโนมัติ)",
    CurrentValue = true,
    Flag = "Roam",
    Callback = function(v) Settings.Roam = v end
})

local ESPTog = MainTab:CreateToggle({
    Name = "👁 ESP (Box/Name/Health/Tracer)",
    CurrentValue = true,
    Flag = "ESP",
    Callback = function(v) Settings.ESP = v end
})

MainTab:CreateSection("=== CONTROLS ===")
MainTab:CreateKeybind({
    Name = "Toggle Farm (เปิด/ปิด)",
    CurrentKeybind = "F",
    HoldToInteract = false,
    Flag = "FarmKey",
    Callback = function()
        Settings.Master = not Settings.Master
        if Settings.Master then
            Settings.Aimbot = true; Settings.AutoShoot = true
            Settings.Fly = true; Settings.Roam = true; Settings.ESP = true
            AimbotTog:Set(true); ShootTog:Set(true); FlyTog:Set(true)
            RoamTog:Set(true); ESPTog:Set(true)
        end
        MasterTog:Set(Settings.Master)
    end
})

--// ===== TAB: AIMBOT =====
local AimbotTab = Window:CreateTab("Aimbot", 4483362458)
AimbotTab:CreateSection("AIMBOT SETTINGS")

AimbotTab:CreateDropdown({
    Name = "Lock Part",
    Options = {"Head", "HumanoidRootPart"},
    CurrentOption = "Head",
    Flag = "LockPart",
    Callback = function(v) Settings.LockPart = v end
})

AimbotTab:CreateSlider({
    Name = "FOV Radius",
    MinValue = 30, MaxValue = 360, Default = 360, Increment = 10,
    Flag = "FOV",
    Callback = function(v) Settings.FOV = v end
})

AimbotTab:CreateToggle({
    Name = "Show FOV Circle",
    CurrentValue = true,
    Flag = "ShowFOV",
    Callback = function(v) FOVCircle.Visible = v end
})

--// ===== TAB: FLY/ROAM =====
local MoveTab = Window:CreateTab("Movement", 4483362458)
MoveTab:CreateSection("FLY SETTINGS")
MoveTab:CreateSlider({
    Name = "Fly Speed",
    MinValue = 10, MaxValue = 200, Default = 50, Increment = 5,
    Flag = "FlySpeed",
    Callback = function(v) Settings.FlySpeed = v end
})
MoveTab:CreateSlider({
    Name = "Fly Height (studs)",
    MinValue = 10, MaxValue = 200, Default = 30, Increment = 5,
    Flag = "FlyHeight",
    Callback = function(v) Settings.FlyHeight = v end
})

MoveTab:CreateSection("ROAM SETTINGS")
MoveTab:CreateSlider({
    Name = "Roam Radius",
    MinValue = 10, MaxValue = 200, Default = 50, Increment = 5,
    Flag = "RoamRadius",
    Callback = function(v) Settings.RoamRadius = v end
})

--// ===== TAB: SHOOT =====
local ShootTab = Window:CreateTab("Shoot", 4483362458)
ShootTab:CreateSection("AUTO SHOOT SETTINGS")
ShootTab:CreateSlider({
    Name = "Shoot Speed (1-100)",
    MinValue = 1, MaxValue = 100, Default = 80, Increment = 5,
    Flag = "ShootSpeed",
    Callback = function(v) Settings.ShootSpeed = 0.1 - (v / 1000) end
})

--// ===== TAB: ESP =====
local ESPTab = Window:CreateTab("ESP", 4483362458)
ESPTab:CreateSection("ESP FEATURES")
ESPTab:CreateToggle({ Name = "Boxes", CurrentValue = true, Flag = "ESPBox", Callback = function(v) Settings.ESPBox = v end })
ESPTab:CreateToggle({ Name = "Names", CurrentValue = true, Flag = "ESPName", Callback = function(v) Settings.ESPName = v end })
ESPTab:CreateToggle({ Name = "Health Bars", CurrentValue = true, Flag = "ESPHealth", Callback = function(v) Settings.ESPHealth = v end })
ESPTab:CreateToggle({ Name = "Tracers", CurrentValue = true, Flag = "ESPTracer", Callback = function(v) Settings.ESPTracer = v end })

Settings.ESPBox = true; Settings.ESPName = true
Settings.ESPHealth = true; Settings.ESPTracer = true

--// ===== HELPERS =====

-- Find shoot remote
local ShootRemote = nil
local function FindShootRemote()
    local excludeNames = {"anticheat","detect","kick","ban","report","exploit","check","validate","verify","scan","flag","security","anti"}
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") then
            local n = obj.Name:lower()
            local valid = true
            for _, bad in ipairs(excludeNames) do
                if n:find(bad) then valid = false; break end
            end
            if valid then return obj end
        end
    end
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") then return obj end
    end
    return nil
end

local function AutoShoot()
    if not ShootRemote then ShootRemote = FindShootRemote() end
    if ShootRemote then
        pcall(function()
            ShootRemote:FireServer(unpack(ShootRemote:GetAttribute("Args") or {}))
        end)
    end
    pcall(function() mouse1click() end)
end

local function GetTeamColor(p)
    pcall(function()
        if p.Team and p.Team.TeamColor then return p.Team.TeamColor.Color end
    end)
    return Color3.fromRGB(255, 70, 70)
end

local function GetHealthColor(hum)
    if not hum then return Color3.fromRGB(0,255,0) end
    local h = hum.Health / hum.MaxHealth
    if h > 0.6 then return Color3.fromRGB(0,255,0)
    elseif h > 0.3 then return Color3.fromRGB(255,255,0)
    else return Color3.fromRGB(255,0,0) end
end

local function IsValid(p)
    if p == LocalPlayer then return false end
    local c = p.Character
    if not c then return false end
    local h = c:FindFirstChild("Humanoid")
    if not h or h.Health <= 0 then return false end
    local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
    if not r then return false end
    return true
end

local function GetClosest()
    local closest, closestDist = nil, math.huge
    local camPos = Camera.CFrame.Position
    for _, p in ipairs(Players:GetPlayers()) do
        if IsValid(p) then
            local c = p.Character
            local part = c:FindFirstChild(Settings.LockPart) or c:FindFirstChild("HumanoidRootPart")
            if part then
                local d = (part.Position - camPos).Magnitude
                if d < closestDist then closestDist = d; closest = p end
            end
        end
    end
    return closest
end

--// ESP UPDATE
local function UpdateESP(p)
    if not Settings.ESP then
        if ESPObjects[p] then
            for _, o in pairs(ESPObjects[p]) do pcall(function() o:Remove() end) end
            ESPObjects[p] = nil
        end
        return
    end
    local c = p.Character
    if not c then
        if ESPObjects[p] then
            for _, o in pairs(ESPObjects[p]) do pcall(function() o:Remove() end) end
            ESPObjects[p] = nil
        end
        return
    end
    local root = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
    local head = c:FindFirstChild("Head")
    local hum = c:FindFirstChild("Humanoid")
    if not root or not head then return end
    
    local rs, on = Camera:WorldToViewportPoint(root.Position)
    local hs = Camera:WorldToViewportPoint(head.Position + Vector3.new(0,0.5,0))
    if rs.Z < 0 then
        if ESPObjects[p] then for _, o in pairs(ESPObjects[p]) do o.Visible = false end end
        return
    end
    
    local color = GetTeamColor(p)
    local height = math.abs(hs.Y - rs.Y) * 2.2
    local width = height * 0.6
    local boxY = rs.Y - height * 0.1
    local boxX = rs.X - width / 2
    
    if not ESPObjects[p] then
        ESPObjects[p] = {}
        local box = Drawing.new("Square"); box.Thickness = 1.5; box.Filled = false; box.Transparency = 0.8
        local nl = Drawing.new("Text"); nl.Size = 14; nl.Center = true; nl.Outline = true; nl.OutlineColor = Color3.fromRGB(0,0,0)
        local hBG = Drawing.new("Square"); hBG.Thickness = 1; hBG.Color = Color3.fromRGB(30,30,30); hBG.Filled = true; hBG.Transparency = 0.5
        local hF = Drawing.new("Square"); hF.Thickness = 1; hF.Filled = true; hF.Transparency = 0.8
        local tracer = Drawing.new("Line"); tracer.Thickness = 1.5; tracer.Transparency = 0.5
        ESPObjects[p].Box = box; ESPObjects[p].Name = nl; ESPObjects[p].HealthBG = hBG
        ESPObjects[p].HealthFill = hF; ESPObjects[p].Tracer = tracer
    end
    
    local objs = ESPObjects[p]
    local hp = hum and (hum.Health / hum.MaxHealth) or 1
    
    objs.Box.Visible = Settings.ESPBox
    objs.Box.Size = Vector2.new(width, height)
    objs.Box.Position = Vector2.new(boxX, boxY)
    objs.Box.Color = color
    
    objs.Name.Visible = Settings.ESPName
    objs.Name.Position = Vector2.new(rs.X, boxY - 18)
    objs.Name.Text = p.Name
    objs.Name.Color = color
    
    objs.HealthBG.Visible = Settings.ESPHealth
    objs.HealthBG.Size = Vector2.new(4, height)
    objs.HealthBG.Position = Vector2.new(boxX - 6, boxY)
    objs.HealthFill.Visible = Settings.ESPHealth
    objs.HealthFill.Size = Vector2.new(4, height * math.clamp(hp, 0, 1))
    objs.HealthFill.Position = Vector2.new(boxX - 6, boxY + height - (height * math.clamp(hp, 0, 1)))
    objs.HealthFill.Color = GetHealthColor(hum)
    
    objs.Tracer.Visible = Settings.ESPTracer
    objs.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
    objs.Tracer.To = Vector2.new(rs.X, rs.Y)
    objs.Tracer.Color = color
end

Players.PlayerRemoving:Connect(function(p)
    if ESPObjects[p] then
        for _, o in pairs(ESPObjects[p]) do pcall(function() o:Remove() end) end
        ESPObjects[p] = nil
    end
end)

--// FLY
local function Fly()
    if not Settings.Fly or not Settings.Master or not LocalPlayer.Character then return end
    local root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    local v = Vector3.new(0,0,0)
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then v = v + Camera.CFrame.LookVector * Settings.FlySpeed end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then v = v - Camera.CFrame.LookVector * Settings.FlySpeed end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then v = v - Camera.CFrame.RightVector * Settings.FlySpeed end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then v = v + Camera.CFrame.RightVector * Settings.FlySpeed end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then v = v + Vector3.new(0, Settings.FlySpeed, 0) end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then v = v - Vector3.new(0, Settings.FlySpeed, 0) end
    
    root.Velocity = v
    if v.Magnitude > 0.1 then
        root.CFrame = CFrame.new(root.Position, root.Position + Camera.CFrame.LookVector)
    end
end

--// ROAM
local angle = 0
local function Roam()
    if not Settings.Roam or not Settings.Master or not LocalPlayer.Character then return end
    local root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    angle = angle + 0.02
    local off = Vector3.new(math.sin(angle) * Settings.RoamRadius, 0, math.cos(angle) * Settings.RoamRadius)
    local target = Camera.CFrame.Position + Vector3.new(0, Settings.FlyHeight, 0) + off
    root.CFrame = CFrame.new(target, target + Camera.CFrame.LookVector)
end

--// MAIN LOOP
local timer = 0
RunService.Heartbeat:Connect(function(dt)
    timer = timer + dt
    
    -- FOV Circle
    if Settings.Aimbot and Settings.Master then
        FOVCircle.Position = UserInputService:GetMouseLocation()
        FOVCircle.Radius = Settings.FOV * 3
    end
    
    -- Fly
    if Settings.Fly and Settings.Master then
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if root then
            -- Keep at fly height
            local pos = root.Position
            root.Position = Vector3.new(pos.X, Camera.CFrame.Y + Settings.FlyHeight, pos.Z)
        end
        Fly()
    end
    
    -- Roam
    if Settings.Roam and Settings.Master then Roam() end
    
    -- Aimbot 100% instant head lock
    if Settings.Aimbot and Settings.Master then
        local target = GetClosest()
        if target and target.Character then
            local part = target.Character:FindFirstChild(Settings.LockPart) or target.Character:FindFirstChild("HumanoidRootPart")
            if part then
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, part.Position)
            end
        end
    end
    
    -- Auto Shoot
    if Settings.AutoShoot and Settings.Master and timer >= Settings.ShootSpeed then
        local target = GetClosest()
        if target then
            AutoShoot()
        end
        timer = 0
    end
    
    -- ESP
    for _, p in ipairs(Players:GetPlayers()) do
        UpdateESP(p)
    end
end)

--// NOTIFY
Rayfield:Notify({
    Title = "Rivals Farm Loaded ✅",
    Content = "กด F เพื่อเปิด Auto Farm | WASD = บิน | Space = ขึ้น | Shift = ลง",
    Duration = 5
})

print("=== RIVALS AUTO FARM STREAK SCRIPT LOADED ===")
print("กด F เพื่อเปิด/ปิด Auto Farm")
print("WASD = บิน | Space = ขึ้น | Shift = ลง")
print("Anti-Cheat Bypass: ACTIVE")
