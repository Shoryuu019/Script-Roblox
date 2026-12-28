--[[ SysHub - Blair v6.9.37 (Spirit Box check all) + Sprint Fix v6.5 (StaminaController Bypass) + Ghostsweeper Auto-Flag + Delta Register Limit Fix + Thermometer Sync ]]
local S = {}

S.shared = (getgenv and getgenv()) or _G
if not S.shared.SysHubStaminaState then
    S.shared.SysHubStaminaState = { enabled = false, ctrl = nil, hooked = false, mobileHeld = false }
end
S.staminaState = S.shared.SysHubStaminaState

S.WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
if not S.WindUI then
    S.WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()
end

S.Window = S.WindUI:CreateWindow({
    Title = "SysHub - Blair"; Icon = "rbxassetid://140026247905567";
    Author = "Premium"; Folder = "SysHub";
    Size = UDim2.fromOffset(640, 540); MinSize = Vector2.new(550, 420);
    Resizable = true; Theme = "Sky";
})

pcall(function()
    S.Window:EditOpenButton({
        Title = "SysHub - Blair"; Icon = "ghost";
        CornerRadius = UDim.new(0, 30); StrokeThickness = 1.5;
        Color = ColorSequence.new(Color3.fromHex("87CEFA"), Color3.fromHex("191970"));
        OnlyMobile = true; Enabled = true; Draggable = true;
    })
end)

pcall(function()
    if S.Window.Open then S.Window:Open() end
end)

S.Players = game:GetService("Players")
S.Workspace = game:GetService("Workspace")
S.ReplicatedStorage = game:GetService("ReplicatedStorage")
S.RunService = game:GetService("RunService")
S.Lighting = game:GetService("Lighting")
S.UserInputService = game:GetService("UserInputService")
S.LocalPlayer = S.Players.LocalPlayer

S.Remotes = S.ReplicatedStorage:FindFirstChild("Remotes") or S.ReplicatedStorage:WaitForChild("Remotes", 2)
S.AchievementEvents = S.ReplicatedStorage:FindFirstChild("AchievementServiceEvents")
S.OnAchievementAwarded = S.AchievementEvents and S.AchievementEvents:FindFirstChild("OnAchievementAwarded")
S.SelectGhostRemote = S.Remotes and (S.Remotes:FindFirstChild("SelectGhost") or S.Remotes:FindFirstChild("SelectGhost1"))
S.UVPartRemote = S.Remotes and S.Remotes:FindFirstChild("UVPartInteraction")
S.DiscoveredOrbsRemote = S.Remotes and S.Remotes:FindFirstChild("PlayerDiscoveredGhostOrbs")
S.DiscoveredSLSRemote = S.Remotes and S.Remotes:FindFirstChild("PlayerDiscoveredSLSAnomaly")
S.PlayerSawSLSLeaveRoomRemote = S.Remotes and S.Remotes:FindFirstChild("PlayerSawSLSLeaveRoom")
S.FreezingObjectiveRemote = S.Remotes and S.Remotes:FindFirstChild("FreezingTemperatureObjective")
S.GhostInLOSRemote = S.Remotes and S.Remotes:FindFirstChild("GhostinLOS")
S.TypewriteRemote = S.Remotes and S.Remotes:FindFirstChild("Typewrite")
S.PrintOnClientRemote = S.Remotes and S.Remotes:FindFirstChild("PrintOnClient")
S.PrintStringOnClientRemote = S.Remotes and S.Remotes:FindFirstChild("PrintStringOnClient")

S.ghostEvidencesMap = {
    Krasue = {"EMF Level 5", "Freezing Temperatures", "Ultraviolet"};
    Strigoi = {"Ultraviolet", "Ghost Orb", "EMF Level 5"};
    Revenant = {"EMF Level 5", "Ultraviolet", "Ghost Writing"};
    Phantom = {"Ghost Orb", "Ultraviolet", "SLS Anomaly"};
    Faejkur = {"EMF Level 5", "Freezing Temperatures", "Ghost Writing"};
    Shade = {"EMF Level 5", "SLS Anomaly", "Ghost Writing"};
    ZoZo = {"EMF Level 5", "Ultraviolet", "Spirit Box"};
    Yama = {"Ghost Writing", "Spirit Box", "SLS Anomaly"};
    Nook = {"EMF Level 5", "Freezing Temperatures", "Ghost Orb"};
    Mare = {"Freezing Temperatures", "SLS Anomaly", "Spirit Box"};
    Poltergeist = {"Ultraviolet", "Ghost Orb", "Spirit Box"};
    Harrow = {"SLS Anomaly", "Ghost Orb", "Ghost Writing"};
    Oni = {"SLS Anomaly", "Ultraviolet", "Ghost Writing"};
    Yurei = {"Ultraviolet", "Freezing Temperatures", "Spirit Box"};
    Jiangshi = {"Freezing Temperatures", "Ultraviolet", "SLS Anomaly"};
    Demon = {"Freezing Temperatures", "Ghost Writing", "Spirit Box"};
    Lament = {"Ghost Orb", "EMF Level 5", "Spirit Box"};
    Banshee = {"EMF Level 5", "SLS Anomaly", "Freezing Temperatures"};
    Spirit = {"Ultraviolet", "Ghost Writing", "Spirit Box"};
    Wraith = {"Freezing Temperatures", "Ghost Orb", "SLS Anomaly"};
    Vuult = {"EMF Level 5", "Ghost Orb", "SLS Anomaly"};
}

S.detectedEvidences = {}
S.ghostRoomTemp = nil
S.ghostRoomName = nil
S.ghostRoomZone = nil
S.roamRoomZone = nil
S.roamRoomName = nil
S.roamRoomTemp = nil
S.ghostRoomState = nil
S.ghostEspRoomName = nil
S.ghostEspRoomTemp = nil
S.ghostEspHunting = false
S.topColdRooms = {}
S.roomTempHistory = {}
S.freezingConfirmCounts = setmetatable({}, {__mode = "k"})
S.lastGhostRoomSwitch = 0
S._lastTempPoll = nil
S.autoEvidenceDetectActive = false
S.autoLockGhostActive = false
S.autoDeduce3rdEvidence = true
S.instantInteractEnabled = false
S.infiniteStaminaEnabled = false
S.infiniteNoclipEnabled = false
S.customWalkSpeedEnabled = false
S.huntNotifyEnabled = true
S.targetWalkSpeed = 20
S.DEFAULT_WALKSPEED = 20
S.originalWalkSpeed = nil
S.capturedSprintSpeed = nil
S.autoStatusParagraph = nil
S.walkSpeedSlider = nil
S.statusUpdateFailures = 0
S.STATUS_MAX_FAILURES = 3
S.hookedTools = setmetatable({}, {__mode = "k"})
S.hookedRemotes = setmetatable({}, {__mode = "k"})
S.hookedValueObjects = setmetatable({}, {__mode = "k"})
S.debugCounts = setmetatable({}, {__mode = "k"})
S.uvEvidenceFired = false
S.ghostOrbEvidenceFired = false
S.lastHuntNotify = 0

S.autoFlagBombsEnabled = false
S.ghostSweeperModule = nil
S.ghostSweeperLatestBoard = nil
S.ghostSweeperLastFlaggedBoard = nil
S.ghostSweeperHookInstalled = false

S.sprintGuiHooked = setmetatable({}, {__mode = "k"})
S._sprintBind = nil
S._customSpeedBind = nil
S._wsGuardFlag = false
S._staminaCtrl = nil

-- [PATCH 1] State untuk thermometer reading
S.thermometerReading = nil
S.thermometerTick = 0
S.thermometerValueObj = nil

-- ============================================================
-- RESPONSIVE NOTIFICATION SYSTEM
-- ============================================================
local safeNotify = (function()
    local TweenService = game:GetService("TweenService")
    local CoreGui = game:GetService("CoreGui")
    local PlayerGui = S.Players.LocalPlayer:WaitForChild("PlayerGui")

    local GUI_NAME = "SysHub_Notifications"
    local MAX_NOTIFS = 5
    local DEFAULT_DURATION = 4

    pcall(function() local e = CoreGui:FindFirstChild(GUI_NAME); if e then e:Destroy() end end)
    pcall(function() local e = PlayerGui:FindFirstChild(GUI_NAME); if e then e:Destroy() end end)

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = GUI_NAME
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.DisplayOrder = 2147483647

    local parentOk = pcall(function() screenGui.Parent = CoreGui end)
    if not parentOk or not screenGui.Parent then
        screenGui.Parent = PlayerGui
    end

    local container = Instance.new("Frame")
    container.Name = "Container"
    container.Size = UDim2.new(0, 320, 1, -40)
    container.Position = UDim2.new(1, -340, 0, 20)
    container.BackgroundTransparency = 1
    container.Parent = screenGui

    local listLayout = Instance.new("UIListLayout")
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.VerticalAlignment = Enum.VerticalAlignment.Top
    listLayout.Padding = UDim.new(0, 8)
    listLayout.Parent = container

    local activeNotifs = {}
    local layoutOrder = 0

    local function createNotif(title, content)
        local frame = Instance.new("Frame")
        frame.Name = "Notif"
        frame.Size = UDim2.new(1, 0, 0, 72)
        frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
        frame.BackgroundTransparency = 0.05
        frame.BorderSizePixel = 0
        frame.ClipsDescendants = true
        layoutOrder = layoutOrder + 1
        frame.LayoutOrder = layoutOrder

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 10)
        corner.Parent = frame

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(135, 206, 250)
        stroke.Thickness = 1.5
        stroke.Transparency = 0.3
        stroke.Parent = frame

        local accent = Instance.new("Frame")
        accent.Name = "Accent"
        accent.Size = UDim2.new(0, 4, 1, -16)
        accent.Position = UDim2.new(0, 0, 0, 8)
        accent.BackgroundColor3 = Color3.fromRGB(135, 206, 250)
        accent.BorderSizePixel = 0
        accent.Parent = frame

        local accentCorner = Instance.new("UICorner")
        accentCorner.CornerRadius = UDim.new(0, 10)
        accentCorner.Parent = accent

        local titleLabel = Instance.new("TextLabel")
        titleLabel.Name = "Title"
        titleLabel.Size = UDim2.new(1, -20, 0, 22)
        titleLabel.Position = UDim2.new(0, 14, 0, 8)
        titleLabel.BackgroundTransparency = 1
        titleLabel.TextColor3 = Color3.fromRGB(135, 206, 250)
        titleLabel.TextSize = 14
        titleLabel.Font = Enum.Font.GothamBold
        titleLabel.TextXAlignment = Enum.TextXAlignment.Left
        titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
        titleLabel.Text = title
        titleLabel.Parent = frame

        local contentLabel = Instance.new("TextLabel")
        contentLabel.Name = "Content"
        contentLabel.Size = UDim2.new(1, -20, 0, 30)
        contentLabel.Position = UDim2.new(0, 14, 0, 32)
        contentLabel.BackgroundTransparency = 1
        contentLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
        contentLabel.TextSize = 12
        contentLabel.Font = Enum.Font.Gotham
        contentLabel.TextXAlignment = Enum.TextXAlignment.Left
        contentLabel.TextYAlignment = Enum.TextYAlignment.Top
        contentLabel.TextWrapped = true
        contentLabel.TextTruncate = Enum.TextTruncate.AtEnd
        contentLabel.Text = content
        contentLabel.Parent = frame

        local progress = Instance.new("Frame")
        progress.Name = "Progress"
        progress.Size = UDim2.new(1, 0, 0, 3)
        progress.Position = UDim2.new(0, 0, 1, -3)
        progress.BackgroundColor3 = Color3.fromRGB(135, 206, 250)
        progress.BorderSizePixel = 0
        progress.Parent = frame

        return frame, progress
    end

    local function showNotif(title, content, duration)
        if #activeNotifs >= MAX_NOTIFS then
            local oldest = table.remove(activeNotifs, 1)
            if oldest and oldest.frame then
                pcall(function() oldest.frame:Destroy() end)
            end
        end

        local frame, progress = createNotif(title, content)
        frame.Parent = container

        frame.Position = UDim2.new(1, 50, 0, 0)
        TweenService:Create(
            frame,
            TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {Position = UDim2.new(0, 0, 0, 0)}
        ):Play()

        TweenService:Create(
            progress,
            TweenInfo.new(duration, Enum.EasingStyle.Linear),
            {Size = UDim2.new(0, 0, 0, 3)}
        ):Play()

        local data = {frame = frame, progress = progress}
        table.insert(activeNotifs, data)

        task.delay(duration, function()
            if not frame.Parent then return end
            local slideOut = TweenService:Create(
                frame,
                TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                {Position = UDim2.new(1, 50, 0, 0)}
            )
            slideOut:Play()
            slideOut.Completed:Wait()
            pcall(function() frame:Destroy() end)
            for i, d in ipairs(activeNotifs) do
                if d.frame == frame then
                    table.remove(activeNotifs, i)
                    break
                end
            end
        end)
    end

    return function(opts)
        if not opts then return end
        local title = tostring(opts.Title or "SysHub")
        local content = tostring(opts.Content or opts.Text or "")
        local duration = tonumber(opts.Duration) or DEFAULT_DURATION
        if duration < 1 then duration = 1 end
        if duration > 10 then duration = 10 end
        task.spawn(function()
            pcall(function()
                showNotif(title, content, duration)
            end)
        end)
    end
end)()

local function isFreezingValue(val)
    if type(val) ~= "number" or val ~= val then return false end
    if val <= 0 then return true end
    return math.floor(val * 100 + 0.5) <= 9
end

local function matchGhostsFromEvidences(list)
    if not list or #list == 0 then return {} end
    local out = {}
    for ghost, evs in pairs(S.ghostEvidencesMap) do
        local ok = true
        for _, sel in ipairs(list) do
            local found = false
            for _, ge in ipairs(evs) do
                if string.lower(ge) == string.lower(sel) then found = true; break end
            end
            if not found then ok = false; break end
        end
        if ok then table.insert(out, ghost) end
    end
    table.sort(out)
    return out
end

local function selectGhostInJournal(name)
    if not name or name == "" then return end
    pcall(function() if S.SelectGhostRemote then S.SelectGhostRemote:FireServer(name) end end)
end

local function updateAutoStatusText()
    local count = #S.detectedEvidences
    local evStr = (count > 0) and ("- " .. table.concat(S.detectedEvidences, "\n- ")) or "Belum ada bukti"
    local cand = matchGhostsFromEvidences(S.detectedEvidences)
    local ghostStr = "Menunggu bukti..."
    if count > 0 then
        if #cand == 1 then ghostStr = "PASTI: " .. cand[1]
        elseif #cand == 0 then ghostStr = "Tidak ada cocok"
        else ghostStr = "Sisa " .. #cand .. ": " .. table.concat(cand, ", ") end
    end
    local tempStr = ""
    if S.ghostRoomTemp ~= nil then
        local stateTag = ""
        if S.ghostRoomState == "FREEZING" then
            stateTag = " [FREEZING]"
        elseif S.ghostRoomState == "CAP_010" then
            stateTag = " [Mentok 0.10 / Non-Freezing]"
        elseif S.ghostRoomState == "COOLING" then
            stateTag = " [Ghost Room Aktif]"
        elseif S.ghostRoomState == "CONFIRMED" then
            stateTag = " [Terkonfirmasi]"
        elseif S.ghostRoomState == "SCANNING" then
            stateTag = " [Mencari / Belum Turun]"
        end
        tempStr = "\nSuhu Ghost Room (zone): " .. string.format("%.2f", S.ghostRoomTemp) .. " C"
        if S.ghostRoomName then tempStr = tempStr .. " (" .. S.ghostRoomName .. ")" end
        tempStr = tempStr .. stateTag

        -- [PATCH 2] Tampilkan bacaan thermometer real dari posisi player
        if S.thermometerReading ~= nil and (tick() - S.thermometerTick) < 5 then
            tempStr = tempStr .. "\nThermometer (posisi kamu): " .. string.format("%.2f", S.thermometerReading) .. " C"
            if S.ghostRoomZone and S.LocalPlayer.Character then
                local hrp = S.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local okIn = S._pointInZone(S.ghostRoomZone, hrp.Position, 0.05, 1.0)
                    if okIn and math.abs(S.thermometerReading - S.ghostRoomTemp) > 0.15 then
                        tempStr = tempStr .. "  [⚠ beda dgn zone]"
                    end
                end
            end
        else
            tempStr = tempStr .. "\nThermometer: (belum dipegang / stale)"
        end

        if S.ghostEspRoomName then
            local gTempStr = (S.ghostEspRoomTemp ~= nil) and (" (" .. string.format("%.2f", S.ghostEspRoomTemp) .. " C)") or ""
            local huntStr = S.ghostEspHunting and " [HUNTING]" or ""
            tempStr = tempStr .. "\nPosisi Ghost (ESP): " .. S.ghostEspRoomName .. gTempStr .. huntStr
        end
        if S.roamRoomName and S.roamRoomTemp ~= nil then
            tempStr = tempStr .. "\nRoam Terdeteksi: " .. S.roamRoomName .. " (" .. string.format("%.2f", S.roamRoomTemp) .. " C)"
        end
        if S.topColdRooms and #S.topColdRooms > 0 then
            local parts = {}
            for _, item in ipairs(S.topColdRooms) do
                table.insert(parts, item.name .. " (" .. string.format("%.2f", item.temp) .. " C)")
            end
            tempStr = tempStr .. "\nTerdingin: " .. table.concat(parts, " | ")
        end
    else
        tempStr = "\nSuhu Ghost Room: menunggu data..."
    end
    local activeStr = S.autoEvidenceDetectActive and "" or "\n[Auto Detect: OFF]"
    return "Bukti (" .. count .. "/3)" .. tempStr .. activeStr .. "\n\n" .. evStr .. "\n\nAnalisis:\n" .. ghostStr
end

S.STATUS_REFRESH_INTERVAL = 0.5
S.lastStatusRefresh = 0

local function refreshAutoStatusUI(force)
    if not S.autoStatusParagraph then return end
    if S.statusUpdateFailures >= S.STATUS_MAX_FAILURES then return end
    local now = tick()
    if not force and (now - S.lastStatusRefresh) < S.STATUS_REFRESH_INTERVAL then return end
    S.lastStatusRefresh = now
    local t = updateAutoStatusText()
    local ok = pcall(function()
        if S.autoStatusParagraph.Set then S.autoStatusParagraph:Set(t)
        elseif S.autoStatusParagraph.SetContent then S.autoStatusParagraph:SetContent(t)
        elseif S.autoStatusParagraph.SetDesc then S.autoStatusParagraph:SetDesc(t) end
    end)
    if not ok then
        S.statusUpdateFailures = S.statusUpdateFailures + 1
        if S.statusUpdateFailures >= S.STATUS_MAX_FAILURES then S.autoStatusParagraph = nil end
    end
end

local function addDetectedEvidence(name)
    if not S.autoEvidenceDetectActive or not name or name == "" then return end
    for _, e in ipairs(S.detectedEvidences) do
        if string.lower(e) == string.lower(name) then return end
    end
    table.insert(S.detectedEvidences, name)
    safeNotify({Title = "BUKTI!", Content = "[" .. #S.detectedEvidences .. "/3] " .. name, Duration = 5})
    print("[SysHub] Evidence: " .. name)
    local cand = matchGhostsFromEvidences(S.detectedEvidences)
    if #cand == 1 and S.autoLockGhostActive then
        local canLock = (#S.detectedEvidences >= 3) or (S.autoDeduce3rdEvidence and #S.detectedEvidences >= 2)
        if canLock then selectGhostInJournal(cand[1]); safeNotify({Title = "TERKUNCI!", Content = cand[1], Duration = 6}) end
    end
    refreshAutoStatusUI(true)
end

function S._isExcludedZone(z, zonesRoot)
    local p = z
    local depth = 0
    while p and p ~= zonesRoot and depth < 8 do
        local zn = p.Name:lower()
        if p:FindFirstChild("Exclude") then return true end
        local okAttr, attrEx = pcall(function() return p:GetAttribute("Exclude") end)
        if okAttr and attrEx == true then return true end
        if zn:find("hitbox", 1, true) or zn:find("zonelist", 1, true) or zn == "zones" then return true end
        if zn == "outside" or zn == "exterior" or zn == "van" or zn == "truck" or zn == "lobby" then return true end
        p = p.Parent
        depth = depth + 1
    end
    return false
end

function S._getTempRefSample(samples, targetTime)
    local best = samples[1]
    for i = 1, #samples do
        if samples[i].t <= targetTime then
            best = samples[i]
        else
            break
        end
    end
    return best
end

function S._pointInZone(zone, pos, marginXZ, marginY)
    if not zone or not pos then return false, 999999 end
    marginXZ = marginXZ or 0.5
    marginY = marginY or 1.5
    local parts = {}
    if zone:IsA("BasePart") then
        table.insert(parts, zone)
    else
        for _, d in ipairs(zone:GetDescendants()) do
            if d:IsA("BasePart") then
                table.insert(parts, d)
            end
        end
    end
    local bestDist = 999999
    local inside = false
    for _, part in ipairs(parts) do
        local lp = part.CFrame:PointToObjectSpace(pos)
        local hs = part.Size * 0.5
        if math.abs(lp.X) <= hs.X + marginXZ and math.abs(lp.Y) <= hs.Y + marginY and math.abs(lp.Z) <= hs.Z + marginXZ then
            inside = true
            local d = lp.Magnitude
            if d < bestDist then bestDist = d end
        end
    end
    return inside, bestDist
end

function S._findOrbZone(validRooms)
    local map = S.Workspace:FindFirstChild("Map")
    local orbs = map and map:FindFirstChild("Orbs")
    if not orbs then return nil end
    local orbPos = nil
    for _, d in ipairs(orbs:GetDescendants()) do
        if d:IsA("ParticleEmitter") and d.Enabled then
            local p = d.Parent
            if p and p:IsA("Attachment") then
                orbPos = p.WorldPosition; break
            elseif p and p:IsA("BasePart") then
                orbPos = p.Position; break
            end
        elseif d:IsA("BasePart") and d.Transparency < 1 then
            orbPos = d.Position; break
        end
    end
    if not orbPos then return nil end
    local bestRoom, bestDist = nil, 999999
    for _, r in ipairs(validRooms) do
        local ok, dist = S._pointInZone(r.zone, orbPos, 1.5, 2.5)
        if ok and dist < bestDist then
            bestDist = dist
            bestRoom = r
        end
    end
    return bestRoom
end

function S._findGhostModel()
    local c = S.Workspace:FindFirstChild("Ghost")
    if c and c:IsA("Model") then
        local r = c.PrimaryPart or c:FindFirstChild("HumanoidRootPart") or c:FindFirstChildWhichIsA("BasePart")
        if r then
            local hv = c:FindFirstChild("Hunting") or c:FindFirstChild("HuntingValue")
            local hunting = (hv and hv:IsA("BoolValue") and hv.Value == true) or false
            return c, r, hunting
        end
    end
    for _, ch in ipairs(S.Workspace:GetChildren()) do
        if ch:IsA("Model") and ch ~= S.LocalPlayer.Character and not S.Players:GetPlayerFromCharacter(ch) then
            if ch.Name ~= "SLS_GHOST" and ch.Name ~= "ShadowyFigure" then
                local isGhost = ch:FindFirstChild("Hunting") or ch:FindFirstChild("HuntingValue")
                    or ch:FindFirstChild("OriginalGhostName") or ch:GetAttribute("Ghost")
                    or ch:GetAttribute("OriginalGhostName") or ch.Name:lower():find("ghost")
                if isGhost then
                    local r = ch.PrimaryPart or ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChildWhichIsA("BasePart")
                    if r then
                        local hv = ch:FindFirstChild("Hunting") or ch:FindFirstChild("HuntingValue")
                        local hunting = (hv and hv:IsA("BoolValue") and hv.Value == true) or false
                        return ch, r, hunting
                    end
                end
            end
        end
    end
    return nil, nil, false
end

function S._findGhostZone(validRooms)
    local _, gRoot, isHunting = S._findGhostModel()
    if not gRoot then return nil, false end
    local pos = gRoot.Position
    local bestRoom, bestDist = nil, 999999
    for _, r in ipairs(validRooms) do
        local ok, dist = S._pointInZone(r.zone, pos, 0.05, 1.0)
        if ok and dist < bestDist then
            bestDist = dist
            bestRoom = r
        end
    end
    if not bestRoom then
        for _, r in ipairs(validRooms) do
            local ok, dist = S._pointInZone(r.zone, pos, 1.5, 2.5)
            if ok and dist < bestDist then
                bestDist = dist
                bestRoom = r
            end
        end
    end
    return bestRoom, isHunting
end

local function updateGhostRoomTemp()
    local map = S.Workspace:FindFirstChild("Map")
    local zones = map and map:FindFirstChild("Zones")
    if not zones then
        S.ghostRoomTemp = nil; S.ghostRoomName = nil; S.ghostRoomZone = nil
        S.roamRoomZone = nil; S.roamRoomName = nil; S.roamRoomTemp = nil
        S.ghostRoomState = nil; S.ghostEspRoomName = nil; S.ghostEspRoomTemp = nil; S.ghostEspHunting = false
        S.topColdRooms = {}
        return
    end

    local now = tick()
    local dt = now - (S._lastTempPoll or now)
    if dt < 0.05 then dt = 0.5 elseif dt > 2.0 then dt = 2.0 end
    S._lastTempPoll = now

    local validRooms = {}
    local activeSet = {}
    local allTemps = {}
    local maxTemp = -999

    for _, desc in ipairs(zones:GetDescendants()) do
        if desc.Name == "_____Temperature" and (desc:IsA("NumberValue") or desc:IsA("IntValue")) and typeof(desc.Value) == "number" then
            local z = desc.Parent
            if z and z ~= zones and not activeSet[z] and not S._isExcludedZone(z, zones) then
                local temp = desc.Value
                if temp > -100 and temp < 100 then
                    activeSet[z] = true
                    if temp > maxTemp then maxTemp = temp end
                    table.insert(allTemps, temp)

                    local hist = S.roomTempHistory[z]
                    if not hist then
                        hist = { samples = {}, wasAboveFreezing = (temp > 0.10), ghostInsideTime = 0, hadGhostTemp = false }
                        S.roomTempHistory[z] = hist
                    end
                    if temp > 0.10 then hist.wasAboveFreezing = true end

                    local samples = hist.samples
                    table.insert(samples, { t = now, temp = temp })
                    while #samples > 1 and (now - samples[1].t) > 60 do
                        table.remove(samples, 1)
                    end

                    table.insert(validRooms, { zone = z, temp = temp, hist = hist, isOrbRoom = false, isGhostInside = false })
                end
            end
        end
    end

    for z in pairs(S.roomTempHistory) do
        if not activeSet[z] or not z.Parent then
            S.roomTempHistory[z] = nil
        end
    end

    if #validRooms == 0 then
        S.ghostRoomTemp = nil; S.ghostRoomName = nil; S.ghostRoomZone = nil
        S.roamRoomZone = nil; S.roamRoomName = nil; S.roamRoomTemp = nil
        S.ghostRoomState = nil; S.ghostEspRoomName = nil; S.ghostEspRoomTemp = nil; S.ghostEspHunting = false
        S.topColdRooms = {}
        return
    end

    table.sort(allTemps)
    local ambientTemp = allTemps[math.ceil(#allTemps / 2)]
    if maxTemp <= 0.05 and allTemps[1] >= 0 then
        S.ghostRoomTemp = nil; S.ghostRoomName = nil; S.ghostRoomZone = nil
        S.roamRoomZone = nil; S.roamRoomName = nil; S.roamRoomTemp = nil
        S.ghostRoomState = nil; S.ghostEspRoomName = nil; S.ghostEspRoomTemp = nil; S.ghostEspHunting = false
        S.topColdRooms = {}
        return
    end

    local orbMatch = S._findOrbZone(validRooms)
    if orbMatch then orbMatch.isOrbRoom = true end

    local ghostMatch, ghostHunting = S._findGhostZone(validRooms)
    S.ghostEspRoomName = ghostMatch and ghostMatch.zone.Name or nil
    S.ghostEspRoomTemp = ghostMatch and ghostMatch.temp or nil
    S.ghostEspHunting = ghostHunting
    if ghostMatch and not ghostHunting then
        ghostMatch.isGhostInside = true
    end

    local allRatesShort, allRatesMed, allRatesLong = {}, {}, {}
    for _, r in ipairs(validRooms) do
        local samples = r.hist.samples
        local shortRef = S._getTempRefSample(samples, now - 3)
        local medRef = S._getTempRefSample(samples, now - 10)
        local longRef = S._getTempRefSample(samples, now - 30)

        r.dtShort = now - shortRef.t
        r.dtMed = now - medRef.t
        r.dtLong = now - longRef.t
        r.shortRefTemp = shortRef.temp
        r.medRefTemp = medRef.temp
        r.longRefTemp = longRef.temp

        r.rateShort = (r.dtShort >= 0.8) and ((r.temp - shortRef.temp) / r.dtShort) or 0
        r.rateMed = (r.dtMed >= 1.5) and ((r.temp - medRef.temp) / r.dtMed) or 0
        r.rateLong = (r.dtLong >= 4.0) and ((r.temp - longRef.temp) / r.dtLong) or 0

        local rMin10, rMax60 = r.temp, r.temp
        for i = #samples, 1, -1 do
            local s = samples[i]
            if s.temp > rMax60 then rMax60 = s.temp end
            if (now - s.t) <= 10 and s.temp < rMin10 then
                rMin10 = s.temp
            end
        end
        r.warmRise10 = r.temp - rMin10
        r.max60 = rMax60

        table.insert(allRatesShort, r.rateShort)
        table.insert(allRatesMed, r.rateMed)
        table.insert(allRatesLong, r.rateLong)
    end

    table.sort(allRatesShort)
    table.sort(allRatesMed)
    table.sort(allRatesLong)
    local medianRateShort = allRatesShort[math.ceil(#allRatesShort / 2)]
    local medianRateMed = allRatesMed[math.ceil(#allRatesMed / 2)]
    local medianRateLong = allRatesLong[math.ceil(#allRatesLong / 2)]

    for _, r in ipairs(validRooms) do
        r.relRateShort = r.rateShort - medianRateShort
        r.relRateMed = r.rateMed - medianRateMed
        r.relRateLong = r.rateLong - medianRateLong
        r.relDrop10 = (r.temp - r.medRefTemp) - (medianRateMed * r.dtMed)
        r.relDrop30 = (r.temp - r.longRefTemp) - (medianRateLong * r.dtLong)
        r.ambientDiff = ambientTemp - r.temp
    end

    local byZone = {}
    local best = nil
    local coldList = {}

    for _, r in ipairs(validRooms) do
        byZone[r.zone] = r

        if isFreezingValue(r.temp) then
            local confirmed = (r.temp < -0.005) or (r.temp > 0.005) or r.hist.wasAboveFreezing
            if not confirmed then
                S.freezingConfirmCounts[r.zone] = (S.freezingConfirmCounts[r.zone] or 0) + 1
                if S.freezingConfirmCounts[r.zone] >= 2 and ambientTemp > 1.0 then
                    confirmed = true
                end
            else
                S.freezingConfirmCounts[r.zone] = 2
            end
            r.freezingConfirmed = confirmed
            if S.autoEvidenceDetectActive and confirmed then
                addDetectedEvidence("Freezing Temperatures")
            end
        else
            S.freezingConfirmCounts[r.zone] = 0
            r.freezingConfirmed = false
        end

        local uninitZero = (math.abs(r.temp) <= 0.005 and not r.freezingConfirmed)
        if not uninitZero then
            table.insert(coldList, { name = r.zone.Name, temp = r.temp })
        end

        r.isWarming = (r.warmRise10 >= 0.45 and r.rateShort > 0.02 and r.rateMed > 0.015)
        local isCoolingFast = (r.dtMed >= 2.5 and r.relDrop10 <= -0.35 and r.relRateMed <= -0.04 and r.relRateShort <= -0.015 and r.warmRise10 < 0.25)
        local isCoolingSteady = (r.dtLong >= 10.0 and r.relDrop30 <= -0.55 and r.relRateLong <= -0.025 and r.relRateMed <= -0.015 and r.warmRise10 < 0.25)
        r.isActivelyCooling = (isCoolingFast or isCoolingSteady) and not r.isWarming

        if r.isGhostInside then
            r.hist.ghostInsideTime = math.min(30, (r.hist.ghostInsideTime or 0) + dt)
        elseif not ghostHunting then
            r.hist.ghostInsideTime = math.max(0, (r.hist.ghostInsideTime or 0) - dt * 0.25)
        end

        if not uninitZero and (r.temp <= 0.18 or (r.max60 - r.temp) >= 2.5) then
            r.hist.hadGhostTemp = true
        elseif r.temp > 5.0 and r.temp >= ambientTemp - 2.0 and r.warmRise10 >= 1.0 then
            r.hist.hadGhostTemp = false
        end

        local coldScore = (not uninitZero) and (math.max(0, r.ambientDiff) * 3.0) or -999
        local coolScore = r.isActivelyCooling and ((-r.relDrop30) * 4.0 + (-r.relRateMed) * 35.0) or 0
        local ghostScore = (r.isGhostInside and 30.0 or 0) + math.min(20.0, r.hist.ghostInsideTime or 0)
        local orbScore = r.isOrbRoom and 45.0 or 0
        local memoryScore = (r.hist.hadGhostTemp and not r.isWarming) and 20.0 or 0
        local warmPenalty = r.isWarming and -18.0 or 0
        r.totalScore = coldScore + coolScore + ghostScore + orbScore + memoryScore + warmPenalty

        if not uninitZero and isFreezingValue(r.temp) and r.freezingConfirmed and r.warmRise10 < 0.80 then
            r.tier = 4
            r.totalScore = r.totalScore + 1000
        elseif not uninitZero and r.temp <= 0.18 and r.warmRise10 < 0.60 then
            r.tier = 3
            r.totalScore = r.totalScore + 600
        elseif r.isActivelyCooling or r.isGhostInside or r.isOrbRoom then
            r.tier = 2
        elseif not uninitZero and (r.ambientDiff >= 1.2 or r.hist.hadGhostTemp) then
            r.tier = 1
        else
            r.tier = 0
        end

        if not best or r.totalScore > best.totalScore or (r.totalScore == best.totalScore and r.temp < best.temp) then
            best = r
        end
    end

    table.sort(coldList, function(a, b) return a.temp < b.temp end)
    local top3 = {}
    for i = 1, math.min(3, #coldList) do
        table.insert(top3, coldList[i])
    end
    S.topColdRooms = top3

    local curEntry = S.ghostRoomZone and byZone[S.ghostRoomZone] or nil
    local chosen = curEntry
    if not curEntry then
        chosen = best
        S.lastGhostRoomSwitch = now
    elseif best and best.zone ~= curEntry.zone then
        local sinceSwitch = now - (S.lastGhostRoomSwitch or 0)
        if best.tier > curEntry.tier then
            if best.tier >= 3 or curEntry.tier == 0 or best.isGhostInside or best.isOrbRoom or sinceSwitch >= 2.0 then
                chosen = best
                S.lastGhostRoomSwitch = now
            end
        elseif best.tier == curEntry.tier and best.totalScore > curEntry.totalScore + 4.0 and sinceSwitch >= 2.0 then
            chosen = best
            S.lastGhostRoomSwitch = now
        end
    end

    S.ghostRoomZone = chosen.zone
    S.ghostRoomTemp = chosen.temp
    S.ghostRoomName = chosen.zone.Name

    if isFreezingValue(chosen.temp) and chosen.freezingConfirmed then
        S.ghostRoomState = "FREEZING"
    elseif math.floor(chosen.temp * 100 + 0.5) <= 12 and not (math.abs(chosen.temp) <= 0.005 and not chosen.freezingConfirmed) then
        S.ghostRoomState = "CAP_010"
    elseif chosen.isActivelyCooling or chosen.isGhostInside or chosen.isOrbRoom then
        S.ghostRoomState = "COOLING"
    elseif chosen.hist.hadGhostTemp or chosen.ambientDiff >= 1.2 then
        S.ghostRoomState = "CONFIRMED"
    else
        S.ghostRoomState = "SCANNING"
    end

    -- [PATCH 3] Validasi ghost room pakai thermometer jika player berdiri di dalamnya
    if S.thermometerReading ~= nil and (tick() - S.thermometerTick) < 2
       and S.LocalPlayer.Character then
        local hrp = S.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            local okIn = S._pointInZone(chosen.zone, hrp.Position, 0.05, 1.0)
            if okIn then
                local diff = math.abs(S.thermometerReading - chosen.temp)
                if diff > 0.5 then
                    S.ghostRoomTemp = S.thermometerReading
                    if isFreezingValue(S.thermometerReading) then
                        S.ghostRoomState = "FREEZING"
                    elseif math.floor(S.thermometerReading * 100 + 0.5) <= 12 then
                        S.ghostRoomState = "CAP_010"
                    end
                end
            end
        end
    end

    local roamCandidate = nil
    for _, r in ipairs(validRooms) do
        if r.zone ~= chosen.zone and (r.isActivelyCooling or r.isGhostInside) then
            if not roamCandidate or r.totalScore > roamCandidate.totalScore then
                roamCandidate = r
            end
        end
    end
    if roamCandidate then
        S.roamRoomZone = roamCandidate.zone
        S.roamRoomName = roamCandidate.zone.Name
        S.roamRoomTemp = roamCandidate.temp
    else
        S.roamRoomZone = nil
        S.roamRoomName = nil
        S.roamRoomTemp = nil
    end
end

task.spawn(function()
    while true do pcall(updateGhostRoomTemp); refreshAutoStatusUI(); task.wait(0.5) end
end)

local function notifyHunt(source)
    if not S.huntNotifyEnabled then return end
    local now = tick()
    if now - S.lastHuntNotify < 5 then return end
    S.lastHuntNotify = now
    safeNotify({Title = "⚠️ GHOST HUNTING!", Content = "Ghost mulai berburu! [" .. tostring(source or "?") .. "]", Duration = 4})
end

S.watchedHuntingValues = setmetatable({}, {__mode = "k"})
local function isSLSVisualModel(name) return name == "SLS_GHOST" end
local function isIgnoredModel(name) return name == "ShadowyFigure" end

local function isRealGhostModel(model)
    if not model or not model:IsA("Model") then return false end
    if isIgnoredModel(model.Name) then return false end
    if model:IsA("Tool") then return false end
    local p = model.Parent
    while p do
        if p:IsA("Tool") then return false end
        p = p.Parent
    end
    local fullName = model:GetFullName()
    if fullName:find("Map.Items", 1, true) or fullName:find("Backpack", 1, true) then return false end
    local hasGhostAttr = model:GetAttribute("Ghost") ~= nil or model:GetAttribute("OriginalGhostName") ~= nil
    local hasGhostChild = model:FindFirstChild("OriginalGhostName") ~= nil
    local nameLow = model.Name:lower()
    local isGhostName = nameLow:find("ghost")
    local isSLSName = isSLSVisualModel(model.Name)
    return hasGhostAttr or hasGhostChild or isGhostName or isSLSName
end

local function watchHuntingValue(bv, modelName, isSLSVisual)
    if not bv or not bv:IsA("BoolValue") or S.watchedHuntingValues[bv] then return end
    S.watchedHuntingValues[bv] = true
    local function handle()
        if not bv.Value then return end
        if isSLSVisual then
            if S.autoEvidenceDetectActive then addDetectedEvidence("SLS Anomaly") end
        else
            notifyHunt("Hunting=" .. modelName)
        end
    end
    bv:GetPropertyChangedSignal("Value"):Connect(handle)
    handle()
end

local function inspectHuntModel(model)
    if not model or not model:IsA("Model") then return end
    if S.Players:GetPlayerFromCharacter(model) then return end
    if isIgnoredModel(model.Name) then return end
    if not isRealGhostModel(model) then return end
    local isSLSVisual = isSLSVisualModel(model.Name)
    if isSLSVisual and S.autoEvidenceDetectActive then addDetectedEvidence("SLS Anomaly") end
    local hv = model:FindFirstChild("Hunting") or model:FindFirstChild("HuntingValue")
    if hv then watchHuntingValue(hv, model.Name, isSLSVisual) end
end

task.spawn(function()
    for _, v in ipairs(S.Workspace:GetChildren()) do inspectHuntModel(v) end
    S.Workspace.ChildAdded:Connect(function(c)
        task.wait(0.2)
        inspectHuntModel(c)
        if c:IsA("Model") and not isIgnoredModel(c.Name) then
            for _, d in ipairs(c:GetChildren()) do
                if d:IsA("BoolValue") then watchHuntingValue(d, c.Name, isSLSVisualModel(c.Name)) end
            end
        end
    end)
end)

if S.GhostInLOSRemote and S.GhostInLOSRemote:IsA("RemoteEvent") then
    S.GhostInLOSRemote.OnClientEvent:Connect(function() notifyHunt("GhostinLOS") end)
end

S.EVIDENCE_PATTERNS = {
    {pat = "emflevel5", ev = "EMF Level 5"};
    {pat = "emflevelfive", ev = "EMF Level 5"};
    {pat = "emf_level_5", ev = "EMF Level 5"};
    {pat = "emf5", ev = "EMF Level 5"};
    {pat = "freezingtemperature", ev = "Freezing Temperatures"};
    {pat = "freezing_temperature", ev = "Freezing Temperatures"};
    {pat = "freezingtempature", ev = "Freezing Temperatures"};
    {pat = "isfreezing", ev = "Freezing Temperatures"};
    {pat = "ghostwriting", ev = "Ghost Writing"};
    {pat = "ghost_writing", ev = "Ghost Writing"};
    {pat = "haswritten", ev = "Ghost Writing"};
    {pat = "spiritbox", ev = "Spirit Box"};
    {pat = "spirit_box", ev = "Spirit Box"};
    {pat = "ultraviolet", ev = "Ultraviolet"};
    {pat = "uvfingerprint", ev = "Ultraviolet"};
    {pat = "ghostorb", ev = "Ghost Orb"};
    {pat = "ghost_orb", ev = "Ghost Orb"};
    {pat = "slsanomaly", ev = "SLS Anomaly"};
    {pat = "sls_anomaly", ev = "SLS Anomaly"};
}

local function detectEvidenceFromString(s)
    if type(s) ~= "string" then return nil end
    if #s < 3 or #s > 200 then return nil end
    local low = s:lower()
    for _, p in ipairs(S.EVIDENCE_PATTERNS) do
        if low:find(p.pat, 1, true) then return p.ev end
    end
    return nil
end

local function fireGhostOrbEvidence(reason)
    if not S.autoEvidenceDetectActive then return end
    if S.ghostOrbEvidenceFired then return end
    S.ghostOrbEvidenceFired = true
    addDetectedEvidence("Ghost Orb")
end

if S.DiscoveredOrbsRemote and S.DiscoveredOrbsRemote:IsA("RemoteEvent") then
    S.DiscoveredOrbsRemote.OnClientEvent:Connect(function(...) fireGhostOrbEvidence("PlayerDiscoveredGhostOrbs") end)
end

if S.OnAchievementAwarded and S.OnAchievementAwarded:IsA("RemoteEvent") then
    S.OnAchievementAwarded.OnClientEvent:Connect(function(...)
        local args = {...}
        local allText = ""
        for _, a in ipairs(args) do
            if type(a) == "string" then allText = allText .. " " .. a:lower()
            elseif type(a) == "table" then
                for k, v in pairs(a) do
                    if type(v) == "string" then allText = allText .. " " .. v:lower()
                    elseif type(k) == "string" then allText = allText .. " " .. k:lower() end
                end
            end
        end
        if allText:find("orb", 1, true) then fireGhostOrbEvidence("Achievement orb") end
    end)
end

S.ORB_KW = {"ghostorb", "ghost_orb", "ghost orb"}
local function matchesOrbName(name)
    local n = (name or ""):lower()
    for _, kw in ipairs(S.ORB_KW) do if n:find(kw, 1, true) then return true end end
    if n == "orb" or n == "orbs" then return true end
    return false
end

local function checkOrbInContainer(root)
    if not root or S.ghostOrbEvidenceFired then return end
    for _, v in ipairs(root:GetDescendants()) do
        if v:IsA("ParticleEmitter") then
            if v.Enabled and (matchesOrbName(v.Name) or (v.Parent and matchesOrbName(v.Parent.Name))) then fireGhostOrbEvidence("ParticleEmitter"); return end
        elseif v:IsA("BasePart") then
            if v.Transparency < 1 and matchesOrbName(v.Name) then fireGhostOrbEvidence("BasePart"); return end
        end
    end
end

task.spawn(function()
    local map = S.Workspace:WaitForChild("Map", 30)
    if not map then return end
    local orbs = map:WaitForChild("Orbs", 30)
    if orbs then
        orbs.DescendantAdded:Connect(function(d)
            if not S.autoEvidenceDetectActive or S.ghostOrbEvidenceFired then return end
            task.wait(0.05)
            if d:IsA("ParticleEmitter") and d.Enabled and (matchesOrbName(d.Name) or (d.Parent and matchesOrbName(d.Parent.Name))) then
                fireGhostOrbEvidence("Map.Orbs ParticleEmitter")
            end
        end)
    end
end)

task.spawn(function()
    while true do
        task.wait(2)
        if S.autoEvidenceDetectActive and not S.ghostOrbEvidenceFired then
            local map = S.Workspace:FindFirstChild("Map")
            local orbs = map and map:FindFirstChild("Orbs")
            if orbs then checkOrbInContainer(orbs) end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(10)
        if S.autoEvidenceDetectActive and not S.ghostOrbEvidenceFired then checkOrbInContainer(S.Workspace) end
    end
end)

if S.DiscoveredSLSRemote and S.DiscoveredSLSRemote:IsA("RemoteEvent") then
    S.DiscoveredSLSRemote.OnClientEvent:Connect(function(...) if S.autoEvidenceDetectActive then addDetectedEvidence("SLS Anomaly") end end)
end

if S.PlayerSawSLSLeaveRoomRemote and S.PlayerSawSLSLeaveRoomRemote:IsA("RemoteEvent") then
    S.PlayerSawSLSLeaveRoomRemote.OnClientEvent:Connect(function(...) if S.autoEvidenceDetectActive then addDetectedEvidence("SLS Anomaly") end end)
end

if S.FreezingObjectiveRemote and S.FreezingObjectiveRemote:IsA("RemoteEvent") then
    S.FreezingObjectiveRemote.OnClientEvent:Connect(function(...)
        if not S.autoEvidenceDetectActive then return end
        pcall(updateGhostRoomTemp)
        if S.ghostRoomTemp ~= nil and isFreezingValue(S.ghostRoomTemp) then addDetectedEvidence("Freezing Temperatures") end
    end)
end

local function fireUVEvidence(reason)
    if not S.autoEvidenceDetectActive then return end
    if S.uvEvidenceFired then return end
    S.uvEvidenceFired = true
    addDetectedEvidence("Ultraviolet")
end

S.UV_STRICT_KW = {"uv_fingerprint", "uv_hand", "uv_foot", "uv_print", "uv_palm", "uv_mark",
                       "uvfingerprint", "uvhandprint", "uvfootprint", "uvpalmprint"}
local function matchesUVName(name)
    local n = (name or ""):lower()
    if n == "uv_part" or n == "uvpart" then return false end
    for _, kw in ipairs(S.UV_STRICT_KW) do if n:find(kw, 1, true) then return true end end
    return false
end

local function isInsideToolOrCharacter(v)
    local p = v
    while p do
        if p:IsA("Tool") then return true end
        if p:IsA("Model") and S.Players:GetPlayerFromCharacter(p) then return true end
        p = p.Parent
    end
    return false
end

local function instanceVisible(v, depth)
    depth = depth or 0
    if not v or depth > 5 then return false end
    if v:IsA("BasePart") then if v.Transparency < 1 then return true end
    elseif v:IsA("Decal") or v:IsA("Texture") then if v.Transparency < 1 then return true end
    elseif v:IsA("SurfaceGui") or v:IsA("BillboardGui") then if v.Enabled then return true end
    elseif v:IsA("ImageLabel") or v:IsA("ImageButton") then if v.ImageTransparency < 1 and v.Visible then return true end
    elseif v:IsA("TextLabel") or v:IsA("TextButton") or v:IsA("TextBox") then if v.TextTransparency < 1 and v.Visible then return true end
    elseif v:IsA("ParticleEmitter") or v:IsA("PointLight") or v:IsA("SpotLight") or v:IsA("SurfaceLight") then if v.Enabled then return true end
    elseif v:IsA("Beam") or v:IsA("Trail") then if v.Enabled then return true end
    elseif v:IsA("BoolValue") then if v.Value == true then return true end end
    for _, d in ipairs(v:GetDescendants()) do if instanceVisible(d, depth + 1) then return true end end
    return false
end

local function checkUVInContainer(root)
    if not root or S.uvEvidenceFired then return end
    for _, d in ipairs(root:GetDescendants()) do
        if matchesUVName(d.Name) and not isInsideToolOrCharacter(d) then
            if instanceVisible(d) then fireUVEvidence("UV"); return end
        end
    end
end

task.spawn(function()
    local map = S.Workspace:WaitForChild("Map", 30)
    if not map then return end
    local prints = map:WaitForChild("Prints", 30)
    if prints then
        prints.DescendantAdded:Connect(function(d)
            if not S.autoEvidenceDetectActive or S.uvEvidenceFired then return end
            task.wait(0.05)
            if matchesUVName(d.Name) and instanceVisible(d) then fireUVEvidence("Map.Prints") end
        end)
    end
end)

task.spawn(function()
    while true do
        task.wait(1)
        if S.autoEvidenceDetectActive and not S.uvEvidenceFired then
            local map = S.Workspace:FindFirstChild("Map")
            local prints = map and map:FindFirstChild("Prints")
            if prints then checkUVInContainer(prints) end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(8)
        if S.autoEvidenceDetectActive and not S.uvEvidenceFired then checkUVInContainer(S.Workspace) end
    end
end)

S.uvLightToolsHooked = setmetatable({}, {__mode = "k"})
local function hookUVLightTool(t)
    if not t or S.uvLightToolsHooked[t] then return end
    if not t:IsA("Tool") or t.Name ~= "UV Light" then return end
    S.uvLightToolsHooked[t] = true
    pcall(function()
        t.Activated:Connect(function()
            task.wait(0.1)
            if S.autoEvidenceDetectActive and not S.uvEvidenceFired then
                local map = S.Workspace:FindFirstChild("Map")
                local prints = map and map:FindFirstChild("Prints")
                if prints then checkUVInContainer(prints) end
            end
        end)
    end)
end

task.spawn(function()
    local function checkContainer(root)
        if not root then return end
        for _, v in ipairs(root:GetChildren()) do
            if v:IsA("Tool") and v.Name == "UV Light" then hookUVLightTool(v) end
        end
        root.ChildAdded:Connect(function(v)
            if v:IsA("Tool") and v.Name == "UV Light" then task.wait(0.1); hookUVLightTool(v) end
        end)
    end
    local bp = S.LocalPlayer:WaitForChild("Backpack", 30)
    checkContainer(bp)
    if S.LocalPlayer.Character then checkContainer(S.LocalPlayer.Character) end
    S.LocalPlayer.CharacterAdded:Connect(function(c) task.wait(0.5); checkContainer(c) end)
end)

if S.UVPartRemote and S.UVPartRemote:IsA("RemoteEvent") then
    S.UVPartRemote.OnClientEvent:Connect(function(...) if S.autoEvidenceDetectActive then fireUVEvidence("UVPartInteraction") end end)
end

S.SPIRITBOX_QUESTION_TEXTS_NORM = {["where are you"]=true, ["are you close"]=true, ["are you friendly"]=true}
local function normalizeForQuestionCheck(s)
    if type(s) ~= "string" then return nil end
    local low = s:lower()
    low = low:gsub("^%s+", ""):gsub("%s+$", "")
    low = low:gsub("[%?%!%.%,;:]+$", "")
    low = low:gsub("^[%?%!%.%,;:]+", "")
    return low:gsub("%s+", " ")
end
local function isSpiritBoxQuestionText(txt)
    local norm = normalizeForQuestionCheck(txt)
    return norm ~= nil and S.SPIRITBOX_QUESTION_TEXTS_NORM[norm] == true
end

S.SPIRITBOX_IGNORE = {
    ["turn"]=true,["toggle"]=true,["on"]=true,["off"]=true,["enable"]=true,["disable"]=true,
    ["equip"]=true,["unequip"]=true,["ready"]=true,["activate"]=true,["deactivate"]=true,
    ["question"]=true,["ask"]=true,["open"]=true,["close"]=true,["start"]=true,["stop"]=true,["test"]=true,
    ["status"]=true,["status: ok"]=true,["ok"]=true,["rec"]=true,["loading"]=true,["error"]=true,
    ["warning"]=true,["camera"]=true,["connected"]=true,["disconnected"]=true,["online"]=true,["offline"]=true,
    ["standby"]=true,["ready to record"]=true,
}
S.SPIRIT_KEYWORDS = {
    ["death"]=true,["dead"]=true,["die"]=true,["dies"]=true,["dying"]=true,["died"]=true,
    ["kill"]=true,["kills"]=true,["killing"]=true,["killed"]=true,["murder"]=true,["murdered"]=true,
    ["run"]=true,["running"]=true,["ran"]=true,["runs"]=true,["hide"]=true,["hiding"]=true,["hides"]=true,
    ["breath"]=true,["breathe"]=true,["breathing"]=true,["breaths"]=true,
    ["help me"]=true,["help us"]=true,["save me"]=true,["save us"]=true,
    ["i see you"]=true,["see you"]=true,["stay away"]=true,["go away"]=true,
    ["let me out"]=true,["get out"]=true,["i am here"]=true,["im here"]=true,
    ["i am lost"]=true,["im lost"]=true,["you die"]=true,["i die"]=true,
    ["will die"]=true,["going to die"]=true,["you will die"]=true,["youre going to die"]=true,
    ["you killed"]=true,["i killed"]=true,["behind you"]=true,["behind"]=true,
    ["helpme"]=true,["helpus"]=true,["saveme"]=true,["saveus"]=true,
    ["iseeyou"]=true,["seeyou"]=true,["stayaway"]=true,["goaway"]=true,["letmeout"]=true,["getout"]=true,
    ["iamhere"]=true,["imhere"]=true,["iamlost"]=true,["imlost"]=true,["youdie"]=true,["idie"]=true,
    ["willdie"]=true,["goingtodie"]=true,["youwilldie"]=true,["youregoingtodie"]=true,
    ["youkilled"]=true,["ikilled"]=true,["behindyou"]=true,
    ["help"]=true,["save"]=true,["blood"]=true,["bloody"]=true,["afraid"]=true,["scared"]=true,["fear"]=true,
    ["yes"]=true,["no"]=true,["maybe"]=true,["never"]=true,["always"]=true,
    ["hello"]=true,["hi"]=true,["hey"]=true,["bye"]=true,["goodbye"]=true,
    ["leave"]=true,["leaving"]=true,["stay"]=true,["here"]=true,["there"]=true,["near"]=true,["close"]=true,
    ["old"]=true,["young"]=true,["child"]=true,["baby"]=true,
    ["male"]=true,["female"]=true,["man"]=true,["woman"]=true,["boy"]=true,["girl"]=true,
    ["alone"]=true,["cold"]=true,["hot"]=true,["dark"]=true,["light"]=true,
    ["door"]=true,["window"]=true,["basement"]=true,["attic"]=true,
    ["kitchen"]=true,["bedroom"]=true,["bathroom"]=true,["garage"]=true,["hall"]=true,
    ["why"]=true,["what"]=true,["where"]=true,["who"]=true,["how"]=true,
}

S.NOISE_PATH_FRAGMENTS = {"ToolBarGui", "ItemPreview", "ToolViewport", "ZoneBillboard", "SpawnPointBillboard"}
S.NOISE_NAME_EXACT = {"ButtonA", "ButtonB", "ButtonC", "RoomName"}
local function isNoiseSource(v)
    local directName = v.Name or ""
    for _, nm in ipairs(S.NOISE_NAME_EXACT) do if directName == nm then return true end end
    local p, depth = v, 0
    while p and depth < 12 do
        local n = p.Name or ""
        for _, frag in ipairs(S.NOISE_PATH_FRAGMENTS) do if n == frag or n:find(frag, 1, true) then return true end end
        p = p.Parent; depth = depth + 1
    end
    return false
end

local function extractStrings(v, depth, out)
    depth = depth or 0; out = out or {}
    if depth > 4 then return out end
    local t = type(v)
    if t == "string" then table.insert(out, v)
    elseif t == "table" then
        for k, vv in pairs(v) do
            extractStrings(vv, depth + 1, out)
            if type(k) == "string" then extractStrings(k, depth + 1, out) end
        end
    elseif typeof(v) == "Instance" then
        if v:IsA("StringValue") then table.insert(out, v.Value)
        elseif v:IsA("TextLabel") or v:IsA("TextButton") or v:IsA("TextBox") then table.insert(out, v.Text) end
    end
    return out
end

local function sanitizeSpiritString(s)
    if type(s) ~= "string" then return nil end
    s = s:gsub("^%s+", ""):gsub("%s+$", "")
    s = s:gsub("^[%p]+", ""):gsub("[%p]+$", "")
    s = s:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if #s < 2 then return nil end
    return s
end

local function testSpiritString(s)
    if type(s) ~= "string" then return false end
    local cleaned = sanitizeSpiritString(s)
    if not cleaned then return false end
    if #cleaned > 60 or cleaned:match("^[%d%.%s%-]+$") then return false end
    local low = cleaned:lower()
    if S.SPIRITBOX_IGNORE[low] then return false end
    if low:find("[%[%]{}<>@#%$%%%^&%*_=+|\\/]") then return false end
    if low:find("spiritbox") or low:find("spirit box") then return false end
    if S.SPIRIT_KEYWORDS[low] then return true end
    local nospace = low:gsub("%s+", "")
    if S.SPIRIT_KEYWORDS[nospace] then return true end
    local lettersOnly = low:gsub("[^%a]", "")
    if #lettersOnly >= 2 and #lettersOnly <= 20 and S.SPIRIT_KEYWORDS[lettersOnly] then return true end
    for kw in pairs(S.SPIRIT_KEYWORDS) do
        if #kw >= 4 and kw:find(" ", 1, true) and low:find(kw, 1, true) then return true end
    end
    return false
end

S.lastSpiritBoxEquippedTime = 0
local function isSpiritBoxEquippedByAnyone()
    local char = S.LocalPlayer.Character
    if char then
        for _, v in ipairs(char:GetChildren()) do
            if v:IsA("Tool") and (v.Name == "Spirit Box" or v.Name == "SpiritBox") then S.lastSpiritBoxEquippedTime = tick(); return true end
        end
    end
    for _, plr in ipairs(S.Players:GetPlayers()) do
        if plr ~= S.LocalPlayer then
            local c = plr.Character
            if c then
                for _, v in ipairs(c:GetChildren()) do
                    if v:IsA("Tool") and (v.Name == "Spirit Box" or v.Name == "SpiritBox") then S.lastSpiritBoxEquippedTime = tick(); return true end
                end
            end
        end
    end
    return false
end

S.SPIRITBOX_GRACE_PERIOD = 5
local function isSpiritBoxActive()
    if isSpiritBoxEquippedByAnyone() then return true end
    if S.lastSpiritBoxEquippedTime > 0 and (tick() - S.lastSpiritBoxEquippedTime) < S.SPIRITBOX_GRACE_PERIOD then return true end
    return false
end

S.SOURCE_HINTS = {"spiritbox", "spirit_box", "spiritboxui",
    "spiritresponse", "spirit_response", "spiritvoice", "spirit_voice",
    "ghostresponse", "ghost_response", "ghosttext", "ghost_text",
    "responsetext", "response_text"}

local function sourceMatches(v)
    local p, depth = v, 0
    while p and depth < 6 do
        local n = (p.Name or ""):lower()
        for _, kw in ipairs(S.SOURCE_HINTS) do if n == kw or n:find(kw, 1, true) then return true end end
        p = p.Parent; depth = depth + 1
    end
    return false
end

local function handleSpiritBoxEvent(sourceName, ...)
    if not S.autoEvidenceDetectActive then return end
    if not isSpiritBoxActive() then return end
    local args = {...}
    local allStrings = {}
    for _, a in ipairs(args) do extractStrings(a, 0, allStrings) end
    for _, s in ipairs(allStrings) do
        if isSpiritBoxQuestionText(s) then return end
        if testSpiritString(s) then addDetectedEvidence("Spirit Box"); return end
    end
end

S.hookedSpiritSounds = setmetatable({}, {__mode = "k"})
S.SPIRIT_RESPONSE_WHITELIST = {
    "ghosttalk", "ghost_talk", "ghost talk", "ghostvoice", "ghost_voice", "ghost voice",
    "ghostresponse", "ghost_response", "ghost response", "spiritvoice", "spirit_voice", "spirit voice",
    "spiritresponse", "spirit_response", "spirit response", "spiritanswer", "spirit_answer", "spirit answer",
}
local function isGhostResponseSound(s)
    if not s or not s:IsA("Sound") then return false end
    local n = (s.Name or ""):lower()
    for _, hint in ipairs(S.SPIRIT_RESPONSE_WHITELIST) do if n:find(hint, 1, true) then return true end end
    return false
end

S.SPIRIT_TOOL_SFX_EXCLUDE = {"interactsfx","interact_sfx","interact","static","click","press","tap",
    "turnon","turn_on","turnoff","turn_off","turn on","turn off","activate","deactivate","equip","unequip",
    "toggle","switch","power","startup","shutdown","beep","close","near","far","nexttoyou","rightbyou","behindyou","on","off"}
local function isExcludedToolSFX(name)
    if type(name) ~= "string" or #name == 0 then return false end
    local n = name:lower()
    for _, ex in ipairs(S.SPIRIT_TOOL_SFX_EXCLUDE) do if n == ex then return true end end
    return false
end

local function fireSpiritBoxFromSound(s)
    if not S.autoEvidenceDetectActive then return end
    if not isSpiritBoxActive() then return end
    if not isGhostResponseSound(s) then return end
    if isExcludedToolSFX(s.Name) then return end
    addDetectedEvidence("Spirit Box")
end

local function hookSpiritSound(s)
    if not s or not s:IsA("Sound") or S.hookedSpiritSounds[s] then return end
    S.hookedSpiritSounds[s] = true
    pcall(function() s:GetPropertyChangedSignal("Playing"):Connect(function() if s.Playing then fireSpiritBoxFromSound(s) end end) end)
    pcall(function() s.Played:Connect(function() fireSpiritBoxFromSound(s) end) end)
end

local function scanSpiritSounds(root)
    if not root then return end
    for _, d in ipairs(root:GetDescendants()) do if d:IsA("Sound") then hookSpiritSound(d) end end
    root.DescendantAdded:Connect(function(d) if d:IsA("Sound") then hookSpiritSound(d) end end)
end

task.spawn(function()
    local map = S.Workspace:WaitForChild("Map", 30)
    if not map then return end
    local items = map:FindFirstChild("Items")
    if items then
        local sb = items:FindFirstChild("Spirit Box") or items:FindFirstChild("SpiritBox")
        if sb then scanSpiritSounds(sb) end
    end
end)

local function scanPlayerForSpiritBox(plr)
    if not plr then return end
    local function scanChar(ch)
        if not ch then return end
        for _, t in ipairs(ch:GetChildren()) do
            if t:IsA("Tool") and (t.Name == "Spirit Box" or t.Name == "SpiritBox") then scanSpiritSounds(t) end
        end
        ch.ChildAdded:Connect(function(t)
            task.wait(0.1)
            if t:IsA("Tool") and (t.Name == "Spirit Box" or t.Name == "SpiritBox") then scanSpiritSounds(t) end
        end)
    end
    if plr.Character then scanChar(plr.Character) end
    plr.CharacterAdded:Connect(function(ch) task.wait(1); scanChar(ch) end)
end

for _, plr in ipairs(S.Players:GetPlayers()) do scanPlayerForSpiritBox(plr) end
S.Players.PlayerAdded:Connect(scanPlayerForSpiritBox)

task.spawn(function()
    while true do
        task.wait(3)
        for _, plr in ipairs(S.Players:GetPlayers()) do
            local bp = plr:FindFirstChild("Backpack")
            if bp then
                for _, t in ipairs(bp:GetChildren()) do
                    if t:IsA("Tool") and (t.Name == "Spirit Box" or t.Name == "SpiritBox") then
                        if not S.hookedSpiritSounds[t] then
                            for _, d in ipairs(t:GetDescendants()) do if d:IsA("Sound") then hookSpiritSound(d) end end
                            S.hookedSpiritSounds[t] = true
                        end
                    end
                end
            end
        end
    end
end)

S.hookedButtons = setmetatable({}, {__mode = "k"})
local function hookSpiritBoxButton(btn)
    if not btn or S.hookedButtons[btn] then return end
    if not btn:IsA("TextButton") and not btn:IsA("ImageButton") then return end
    S.hookedButtons[btn] = true
end

task.spawn(function()
    local map = S.Workspace:WaitForChild("Map", 30)
    if not map then return end
    local items = map:FindFirstChild("Items")
    if items then
        local sb = items:FindFirstChild("Spirit Box") or items:FindFirstChild("SpiritBox")
        if sb then
            for _, d in ipairs(sb:GetDescendants()) do
                if d:IsA("TextButton") or d:IsA("ImageButton") then hookSpiritBoxButton(d) end
            end
            sb.DescendantAdded:Connect(function(d)
                task.wait(0.05)
                if d:IsA("TextButton") or d:IsA("ImageButton") then hookSpiritBoxButton(d) end
            end)
        end
    end
end)

task.spawn(function()
    local board = S.Workspace:WaitForChild("Spirit Board", 20)
    if not board then return end
    local uiQuestion = board:FindFirstChild("UIQuestion")
    if uiQuestion and uiQuestion:IsA("RemoteEvent") and not S.hookedRemotes[uiQuestion] then
        S.hookedRemotes[uiQuestion] = true
        uiQuestion.OnClientEvent:Connect(function(...) handleSpiritBoxEvent("SpiritBoard:UIQuestion", ...) end)
    end
    local activated = board:FindFirstChild("ActivatedStateChanged")
    if activated and activated:IsA("RemoteEvent") and not S.hookedRemotes[activated] then
        S.hookedRemotes[activated] = true
        activated.OnClientEvent:Connect(function(...) handleSpiritBoxEvent("SpiritBoard:ActivatedStateChanged", ...) end)
    end
end)

S.watchedFloatingTexts = setmetatable({}, {__mode = "k"})
local function isFloatingText3D(v)
    local p = v; local hasGui = false
    while p do
        if p:IsA("PlayerGui") then return false end
        if p:IsA("BillboardGui") or p:IsA("SurfaceGui") then hasGui = true end
        if p == S.Workspace then return hasGui end
        p = p.Parent
    end
    return false
end

local function watchFloatingText(v)
    if not v or S.watchedFloatingTexts[v] then return end
    if not v:IsA("TextLabel") and not v:IsA("TextButton") and not v:IsA("TextBox") then return end
    S.watchedFloatingTexts[v] = true
    local function checkText(txt)
        if type(txt) ~= "string" or #txt == 0 then return end
        if isNoiseSource(v) or isSpiritBoxQuestionText(txt) then return end
        local cleaned = sanitizeSpiritString(txt)
        if not cleaned or not testSpiritString(cleaned) then return end
        if isFloatingText3D(v) or sourceMatches(v) then handleSpiritBoxEvent("Text:" .. v.Name, txt) end
    end
    if v.Text and #v.Text > 0 then pcall(checkText, v.Text) end
    task.spawn(function() task.wait(0.4); if v.Parent and v.Text and #v.Text > 0 then pcall(checkText, v.Text) end end)
    pcall(function() v:GetPropertyChangedSignal("Text"):Connect(function() checkText(v.Text) end) end)
end

S.scannedRoots = setmetatable({}, {__mode = "k"})
local function scanAllTexts(root)
    if not root then return end
    for _, v in ipairs(root:GetDescendants()) do
        if v:IsA("TextLabel") or v:IsA("TextButton") or v:IsA("TextBox") then watchFloatingText(v) end
    end
    if not S.scannedRoots[root] then
        S.scannedRoots[root] = true
        pcall(function()
            root.DescendantAdded:Connect(function(d)
                task.wait(0.1)
                if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then watchFloatingText(d) end
            end)
        end)
    end
end

task.spawn(function()
    scanAllTexts(S.Workspace)
    local pg = S.LocalPlayer:WaitForChild("PlayerGui", 15)
    if pg then scanAllTexts(pg) end
end)

if S.TypewriteRemote and S.TypewriteRemote:IsA("RemoteEvent") and not S.hookedRemotes[S.TypewriteRemote] then
    S.hookedRemotes[S.TypewriteRemote] = true
    S.TypewriteRemote.OnClientEvent:Connect(function(...) handleSpiritBoxEvent("Typewrite", ...) end)
end
if S.PrintOnClientRemote and S.PrintOnClientRemote:IsA("RemoteEvent") and not S.hookedRemotes[S.PrintOnClientRemote] then
    S.hookedRemotes[S.PrintOnClientRemote] = true
    S.PrintOnClientRemote.OnClientEvent:Connect(function(...) handleSpiritBoxEvent("PrintOnClient", ...) end)
end
if S.PrintStringOnClientRemote and S.PrintStringOnClientRemote:IsA("RemoteEvent") and not S.hookedRemotes[S.PrintStringOnClientRemote] then
    S.hookedRemotes[S.PrintStringOnClientRemote] = true
    S.PrintStringOnClientRemote.OnClientEvent:Connect(function(...) handleSpiritBoxEvent("PrintStringOnClient", ...) end)
end

task.spawn(function()
    if not S.Remotes then return end
    local HINT_NAMES = {"ghostresponse","spiritresponse","spirittext","ghosttext","responsetext","spiritvoice"}
    local function tryHook(r)
        if not r or not r:IsA("RemoteEvent") or S.hookedRemotes[r] then return end
        local n = r.Name:lower()
        for _, hint in ipairs(HINT_NAMES) do
            if n == hint then
                S.hookedRemotes[r] = true
                r.OnClientEvent:Connect(function(...) handleSpiritBoxEvent("Remote:" .. r.Name, ...) end)
                return
            end
        end
    end
    for _, r in ipairs(S.Remotes:GetChildren()) do tryHook(r) end
    S.Remotes.ChildAdded:Connect(function(r) task.wait(0.05); tryHook(r) end)
end)

local function isSpiritBoxTool(t)
    if not t or not t:IsA("Tool") then return false end
    local n = t.Name:lower()
    return n == "spirit box" or n == "spiritbox"
end

local function hookSpiritBoxTool(t)
    if not t or S.hookedTools[t] then return end
    S.hookedTools[t] = true
    for _, v in ipairs(t:GetDescendants()) do
        if v:IsA("RemoteEvent") then
            if not S.hookedRemotes[v] then
                S.hookedRemotes[v] = true
                v.OnClientEvent:Connect(function(...) handleSpiritBoxEvent("Tool:" .. v.Name, ...) end)
            end
        elseif v:IsA("Sound") then
            hookSpiritSound(v)
        end
    end
end

task.spawn(function()
    while true do
        task.wait(2)
        local map = S.Workspace:FindFirstChild("Map")
        if map then
            local items = map:FindFirstChild("Items")
            if items then for _, v in ipairs(items:GetDescendants()) do if isSpiritBoxTool(v) then hookSpiritBoxTool(v) end end end
        end
        for _, plr in ipairs(S.Players:GetPlayers()) do
            local bp = plr:FindFirstChild("Backpack")
            if bp then for _, v in ipairs(bp:GetChildren()) do if isSpiritBoxTool(v) then hookSpiritBoxTool(v) end end end
            local ch = plr.Character
            if ch then for _, v in ipairs(ch:GetChildren()) do if isSpiritBoxTool(v) then hookSpiritBoxTool(v) end end end
        end
    end
end)

local function hookBoolValue(bv, evidence)
    if not bv or not bv:IsA("BoolValue") or S.hookedValueObjects[bv] then return end
    S.hookedValueObjects[bv] = true
    if bv.Value then addDetectedEvidence(evidence) end
    bv:GetPropertyChangedSignal("Value"):Connect(function() if bv.Value then addDetectedEvidence(evidence) end end)
end

local function hookNumberValue(nv, callback)
    if not nv or not nv:IsA("NumberValue") or S.hookedValueObjects[nv] then return end
    S.hookedValueObjects[nv] = true
    nv:GetPropertyChangedSignal("Value"):Connect(function() callback(nv.Value) end)
end

local function hookEMF(t)
    if not t or S.hookedTools[t] then return end
    S.hookedTools[t] = true
    for _, v in ipairs(t:GetDescendants()) do
        if v:IsA("BoolValue") then
            local n = v.Name:lower()
            if n:find("levelfive") or n:find("level5") or n:find("level_five") or n:find("emf5") then hookBoolValue(v, "EMF Level 5") end
        elseif v:IsA("NumberValue") then
            local n = v.Name:lower()
            if n:find("level") or n:find("emf") then
                hookNumberValue(v, function(val) if typeof(val) == "number" and val >= 5 then addDetectedEvidence("EMF Level 5") end end)
            end
        end
    end
    pcall(function()
        t:GetAttributeChangedSignal("RecentlyLevelFive"):Connect(function()
            if t:GetAttribute("RecentlyLevelFive") == true then addDetectedEvidence("EMF Level 5") end
        end)
    end)
end

-- [PATCH 1] hookThermometer capture value
local function hookThermometer(t)
    if not t or S.hookedTools[t] then return end
    S.hookedTools[t] = true
    for _, v in ipairs(t:GetDescendants()) do
        if v:IsA("BoolValue") and v.Name:lower():find("freez") then
            hookBoolValue(v, "Freezing Temperatures")
        elseif v:IsA("NumberValue") and (v.Name:lower():find("temp") or v.Name:lower():find("freez")) then
            S.thermometerValueObj = v
            local function capture()
                if typeof(v.Value) ~= "number" then return end
                S.thermometerReading = v.Value
                S.thermometerTick = tick()
                refreshAutoStatusUI(true)
            end
            capture()
            v:GetPropertyChangedSignal("Value"):Connect(capture)
        end
    end
end

local function hookBook(t)
    if not t or S.hookedTools[t] then return end
    S.hookedTools[t] = true
    for _, v in ipairs(t:GetDescendants()) do
        if v:IsA("BoolValue") and v.Name:lower():find("writ") then hookBoolValue(v, "Ghost Writing") end
    end
    pcall(function()
        t:GetAttributeChangedSignal("Written"):Connect(function()
            if t:GetAttribute("Written") == true then addDetectedEvidence("Ghost Writing") end
        end)
    end)
end

local function hookUVLight(t)
    if not t or S.hookedTools[t] then return end
    S.hookedTools[t] = true
end

S.sniffed = setmetatable({}, {__mode = "k"})
local function sniffInstance(v)
    if not v or S.sniffed[v] then return end
    if v:IsA("BoolValue") then
        if S.hookedValueObjects[v] then S.sniffed[v] = true; return end
        S.sniffed[v] = true; S.hookedValueObjects[v] = true
        local function check()
            if v.Value then
                local ev = detectEvidenceFromString(v.Name)
                if not ev and v.Parent then ev = detectEvidenceFromString(v.Parent.Name) end
                if ev then addDetectedEvidence(ev) end
            end
        end
        if v.Value then check() end
        v:GetPropertyChangedSignal("Value"):Connect(check)
    elseif v:IsA("StringValue") then
        if S.hookedValueObjects[v] then S.sniffed[v] = true; return end
        S.sniffed[v] = true; S.hookedValueObjects[v] = true
        local function check()
            local ev = detectEvidenceFromString(v.Value) or detectEvidenceFromString(v.Name)
            if ev then addDetectedEvidence(ev) end
        end
        if v.Value ~= "" then check() end
        v:GetPropertyChangedSignal("Value"):Connect(check)
    elseif v:IsA("NumberValue") then
        if S.hookedValueObjects[v] then S.sniffed[v] = true; return end
        S.sniffed[v] = true; S.hookedValueObjects[v] = true
        v:GetPropertyChangedSignal("Value"):Connect(function()
            if not S.autoEvidenceDetectActive then return end
            local n, val = v.Name:lower(), v.Value
            if typeof(val) ~= "number" then return end
            if (n:find("level") or n:find("emf")) and val >= 5 then addDetectedEvidence("EMF Level 5") end
        end)
    else
        local ok, attrs = pcall(function() return v:GetAttributes() end)
        if not ok or not attrs then return end
        local hasRelevant = false
        for name, val in pairs(attrs) do
            if detectEvidenceFromString(name) then hasRelevant = true; break end
            if type(val) == "string" and detectEvidenceFromString(val) then hasRelevant = true; break end
        end
        if not hasRelevant then return end
        S.sniffed[v] = true
        v.AttributeChanged:Connect(function(name)
            if not S.autoEvidenceDetectActive then return end
            local val = v:GetAttribute(name)
            local ev = detectEvidenceFromString(name)
            if ev and (val == true or (type(val) == "number" and val > 0)) then addDetectedEvidence(ev) end
        end)
    end
end

local function sniffContainer(root, maxDepth)
    if not root then return end
    maxDepth = maxDepth or 3
    local function walk(inst, depth)
        if depth > maxDepth then return end
        sniffInstance(inst)
        for _, c in ipairs(inst:GetChildren()) do walk(c, depth + 1) end
    end
    pcall(walk, root, 0)
end

do
    sniffContainer(S.LocalPlayer:FindFirstChild("Backpack"), 3)
    if S.LocalPlayer.Character then sniffContainer(S.LocalPlayer.Character, 3) end
    local map = S.Workspace:FindFirstChild("Map")
    if map then
        local items = map:FindFirstChild("Items")
        if items then sniffContainer(items, 3) end
        local zones = map:FindFirstChild("Zones")
        if zones then sniffContainer(zones, 3) end
    end
end

local function hookToolByName(t)
    if not t or S.hookedTools[t] then return end
    local n = t.Name
    if n == "EMF Reader" or n == "EMF" then hookEMF(t)
    elseif n == "Thermometer" or n == "Temperature Meter" then hookThermometer(t)
    elseif n == "Ghost Writing Book" or n == "Writing Book" then hookBook(t)
    elseif isSpiritBoxTool(t) then hookSpiritBoxTool(t)
    elseif n == "UV Light" then hookUVLight(t); hookUVLightTool(t) end
    sniffInstance(t)
end

task.spawn(function()
    local map = S.Workspace:WaitForChild("Map", 30)
    if not map then return end
    local items = map:WaitForChild("Items", 30)
    if not items then return end
    for _, v in ipairs(items:GetChildren()) do if v:IsA("Tool") then hookToolByName(v) end end
    items.ChildAdded:Connect(function(v) if v:IsA("Tool") then task.wait(0.05); hookToolByName(v) end end)
end)

task.spawn(function()
    local bp = S.LocalPlayer:WaitForChild("Backpack", 30)
    if bp then
        for _, v in ipairs(bp:GetChildren()) do if v:IsA("Tool") then hookToolByName(v) end end
        bp.ChildAdded:Connect(function(v) if v:IsA("Tool") then task.wait(0.05); hookToolByName(v) end end)
    end
end)

S.LocalPlayer.CharacterAdded:Connect(function(c)
    task.wait(2)
    for _, v in ipairs(c:GetChildren()) do if v:IsA("Tool") then hookToolByName(v) end end
    sniffContainer(c, 3)
end)

S.promptCache = setmetatable({}, {__mode = "k"})
local function applyInstantInteract(p)
    if not p:IsA("ProximityPrompt") or S.promptCache[p] then return end
    S.promptCache[p] = p.HoldDuration
    if p.HoldDuration > 0 then p.HoldDuration = 0 end
end

local function restoreInstantInteract()
    for p, origHold in pairs(S.promptCache) do
        if p.Parent then pcall(function() p.HoldDuration = origHold end) end
    end
    S.promptCache = setmetatable({}, {__mode = "k"})
end

S.PromptConn = nil
local function enablePromptWatcher()
    if S.PromptConn then return end
    S.PromptConn = S.Workspace.DescendantAdded:Connect(function(d) if d:IsA("ProximityPrompt") then applyInstantInteract(d) end end)
end
local function disablePromptWatcher()
    if S.PromptConn then S.PromptConn:Disconnect(); S.PromptConn = nil end
end

-- ============================================================
-- INFINITE STAMINA + SPRINT BOOST v6.5
-- ============================================================
S.StaminaNumberValues, S.StaminaAttrTargets = {}, {}
S.LastStaminaScan = 0
S.LastForceStamina = 0
S.LastRemoteRetry = 0
S.ASK_STAMINA_MAX = 100
S.StaminaRemotes = {Drain = nil, ChangeDuration = nil, Ask = nil, SprintState = nil}

local function forceStamina()
    for nv, maxVal in pairs(S.StaminaNumberValues) do
        if nv.Parent then
            if nv:IsA("NumberValue") or nv:IsA("IntValue") then
                local cur = nv.Value
                if cur > maxVal then S.StaminaNumberValues[nv] = cur
                elseif cur < maxVal then nv.Value = maxVal end
            end
        end
    end
    for _, t in ipairs(S.StaminaAttrTargets) do
        local cur = t.inst:GetAttribute(t.name)
        if type(cur) == "number" then
            if cur > t.max then t.max = cur
            elseif cur < t.max then pcall(function() t.inst:SetAttribute(t.name, t.max) end) end
        end
    end
end

local function isStaminaName(name)
    local n = (name or ""):lower()
    return n:find("stam") or n:find("sprint") or n:find("energybar")
        or n:find("energy_bar") or n:find("exhaust") or n:find("endurance") or n:find("fatigue")
end

local function resolveStaminaRemotes()
    S.StaminaRemotes.Drain = nil; S.StaminaRemotes.ChangeDuration = nil; S.StaminaRemotes.Ask = nil; S.StaminaRemotes.SprintState = nil
    local function try(container)
        if not container then return end
        for _, c in ipairs(container:GetChildren()) do
            local n = c.Name
            if n == "DrainSprintStamina" and c:IsA("RemoteEvent") then S.StaminaRemotes.Drain = c
            elseif n == "ChangeStaminaDuration" and c:IsA("RemoteEvent") then S.StaminaRemotes.ChangeDuration = c
            elseif n == "AskClientStamina" and c:IsA("RemoteFunction") then S.StaminaRemotes.Ask = c
            elseif n == "SprintState" and c:IsA("RemoteEvent") then S.StaminaRemotes.SprintState = c end
        end
    end
    local rs = S.ReplicatedStorage
    try(rs); try(rs:FindFirstChild("Remotes")); try(rs:FindFirstChild("Bindables"))
    try(rs:FindFirstChild("SharedRemotes")); try(rs:FindFirstChild("StaminaRemotes"))
    if not (S.StaminaRemotes.Drain and S.StaminaRemotes.Ask) then
        for _, c in ipairs(rs:GetDescendants()) do
            if c.Name == "DrainSprintStamina" and c:IsA("RemoteEvent") and not S.StaminaRemotes.Drain then S.StaminaRemotes.Drain = c
            elseif c.Name == "AskClientStamina" and c:IsA("RemoteFunction") and not S.StaminaRemotes.Ask then S.StaminaRemotes.Ask = c
            elseif c.Name == "ChangeStaminaDuration" and c:IsA("RemoteEvent") and not S.StaminaRemotes.ChangeDuration then S.StaminaRemotes.ChangeDuration = c
            elseif c.Name == "SprintState" and c:IsA("RemoteEvent") and not S.StaminaRemotes.SprintState then S.StaminaRemotes.SprintState = c end
        end
    end
end

local function installAskStaminaHook()
    local rf = S.StaminaRemotes.Ask
    if not rf or not rf:IsA("RemoteFunction") then return end
    pcall(function()
        rf.OnClientInvoke = function(...)
            if S.infiniteStaminaEnabled then return S.ASK_STAMINA_MAX end
            return nil
        end
    end)
end

S.drainHookConn = nil
S.durationHookConn = nil
local function installDrainHooks()
    if S.drainHookConn then pcall(function() S.drainHookConn:Disconnect() end); S.drainHookConn = nil end
    if S.durationHookConn then pcall(function() S.durationHookConn:Disconnect() end); S.durationHookConn = nil end
    local drain = S.StaminaRemotes.Drain
    if drain and drain:IsA("RemoteEvent") then
        S.drainHookConn = drain.OnClientEvent:Connect(function(...) if S.infiniteStaminaEnabled then return end; pcall(forceStamina) end)
    end
    local cd = S.StaminaRemotes.ChangeDuration
    if cd and cd:IsA("RemoteEvent") then
        S.durationHookConn = cd.OnClientEvent:Connect(function(...) if S.infiniteStaminaEnabled then return end end)
    end
end

local function scanStaminaAll()
    local roots = {S.LocalPlayer.Character, S.LocalPlayer}
    for _, root in ipairs(roots) do
        if root then
            for _, v in ipairs(root:GetDescendants()) do
                if (v:IsA("NumberValue") or v:IsA("IntValue")) and isStaminaName(v.Name) then
                    if not S.StaminaNumberValues[v] or v.Value > S.StaminaNumberValues[v] then S.StaminaNumberValues[v] = v.Value end
                end
            end
        end
    end
    local maxSeen = 0
    for nv, mx in pairs(S.StaminaNumberValues) do if nv.Parent and mx > maxSeen then maxSeen = mx end end
    if maxSeen > S.ASK_STAMINA_MAX then S.ASK_STAMINA_MAX = maxSeen end
    for nv in pairs(S.StaminaNumberValues) do if not nv.Parent then S.StaminaNumberValues[nv] = nil end end
    local attrTargets = {S.LocalPlayer}
    if S.LocalPlayer.Character then
        table.insert(attrTargets, S.LocalPlayer.Character)
        local hum = S.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then table.insert(attrTargets, hum) end
    end
    local bp = S.LocalPlayer:FindFirstChild("Backpack")
    if bp then table.insert(attrTargets, bp) end
    for _, inst in ipairs(attrTargets) do
        local ok, attrs = pcall(function() return inst:GetAttributes() end)
        if ok and attrs then
            for name, val in pairs(attrs) do
                if type(val) == "number" and isStaminaName(name) then
                    local found = false
                    for _, t in ipairs(S.StaminaAttrTargets) do
                        if t.inst == inst and t.name == name then
                            if val > t.max then t.max = val end
                            found = true; break
                        end
                    end
                    if not found then table.insert(S.StaminaAttrTargets, {inst = inst, name = name, max = val}) end
                end
            end
        end
    end
end

S.MobileSprintButton = nil
S.mobileSprintButtonHeld = false
S.SPRINT_NAME_HINTS = {"sprintbutton", "sprint", "runbutton", "run_button", "dash", "boost"}
local function nameMatchesSprint(n)
    if type(n) ~= "string" or #n == 0 then return false end
    local low = n:lower()
    for _, hint in ipairs(S.SPRINT_NAME_HINTS) do if low == hint or low:find(hint, 1, true) then return true end end
    return false
end

local function hookMobileButton(btn)
    if not btn then return end
    pcall(function() btn.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.Touch then S.mobileSprintButtonHeld = true; S.staminaState.mobileHeld = true end end) end)
    pcall(function() btn.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.Touch then S.mobileSprintButtonHeld = false; S.staminaState.mobileHeld = false end end) end)
    pcall(function() btn.MouseButton1Down:Connect(function() S.mobileSprintButtonHeld = true; S.staminaState.mobileHeld = true end) end)
    pcall(function() btn.MouseButton1Up:Connect(function() S.mobileSprintButtonHeld = false; S.staminaState.mobileHeld = false end) end)
end

local function tryHookCandidate(d)
    if not d or not d.Name then return end
    if S.MobileSprintButton and S.MobileSprintButton.Parent then return end
    if not nameMatchesSprint(d.Name) then return end
    if not (d:IsA("TextButton") or d:IsA("ImageButton") or d:IsA("Frame") or d:IsA("ImageLabel")) then return end
    if d.AbsolutePosition == nil or d.AbsoluteSize == nil then return end
    S.MobileSprintButton = d; hookMobileButton(d)
end

local function scanForSprintButtonIn(root)
    if not root then return end
    for _, d in ipairs(root:GetDescendants()) do
        if S.MobileSprintButton and S.MobileSprintButton.Parent then return end
        tryHookCandidate(d)
    end
end

local function findMobileSprintButton()
    if S.MobileSprintButton and S.MobileSprintButton.Parent then return end
    S.MobileSprintButton = nil
    local pg = S.LocalPlayer:FindFirstChild("PlayerGui")
    if pg then scanForSprintButtonIn(pg) end
    if S.MobileSprintButton and S.MobileSprintButton.Parent then return end
    pcall(function() scanForSprintButtonIn(game:GetService("CoreGui")) end)
end

local function hookStaminaController()
    if S.staminaState.hooked then
        if S.staminaState.ctrl then S._staminaCtrl = S.staminaState.ctrl end
        return true
    end
    local rm = S.ReplicatedStorage:FindFirstChild("ReplicatedModules")
    if not rm then return false end
    local mod = rm:FindFirstChild("StaminaController")
    if not mod then return false end
    local ok, klass = pcall(require, mod)
    if not ok or type(klass) ~= "table" then return false end
    local origNew = klass.new
    if type(origNew) == "function" then
        klass.new = function(...)
            local obj = origNew(...)
            S.staminaState.ctrl = obj
            S._staminaCtrl = obj
            return obj
        end
    end
    local origUpdate = klass.Update
    if type(origUpdate) ~= "function" then return false end
    klass.Update = function(self, args)
        S.staminaState.ctrl = self
        S._staminaCtrl = self
        if S.staminaState.enabled then
            if type(args) ~= "table" then args = {} end
            args.BypassLimits = true
            if S.UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
               or S.UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
               or S.staminaState.mobileHeld then
                args.WantsSprint = true
                args.PhysicallySprinting = true
            end
        end
        return origUpdate(self, args)
    end
    S.staminaState.hooked = true
    return true
end

local function checkSprintState()
    local char = S.LocalPlayer.Character
    if char then
        local attr = char:GetAttribute("Sprinting") or char:GetAttribute("IsSprinting") or char:GetAttribute("Sprint") or char:GetAttribute("Running")
        if attr == true then return true end
        for _, v in ipairs(char:GetChildren()) do
            local n = v.Name:lower()
            if v:IsA("BoolValue") and (n:find("sprint") or n:find("run")) and v.Value then return true end
            if v:IsA("IntValue") and (n:find("sprint") or n:find("run")) and v.Value > 0 then return true end
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            local hattr = hum:GetAttribute("Sprinting") or hum:GetAttribute("IsSprinting")
            if hattr == true then return true end
        end
    end
    local lattr = S.LocalPlayer:GetAttribute("Sprinting") or S.LocalPlayer:GetAttribute("IsSprinting")
    if lattr == true then return true end
    return false
end

S.cachedTouchCheck = false
S.cachedTouchTick = 0
local function isSprintInput()
    local ctrl = S.staminaState.ctrl or S._staminaCtrl
    if ctrl then
        local ok, spr = pcall(function() return ctrl:IsSprinting() end)
        if ok and spr then return true end
    end
    if checkSprintState() then return true end
    if S.UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then return true end
    if S.UserInputService:IsKeyDown(Enum.KeyCode.RightShift) then return true end
    if S.staminaState.mobileHeld then return true end
    if S.UserInputService.TouchEnabled then
        if S.mobileSprintButtonHeld then return true end
        if not S.MobileSprintButton then
            local now = tick()
            if now - S.cachedTouchTick > 0.15 then
                S.cachedTouchTick = now
                local ok, touches = pcall(function() return S.UserInputService:GetTouches() end)
                S.cachedTouchCheck = (ok and touches and #touches > 0) or false
            end
            if S.cachedTouchCheck then return true end
        end
    end
    return false
end

local function getSprintTarget()
    local baseWS = S.customWalkSpeedEnabled and S.targetWalkSpeed or S.originalWalkSpeed
    if baseWS then
        local base = baseWS * 1.5
        if not S.customWalkSpeedEnabled and S.capturedSprintSpeed and S.originalWalkSpeed
           and S.capturedSprintSpeed > S.originalWalkSpeed + 0.5
           and S.capturedSprintSpeed < S.originalWalkSpeed * 2.0
           and S.capturedSprintSpeed > base then
            base = S.capturedSprintSpeed
        end
        return base
    end
    return 9.75
end

S.sprintStateConn = nil
local function installSprintStateHook()
    if S.sprintStateConn then pcall(function() S.sprintStateConn:Disconnect() end); S.sprintStateConn = nil end
    local sr = S.StaminaRemotes.SprintState
    if not sr or not sr:IsA("RemoteEvent") then return end
    S.sprintStateConn = sr.OnClientEvent:Connect(function(state)
        if typeof(state) == "boolean" then
            S.mobileSprintButtonHeld = state
            S.staminaState.mobileHeld = state
        end
    end)
end

task.spawn(function()
    while true do
        if S.infiniteStaminaEnabled then
            local now = tick()
            if now - S.LastStaminaScan > 3 then S.LastStaminaScan = now; pcall(scanStaminaAll) end
            if now - S.LastForceStamina > 0.3 then S.LastForceStamina = now; pcall(forceStamina) end
            if (not S.StaminaRemotes.Ask or not S.StaminaRemotes.Drain) and (now - S.LastRemoteRetry > 5) then
                S.LastRemoteRetry = now
                resolveStaminaRemotes(); installAskStaminaHook(); installDrainHooks(); installSprintStateHook()
            end
        end
        task.wait(0.15)
    end
end)

task.spawn(function()
    if S.UserInputService.TouchEnabled then pcall(findMobileSprintButton) end
    while true do
        task.wait(5)
        if S.UserInputService.TouchEnabled and not (S.MobileSprintButton and S.MobileSprintButton.Parent) then pcall(findMobileSprintButton) end
    end
end)

task.spawn(function()
    local pg = S.LocalPlayer:WaitForChild("PlayerGui", 30)
    if pg then
        pg.DescendantAdded:Connect(function(d)
            if S.MobileSprintButton and S.MobileSprintButton.Parent then return end
            task.wait(0.1); tryHookCandidate(d)
        end)
    end
end)

task.spawn(function()
    pcall(function()
        local cg = game:GetService("CoreGui")
        cg.DescendantAdded:Connect(function(d)
            if S.MobileSprintButton and S.MobileSprintButton.Parent then return end
            task.wait(0.1); tryHookCandidate(d)
        end)
    end)
end)

resolveStaminaRemotes(); installAskStaminaHook(); installDrainHooks(); installSprintStateHook()

task.spawn(function()
    while true do
        if hookStaminaController() then break end
        task.wait(0.5)
    end
end)

local function hookSprintGuiValue(v)
    if not v or S.sprintGuiHooked[v] then return end
    if not (v:IsA("BoolValue") or v:IsA("IntValue") or v:IsA("NumberValue")) then return end
    local n = v.Name:lower()
    if not n:find("sprint") and not n:find("run") then return end
    S.sprintGuiHooked[v] = true
    local function update()
        local val
        if v:IsA("BoolValue") then val = v.Value else val = (v.Value > 0) end
        S.mobileSprintButtonHeld = val
        S.staminaState.mobileHeld = val
    end
    update()
    v:GetPropertyChangedSignal("Value"):Connect(update)
end
task.spawn(function()
    local pg = S.LocalPlayer:WaitForChild("PlayerGui", 15)
    if pg then
        for _, d in ipairs(pg:GetDescendants()) do hookSprintGuiValue(d) end
        pg.DescendantAdded:Connect(function(d) task.wait(0.1); hookSprintGuiValue(d) end)
    end
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        local hum = S.LocalPlayer.Character and S.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum and S.originalWalkSpeed and not S.customWalkSpeedEnabled then
            local ws = hum.WalkSpeed
            if ws > S.originalWalkSpeed + 0.5 and ws < S.originalWalkSpeed * 2.0
               and (not S.capturedSprintSpeed or ws > S.capturedSprintSpeed) then S.capturedSprintSpeed = ws end
        end
    end
end)

S.WalkSpeedConn = nil
local function attachWalkSpeed(char)
    if S.WalkSpeedConn then S.WalkSpeedConn:Disconnect() end
    S.WalkSpeedConn = nil
    local hum = char:WaitForChild("Humanoid", 5)
    if not hum then return end
    if not S.originalWalkSpeed then S.originalWalkSpeed = hum.WalkSpeed end
    S.WalkSpeedConn = hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        if S._wsGuardFlag then return end
        if S.originalWalkSpeed and not S.customWalkSpeedEnabled then
            local ws = hum.WalkSpeed
            if ws > S.originalWalkSpeed + 0.5 and ws < S.originalWalkSpeed * 2.0
               and (not S.capturedSprintSpeed or ws > S.capturedSprintSpeed) then S.capturedSprintSpeed = ws end
        end
        if S.customWalkSpeedEnabled and not S.infiniteStaminaEnabled and hum.WalkSpeed ~= S.targetWalkSpeed then
            S._wsGuardFlag = true; hum.WalkSpeed = S.targetWalkSpeed; S._wsGuardFlag = false
        end
        if S.infiniteStaminaEnabled and isSprintInput() then
            local target = getSprintTarget()
            if hum.WalkSpeed ~= target then
                S._wsGuardFlag = true; hum.WalkSpeed = target; S._wsGuardFlag = false
            end
        end
    end)
end

if S.LocalPlayer.Character then attachWalkSpeed(S.LocalPlayer.Character) end
S.LocalPlayer.CharacterAdded:Connect(function(c) task.wait(0.3); attachWalkSpeed(c) end)

if S._sprintBind then pcall(function() S.RunService:UnbindFromRenderStep(S._sprintBind) end) end
S._sprintBind = "SysHub_SprintSpeed"
S.RunService:BindToRenderStep(S._sprintBind, Enum.RenderPriority.Last.Value, function()
    if not S.infiniteStaminaEnabled then return end
    local char = S.LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if isSprintInput() then
        local target = getSprintTarget()
        if hum.WalkSpeed ~= target then
            S._wsGuardFlag = true; hum.WalkSpeed = target; S._wsGuardFlag = false
        end
    end
end)

if S._customSpeedBind then pcall(function() S.RunService:UnbindFromRenderStep(S._customSpeedBind) end) end
S._customSpeedBind = "SysHub_CustomSpeed"
S.RunService:BindToRenderStep(S._customSpeedBind, Enum.RenderPriority.Last.Value, function()
    if not S.customWalkSpeedEnabled then return end
    if S.infiniteStaminaEnabled and isSprintInput() then return end
    local char = S.LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if hum.WalkSpeed ~= S.targetWalkSpeed then
        S._wsGuardFlag = true; hum.WalkSpeed = S.targetWalkSpeed; S._wsGuardFlag = false
    end
end)

S.NoclipConn, S.CachedParts, S.CacheTick = nil, {}, 0
S.OrigCollide = setmetatable({}, {__mode = "k"})
local function refreshNoclipCache()
    local char = S.LocalPlayer.Character
    if not char then S.CachedParts = {}; return end
    local list = {}
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            if S.OrigCollide[p] == nil then S.OrigCollide[p] = p.CanCollide end
            table.insert(list, p)
        end
    end
    S.CachedParts = list
end

local function enableNoclip()
    if S.NoclipConn then S.NoclipConn:Disconnect() end
    refreshNoclipCache(); S.CacheTick = tick()
    S.NoclipConn = S.RunService.Heartbeat:Connect(function()
        local char = S.LocalPlayer.Character
        if not char then return end
        if tick() - S.CacheTick > 2 then refreshNoclipCache(); S.CacheTick = tick() end
        for _, p in ipairs(S.CachedParts) do if p.Parent and p.CanCollide then p.CanCollide = false end end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and hum:GetState() == Enum.HumanoidStateType.Climbing then hum:ChangeState(Enum.HumanoidStateType.Freefall) end
    end)
end

local function disableNoclip()
    if S.NoclipConn then S.NoclipConn:Disconnect() end
    S.NoclipConn = nil
    for p, o in pairs(S.OrigCollide) do if p.Parent then pcall(function() p.CanCollide = o end) end end
    S.OrigCollide = setmetatable({}, {__mode = "k"}); S.CachedParts = {}
end

local function teleportTo(cf)
    if not cf then return false end
    local hrp = S.LocalPlayer.Character and S.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    pcall(function() hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero end)
    hrp.CFrame = cf
    task.spawn(function()
        task.wait(0.05); if hrp.Parent then hrp.CFrame = cf end
        task.wait(0.05); if hrp.Parent then hrp.CFrame = cf end
    end)
    return true
end

local function findVanCFrame()
    local map = S.Workspace:FindFirstChild("Map")
    local van = (map and map:FindFirstChild("Van")) or S.Workspace:FindFirstChild("IntroVan") or S.Workspace:FindFirstChild("Van")
    if not van then return nil end
    local core = van:FindFirstChild("CoreElements")
    if core then local sp = core:FindFirstChild("SpawnLocation"); if sp and sp:IsA("BasePart") then return sp.CFrame + Vector3.new(0, 3, 0) end end
    local sp2 = van:FindFirstChild("SpawnLocation", true); if sp2 and sp2:IsA("BasePart") then return sp2.CFrame + Vector3.new(0, 3, 0) end
    local seat = van:FindFirstChildWhichIsA("VehicleSeat", true) or van:FindFirstChildWhichIsA("Seat", true)
    if seat then return seat.CFrame + Vector3.new(0, 3, 0) end
    local p = van:FindFirstChildWhichIsA("BasePart", true); if p then return p.CFrame + Vector3.new(0, 4, 0) end
    return nil
end

local function findGeneratorCFrame()
    local map = S.Workspace:FindFirstChild("Map")
    local gf = map and map:FindFirstChild("Generators")
    if gf then local p = gf:FindFirstChildWhichIsA("BasePart", true); if p then return p.CFrame + Vector3.new(0, 1.5, 2.5) end end
    return nil
end

-- ============================================================
-- GHOSTSWEEPER AUTO-FLAG (merge dengan File 3)
-- ============================================================
local function findGhostSweeperGui()
    local pg = S.LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        local g = pg:FindFirstChild("GhostSweeperActive")
        if g then return g end
    end
    for _, d in ipairs(S.Workspace:GetDescendants()) do
        if d.Name == "GhostSweeperActive" and (d:IsA("SurfaceGui") or d:IsA("BillboardGui") or d:IsA("ScreenGui")) then
            return d
        end
    end
    return nil
end

local function applyGhostFlagsToBoard(board)
    if not board or not board.IsGhost or not board.Size or not board.Placed then return 0 end
    local gui = findGhostSweeperGui()
    if not gui then return 0 end
    local gameFrame = gui:FindFirstChild("GameFrame")
    if not gameFrame or not gameFrame.Visible then return 0 end
    local tilesFrame = gameFrame:FindFirstChild("TilesFrame")
    if not tilesFrame then return 0 end

    local tiles = {}
    for _, child in ipairs(tilesFrame:GetChildren()) do
        if child:IsA("GuiButton") then table.insert(tiles, child) end
    end
    if #tiles == 0 or #tiles < board.Size then return 0 end

    table.sort(tiles, function(a, b)
        local ay, by = a.AbsolutePosition.Y, b.AbsolutePosition.Y
        if math.abs(ay - by) > 2 then return ay < by end
        return a.AbsolutePosition.X < b.AbsolutePosition.X
    end)

    local FlagState = S.ghostSweeperModule and S.ghostSweeperModule.Flagged
    local flaggedCount = 0
    for cell = 1, board.Size do
        if board.IsGhost[cell] then
            if board.State and FlagState and board.State[cell] ~= FlagState then
                board.State[cell] = FlagState
            end
            local tile = tiles[cell]
            if tile then
                local tileBtn = tile:FindFirstChild("Tile")
                if tileBtn then tileBtn.ImageTransparency = 0; tileBtn.BackgroundTransparency = 0 end
                local flagGui = tile:FindFirstChild("Flag"); if flagGui then flagGui.Visible = true end
                local bombGui = tile:FindFirstChild("Bomb"); if bombGui then bombGui.Visible = false end
                local digitGui = tile:FindFirstChild("Digit"); if digitGui then digitGui.Visible = false end
                local numberGui = tile:FindFirstChild("Number"); if numberGui then numberGui.Visible = false end
                local blankGui = tile:FindFirstChild("Blank"); if blankGui then blankGui.Visible = false end
            end
            flaggedCount = flaggedCount + 1
        end
    end
    return flaggedCount
end

local function installGhostSweeperHook()
    if S.ghostSweeperHookInstalled then return true end
    local rm = S.ReplicatedStorage:FindFirstChild("ReplicatedModules")
    if not rm then return false end
    local module = rm:FindFirstChild("GhostSweeperBoard")
    if not module then return false end
    local ok, BoardClass = pcall(require, module)
    if not ok or not BoardClass then return false end
    S.ghostSweeperModule = BoardClass

    local origNew = BoardClass.new
    if origNew then
        BoardClass.new = function(...)
            local b = origNew(...)
            S.ghostSweeperLatestBoard = b
            return b
        end
    end

    local origReveal = BoardClass.Reveal
    if origReveal then
        BoardClass.Reveal = function(self, ...)
            S.ghostSweeperLatestBoard = self
            local r1, r2 = origReveal(self, ...)
            if S.autoFlagBombsEnabled and self.Placed and self ~= S.ghostSweeperLastFlaggedBoard then
                task.spawn(function()
                    local count = applyGhostFlagsToBoard(self)
                    if count > 0 then
                        S.ghostSweeperLastFlaggedBoard = self
                        safeNotify({Title = "Ghostsweeper", Content = count .. " bom berhasil di-flag!", Duration = 3})
                    end
                end)
            end
            return r1, r2
        end
    end

    local origToggleFlag = BoardClass.ToggleFlag
    if origToggleFlag then
        BoardClass.ToggleFlag = function(self, cell)
            S.ghostSweeperLatestBoard = self
            return origToggleFlag(self, cell)
        end
    end

    -- === MERGE POINT: File 3 masuk dari sini ===
    local origChord = BoardClass.Chord
    if origChord then
        BoardClass.Chord = function(self, ...)
            S.ghostSweeperLatestBoard = self
            return origChord(self, ...)
        end
    end

    S.ghostSweeperHookInstalled = true
    return true
end

-- ============================================================
-- ESP (dari File 3)
-- ============================================================
S.espFolder = Instance.new("Folder")
S.espFolder.Name = "SysHub_ESP_Holder"
pcall(function() S.espFolder.Parent = game:GetService("CoreGui") end)
if not S.espFolder.Parent then S.espFolder.Parent = S.Workspace end

S.espTrackers = {Ghost = {}, GhostRoom = {}, Cursed = {}, BooBoo = {}, Breaker = {}, Teammates = {}}
S.espEnabled = {Ghost = false, GhostRoom = false, Cursed = false, BooBoo = false, Breaker = false, Teammates = false}

local function clearESP(tag)
    if not S.espTrackers[tag] then return end
    for _, item in pairs(S.espTrackers[tag]) do
        pcall(function()
            if item.Highlight then item.Highlight:Destroy() end
            if item.Billboard then item.Billboard:Destroy() end
        end)
    end
    S.espTrackers[tag] = {}
end

local function removeESPSingle(tag, target)
    local e = S.espTrackers[tag] and S.espTrackers[tag][target]
    if not e then return end
    pcall(function()
        if e.Highlight then e.Highlight:Destroy() end
        if e.Billboard then e.Billboard:Destroy() end
    end)
    S.espTrackers[tag][target] = nil
end

local function addESP(tag, target, root, baseText, color)
    if not target or not root then return end
    if not S.espTrackers[tag] then S.espTrackers[tag] = {} end
    if S.espTrackers[tag][target] then
        local e = S.espTrackers[tag][target]
        e.baseText = baseText; e.color = color
        if e.Highlight then e.Highlight.FillColor = color end
        if e.Label then e.Label.TextColor3 = color end
        if e.Billboard and e.Billboard.Adornee ~= root then e.Billboard.Adornee = root end
        return
    end
    local h = Instance.new("Highlight")
    h.Name = "SysESP_" .. tag; h.Adornee = target; h.FillColor = color
    h.OutlineColor = Color3.fromRGB(255, 255, 255); h.FillTransparency = 0.5; h.OutlineTransparency = 0.1
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; h.Parent = S.espFolder
    local b = Instance.new("BillboardGui")
    b.Name = "SysESP_BB_" .. tag; b.Adornee = root; b.AlwaysOnTop = true
    b.Size = UDim2.fromOffset(200, 42); b.StudsOffset = Vector3.new(0, 3, 0); b.MaxDistance = 500; b.Parent = S.espFolder
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.fromScale(1, 1); lbl.BackgroundTransparency = 1; lbl.TextColor3 = color
    lbl.TextStrokeTransparency = 0.2; lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
    lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 13; lbl.Text = baseText; lbl.Parent = b
    S.espTrackers[tag][target] = {Highlight = h, Billboard = b, Label = lbl, Target = target, Root = root, baseText = baseText, color = color}
end

task.spawn(function()
    while true do
        task.wait(0.6)
        local hrp = S.LocalPlayer.Character and S.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local myPos = hrp and hrp.Position or Vector3.zero
        for tag, items in pairs(S.espTrackers) do
            for obj, e in pairs(items) do
                if not e.Target or not e.Target.Parent or not e.Root or not e.Root.Parent then
                    removeESPSingle(tag, obj)
                elseif hrp and e.Label then
                    local dist = math.floor((e.Root.Position - myPos).Magnitude)
                    e.Label.Text = e.baseText .. "\n[" .. dist .. " studs]"
                end
            end
        end
    end
end)

local function scanGhostESP()
    if not S.espEnabled.Ghost then return end
    local c = S.Workspace:FindFirstChild("Ghost")
    local found = false
    if c and c:IsA("Model") then
        local r = c.PrimaryPart or c:FindFirstChild("HumanoidRootPart") or c:FindFirstChildWhichIsA("BasePart")
        if r then
            local hunting = c:FindFirstChild("Hunting") and c.Hunting.Value == true
            addESP("Ghost", c, r, hunting and "GHOST (HUNTING!)" or "GHOST",
                hunting and Color3.fromRGB(255, 30, 30) or Color3.fromRGB(255, 75, 75))
            found = true
        end
    end
    if not found then
        for _, ch in ipairs(S.Workspace:GetChildren()) do
            if ch:IsA("Model") and ch ~= S.LocalPlayer.Character and not S.Players:GetPlayerFromCharacter(ch) then
                if ch.Name ~= "SLS_GHOST" and ch.Name ~= "ShadowyFigure" then
                    local isGhost = ch:FindFirstChild("Hunting") or ch:FindFirstChild("OriginalGhostName")
                        or ch:GetAttribute("Ghost") or ch.Name:lower():find("ghost")
                    if isGhost then
                        local r = ch.PrimaryPart or ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChildWhichIsA("BasePart")
                        if r then
                            local hunting = ch:FindFirstChild("Hunting") and ch.Hunting.Value == true
                            addESP("Ghost", ch, r, hunting and "GHOST (HUNTING!)" or "GHOST",
                                hunting and Color3.fromRGB(255, 30, 30) or Color3.fromRGB(255, 75, 75))
                            break
                        end
                    end
                end
            end
        end
    end
end

S.currentRoomZone = nil
S.currentRoamZone = nil
local function scanGhostRoomESP()
    if not S.espEnabled.GhostRoom then
        clearESP("GhostRoom")
        S.currentRoomZone = nil
        S.currentRoamZone = nil
        return
    end
    if not S.ghostRoomZone or not S.ghostRoomZone.Parent then
        pcall(updateGhostRoomTemp)
    end
    local zone = S.ghostRoomZone
    if not zone or not zone.Parent then
        clearESP("GhostRoom")
        S.currentRoomZone = nil
        S.currentRoamZone = nil
        return
    end
    if S.currentRoomZone and S.currentRoomZone ~= zone then
        removeESPSingle("GhostRoom", S.currentRoomZone)
        S.currentRoomZone = nil
    end
    local p = zone:IsA("BasePart") and zone or zone:FindFirstChildWhichIsA("BasePart", true)
    if p then
        local temp = S.ghostRoomTemp or 0
        local isFreezing = isFreezingValue(temp)
        local state = S.ghostRoomState
        local color, tag
        if state == "FREEZING" or isFreezing then
            color = Color3.fromRGB(0, 255, 255)
            tag = "FREEZING"
        elseif state == "CAP_010" then
            color = Color3.fromRGB(80, 220, 255)
            tag = "GHOST ROOM (0.10)"
        elseif state == "COOLING" or state == "CONFIRMED" then
            color = Color3.fromRGB(100, 180, 255)
            tag = "GHOST ROOM"
        else
            color = Color3.fromRGB(160, 180, 200)
            tag = "SCANNING"
        end
        addESP("GhostRoom", zone, p, tag .. " " .. zone.Name .. " (" .. string.format("%.2f", temp) .. ")", color)
        S.currentRoomZone = zone
    end

    local roamZone = S.roamRoomZone
    if S.currentRoamZone and (S.currentRoamZone ~= roamZone or not S.currentRoamZone.Parent) then
        if S.currentRoamZone ~= S.currentRoomZone then
            removeESPSingle("GhostRoom", S.currentRoamZone)
        end
        S.currentRoamZone = nil
    end
    if roamZone and roamZone.Parent and roamZone ~= zone then
        local rp = roamZone:IsA("BasePart") and roamZone or roamZone:FindFirstChildWhichIsA("BasePart", true)
        if rp then
            local rtemp = S.roamRoomTemp or 0
            addESP("GhostRoom", roamZone, rp, "ROAMING " .. roamZone.Name .. " (" .. string.format("%.2f", rtemp) .. ")", Color3.fromRGB(255, 190, 60))
            S.currentRoamZone = roamZone
        end
    end
end

local function scanBreakerESP()
    if not S.espEnabled.Breaker then return end
    local map = S.Workspace:FindFirstChild("Map")
    local gf = map and map:FindFirstChild("Generators")
    if gf then
        for _, g in ipairs(gf:GetChildren()) do
            local p = g:IsA("BasePart") and g or g:FindFirstChildWhichIsA("BasePart", true)
            if p then addESP("Breaker", g, p, "BREAKER: " .. g.Name, Color3.fromRGB(255, 220, 50)) end
        end
    end
end

local function isBooBooName(name)
    local n = (name or ""):lower()
    return n:find("booboo") or n:find("boo-boo") or n:find("boo_boo")
end

S.CURSED_KW = {"music box","musicbox","music_box","tarot","tarotcard","tarot_card","tarot cards",
    "ouija","ouijaboard","ouija board","spirit board","spiritboard","summoning circle","summoningcircle",
    "summoning","monkey paw","monkeypaw","haunted mirror","hauntedmirror","cursed","cursedpossession",
    "curseditem","cursedobject","voodoo","brokenmusic","broken_music","broken music"}
local function hasCursedKeyword(name)
    local n = (name or ""):lower()
    for _, kw in ipairs(S.CURSED_KW) do if n:find(kw, 1, true) then return true end end
    return false
end

S.cursedScanned = setmetatable({}, {__mode = "k"})
local function scanCursedESP()
    if not S.espEnabled.Cursed then return end
    for obj in pairs(S.espTrackers.Cursed) do if not obj.Parent then removeESPSingle("Cursed", obj) end end
    local map = S.Workspace:FindFirstChild("Map")
    local function tryMark(item)
        if not item or not item.Parent or S.espTrackers.Cursed[item] or S.cursedScanned[item] then return end
        if isBooBooName(item.Name) then return end
        if S.Players:GetPlayerFromCharacter(item) then return end
        if item:IsA("Tool") and item.Parent and item.Parent:FindFirstChildOfClass("Humanoid") then return end
        if not hasCursedKeyword(item.Name) then return end
        local p = item:IsA("BasePart") and item or item:FindFirstChild("Handle") or item:FindFirstChildWhichIsA("BasePart", true)
        if not p then return end
        if p.Transparency >= 1 and (not item:IsA("Model") or #item:GetChildren() == 0) then return end
        addESP("Cursed", item, p, "CURSED: " .. item.Name, Color3.fromRGB(220, 80, 255))
        S.cursedScanned[item] = true
    end
    local folders = {"CursedSpawns","CursedPossessions","CursedItems","CursedObjects","Cursed","Possessions","Cursed_Objects","Cursed_Possessions"}
    for _, folderName in ipairs(folders) do
        if map then local f = map:FindFirstChild(folderName); if f then for _, item in ipairs(f:GetChildren()) do tryMark(item) end end end
        local f2 = S.Workspace:FindFirstChild(folderName); if f2 then for _, item in ipairs(f2:GetChildren()) do tryMark(item) end end
    end
    if map then
        local items = map:FindFirstChild("Items")
        if items then for _, item in ipairs(items:GetChildren()) do tryMark(item) end end
        for _, item in ipairs(map:GetChildren()) do tryMark(item) end
    end
    for _, item in ipairs(S.Workspace:GetChildren()) do tryMark(item) end
end

S.boobooScanned = setmetatable({}, {__mode = "k"})
local function scanBooBooESP()
    if not S.espEnabled.BooBoo then return end
    for obj in pairs(S.espTrackers.BooBoo) do if not obj.Parent then removeESPSingle("BooBoo", obj) end end
    local function tryMark(item)
        if not item or not item.Parent or S.espTrackers.BooBoo[item] or S.boobooScanned[item] then return end
        if S.Players:GetPlayerFromCharacter(item) then return end
        if item:IsA("Tool") and item.Parent and item.Parent:FindFirstChildOfClass("Humanoid") then return end
        if not isBooBooName(item.Name) then return end
        local p = item:IsA("BasePart") and item or item:FindFirstChild("Handle") or item:FindFirstChildWhichIsA("BasePart", true)
        if not p or p.Transparency >= 1 then return end
        addESP("BooBoo", item, p, "Boo-Boo Doll", Color3.fromRGB(255, 100, 220))
        S.boobooScanned[item] = true
    end
    for _, item in ipairs(S.Workspace:GetChildren()) do tryMark(item) end
    local map = S.Workspace:FindFirstChild("Map")
    if map then for _, item in ipairs(map:GetChildren()) do tryMark(item) end end
end

S.teammateHooked = setmetatable({}, {__mode = "k"})
local function killTeammateESP(char) if char then removeESPSingle("Teammates", char) end end
local function isPlayerDead(plr, char, hum)
    if not char or not char.Parent or char.Parent ~= S.Workspace then return true end
    if not hum or hum.Health <= 0 then return true end
    local st = hum:GetState()
    if st == Enum.HumanoidStateType.Dead then return true end
    if st == Enum.HumanoidStateType.Physics and hum.Health <= 0 then return true end
    if hum.PlatformStand and hum.Health <= 0 then return true end
    if plr and plr.Character ~= char then return true end
    return false
end

local function attachTeammateDeathHook(plr, char)
    if S.teammateHooked[char] then return end
    S.teammateHooked[char] = true
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.Died:Connect(function() killTeammateESP(char) end)
        hum:GetPropertyChangedSignal("Health"):Connect(function() if hum.Health <= 0 then killTeammateESP(char) end end)
        hum.StateChanged:Connect(function(_, newState)
            if newState == Enum.HumanoidStateType.Dead then killTeammateESP(char)
            elseif newState == Enum.HumanoidStateType.Physics and hum.Health <= 0 then killTeammateESP(char) end
        end)
    end
    char.AncestryChanged:Connect(function(_, newParent) if newParent == nil or newParent ~= S.Workspace then killTeammateESP(char) end end)
    pcall(function() plr.CharacterRemoving:Connect(function(c) if c == char then killTeammateESP(char) end end) end)
end

local function scanTeammatesESP()
    if not S.espEnabled.Teammates then
        for obj in pairs(S.espTrackers.Teammates) do removeESPSingle("Teammates", obj) end
        return
    end
    for obj in pairs(S.espTrackers.Teammates) do
        if not obj.Parent or obj.Parent ~= S.Workspace then killTeammateESP(obj)
        else
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local owner = S.Players:GetPlayerFromCharacter(obj)
            if isPlayerDead(owner, obj, hum) then killTeammateESP(obj) end
        end
    end
    for _, plr in ipairs(S.Players:GetPlayers()) do
        if plr ~= S.LocalPlayer then
            local char = plr.Character
            if char and char.Parent == S.Workspace and not S.espTrackers.Teammates[char] then
                local hum = char:FindFirstChildOfClass("Humanoid")
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hum and hrp and not isPlayerDead(plr, char, hum) then
                    addESP("Teammates", char, hrp, plr.DisplayName, Color3.fromRGB(60, 255, 120))
                    attachTeammateDeathHook(plr, char)
                end
            end
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.5)
        if S.espEnabled.Ghost then pcall(scanGhostESP) end
        if S.espEnabled.GhostRoom then pcall(scanGhostRoomESP) end
        if S.espEnabled.Breaker then pcall(scanBreakerESP) end
        if S.espEnabled.Cursed then pcall(scanCursedESP) end
        if S.espEnabled.BooBoo then pcall(scanBooBooESP) end
        if S.espEnabled.Teammates then pcall(scanTeammatesESP) end
    end
end)

S.fullBrightEnabled = false
S.origLight = {
    Brightness = S.Lighting.Brightness; ClockTime = S.Lighting.ClockTime; FogEnd = S.Lighting.FogEnd;
    GlobalShadows = S.Lighting.GlobalShadows; Ambient = S.Lighting.Ambient; OutdoorAmbient = S.Lighting.OutdoorAmbient;
}
S.applyingFB = false
S.LightingConn = nil

local function setFullBright(s)
    S.fullBrightEnabled = s
    S.applyingFB = true
    if s then
        S.Lighting.Brightness = 2; S.Lighting.ClockTime = 14; S.Lighting.FogEnd = 100000
        S.Lighting.GlobalShadows = false; S.Lighting.Ambient = Color3.fromRGB(220, 220, 220); S.Lighting.OutdoorAmbient = Color3.fromRGB(220, 220, 220)
        if not S.LightingConn then
            local queued = false
            S.LightingConn = S.Lighting.Changed:Connect(function()
                if S.applyingFB or queued then return end
                queued = true
                task.spawn(function() queued = false; if S.fullBrightEnabled then setFullBright(true) end end)
            end)
        end
    else
        if S.LightingConn then S.LightingConn:Disconnect(); S.LightingConn = nil end
        S.Lighting.Brightness = S.origLight.Brightness; S.Lighting.ClockTime = S.origLight.ClockTime; S.Lighting.FogEnd = S.origLight.FogEnd
        S.Lighting.GlobalShadows = S.origLight.GlobalShadows; S.Lighting.Ambient = S.origLight.Ambient; S.Lighting.OutdoorAmbient = S.origLight.OutdoorAmbient
    end
    S.applyingFB = false
end

-- ============================================================
-- TAB DEFINITIONS
-- ============================================================
S.TabAutomation = S.Window:Tab({Title = "Automation", Icon = "play"})
S.TabESP = S.Window:Tab({Title = "ESP & Vision", Icon = "eye"})
S.TabMovement = S.Window:Tab({Title = "Movement", Icon = "wrench"})
S.TabArcade = S.Window:Tab({Title = "Arcade", Icon = "gamepad-2"})

S.SecAuto = S.TabAutomation:Section({Title = "Auto Evidence Hunter", Opened = true})
S.autoStatusParagraph = S.SecAuto:Paragraph({Title = "Status Deteksi Bukti", Content = updateAutoStatusText()})

S.SecAuto:Toggle({
    Title = "Auto Scan & Detect Evidences";
    Description = "Tracking: EMF, Freezing, Writing, Spirit Box, UV, Orb, SLS";
    Value = false;
    Callback = function(s)
        S.autoEvidenceDetectActive = s
        if s then pcall(updateGhostRoomTemp); safeNotify({Title = "Evidence Hunter", Content = "Auto Detect ON", Duration = 3})
        else safeNotify({Title = "Evidence Hunter", Content = "Auto Detect OFF", Duration = 2}) end
        refreshAutoStatusUI(true)
    end;
})

S.TabAutomation:Section({Title = "Ghost Hunt Alert", Opened = true}):Toggle({
    Title = "Hunt Notification"; Description = "Notifikasi saat ghost mulai berburu"; Value = true;
    Callback = function(s) S.huntNotifyEnabled = s end;
})

S.TabAutomation:Section({Title = "Instant Interact", Opened = true}):Toggle({
    Title = "Instant Interact"; Description = "ProximityPrompt jadi 1-tap"; Value = false;
    Callback = function(s)
        S.instantInteractEnabled = s
        if s then
            for _, v in ipairs(S.Workspace:GetDescendants()) do if v:IsA("ProximityPrompt") then pcall(applyInstantInteract, v) end end
            enablePromptWatcher()
        else disablePromptWatcher(); restoreInstantInteract() end
    end;
})

S.TabAutomation:Section({Title = "Utility", Opened = false}):Button({
    Title = "Reset Bukti";
    Callback = function()
        S.detectedEvidences = {}; S.uvEvidenceFired = false; S.ghostOrbEvidenceFired = false; refreshAutoStatusUI(true)
        safeNotify({Title = "Reset", Content = "Data bukti dibersihkan.", Duration = 2})
    end;
})

S.SecESP = S.TabESP:Section({Title = "Visual ESP", Opened = true})
S.SecESP:Toggle({Title = "Ghost ESP", Value = false, Callback = function(s) S.espEnabled.Ghost = s; if not s then clearESP("Ghost") else scanGhostESP() end end})
S.SecESP:Toggle({Title = "Ghost Room ESP (Auto-Switch)", Value = false, Callback = function(s) S.espEnabled.GhostRoom = s; if not s then clearESP("GhostRoom"); S.currentRoomZone = nil; S.currentRoamZone = nil else pcall(scanGhostRoomESP) end end})
S.SecESP:Toggle({Title = "Breaker ESP", Value = false, Callback = function(s) S.espEnabled.Breaker = s; if not s then clearESP("Breaker") else scanBreakerESP() end end})
S.SecESP:Toggle({Title = "Cursed Object ESP", Value = false, Callback = function(s) S.espEnabled.Cursed = s; if not s then clearESP("Cursed") else scanCursedESP() end end})
S.SecESP:Toggle({Title = "Boo-Boo Doll ESP", Value = false, Callback = function(s) S.espEnabled.BooBoo = s; if not s then clearESP("BooBoo") else scanBooBooESP() end end})
S.SecESP:Toggle({Title = "Teammates ESP (Hidup saja)", Value = false, Callback = function(s) S.espEnabled.Teammates = s; if not s then clearESP("Teammates") else scanTeammatesESP() end end})

S.TabESP:Section({Title = "Vision", Opened = true}):Toggle({Title = "FullBright & No Fog"; Value = false; Callback = function(s) setFullBright(s) end;})

S.SecMove = S.TabMovement:Section({Title = "Movement", Opened = true})
S.SecMove:Toggle({
    Title = "Infinite Stamina + Sprint Boost"; Value = false;
    Callback = function(s)
        S.infiniteStaminaEnabled = s
        S.staminaState.enabled = s
        if s then
            hookStaminaController()
            pcall(scanStaminaAll)
            pcall(forceStamina)
            if S.UserInputService.TouchEnabled then pcall(findMobileSprintButton) end
            safeNotify({Title = "Stamina", Content = "Infinite Stamina ON", Duration = 3})
        else
            safeNotify({Title = "Stamina", Content = "Infinite Stamina OFF", Duration = 2})
        end
    end;
})
S.SecMove:Toggle({Title = "Infinite NoClip"; Value = false; Callback = function(s) S.infiniteNoclipEnabled = s; if s then enableNoclip() else disableNoclip() end end;})

S.SecMove:Toggle({
    Title = "Enable Custom WalkSpeed"; Value = false;
    Callback = function(s)
        S.customWalkSpeedEnabled = s
        local char = S.LocalPlayer.Character; local hum = char and char:FindFirstChildOfClass("Humanoid")
        if s then if hum then hum.WalkSpeed = S.targetWalkSpeed end
        else
            S.targetWalkSpeed = S.DEFAULT_WALKSPEED
            if S.walkSpeedSlider then
                pcall(function() S.walkSpeedSlider:Set(S.DEFAULT_WALKSPEED) end)
                pcall(function() S.walkSpeedSlider:SetValue(S.DEFAULT_WALKSPEED) end)
                pcall(function() S.walkSpeedSlider.Value = S.DEFAULT_WALKSPEED end)
            end
            if hum then hum.WalkSpeed = S.originalWalkSpeed or 16 end
        end
    end;
})

S.walkSpeedSlider = S.SecMove:Slider({
    Title = "WalkSpeed Value"; Description = "16-120"; Value = {Min = 16, Max = 120, Default = 20};
    Callback = function(v)
        if typeof(v) == "table" then v = v.Value or v.Value1 or tonumber(v) or v end
        v = tonumber(v); if not v then return end
        S.targetWalkSpeed = v
        local char = S.LocalPlayer.Character; local hum = char and char:FindFirstChildOfClass("Humanoid")
        if S.customWalkSpeedEnabled and hum then hum.WalkSpeed = v end
    end;
})

S.SecTP = S.TabMovement:Section({Title = "Quick Teleports", Opened = true})
S.SecTP:Button({Title = "Teleport to Van", Callback = function()
    local cf = findVanCFrame()
    if cf and teleportTo(cf) then safeNotify({Title = "Teleport", Content = "Ke Van", Duration = 2})
    else safeNotify({Title = "Teleport", Content = "Van tidak ditemukan", Duration = 3}) end
end})
S.SecTP:Button({Title = "Teleport to Ghost Room", Callback = function()
    local z = (S.ghostRoomZone and S.ghostRoomZone.Parent) and S.ghostRoomZone or nil
    if not z and S.ghostRoomName then
        local map = S.Workspace:FindFirstChild("Map"); local zones = map and map:FindFirstChild("Zones")
        z = zones and zones:FindFirstChild(S.ghostRoomName, true)
    end
    if z then
        local p = z:IsA("BasePart") and z or z:FindFirstChildWhichIsA("BasePart", true)
        if p and teleportTo(p.CFrame + Vector3.new(0, 1.5, 0)) then safeNotify({Title = "Teleport", Content = "Ke " .. (S.ghostRoomName or z.Name), Duration = 2}); return end
    end
    safeNotify({Title = "Teleport", Content = "Ghost Room tidak ditemukan", Duration = 3})
end})
S.SecTP:Button({Title = "Teleport to Breaker", Callback = function()
    local cf = findGeneratorCFrame()
    if cf and teleportTo(cf) then safeNotify({Title = "Teleport", Content = "Ke Breaker", Duration = 2})
    else safeNotify({Title = "Teleport", Content = "Breaker tidak ditemukan", Duration = 3}) end
end})

-- === TAB ARCADE ===
S.SecArcade = S.TabArcade:Section({Title = "Ghostsweeper", Opened = true})

S.SecArcade:Toggle({
    Title = "Auto-Flag Bom";
    Description = "Otomatis menandai semua bom saat arkade dimulai";
    Value = false;
    Callback = function(s)
        S.autoFlagBombsEnabled = s
        if s then
            local ok = installGhostSweeperHook()
            if not ok then
                safeNotify({Title = "Ghostsweeper", Content = "Gagal hook module. Pastikan di lobby Blair.", Duration = 5})
                S.autoFlagBombsEnabled = false
                return
            end
            if S.ghostSweeperLatestBoard and S.ghostSweeperLatestBoard.Placed and S.ghostSweeperLatestBoard ~= S.ghostSweeperLastFlaggedBoard then
                local count = applyGhostFlagsToBoard(S.ghostSweeperLatestBoard)
                if count > 0 then
                    S.ghostSweeperLastFlaggedBoard = S.ghostSweeperLatestBoard
                    safeNotify({Title = "Ghostsweeper", Content = count .. " bom di-flag!", Duration = 3})
                end
            end
            safeNotify({Title = "Ghostsweeper", Content = "Auto-Flag ON. Mulai arcade!", Duration = 4})
        else
            S.ghostSweeperLastFlaggedBoard = nil
            safeNotify({Title = "Ghostsweeper", Content = "Auto-Flag OFF", Duration = 2})
        end
    end;
})

S.SecArcade:Button({
    Title = "Manual Flag Sekarang";
    Description = "Flag semua bom di board yang aktif (jika ada)";
    Callback = function()
        if not S.autoFlagBombsEnabled then
            safeNotify({Title = "Ghostsweeper", Content = "Aktifkan Auto-Flag dulu.", Duration = 3})
            return
        end
        if not S.ghostSweeperLatestBoard then
            safeNotify({Title = "Ghostsweeper", Content = "Belum ada board terdeteksi. Klik 1 tile dulu.", Duration = 4})
            return
        end
        if not S.ghostSweeperLatestBoard.Placed then
            safeNotify({Title = "Ghostsweeper", Content = "Board belum di-place. Klik 1 tile dulu.", Duration = 4})
            return
        end
        local count = applyGhostFlagsToBoard(S.ghostSweeperLatestBoard)
        if count > 0 then
            S.ghostSweeperLastFlaggedBoard = S.ghostSweeperLatestBoard
            safeNotify({Title = "Ghostsweeper", Content = count .. " bom di-flag!", Duration = 3})
        else
            safeNotify({Title = "Ghostsweeper", Content = "Gagal flag. Coba lagi.", Duration = 3})
        end
    end;
})

task.spawn(function()
    while true do
        task.wait(0.3)
        if S.autoFlagBombsEnabled and S.ghostSweeperLatestBoard
           and S.ghostSweeperLatestBoard.Placed
           and S.ghostSweeperLatestBoard ~= S.ghostSweeperLastFlaggedBoard then
            local ok, count = pcall(applyGhostFlagsToBoard, S.ghostSweeperLatestBoard)
            if ok and count > 0 then
                S.ghostSweeperLastFlaggedBoard = S.ghostSweeperLatestBoard
                safeNotify({Title = "Ghostsweeper", Content = count .. " bom berhasil di-flag!", Duration = 3})
            end
        end
    end
end)

-- === MAP CHANGE CLEANUP ===
S.lastMap = ""
task.spawn(function()
    while true do
        local mn = S.ReplicatedStorage:FindFirstChild("ReplicatedValues")
        mn = mn and mn:FindFirstChild("MapName")
        local cur = mn and mn.Value or ""
        if cur ~= "" and cur ~= S.lastMap then
            S.lastMap = cur
            S.detectedEvidences = {}; S.uvEvidenceFired = false; S.ghostOrbEvidenceFired = false
            S.ghostRoomTemp = nil; S.ghostRoomName = nil; S.ghostRoomZone = nil
            S.roamRoomZone = nil; S.roamRoomName = nil; S.roamRoomTemp = nil
            S.ghostRoomState = nil; S.ghostEspRoomName = nil; S.ghostEspRoomTemp = nil; S.ghostEspHunting = false
            S.topColdRooms = {}; S.roomTempHistory = {}
            S.freezingConfirmCounts = setmetatable({}, {__mode = "k"}); S.lastGhostRoomSwitch = 0; S._lastTempPoll = nil
            S.hookedTools = setmetatable({}, {__mode = "k"}); S.hookedRemotes = setmetatable({}, {__mode = "k"}); S.hookedValueObjects = setmetatable({}, {__mode = "k"})
            S.cursedScanned = setmetatable({}, {__mode = "k"}); S.boobooScanned = setmetatable({}, {__mode = "k"}); S.teammateHooked = setmetatable({}, {__mode = "k"})
            S.hookedSpiritSounds = setmetatable({}, {__mode = "k"}); S.hookedButtons = setmetatable({}, {__mode = "k"}); S.debugCounts = setmetatable({}, {__mode = "k"})
            S.lastSpiritBoxEquippedTime = 0
            S.currentRoomZone = nil; S.currentRoamZone = nil
            S.StaminaNumberValues, S.StaminaAttrTargets = {}, {}; S.LastStaminaScan = 0; S.LastForceStamina = 0; S.LastRemoteRetry = 0
            S.lastHuntNotify = 0; S.statusUpdateFailures = 0
            S.ghostSweeperLastFlaggedBoard = nil
            S.thermometerReading = nil; S.thermometerTick = 0; S.thermometerValueObj = nil
            for tag in pairs(S.espTrackers) do clearESP(tag) end
            refreshAutoStatusUI(true)
        end
        task.wait(3)
    end
end)

refreshAutoStatusUI(true)
safeNotify({Title = "SysHub", Content = "Blair Assistant!", Duration = 5})
print("[SysHub v6.9.37] Loaded")
