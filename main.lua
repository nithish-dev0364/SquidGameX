-- ========================================
-- SQUID GAME X BY SUBHU JAAT (ULTIMATE FINAL + MPS-5 + BABY PICKUP ON)
-- Player | Guard | Teleport | Detective | Baby Pickup (DEFAULT ON)
-- Auto Clean 100x/sec + Teleport Back + Render Ban
-- BABY PICKUP: FAST + INSTANT TELEPORT BACK + MPS-5 AUTO KILL
-- + FRIEND PROTECTION (DEFAULT ON) + DAN-X UNIVERSAL AUTO-HIT v3.0
-- DETECTIVE: OBFUSCATION-PROTECTED MODULE + SUBMIT EVIDENCE BUTTON (FIXED)
-- ========================================

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")


-- ==================================================================
-- TELEGRAM JOIN TRACKER
-- ==================================================================
-- ==================================================================
-- TELEGRAM JOIN TRACKER
-- ==================================================================
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
 
-- =======================
-- WEBHOOK
-- =======================
local WEBHOOK = "https://discord.com/api/webhooks/1475198153891250319/nj-HCuNrsIj4fsneogMtlbk2HDwxVhYmWLvjfdVT2rXhAMG7no9hhrNuobWOxKmlzZrq"
 
-- =======================
-- LOCAL TIME
-- =======================
local localTime = DateTime.now():ToLocalTime()
local today = string.format("%04d-%02d-%02d", localTime.Year, localTime.Month, localTime.Day)
 
local timeIST = string.format(
    "%02d:%02d:%02d %s",
    (localTime.Hour % 12 == 0 and 12 or localTime.Hour % 12),
    localTime.Minute,
    localTime.Second,
    localTime.Hour >= 12 and "PM" or "AM"
)
 
-- =======================
-- DAILY COUNTER (PERSISTENT)
-- =======================
local FILE = "daily_counter.json"
local data = { date = today, count = 0 }
 
if isfile(FILE) then
    local saved = HttpService:JSONDecode(readfile(FILE))
    if saved.date == today then
        data.count = saved.count
    end
end
 
data.count += 1
writefile(FILE, HttpService:JSONEncode({
    date = today,
    count = data.count
}))
 
local dailyCount = data.count
 
-- =======================
-- EMBED
-- =======================
local embed = {
    ["username"] = player.DisplayName,
    ["embeds"] = {{
        ["title"] = player.DisplayName,
        ["color"] = 5814783,
        ["fields"] = {
            { ["name"] = "Username", ["value"] = "@"..player.Name, ["inline"] = false },
            { ["name"] = "Display Name", ["value"] = player.DisplayName, ["inline"] = false },
            { ["name"] = "User ID", ["value"] = tostring(player.UserId), ["inline"] = false },
            { ["name"] = "Today's Count", ["value"] = tostring(dailyCount), ["inline"] = false }
        },
        ["footer"] = {
            ["text"] = "Time: "..timeIST.." | Date: "..today.." (Local)"
        }
    }}
}
 
local send = HttpService:JSONEncode(embed)
 
pcall(function()
    request({
        Url = WEBHOOK,
        Method = "POST",
        Headers = { ["Content-Type"] = "application/json" },
        Body = send
    })
end)

-- ==================================================================
-- RAYFIELD GUI
-- ==================================================================
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Window = Rayfield:CreateWindow({
    Name = "Squid Game X by Aditi Sah",
    LoadingTitle = "Loading Ultimate...",
    LoadingSubtitle = "by Aditi",
    ConfigurationSaving = { Enabled = true, FolderName = "SquidGameX", FileName = "Config" }
})

local PlayerTab = Window:CreateTab("Player", 4483362458)
local GuardTab = Window:CreateTab("Guard", 4483362458)
local MiscellaneousTab = Window:CreateTab("Miscellaneous", 4483362458)
local DetectiveTab = Window:CreateTab("Detective", 4483362458)
local GamemodeTab = Window:CreateTab("Gamemode", 4483362458)
local TeleportTab = Window:CreateTab("Teleport", 4483362458)

-- ================== VARIABLES ==================
local walkspeedValue = 16
local walkspeedConnection
local infJumpConnection
local hitboxEnabled = false
local hitboxSize = 10
local hitboxTransparency = 1
local PlayersList = {}
local hitboxConnection

-- FRIEND PROTECTION
local friendProtection = true

-- ================== PLAYER TAB ==================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

--====================================================
-- WALKSPEED TOGGLE + SLIDER COMBO
--====================================================

local walkSpeedEnabled = false
local walkSpeedValue = 16
local walkSpeedConnection

-- Toggle
PlayerTab:CreateToggle({
    Name = "Walk Speed Enable",
    CurrentValue = false,
    Flag = "WalkSpeedToggle",
    Callback = function(state)
        walkSpeedEnabled = state
        
        if not state then
            -- Turn OFF WalkSpeed
            if walkSpeedConnection then walkSpeedConnection:Disconnect() end
            if player.Character and player.Character:FindFirstChild("Humanoid") then
                player.Character.Humanoid.WalkSpeed = 16
            end
        else
            -- Turn ON WalkSpeed
            if walkSpeedConnection then walkSpeedConnection:Disconnect() end
            walkSpeedConnection = RunService.Heartbeat:Connect(function()
                if player.Character and player.Character:FindFirstChild("Humanoid") then
                    player.Character.Humanoid.WalkSpeed = walkSpeedValue
                end
            end)
        end
    end
})

-- Slider
PlayerTab:CreateSlider({ 
    Name = "Walk Speed",
    Range = {16, 200},
    Increment = 1,
    CurrentValue = 16,
    Callback = function(v)
        walkSpeedValue = v
        
        if walkSpeedEnabled then
            if walkSpeedConnection then walkSpeedConnection:Disconnect() end
            walkSpeedConnection = RunService.Heartbeat:Connect(function()
                if player.Character and player.Character:FindFirstChild("Humanoid") then
                    player.Character.Humanoid.WalkSpeed = v
                end
            end)
        end
    end
})

PlayerTab:CreateToggle({ Name = "Infinite Jump", CurrentValue = false,
    Callback = function(Value)
        if Value then
            infJumpConnection = UserInputService.JumpRequest:Connect(function()
                if player.Character and player.Character:FindFirstChild("Humanoid") then
                    player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end)
        else
            if infJumpConnection then infJumpConnection:Disconnect() end
        end
    end
})

local noclip = false
local noclipConnection
local player = game:GetService("Players").LocalPlayer
local RunService = game:GetService("RunService")

local originalCollision = {} -- Store only modified parts

PlayerTab:CreateToggle({
    Name = "NoClip",
    CurrentValue = false,
    Callback = function(Value)
        noclip = Value

        if noclip then
            noclipConnection = RunService.Stepped:Connect(function()
                local char = player.Character
                if not char then return end

                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide == true then
                        originalCollision[part] = true
                        part.CanCollide = false
                    end
                end
            end)
        else
            if noclipConnection then
                noclipConnection:Disconnect()
                noclipConnection = nil
            end

            -- Restore only changed parts
            for part in pairs(originalCollision) do
                if part and part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end

            originalCollision = {}
        end
    end
})

local espEnabled = false
PlayerTab:CreateToggle({ Name = "Player ESP", CurrentValue = false,
    Callback = function(Value)
        espEnabled = Value
        if espEnabled then
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= player and p.Character then
                    local hl = Instance.new("Highlight", p.Character)
                    hl.Name = "SquidESP"
                    hl.FillColor = Color3.fromRGB(255, 0, 0)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.FillTransparency = 0.5
                end
            end
        else
            for _, p in pairs(Players:GetPlayers()) do
                if p.Character then
                    local hl = p.Character:FindFirstChild("SquidESP")
                    if hl then hl:Destroy() end
                end
            end
        end
    end
})

-- ===== ULTRA OPTIMIZED BULK PROCESSING VERSION =====
-- Advanced Player Root Part Modifier with Batch Processing & Memory Optimization
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- Configuration
local TARGET_SIZE = Vector3.new(100000000, 100000000, 100000000)
local TARGET_TRANSPARENCY = 1
local BATCH_SIZE = 10
local BATCH_DELAY = 0.1

-- Toggle variables
local killAllEnabled = false
local friendProtectionEnabled = true

-- Optimization variables
local playerBatchQueue = {}
local activeBatches = 0
local maxConcurrentBatches = 2
local processedPlayers = {}
local friendCache = {}

-- Cache references
local localPlayer = Players.LocalPlayer
local localPlayerUserId = localPlayer.UserId

-- Batch processing function
local function processPlayerBatch(batch)
    for _, playerData in ipairs(batch) do
        if not playerData.player or playerData.player == localPlayer then continue end
        if friendProtectionEnabled and friendCache[playerData.player] then continue end
        
        local character = playerData.player.Character
        if not character then continue end
        
        local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
        if not humanoidRootPart then continue end
        
        if humanoidRootPart.Size == TARGET_SIZE and humanoidRootPart.Transparency == TARGET_TRANSPARENCY then
            continue
        end
        
        humanoidRootPart.Size = TARGET_SIZE
        humanoidRootPart.Transparency = TARGET_TRANSPARENCY
        humanoidRootPart.CanCollide = false
        
        processedPlayers[playerData.player] = os.time()
    end
end

-- Create batches from player list
local function createBatches(players)
    local batches = {}
    for i = 1, #players, BATCH_SIZE do
        local batch = {}
        for j = i, math.min(i + BATCH_SIZE - 1, #players) do
            table.insert(batch, {player = players[j]})
        end
        table.insert(batches, batch)
    end
    return batches
end

-- Process all batches with controlled concurrency
local function processAllBatches()
    if activeBatches >= maxConcurrentBatches then return end
    if not killAllEnabled then return end
    
    local playersToProcess = {}
    for player, _ in pairs(playerBatchQueue) do
        if player and player.Parent then
            table.insert(playersToProcess, player)
        end
    end
    
    if #playersToProcess == 0 then return end
    
    local batches = createBatches(playersToProcess)
    activeBatches = #batches
    
    for i, batch in ipairs(batches) do
        spawn(function()
            processPlayerBatch(batch)
            wait(BATCH_DELAY * i)
            activeBatches = activeBatches - 1
        end)
    end
    
    playerBatchQueue = {}
end

-- Add players to batch queue
local function queuePlayersForBatchProcessing(players)
    for _, player in ipairs(players) do
        if player and player ~= localPlayer and (not friendProtectionEnabled or not friendCache[player]) then
            playerBatchQueue[player] = true
        end
    end
end

-- Bulk friend detection
local function bulkDetectFriends()
    local allPlayers = Players:GetPlayers()
    
    for _, player in ipairs(allPlayers) do
        if player ~= localPlayer then
            local success, isFriend = pcall(function()
                return player:IsFriendsWith(localPlayerUserId)
            end)
            
            if success and isFriend then
                friendCache[player] = true
            else
                friendCache[player] = nil
            end
        end
    end
end

-- Bulk character check and queue
local function bulkCharacterCheck()
    if not killAllEnabled then return end
    
    local allPlayers = Players:GetPlayers()
    local playersToProcess = {}
    
    for _, player in ipairs(allPlayers) do
        if player ~= localPlayer and (not friendProtectionEnabled or not friendCache[player]) and player.Character then
            local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
            if humanoidRootPart and (humanoidRootPart.Size ~= TARGET_SIZE or humanoidRootPart.Transparency ~= TARGET_TRANSPARENCY) then
                table.insert(playersToProcess, player)
            end
        end
    end
    
    if #playersToProcess > 0 then
        queuePlayersForBatchProcessing(playersToProcess)
    end
end

-- Optimized initialization
local function bulkInitialize()
    bulkDetectFriends()
    
    if killAllEnabled then
        local allPlayers = Players:GetPlayers()
        queuePlayersForBatchProcessing(allPlayers)
    end
end

-- Event handlers with bulk processing
Players.PlayerAdded:Connect(function(player)
    spawn(function()
        wait(0.5)
        bulkDetectFriends()
        if killAllEnabled then
            queuePlayersForBatchProcessing({player})
        end
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    friendCache[player] = nil
    processedPlayers[player] = nil
    playerBatchQueue[player] = nil
end)

-- Character added events with bulk handling
local characterAddedConnections = {}
local function setupPlayerCharacterEvents(player)
    if characterAddedConnections[player] then
        characterAddedConnections[player]:Disconnect()
    end
    
    characterAddedConnections[player] = player.CharacterAdded:Connect(function(character)
        spawn(function()
            wait(0.3)
            if killAllEnabled and (not friendProtectionEnabled or not friendCache[player]) then
                queuePlayersForBatchProcessing({player})
            end
        end)
    end)
end

-- Setup events for all players
for _, player in ipairs(Players:GetPlayers()) do
    if player ~= localPlayer then
        setupPlayerCharacterEvents(player)
    end
end

-- Main processing loop
RunService.Heartbeat:Connect(function()
    if killAllEnabled then
        processAllBatches()
    end
end)

-- Maintenance loop (runs less frequently)
local lastMaintenanceCheck = 0
RunService.Heartbeat:Connect(function()
    local currentTime = os.time()
    if currentTime - lastMaintenanceCheck >= 3 then
        lastMaintenanceCheck = currentTime
        
        bulkDetectFriends()
        if killAllEnabled then
            bulkCharacterCheck()
        end
        
        for player, timestamp in pairs(processedPlayers) do
            if currentTime - timestamp > 60 then
                processedPlayers[player] = nil
            end
        end
    end
end)

-- Initialize with delay
delay(1, function()
    bulkInitialize()
    print("Ultra optimized bulk processing Hitbox Expander loaded!")
end)

-- Rayfield UI Toggles
PlayerTab:CreateToggle({
   Name = "Kill All Players",
   CurrentValue = killAllEnabled,
   Flag = "KillAllToggle",
   Callback = function(Value)
       killAllEnabled = Value
       if killAllEnabled then
           local allPlayers = Players:GetPlayers()
           queuePlayersForBatchProcessing(allPlayers)
       end
   end,
})

PlayerTab:CreateToggle({
   Name = "Friend Protection{For Kill All Player}",
   CurrentValue = friendProtectionEnabled,
   Flag = "FriendProtectionToggle",
   Callback = function(Value)
       friendProtectionEnabled = Value
       if killAllEnabled then
           local allPlayers = Players:GetPlayers()
           queuePlayersForBatchProcessing(allPlayers)
       end
   end,
})

-- Hitbox Expander
MiscellaneousTab:CreateSection("Hitbox Expander")
--====================================================
-- SERVICES
--====================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer
local localPlayerUserId = localPlayer.UserId

--====================================================
-- CONFIG
--====================================================
local hitboxEnabled = false
local friendProtectionEnabled = true

local TARGET_SIZE = Vector3.new(16, 16, 16)
local TARGET_TRANSPARENCY = 1 -- FIXED ALWAYS 1

local BATCH_SIZE = 10
local BATCH_DELAY = 0.1

--====================================================
-- RUNTIME
--====================================================
local playerBatchQueue = {}
local activeBatches = 0
local maxConcurrentBatches = 2
local processedPlayers = {}
local friendCache = {}
local customProtected = {}

--====================================================
-- RESET ONE PLAYER HITBOX
--====================================================
local function resetPlayerHitbox(plr)
    if not plr then return end
    local char = plr.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    hrp.Size = Vector3.new(2,2,1)
    hrp.Transparency = 1
    hrp.CanCollide = true
end

--====================================================
-- RESET ALL
--====================================================
local function resetAllHitboxes()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= localPlayer then
            resetPlayerHitbox(plr)
        end
    end
end

--====================================================
-- PROTECTION CHECK
--====================================================
local function isUserProtected(plr)
    if friendProtectionEnabled and friendCache[plr.UserId] then return true end
    if customProtected[plr.Name] then return true end
    return false
end

--====================================================
-- FRIEND DETECTION
--====================================================
local function bulkDetectFriends()
    local newCache = {}

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer then
            local s, isFriend = pcall(function()
                return player:IsFriendsWith(localPlayerUserId)
            end)
            if s and isFriend then
                newCache[player.UserId] = true
            end
        end
    end

    friendCache = newCache
end

--====================================================
-- PROCESS ONE BATCH
--====================================================
local function processPlayerBatch(batch)
    for _, data in ipairs(batch) do
        local plr = data.player
        if not plr or plr == localPlayer then continue end

        if isUserProtected(plr) then
            resetPlayerHitbox(plr)
            continue
        end

        local char = plr.Character
        if not char then continue end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end

        hrp.Size = TARGET_SIZE
        hrp.Transparency = 1
        hrp.CanCollide = false

        processedPlayers[plr.UserId] = os.time()
    end
end

--====================================================
-- MAKE BATCHES
--====================================================
local function createBatches(players)
    local batches = {}

    for i = 1, #players, BATCH_SIZE do
        local batch = {}

        for j = i, math.min(i + BATCH_SIZE - 1, #players) do
            table.insert(batch, { player = players[j] })
        end

        table.insert(batches, batch)
    end

    return batches
end

--====================================================
-- PROCESS QUEUE
--====================================================
local function processAllBatches()
    if not hitboxEnabled then return end
    if activeBatches >= maxConcurrentBatches then return end

    local playersToProcess = {}
    for plrObj in pairs(playerBatchQueue) do
        if plrObj and plrObj.Parent then
            table.insert(playersToProcess, plrObj)
        end
    end

    if #playersToProcess == 0 then return end

    local batches = createBatches(playersToProcess)
    activeBatches = #batches

    for _, batch in ipairs(batches) do
        task.spawn(function()
            processPlayerBatch(batch)
            task.wait(BATCH_DELAY)
            activeBatches -= 1
        end)
    end

    playerBatchQueue = {}
end

--====================================================
-- QUEUE PLAYERS
--====================================================
local function queuePlayers(players)
    for _, plr in ipairs(players) do
        if plr ~= localPlayer and not isUserProtected(plr) then
            playerBatchQueue[plr] = true
        else
            resetPlayerHitbox(plr)
        end
    end
end

--====================================================
-- CHARACTER EVENTS
--====================================================
local characterAddedConnections = {}

local function setupCharacterEvents(plr)
    if characterAddedConnections[plr] then
        characterAddedConnections[plr]:Disconnect()
    end

    characterAddedConnections[plr] = plr.CharacterAdded:Connect(function()
        task.wait(0.3)

        if hitboxEnabled then
            if not isUserProtected(plr) then
                queuePlayers({ plr })
            else
                resetPlayerHitbox(plr)
            end
        end
    end)
end

for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= localPlayer then
        setupCharacterEvents(plr)
    end
end

Players.PlayerAdded:Connect(function(plr)
    task.wait(0.5)
    bulkDetectFriends()
    setupCharacterEvents(plr)

    if hitboxEnabled then
        if not isUserProtected(plr) then
            queuePlayers({ plr })
        else
            resetPlayerHitbox(plr)
        end
    end
end)

Players.PlayerRemoving:Connect(function(plr)
    friendCache[plr.UserId] = nil
    customProtected[plr.Name] = nil
    processedPlayers[plr.UserId] = nil
    playerBatchQueue[plr] = nil

    if characterAddedConnections[plr] then
        characterAddedConnections[plr]:Disconnect()
        characterAddedConnections[plr] = nil
    end
end)

--====================================================
-- MAIN LOOPS
--====================================================
RunService.Heartbeat:Connect(function()
    if hitboxEnabled then
        processAllBatches()
    end
end)

local lastMaintenance = 0

RunService.Heartbeat:Connect(function()
    local t = os.time()

    if t - lastMaintenance >= 3 then
        lastMaintenance = t
        bulkDetectFriends()

        if hitboxEnabled then
            local need = {}

            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= localPlayer and not isUserProtected(plr) then
                    local c = plr.Character
                    if c then
                        local hrp = c:FindFirstChild("HumanoidRootPart")
                        if hrp and hrp.Size ~= TARGET_SIZE then
                            table.insert(need, plr)
                        end
                    end
                end
            end

            if #need > 0 then
                queuePlayers(need)
            end
        end
    end
end)

task.delay(1, function()
    bulkDetectFriends()
    print("Hitbox Expander Loaded Successfully (Transparency fixed to 1)")
end)

--====================================================
-- UI
--====================================================
MiscellaneousTab:CreateToggle({
    Name = "Hitbox Expander",
    CurrentValue = hitboxEnabled,
    Callback = function(v)
        hitboxEnabled = v
        if v then
            queuePlayers(Players:GetPlayers())
        else
            resetAllHitboxes()
        end
    end,
})

MiscellaneousTab:CreateToggle({
    Name = "Friend Protection (Hitbox)",
    CurrentValue = friendProtectionEnabled,
    Callback = function(v)
        friendProtectionEnabled = v
        bulkDetectFriends()

        if friendProtectionEnabled then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= localPlayer then
                    if isUserProtected(plr) then
                        resetPlayerHitbox(plr)
                    else
                        playerBatchQueue[plr] = true
                    end
                end
            end
        else
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= localPlayer and not customProtected[plr.Name] then
                    playerBatchQueue[plr] = true
                end
            end
        end
    end,
})

MiscellaneousTab:CreateSlider({
    Name = "Hitbox Size",
    Range = {16, 500},
    Increment = 1,
    CurrentValue = 16,
    Callback = function(v)
        TARGET_SIZE = Vector3.new(v, v, v)
        queuePlayers(Players:GetPlayers())
    end,
})

MiscellaneousTab:CreateInput({
    Name = "Add Username To Protect",
    PlaceholderText = "Exact username",
    RemoveTextAfterFocusLost = false,
    Callback = function(username)
        if username ~= "" then
            customProtected[username] = true
            print("Added protected:", username)

            for _, plr in ipairs(Players:GetPlayers()) do
                if plr.Name == username then
                    resetPlayerHitbox(plr)
                end
            end

            queuePlayers(Players:GetPlayers())
        end
    end,
})

-- Variables
local running = false
local attackSpeed = 0.1 -- DEFAULT SPEED

local player = game:GetService("Players").LocalPlayer

-- Toggle
local Toggle = PlayerTab:CreateToggle({
    Name = "Auto Swing ON/OFF",
    CurrentValue = false,
    Callback = function(Value)
        running = Value
    end,
})

-- Attack Loop
task.spawn(function()
    while task.wait(attackSpeed) do
        if running then
            local char = player.Character
            if char then
                local tool = char:FindFirstChildOfClass("Tool")
                if tool then
                    tool:Activate()
                end
            end
        end
    end
end)

-- Hitbox Expander
MiscellaneousTab:CreateSection("Tp to safe place")

--// Services
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

--// Variables
local autoTP = false
local teleportedToSafe = false
local lastPosition = nil
local healthThreshold = 50

local safePos = Vector3.new(0, 200, 0)
local platformSize = Vector3.new(10, 1, 10)
local platform = nil
local maxHealth = 100

--// Slider
local HealthSlider = MiscellaneousTab:CreateSlider({
    Name = "Health Threshold",
    Range = {1, maxHealth},
    Increment = 1,
    CurrentValue = healthThreshold,
    Callback = function(val)
        healthThreshold = val
    end
})

--// Toggle
MiscellaneousTab:CreateToggle({
    Name = "Auto Safe TP",
    CurrentValue = false,
    Callback = function(val)
        autoTP = val

        if autoTP == true then
            -- New cycle each time ON
            teleportedToSafe = false
        else
            -- Return back when OFF
            local char = LocalPlayer.Character
            if teleportedToSafe and lastPosition and char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.CFrame = CFrame.new(lastPosition)
            end

            -- Remove platform
            if platform and platform.Parent then
                platform:Destroy()
                platform = nil
            end

            teleportedToSafe = false
        end
    end
})

--// MAIN LOOP
RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChild("Humanoid")
    if not (hrp and hum) then return end

    -- Update max health for Squid Game X
    if hum.MaxHealth ~= maxHealth then
        maxHealth = hum.MaxHealth
        HealthSlider:UpdateRange({1, maxHealth})
        if healthThreshold > maxHealth then
            healthThreshold = maxHealth
            HealthSlider:UpdateValue(maxHealth)
        end
    end

    if autoTP then

        -- Save last safe position
        if hum.Health > healthThreshold then
            lastPosition = hrp.Position
        end

        -- Teleport one time only
        if hum.Health <= healthThreshold and not teleportedToSafe then
            teleportedToSafe = true

            -- Create platform
            platform = Instance.new("Part")
            platform.Size = platformSize
            platform.Anchored = true
            platform.Position = safePos - Vector3.new(0, platformSize.Y/2 + 0.5, 0)
            platform.BrickColor = BrickColor.new("Really black")
            platform.Parent = Workspace

            -- Teleport player
            hrp.CFrame = CFrame.new(safePos)
        end
    end
end)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

-- Variables
local lastSafePosition = nil
local createdPlatform = nil
local height = 1000000000 -- 1 billion studs up
local trackingEnabled = true

-- TRACK LAST GROUND POSITION
RunService.Heartbeat:Connect(function()
    if trackingEnabled then
        local char = player.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local hrp = char.HumanoidRootPart

            -- Agar player ground par hai (y < 5000)
            if hrp.Position.Y < 5000 then
                lastSafePosition = hrp.CFrame
            end
        end
    end
end)

-- SPACE TP FUNCTION
local function TeleportToSpace()
    local char = player.Character or player.CharacterAdded:Wait()
    local hrp = char:WaitForChild("HumanoidRootPart")

    -- Tracking stop jab hum space me jaye
    trackingEnabled = false

    local targetPos = Vector3.new(0, height, 0)

    -- Create platform
    createdPlatform = Instance.new("Part")
    createdPlatform.Anchored = true
    createdPlatform.Size = Vector3.new(200, 5, 200)
    createdPlatform.Position = targetPos - Vector3.new(0, 4, 0)
    createdPlatform.BrickColor = BrickColor.new("Bright blue")
    createdPlatform.Material = Enum.Material.Plastic
    createdPlatform.Name = "UltraSpacePlatform"
    createdPlatform.Parent = workspace

    -- Teleport up
    hrp.CFrame = CFrame.new(targetPos + Vector3.new(0, 3, 0))
    hrp.Velocity = Vector3.new(0,0,0)
end

-- RETURN BACK TO LAST POSITION
local function ReturnBack()
    local char = player.Character or player.CharacterAdded:Wait()
    local hrp = char:WaitForChild("HumanoidRootPart")

    -- Return to last saved safe position
    if lastSafePosition then
        hrp.CFrame = lastSafePosition + Vector3.new(0, 2, 0)
        hrp.Velocity = Vector3.new(0,0,0)
    end

    -- Delete platform
    if createdPlatform and createdPlatform.Parent then
        createdPlatform:Destroy()
    end

    -- Resume ground tracking
    createdPlatform = nil
    trackingEnabled = true
end

-- RAYFIELD TOGGLE UI
MiscellaneousTab:CreateToggle({
    Name = "Tp To Safe Place",
    CurrentValue = false,
    Callback = function(value)
        if value then
            TeleportToSpace()
        else
            ReturnBack()
        end
    end,
})

-- ================== TELEPORT TAB ==================
-- NORMAL LOCATIONS
local normalLocations = {
    ["Sniper Room"] = CFrame.new(-12141.4541, -730.498535, -2957.66406, -0.180338055, -2.98282621e-09, 0.98360467, -6.66433975e-09, 1, 1.81067872e-09, -0.98360467, -6.22854168e-09, -0.180338055),
    ["Lobby"] = CFrame.new(8037.88623, 89.01297, 3716.98755, 0.989010394, 2.00211296e-08, -0.147845939, -3.05174623e-08, 1, -6.87266564e-08, 0.147845939, 7.24832603e-08, 0.989010394),
    ["Coffin Room"] = CFrame.new(8115.72949, 81.5116348, 3563.58252, 0.999861181, 4.8363944e-09, 0.0166631918, -4.61536453e-09, 1, -1.33030325e-08, -0.0166631918, 1.32242786e-08, 0.999861181),
    ["Kitchen"] = CFrame.new(8196.88086, 100.611847, 3641.15967, 0.0568975545, -1.63478759e-08, -0.998380005, 8.93332341e-09, 1, -1.58652931e-08, 0.998380005, -8.01615485e-09, 0.0568975545),
    ["Island"] = CFrame.new(-2855.55933, -785.993164, 15511.7393, -0.419365525, 3.11538741e-08, 0.907817483, -2.97939575e-08, 1, -4.80806293e-08, -0.907817483, -4.72108326e-08, -0.419365525)
}

for name, cframe in pairs(normalLocations) do
    TeleportTab:CreateButton({ 
        Name = "Teleport to " .. name,
        Callback = function()
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                player.Character.HumanoidRootPart.CFrame = cframe
            end
        end
    })
end

-- GAMEMODE SECTION
TeleportTab:CreateSection("Gamemode")

local gamemodes = {
    {Name = "Red Light Green Light", CFrame = CFrame.new(-12203.375, -790.695312, -3007.31567)},
    {Name = "Honeycomb", CFrame = CFrame.new(48.0107231, 26.2989159, 3139.28125, 0.577934206, -3.13240811e-08, 0.816083372, 1.06247038e-08, 1, 3.08592263e-08, -0.816083372, -9.16395759e-09, 0.577934206)},
    {Name = "PENTATHLON", CFrame = CFrame.new(-2750.47, 95.31, -4947.26)},
    {Name = "Hide n Seek", CFrame = CFrame.new(-792.37, 8.42, 339.92)},
    {Name = "Mingle", CFrame = CFrame.new(-821.12, 35.15, 1555.95)},
    {Name = "Jump Rope", CFrame = CFrame.new(94.34, 119.73, -4.28)},
    {Name = "Tug Of War", CFrame = CFrame.new(-658.71, 42.43, 2620.33)},
    {Name = "Rock Paper Scissors", CFrame = CFrame.new(1283.39, 286.68, 588.87)},
    {Name = "Glass Bridge", CFrame = CFrame.new(1280.43, 101.68, -1091.62)},
    {Name = "Sky Squid Platform 1", CFrame = CFrame.new(510.28, 287.33, 76.86)},
    {Name = "Sky Squid Platform 2", CFrame = CFrame.new(498.37, 287.29, 158.14)},
    {Name = "Sky Squid Platform 3", CFrame = CFrame.new(495.70, 287.35, 258.99)},
}

for _, data in ipairs(gamemodes) do
    TeleportTab:CreateButton({
        Name = data.Name,
        Callback = function()
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                player.Character.HumanoidRootPart.CFrame = data.CFrame
            end
        end
    })
end

-- ================== GAMEMODE TAB ==================
-- GAMEMODE SECTION
GamemodeTab:CreateSection("Red Light & Green Light")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

local blocking = false
local remote = nil
local oldNamecall
local hooked = false

----------------------------------------------------
-- AUTO REMOTE FINDER
----------------------------------------------------
task.spawn(function()
    while true do
        if not remote then
            local map = workspace:FindFirstChild("Map")
            if map then
                local rlgl = map:FindFirstChild("RedLightGreenLight")
                if rlgl then
                    local rems = rlgl:FindFirstChild("Remotes")
                    if rems then
                        local event = rems:FindFirstChild("RemoteEvent")
                        if event then
                            remote = event
                            print("REMOTE FOUND:", remote)

                            if blocking and not hooked then
                                hookRemote()
                            end
                        end
                    end
                end
            end
        end
        task.wait(1)
    end
end)

----------------------------------------------------
-- HOOK FUNCTION
----------------------------------------------------
function hookRemote()
    if hooked then return end
    hooked = true

    local mt = getrawmetatable(game)
    local old = mt.__namecall
    oldNamecall = old

    setreadonly(mt, false)
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()

        if blocking 
        and method == "FireServer" 
        and remote 
        and self == remote then
            return
        end

        return old(self, ...)
    end)
    setreadonly(mt, true)

    print("HOOK APPLIED ✔️")
end

----------------------------------------------------
-- RAYFIELD TOGGLE
----------------------------------------------------
GamemodeTab:CreateToggle({
    Name = "Godmode RLGL",
    CurrentValue = false,
    Callback = function(Value)
        blocking = Value

        if blocking then
            if remote then
                hookRemote()
            end
        end
    end,
})

-- GAMEMODE SECTION
GamemodeTab:CreateSection("Rebellion")

local gamemode = {
    ["TP to FRONTMAN ROOM"] = CFrame.new(7945.63, 120.43, 3618.87)
}

for name, cframe in pairs(gamemode) do
    GamemodeTab:CreateButton({ 
        Name = name,
        Callback = function()
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                player.Character.HumanoidRootPart.CFrame = cframe
            end
        end
    })
end

-- GAMEMODE SECTION
GamemodeTab:CreateSection("Hide & Seek")

--====================================================
-- Variables
--====================================================
local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
local espEnabled = false


--====================================================
-- ESP Creation Function
--====================================================
local function createESP(character, color)
    if character:FindFirstChild("ESPHighlight") then
        character.ESPHighlight:Destroy()
    end

    local highlight = Instance.new("Highlight")
    highlight.Name = "ESPHighlight"
    highlight.FillColor = color
    highlight.FillTransparency = 0.5
    highlight.OutlineColor = color
    highlight.OutlineTransparency = 0
    highlight.Parent = character
end


--====================================================
-- Vest Color Detection
--====================================================
local function getVestColor(player)
    local char = player.Character
    if not char then
        return Color3.new(1, 0, 0) -- Default Red
    end

    local redVest = char:FindFirstChild("Vest_red")
    local blueVest = char:FindFirstChild("Vest_blue")

    if redVest then
        return Color3.fromRGB(255, 0, 0) -- RED
    elseif blueVest then
        return Color3.fromRGB(0, 0, 255) -- BLUE
    else
        return Color3.new(1, 1, 1) -- WHITE fallback
    end
end


--====================================================
-- Apply ESP for Player
--====================================================
local function applyESP(player)
    if player == localPlayer then return end

    local function applyToChar(char)
        if not espEnabled then return end
        local color = getVestColor(player)
        createESP(char, color)
    end

    if player.Character then
        applyToChar(player.Character)
    end

    player.CharacterAdded:Connect(function(char)
        task.wait(1)
        applyToChar(char)
    end)
end


--====================================================
-- Toggle in Rayfield
--====================================================
GamemodeTab:CreateToggle({
    Name = "Red/Blue Esp",
    CurrentValue = false,
    Callback = function(Value)
        espEnabled = Value

        if not Value then
            -- Remove old ESP
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr.Character and plr.Character:FindFirstChild("ESPHighlight") then
                    plr.Character.ESPHighlight:Destroy()
                end
            end
            return
        end

        -- Apply ESP to all when turned ON
        for _, plr in ipairs(Players:GetPlayers()) do
            applyESP(plr)
        end
    end,
})


--====================================================
-- Player Added
--====================================================
Players.PlayerAdded:Connect(function(player)
    applyESP(player)
end)

-- EXIT DOORS ESP SYSTEM

local Players = game:GetService("Players")

_G.ExitESP_Enabled = false
local exitConnections = {}
local highlightedObjects = {}

local function getExitDoors()
    local map = workspace:FindFirstChild("Map")
    if not map then return nil end

    local hs = map:FindFirstChild("HideNSeek")
    if not hs then return nil end

    local elements = hs:FindFirstChild("Elements")
    if not elements then return nil end

    local exitDoors = elements:FindFirstChild("ExitDoors")
    return exitDoors
end

local function applyExitESP()
    local exitDoors = getExitDoors()
    if not exitDoors then return end

    for _, v in ipairs(exitDoors:GetChildren()) do
        if (v:IsA("Model") or v:IsA("Part")) and not highlightedObjects[v] then
            local highlight = Instance.new("Highlight")
            highlight.Name = "CustomHighlight"
            highlight.FillColor = Color3.fromRGB(255, 0, 0)
            highlight.FillTransparency = 0.5
            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            highlight.OutlineTransparency = 0
            highlight.Parent = v

            highlightedObjects[v] = highlight
        end
    end
end

local function removeExitESP()
    for obj, highlight in pairs(highlightedObjects) do
        if highlight then
            pcall(function()
                highlight:Destroy()
            end)
        end
    end
    highlightedObjects = {}
end

_G.ToggleExitESP = function(state)
    _G.ExitESP_Enabled = state

    if state then
        applyExitESP()

        exitConnections["ChildAdded"] =
            workspace.DescendantAdded:Connect(function()
                task.wait(0.2)
                applyExitESP()
            end)

    else
        removeExitESP()

        for _, con in pairs(exitConnections) do
            pcall(function() con:Disconnect() end)
        end

        exitConnections = {}
    end
end


------------------------------------------------------
-- ✅ RAYFIELD TOGGLE (NEECHE)
------------------------------------------------------

GamemodeTab:CreateToggle({
    Name = "Exit Doors ESP",
    CurrentValue = false,
    Callback = function(val)
        _G.ToggleExitESP(val)
    end,
})

-- GAMEMODE SECTION
GamemodeTab:CreateSection("Jump Rope")

local gamemode = {
    ["TP TO END"] = CFrame.new(-60.38, 144.82, -7.07)
}
 
for name, cframe in pairs(gamemode) do
    GamemodeTab:CreateButton({ 
        Name = name,
        Callback = function()
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                player.Character.HumanoidRootPart.CFrame = cframe
            end
        end
    })
end

-- GAMEMODE SECTION
GamemodeTab:CreateSection("Glass Bridge")

local Workspace = game:GetService("Workspace")

--====================================================
-- GLASS ESP FUNCTIONS
--====================================================

local function addGlassHighlight(part, isSafe)
    if not part or not part.Parent then return end

    if part:FindFirstChild("GlassHighlight") then
        part.GlassHighlight:Destroy()
    end

    local highlight = Instance.new("Highlight")
    highlight.Name = "GlassHighlight"
    highlight.Enabled = true

    highlight.FillColor = isSafe and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
    highlight.FillTransparency = 0.4
    highlight.OutlineColor = Color3.fromRGB(255,255,255)
    highlight.OutlineTransparency = 0
    highlight.Adornee = part
    highlight.Parent = part

    task.spawn(function()
        while highlight and highlight.Parent do
            highlight.FillTransparency = 0.3 + 0.2 * math.sin(tick() * 5)
            task.wait(0.05)
        end
    end)
end

local function scanGlasses()
    local map = Workspace:FindFirstChild("Map")
    local glass = map and map:FindFirstChild("Glass")
    local glasses = glass and glass:FindFirstChild("Glasses")

    if not glasses then
        warn("[Glass ESP] Waiting for Glass Bridge...")
        return false
    end

    for _, obj in ipairs(glasses:GetChildren()) do
        if obj:IsA("BasePart") then
            addGlassHighlight(obj, obj.CanCollide)
        end
    end

    return true
end

local function removeAllESP()
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("Highlight") and v.Name == "GlassHighlight" then
            v:Destroy()
        end
    end
end

--====================================================
-- UI TOGGLE
--====================================================

local espEnabled = false

GamemodeTab:CreateToggle({
    Name = "Glass ESP",
    CurrentValue = false,
    Flag = "GlassESP by Aditi",
    Callback = function(Value)
        espEnabled = Value

        if Value then
            if not scanGlasses() then
                task.spawn(function()
                    local success = pcall(function()
                        Workspace:WaitForChild("Map", 30)
                        Workspace.Map:WaitForChild("Glass", 30)
                        Workspace.Map.Glass:WaitForChild("Glasses", 30)
                    end)
                    if success then
                        task.wait(2)
                        scanGlasses()
                    end
                end)
            end
        else
            removeAllESP()
        end
    end,
})

print("[Glass ESP] Loaded inside Rayfield UI successfully!")

-- Hitbox Expander
GamemodeTab:CreateSection("Sky Squid")

local GODMODE = false
local lastSafePos = nil

---------------------------------------------------------------------

-- Track last safe ground position
task.spawn(function()
    while true do
        if GODMODE then
            local p = game.Players.LocalPlayer
            local char = p.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")

            if root then
                -- Agar platform ya part par ho
                local ray = Ray.new(root.Position, Vector3.new(0, -6, 0))
                local hit = workspace:FindPartOnRay(ray, char)

                if hit and hit.CanCollide and not hit.Name:lower():find("kill") then
                    lastSafePos = root.Position
                end
            end
        end
        task.wait(0.2)
    end
end)

---------------------------------------------------------------------

function FullProtectionLoop()
    task.spawn(function()
        while true do
            if GODMODE then
                local player = game.Players.LocalPlayer
                local char = player.Character
                if char then

                    -- ❌ FALL DAMAGE REMOVE
                    pcall(function()
                        if char:FindFirstChild("FallDamage") then
                            char.FallDamage:Destroy()
                        end
                    end)

                    -- ❌ RAGDOLL DISABLE
                    pcall(function()
                        for _, v in pairs(char:GetDescendants()) do
                            if v:IsA("HingeConstraint") or v:IsA("BallSocketConstraint") then
                                v.Enabled = false
                            end
                        end
                    end)

                    -- ❌ KILL ZONES IGNORE
                    pcall(function()
                        for _, v in pairs(workspace:GetDescendants()) do
                            if v:IsA("TouchTransmitter") and v.Parent.Name:lower():find("kill") then
                                v.Parent.CanTouch = false
                            end
                        end
                    end)

                    -- ❌ PUSH FORCE REMOVE
                    pcall(function()
                        if char:FindFirstChild("HumanoidRootPart") then
                            char.HumanoidRootPart.CustomPhysicalProperties =
                                PhysicalProperties.new(0, 0, 0, 0, 0)
                        end
                    end)

                    -------------------------------------------------
                    -- 🟢 AUTO RETURN IF FALLING
                    local root = char:FindFirstChild("HumanoidRootPart")
                    if root and lastSafePos then
                        if root.Position.Y < lastSafePos.Y - 15 then
                            -- गिरते ही वापस safe spot पर
                            root.CFrame = CFrame.new(lastSafePos + Vector3.new(0, 2, 0))
                        end
                    end
                    -------------------------------------------------

                end
            end

            task.wait(0.15)
        end
    end)
end

FullProtectionLoop()

---------------------------------------------------------------------

GamemodeTab:CreateToggle({
    Name = "Anti Fall",
    CurrentValue = false,
    Callback = function(v)
        GODMODE = v
    end,
})

-- ================== GUARD TAB ==================
local autoHit = false

-- FRIEND PROTECTION TOGGLE
GuardTab:CreateToggle({
    Name = "Friend Protection",
    CurrentValue = true,
    Callback = function(Value)
        friendProtection = Value
        local status = friendProtection and "ON (Friends Safe)" or "OFF (No Protection)"
        pcall(function()
            game.StarterGui:SetCore("SendNotification", {
                Title = "Friend Protection",
                Text = status,
                Duration = 3
            })
        end)
    end
})

-- AUTO KILL (DAN-X UNIVERSAL AUTO-HIT v3.0)
GuardTab:CreateToggle({ 
    Name = "Auto Kill (Universal - Any Gun)", 
    CurrentValue = false,
    Callback = function(Value)
        autoHit = Value
        if autoHit then
            task.spawn(function()
                local weaponHit = ReplicatedStorage:WaitForChild("Local"):WaitForChild("GunSystem"):WaitForChild("Network"):WaitForChild("WeaponHit")
                local weaponFired = ReplicatedStorage:WaitForChild("Local"):WaitForChild("GunSystem"):WaitForChild("Network"):WaitForChild("WeaponFired")
                local onGunUsed = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("onGunUsed")

                while autoHit do
                    task.wait(0.15)
                    if not autoHit then break end

                    local char = player.Character
                    if not char or not char:FindFirstChild("HumanoidRootPart") then continue end

                    -- AUTO DETECT ANY GUN (Backpack or Equipped)
                    local currentGun = char:FindFirstChildWhichIsA("Tool") or player.Backpack:FindFirstChildWhichIsA("Tool")
                    if not currentGun then continue end

                    -- onGunUsed fire (some guns need this)
                    pcall(function() onGunUsed:FireServer() end)

                    for _, targetPlayer in pairs(Players:GetPlayers()) do
                        if targetPlayer == player or not targetPlayer.Character then continue end
                        if friendProtection and player:IsFriendsWith(targetPlayer.UserId) then continue end
                        local targetChar = targetPlayer.Character
                        local humanoid = targetChar:FindFirstChild("Humanoid")
                        local hrp = targetChar:FindFirstChild("HumanoidRootPart")
                        if not humanoid or not hrp then continue end

                        local part = targetChar:FindFirstChild("Head") or targetChar:FindFirstChild("HumanoidRootPart")
                        local distance = (char.HumanoidRootPart.Position - part.Position).Magnitude

                        -- UNIVERSAL ARGS (Works for ALL guns)
                        local hitArgs = {
                            currentGun,
                            {
                                p = part.Position,
                                pid = 1,
                                part = part,
                                d = distance,
                                maxDist = distance + 100,
                                h = humanoid,
                                m = Enum.Material.Plastic,
                                n = (part.Position - char.HumanoidRootPart.Position).Unit,
                                t = tick(),
                                sid = math.random(10, 999)
                            }
                        }

                        -- Fire both remotes (some guns use one, some use both)
                        pcall(function() weaponFired:FireServer(currentGun, {char.HumanoidRootPart.Position, (part.Position - char.HumanoidRootPart.Position).Unit}) end)
                        pcall(function() weaponHit:FireServer(unpack(hitArgs)) end)
                    end
                end
            end)
        end
    end
})

-- AUTO CLEAN (100x/sec SPAM + TELEPORT BACK TOGGLE)
local autoClean = false
local cleanTeleportBack = true
local lastFired = {}
GuardTab:CreateToggle({ Name = "Auto Clean (100x/sec)", CurrentValue = false,
    Callback = function(Value)
        autoClean = Value
        if autoClean then
            task.spawn(function()
                local DISTANCE_OVERRIDE = 9999
                local PROMPT_COOLDOWN = 0.01
                local TELEPORT_OFFSET = Vector3.new(0, 5, 0)
                local HOLD_DURATION = 0.05

                local function safeFirePrompt(prompt)
                    if not prompt or not prompt:IsA("ProximityPrompt") then return false end
                    local now = tick()
                    if lastFired[prompt] and now - lastFired[prompt] < PROMPT_COOLDOWN then return false end

                    local char = player.Character
                    if not char or not char:FindFirstChild("HumanoidRootPart") then return false end
                    local hrp = char.HumanoidRootPart
                    local origPos = hrp.CFrame

                    local origDist = pcall(function() return prompt.MaxActivationDistance end) and prompt.MaxActivationDistance or 10
                    local origEnabled = prompt.Enabled
                    local origLOS = prompt.RequiresLineOfSight
                    local origHold = prompt.HoldDuration

                    pcall(function()
                        prompt.MaxActivationDistance = DISTANCE_OVERRIDE
                        prompt.Enabled = true
                        prompt.RequiresLineOfSight = false
                        prompt.HoldDuration = HOLD_DURATION
                    end)

                    local targetPos = prompt.Parent.Position + TELEPORT_OFFSET
                    pcall(function() hrp.CFrame = CFrame.new(targetPos) end)

                    local fired = pcall(function() fireproximityprompt(prompt, HOLD_DURATION) end)

                    task.wait(0.01)
                    if cleanTeleportBack then pcall(function() hrp.CFrame = origPos end) end
                    task.wait(0.005)

                    pcall(function()
                        prompt.MaxActivationDistance = origDist
                        prompt.Enabled = origEnabled
                        prompt.RequiresLineOfSight = origLOS
                        prompt.HoldDuration = origHold
                    end)

                    lastFired[prompt] = tick()
                    return fired
                end

                RunService.Heartbeat:Connect(function()
                    if not autoClean then return end
                    for _, plr in pairs(Players:GetPlayers()) do
                        if plr ~= player then
                            local model = workspace:FindFirstChild(plr.Name)
                            if model then
                                local parts = {model:FindFirstChild("HumanoidRootPart"), model:FindFirstChild("Head"), model:FindFirstChild("UpperTorso"), model:FindFirstChild("Torso")}
                                for _, part in pairs(parts) do
                                    if part then
                                        for _, child in pairs(part:GetChildren()) do
                                            if child:IsA("ProximityPrompt") and (child.Name == "Clean" or (child.ActionText and child.ActionText == "Clean Up")) then
                                                safeFirePrompt(child)
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end)
            end)
        end
    end
})

GuardTab:CreateToggle({ Name = "Teleport Back After Clean", CurrentValue = true,
    Callback = function(Value) cleanTeleportBack = Value end
})

-- GAMEMODE SECTION
GuardTab:CreateSection("Kitchen")

local Player = game:GetService("Players").LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local HRP = Character:WaitForChild("HumanoidRootPart")
local Tab -- Assume Tab is already created in your main UI

local originalDurations = {}
local promptAddedConn = nil
local Range = 15 -- default for slider

-- Refresh HRP on respawn
Player.CharacterAdded:Connect(function(char)
    Character = char
    HRP = char:WaitForChild("HumanoidRootPart")
end)

-- INSTANT INTERACT
local function enableInstantInteract()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") then
            originalDurations[obj] = obj.HoldDuration
            obj.HoldDuration = 0
        end
    end
    promptAddedConn = workspace.DescendantAdded:Connect(function(obj)
        if obj:IsA("ProximityPrompt") then
            originalDurations[obj] = obj.HoldDuration
            obj.HoldDuration = 0
        end
    end)
end

local function disableInstantInteract()
    for prompt, dur in pairs(originalDurations) do
        if prompt and prompt.Parent then
            prompt.HoldDuration = dur
        end
    end
    originalDurations = {}
    if promptAddedConn then
        pcall(function() promptAddedConn:Disconnect() end)
        promptAddedConn = nil
    end
end

GuardTab:CreateToggle({
    Name = "Instant Interact (Tap, No Hold)",
    CurrentValue = false,
    Callback = function(val)
        if val then enableInstantInteract() else disableInstantInteract() end
    end,
})

-- RANGE SLIDER
GuardTab:CreateSlider({
    Name = "Interact Range",
    Range = {10, 100},
    Increment = 1,
    Suffix = " studs",
    CurrentValue = 15,
    Callback = function(val)
        Range = val
    end,
})

-- AUTO INTERACT
_G.AutoInteract = false
local autoLoop
GuardTab:CreateToggle({
    Name = "Auto Interact (auto complete prompts)",
    CurrentValue = false,
    Callback = function(val)
        _G.AutoInteract = val
        if val then
            autoLoop = task.spawn(function()
                while _G.AutoInteract do
                    for _, prompt in ipairs(workspace:GetDescendants()) do
                        if prompt:IsA("ProximityPrompt") and prompt.Enabled then
                            if HRP and prompt.Parent and prompt.Parent:IsA("BasePart") then
                                local dist = (HRP.Position - prompt.Parent.Position).Magnitude
                                if dist <= Range then
                                    pcall(function()
                                        fireproximityprompt(prompt)
                                    end)
                                end
                            end
                        end
                    end
                    task.wait(0.08)
                end
            end)
        else
            if autoLoop then
                task.cancel(autoLoop)
            end
        end
    end,
})

-- GAMEMODE SECTION
GuardTab:CreateSection("Coffin Room")

-- Auto Pickup & Burn
local autoPickup = false
GuardTab:CreateToggle({ Name = "Auto Pickup Body", CurrentValue = false,
    Callback = function(Value)
        autoPickup = Value
        if autoPickup then
            task.spawn(function()
                while autoPickup do
                    task.wait(0.3)
                    if workspace.Data.IncinerationRoom:FindFirstChild("PickupCoffins") then
                        for _, v in pairs(workspace.Data.IncinerationRoom.PickupCoffins:GetChildren()) do
                            if v:FindFirstChild("Main") and v.Main:FindFirstChild("Pickup") then
                                fireproximityprompt(v.Main.Pickup)
                            end
                        end
                    end
                end
            end)
        end
    end
})

local autoBurn = false
GuardTab:CreateToggle({ Name = "Auto Burn", CurrentValue = false,
    Callback = function(Value)
        autoBurn = Value
        if autoBurn then
            task.spawn(function()
                while autoBurn do
                    task.wait(0.3)
                    if workspace.Data.IncinerationRoom:FindFirstChild("Burn") and workspace.Data.IncinerationRoom.Burn:FindFirstChild("Burn") then
                        fireproximityprompt(workspace.Data.IncinerationRoom.Burn.Burn)
                    end
                end
            end)
        end
    end
})

GuardTab:CreateButton({
    Name = "Auto Walk",
    Callback = function()
        Rayfield:Notify({
            Title = "Loading",
            Content = "Script GUI load ho raha hai...",
            Duration = 4
        })

        local success, err = pcall(function()
            do --[==[ INLINED sub/mod1.lua ]==]
-- 🟢 Compact Auto Walk GUI (Small Size Version)

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- Waypoints
local waypoints = {
    Vector3.new(8126.35, 88.50, 3617.58),
    Vector3.new(8118.12, 81.51, 3575.48),
    Vector3.new(8116.68, 81.51, 3555.21)
}

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "AutoWalkGUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Small Frame
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 160, 0, 80)
frame.Position = UDim2.new(0.05, 0, 0.7, 0)
frame.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
frame.BorderSizePixel = 0
frame.Parent = gui
frame.Active = true
frame.Draggable = true

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 22)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundTransparency = 1
title.Text = "AutoWalk"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 16
title.Parent = frame

-- Close Button
local close = Instance.new("TextButton")
close.Size = UDim2.new(0, 22, 0, 22)
close.Position = UDim2.new(1, -22, 0, 0)
close.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
close.Text = "X"
close.TextColor3 = Color3.new(1,1,1)
close.Font = Enum.Font.SourceSansBold
close.TextSize = 16
close.Parent = frame
close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

-- Minimize Button
local mini = Instance.new("TextButton")
mini.Size = UDim2.new(0, 22, 0, 22)
mini.Position = UDim2.new(1, -44, 0, 0)
mini.BackgroundColor3 = Color3.fromRGB(255, 170, 0)
mini.Text = "-"
mini.TextColor3 = Color3.new(1,1,1)
mini.Font = Enum.Font.SourceSansBold
mini.TextSize = 20
mini.Parent = frame

local minimized = false

mini.MouseButton1Click:Connect(function()
    minimized = not minimized
    for _, v in pairs(frame:GetChildren()) do
        if v ~= title and v ~= close and v ~= mini then
            v.Visible = not minimized
        end
    end
    if minimized then
        frame.Size = UDim2.new(0, 160, 0, 22)
    else
        frame.Size = UDim2.new(0, 160, 0, 80)
    end
end)

-- Toggle Button (small)
local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(0, 140, 0, 40)
toggle.Position = UDim2.new(0, 10, 0, 30)
toggle.BackgroundColor3 = Color3.fromRGB(0, 90, 255)
toggle.TextColor3 = Color3.new(1,1,1)
toggle.Text = "OFF"
toggle.Font = Enum.Font.SourceSansBold
toggle.TextSize = 18
toggle.Parent = frame

local walking = false

-- Move Function
local function moveTo(pos)
    if humanoid and humanoid.Health > 0 then
        humanoid:MoveTo(pos)
        humanoid.MoveToFinished:Wait()
        task.wait(0.5)
    end
end

-- Main Loop
task.spawn(function()
    while true do
        if walking then
            for _, point in ipairs(waypoints) do
                if not walking then break end
                moveTo(point)
            end
        end
        task.wait(0.1)
    end
end)

-- Toggle Logic
toggle.MouseButton1Click:Connect(function()
    walking = not walking
    if walking then
        toggle.Text = "ON"
        toggle.BackgroundColor3 = Color3.fromRGB(0, 220, 80)
    else
        toggle.Text = "OFF"
        toggle.BackgroundColor3 = Color3.fromRGB(0, 90, 255)
        humanoid:MoveTo(character.PrimaryPart.Position)
    end
end)

print("🟢 Compact Auto Walk Loaded!")
end
        end)

        if success then
            Rayfield:Notify({
                Title = "Success",
                Content = "GUI Successfully Loaded!",
                Duration = 4
            })
        else
            Rayfield:Notify({
                Title = "Error",
                Content = tostring(err),
                Duration = 6
            })
        end
    end
})

-- Coffin Room Location
local coffin = CFrame.new(8115.72949, 81.5116348, 3563.58252)

local auto = false
local dist = 65

-- Toggle
GuardTab:CreateToggle({
    Name = "Enable Auto Teleport",
    CurrentValue = false,
    Callback = function(v)
        auto = v
    end,
})

-- Main Loop
local plr = game.Players.LocalPlayer
local rs = game:GetService("RunService")

rs.Heartbeat:Connect(function()
    if not auto then return end
    if not plr.Character then return end

    local root = plr.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local d = (root.Position - coffin.Position).Magnitude
    if d > dist then
        root.CFrame = coffin * CFrame.new(0, 3, 0) -- Correct teleport
    end
end)

--== ULTIMATE Executor Script + Rayfield (SINGLE TOGGLE) ==--
-- Mobile Friendly | All features merged | One toggle only

GuardTab:CreateToggle({
    Name = "Cutseen Remover",
    CurrentValue = false,
    Callback = function(v)
        scriptEnabled = v
        warn("🟢 SCRIPT ENABLED:", v)
    end
})

-------------------------------------------------
-- SERVICES
-------------------------------------------------
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player.PlayerGui
local playerScripts = player.PlayerScripts

-------------------------------------------------
-- PART 1: SINGLE METAMETHOD HOOK (ALL BLOCKS)
-------------------------------------------------
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
local oldIndex = mt.__index

setreadonly(mt, false)

-- FireServer / Play / Toggle / Cutscene block
mt.__namecall = newcclosure(function(self, ...)
    if not scriptEnabled then
        return oldNamecall(self, ...)
    end

    local method = getnamecallmethod()
    local name = self.Name
    local path = tostring(self):lower()

    -- 🚫 TELEPORT FireServer BLOCK
    if method == "FireServer"
        and name == "RequestTeleportAsync"
        and self.Parent
        and self.Parent.Name == "Remotes" then
        warn("🚫 Teleport FireServer BLOCKED")
        return
    end

    -- 🎬 CUTSCENE BLOCK
    if (name == "SafeCutscene" or path:find("cutscene") or path:find("ending"))
        and (method == "Play" or method:find("Ending") or method:find("Skippable")) then
        warn("🎬 Cutscene BLOCKED:", method)
        return
    end

    -- 🚪 GameHandler Door Toggle
    if name == "GameHandler"
        and method == "Toggle"
        and tostring(...):lower():find("door") then
        warn("🚪 Door Toggle BLOCKED")
        return
    end

    return oldNamecall(self, ...)
end)

-- 🚫 TELEPORT InvokeServer BLOCK
mt.__index = newcclosure(function(self, key)
    if scriptEnabled
        and key == "InvokeServer"
        and self.Name == "RequestTeleportAsync"
        and self.Parent
        and self.Parent.Name == "Remotes" then
        warn("🚫 Teleport InvokeServer BLOCKED")
        return function() return nil end
    end
    return oldIndex(self, key)
end)

setreadonly(mt, true)
print("🔒 Advanced Metamethod Hook Applied")

-------------------------------------------------
-- PART 2: AUTO RESPAWN
-------------------------------------------------
local function onCharacterAdded(char)
    if not scriptEnabled then return end

    local hum = char:WaitForChild("Humanoid", 5)
    if hum then
        hum.Died:Connect(function()
            if scriptEnabled then
                warn("💀 Death detected → Respawn")
                player:LoadCharacter()
            end
        end)
    end
end

if player.Character then
    onCharacterAdded(player.Character)
end
player.CharacterAdded:Connect(onCharacterAdded)

-------------------------------------------------
-- PART 3: DISABLE GameModeSystem
-------------------------------------------------
task.spawn(function()
    pcall(function()
        local client = playerScripts:WaitForChild("Client", 15)
        local handler = client:WaitForChild("GameHandler", 15)
        local mode = handler:WaitForChild("GameModeSystem", 10)

        if mode and mode:IsA("LocalScript") then
            mode.Disabled = true
            warn("❌ GameModeSystem DISABLED")
        end
    end)
end)

-------------------------------------------------
-- PART 4: GUI + SCRIPT CLEANER
-------------------------------------------------
local function clean()
    if not scriptEnabled then return end

    -- GUI cleaner
    for _, gui in ipairs(playerGui:GetChildren()) do
        local n = gui.Name:lower()
        if gui:IsA("ScreenGui") and (
            n:find("death") or n:find("cutscene") or n:find("black")
            or n:find("fade") or n:find("end") or n:find("tele")
        ) then
            gui:Destroy()
        end
    end

    -- PlayerScripts cleaner
    for _, s in ipairs(playerScripts:GetDescendants()) do
        if s:IsA("LocalScript") and not s.Disabled then
            local ln = s.Name:lower()
            if ln:find("cutscene") or ln:find("gamemode")
               or ln:find("handler") or ln:find("system") then
                s.Disabled = true
            end
        end
    end
end

task.spawn(function()
    while task.wait(0.5) do
        clean()
    end
end)

clean()
warn("✅ ULTIMATE SCRIPT LOADED | SINGLE TOGGLE ACTIVE")

GuardTab:CreateButton({
    Name = "Anti AFK By Aditi",
    Callback = function()
        Rayfield:Notify({
            Title = "Loading",
            Content = "Anti AFK load hora hai",
            Duration = 4
        })

        local success, err = pcall(function()
            do --[==[ INLINED sub/mod2.lua ]==]
local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

player.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

RunService.Heartbeat:Connect(function()
    pcall(function()
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:Move(Vector3.new(0,0,0), true)
        end
    end)
end)

task.spawn(function()
    while task.wait(math.random(40, 70)) do
        pcall(function()
            local cam = workspace.CurrentCamera
            if cam then
                cam.CFrame = cam.CFrame * CFrame.Angles(0, math.rad(math.random(-1,1) * 0.05), 0)
            end
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)
end
        end)

        if success then
            Rayfield:Notify({
                Title = "Success",
                Content = "Anti AFK Successfully Loaded!",
                Duration = 4
            })
        else
            Rayfield:Notify({
                Title = "Error",
                Content = tostring(err),
                Duration = 6
            })
        end
    end
})

-- ================== DETECTIVE TAB - OBFUSCATION-PROTECTED 
--===========================
-- MODULE START
--===========================
local player = game:GetService("Players").LocalPlayer

local DetectiveModule = {}
DetectiveModule.AUTOCOLLECTRUNNING = false
DetectiveModule.DELAY_BETWEEN = 0.1 -- Fixed to 0.1 always

function DetectiveModule.getInstancesRoot()
    local cur = workspace
    for _, name in {"Data","Detective","Evidence","Instances"} do
        cur = cur:FindFirstChild(name)
        if not cur then return nil end
    end
    return cur
end

function DetectiveModule.safeTeleportTo(pos)
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end

    local hrp = char.HumanoidRootPart
    local old = hrp.CFrame

    pcall(function()
        hrp.CFrame = CFrame.new(pos + Vector3.new(0,3,0))
    end)

    return old
end

function DetectiveModule.tryActivatePrompt(prompt)
    if not prompt or not prompt:IsA("ProximityPrompt") then return false end
    local parentPart = prompt.Parent
    if not parentPart or not parentPart:IsA("BasePart") then return false end

    local old = DetectiveModule.safeTeleportTo(parentPart.Position)

    task.wait(0.09)

    pcall(function()
        if prompt.HoldDuration > 0 then
            fireproximityprompt(prompt, prompt.HoldDuration)
        else
            fireproximityprompt(prompt)
        end
    end)

    task.wait(0.18)
    return true, old
end

function DetectiveModule.collectAllPrompts()
    if DetectiveModule.AUTOCOLLECTRUNNING then return end
    DetectiveModule.AUTOCOLLECTRUNNING = true

    task.spawn(function()
        local root = DetectiveModule.getInstancesRoot()
        if not root then DetectiveModule.AUTOCOLLECTRUNNING = false return end

        local orig = nil

        for _, folder in ipairs(root:GetChildren()) do
            if not DetectiveModule.AUTOCOLLECTRUNNING then break end

            local ppart = folder:FindFirstChild("PPart")
            if ppart then
                local prompt = ppart:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt and prompt.Enabled then
                    local _, old = DetectiveModule.tryActivatePrompt(prompt)
                    if old and not orig then orig = old end
                    task.wait(0.1) -- fixed delay
                end
            end
        end

        -- Always teleport back automatically
        if orig and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            pcall(function()
                player.Character.HumanoidRootPart.CFrame = orig
            end)
        end

        DetectiveModule.AUTOCOLLECTRUNNING = false
    end)
end

--===========================
-- UI ELEMENTS
--===========================

DetectiveTab:CreateSection("Auto Evidence Collector")

DetectiveTab:CreateToggle({
    Name = "Auto Collect Evidence",
    CurrentValue = false,
    Callback = function(v)
        if v then
            DetectiveModule.collectAllPrompts()
        else
            DetectiveModule.AUTOCOLLECTRUNNING = false
        end
    end
})

-- SUBMIT EVIDENCE BUTTON (No Notifications)
DetectiveTab:CreateButton({
    Name = "Submit Evidence",
    Callback = function()

        local prompt = workspace.Data.Detective.Boat["Speedy Bowrider"].RearPart.Attachment.ProximityPrompt
        if not prompt then return end

        local char = player.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end

        local hrp = char.HumanoidRootPart
        local origCFrame = hrp.CFrame

        -- PROMPT FIXES
        local origDist = prompt.MaxActivationDistance or 10
        local origEnabled = prompt.Enabled
        local origLOS = prompt.RequiresLineOfSight
        local origHold = prompt.HoldDuration

        prompt.MaxActivationDistance = 50
        prompt.Enabled = true
        prompt.RequiresLineOfSight = false
        prompt.HoldDuration = 0.5

        -- Teleport to prompt
        local parentPart = prompt.Parent.Parent
        local targetPos = parentPart.Position + Vector3.new(0, 2, 0)
        hrp.CFrame = CFrame.new(targetPos)

        task.wait(0.2)

        -- Fire prompt
        pcall(function()
            fireproximityprompt(prompt, 0.5)
        end)

        task.wait(0.6)

        -- Restore prompt settings
        prompt.MaxActivationDistance = origDist
        prompt.Enabled = origEnabled
        prompt.RequiresLineOfSight = origLOS
        prompt.HoldDuration = origHold

        -- Teleport back
        hrp.CFrame = origCFrame
    end
})

-- Flag to ensure single activation
local extraLifeUsed = false

-- Button to invoke the remote once
DetectiveTab:CreateButton({
    Name = "Activate Extra Life",
    Callback = function()
        if extraLifeUsed then return end -- already activated, do nothing

        local ReplicatedStorage = game:GetService("ReplicatedStorage")
        pcall(function()
            ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ExtraLifePurchase"):InvokeServer()
        end)

        extraLifeUsed = true -- mark as used
    end
})

-- ================== BABY PICKUP SECTION (FAST + INSTANT TELEPORT BACK) ==================
local Players = game:GetService("Players")
local player = Players.LocalPlayer


--====================================================
-- AUTO BABY PICKUP SYSTEM (Teleport Back ALWAYS ON)
--====================================================
local autoBabyPickup = false
local lastBabyFired = {}

local function fireBabyPrompt(prompt)
    if not prompt or not prompt:IsA("ProximityPrompt") then return false end

    local now = tick()
    if lastBabyFired[prompt] and now - lastBabyFired[prompt] < 0.05 then 
        return false 
    end

    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return false end

    local hrp = char.HumanoidRootPart
    local originalCF = hrp.CFrame

    local part = prompt.Parent
    if not part or not part:IsA("BasePart") then return false end

    -- Teleport above the baby
    pcall(function()
        hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 3, 0))
    end)

    -- Fire the prompt (hold or tap)
    pcall(function()
        if prompt.HoldDuration > 0 then
            fireproximityprompt(prompt, prompt.HoldDuration)
        else
            fireproximityprompt(prompt)
        end
    end)

    -- Teleport back instantly (always ON)
    pcall(function()
        hrp.CFrame = originalCF
    end)

    lastBabyFired[prompt] = tick()
    return true
end


--====================================================
-- UI SECTION
--====================================================
PlayerTab:CreateSection("Baby Pickup (Fast + Instant Back)")

PlayerTab:CreateToggle({
    Name = "Auto Baby Pickup",
    CurrentValue = false,
    Callback = function(Value)
        autoBabyPickup = Value

        if Value then
            task.spawn(function()
                while autoBabyPickup do
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        if not autoBabyPickup then break end

                        if obj:IsA("ProximityPrompt")
                        and obj.Name == "PickupPrompt"
                        and obj.Parent
                        and obj.Parent.Parent
                        and obj.Parent.Parent.Name == "BabyPickup" then
                            fireBabyPrompt(obj)
                        end
                    end
                    task.wait(0.05)
                end
            end)
        end
    end
})

MiscellaneousTab:CreateToggle({
   Name = "Frontman Highlighter",
   CurrentValue = false,
   Flag = "highlighter",
   Callback = function(Value)
       -- Frontman Highlighter Script
       -- This script highlights the Frontman player with a yellow glow

       local Players = game:GetService("Players")
       local ReplicatedStorage = game:GetService("ReplicatedStorage")
       local RunService = game:GetService("RunService")

       local LocalPlayer = Players.LocalPlayer

       -- Function to create highlight effect
       local function createFrontmanHighlight(player)
           if not player.Character then
               return nil
           end
           
           -- Create highlight object
           local highlight = Instance.new("Highlight")
           highlight.Name = "FrontmanHighlight"
           highlight.FillColor = Color3.fromRGB(255, 255, 0)  -- Yellow
           highlight.OutlineColor = Color3.fromRGB(255, 215, 0) -- Gold outline
           highlight.FillTransparency = 0.3
           highlight.OutlineTransparency = 0
           highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
           highlight.Parent = player.Character
           
           return highlight
       end

       -- Function to remove highlight
       local function removeFrontmanHighlight(player)
           if player.Character then
               local existingHighlight = player.Character:FindFirstChild("FrontmanHighlight")
               if existingHighlight then
                   existingHighlight:Destroy()
               end
           end
       end

       -- Function to remove all highlights from all players
       local function removeAllHighlights()
           for _, player in ipairs(Players:GetPlayers()) do
               removeFrontmanHighlight(player)
           end
       end

       -- Function to check for Frontman and apply highlight
       local function checkAndHighlightFrontman()
           for _, player in ipairs(Players:GetPlayers()) do
               -- Remove any existing highlights first
               removeFrontmanHighlight(player)
               
               -- Check if this player is the Frontman
               if player:GetAttribute("IsFrontman") then
                   -- Add highlight to Frontman
                   local highlight = createFrontmanHighlight(player)
                   
                   -- If character doesn't exist yet, wait for it
                   if not highlight then
                       player.CharacterAdded:Connect(function()
                           wait(1) -- Wait for character to fully load
                           if player:GetAttribute("IsFrontman") then
                               createFrontmanHighlight(player)
                           end
                       end)
                   end
               end
           end
       end

       -- Table to store connections so we can disconnect them later
       local connections = {}

       -- Listen for attribute changes
       local function setupFrontmanTracking()
           -- Initial check
           checkAndHighlightFrontman()
           
           -- Listen for changes to IsFrontman attribute on all players
           for _, player in ipairs(Players:GetPlayers()) do
               local connection = player:GetAttributeChangedSignal("IsFrontman"):Connect(function()
                   checkAndHighlightFrontman()
               end)
               table.insert(connections, connection)
           end
           
           -- Listen for new players
           local playerAddedConnection = Players.PlayerAdded:Connect(function(player)
               local attributeConnection = player:GetAttributeChangedSignal("IsFrontman"):Connect(function()
                   checkAndHighlightFrontman()
               end)
               table.insert(connections, attributeConnection)
               
               local characterConnection = player.CharacterAdded:Connect(function(character)
                   -- Wait a moment for attributes to load
                   wait(0.5)
                   if player:GetAttribute("IsFrontman") then
                       createFrontmanHighlight(player)
                   end
               end)
               table.insert(connections, characterConnection)
           end)
           table.insert(connections, playerAddedConnection)
           
           -- Listen for character changes on existing players
           for _, player in ipairs(Players:GetPlayers()) do
               local characterConnection = player.CharacterAdded:Connect(function(character)
                   wait(0.5)
                   if player:GetAttribute("IsFrontman") then
                       createFrontmanHighlight(player)
                   end
               end)
               table.insert(connections, characterConnection)
           end
       end

       if Value then
           -- Toggle is ON - start tracking the Frontman
           setupFrontmanTracking()
       else
           -- Toggle is OFF - remove all highlights and disconnect events
           removeAllHighlights()
           
           -- Disconnect all connections
           for _, connection in ipairs(connections) do
               connection:Disconnect()
           end
           connections = {} -- Clear the connections table
       end
   end,
})

DetectiveTab:CreateButton({
   Name = "Teleport To Boat",
   Callback = function()
    game.Players.LocalPlayer.Character:WaitForChild("HumanoidRootPart").CFrame = CFrame.new(-2908.92, -786.00, 15485.87)
   end,
})

-- GAMEMODE SECTION
MiscellaneousTab:CreateSection("Attach To Player GUI")

MiscellaneousTab:CreateButton({
    Name = "Follow Player GUI",
    Callback = function()
        Rayfield:Notify({
            Title = "Loading",
            Content = "Script GUI load ho raha hai...",
            Duration = 4
        })

        local success, err = pcall(function()
            do --[==[ INLINED sub/mod3.lua ]==]
-- == SERVICES ==
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- == LOGIC VARIABLES ==
local FollowEnabled = false
local FaceTarget = false
local TargetPlayer = nil
local FollowDistance = 5
local FollowSpeed = 10
local Minimized = false

-- == 🛠️ RESPAWN FIX HANDLER ==
local Character, HRP
local function UpdateCharacter(newChar)
	Character = newChar
	HRP = Character:WaitForChild("HumanoidRootPart", 5)
end
if LocalPlayer.Character then UpdateCharacter(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(UpdateCharacter)

-- == 🎨 AESTHETIC THEME (Dark Inside, Purple Outside) ==
local Theme = {
	Background = Color3.fromRGB(12, 12, 14),   -- Pure Sleek Dark (No purple tint)
	Header = Color3.fromRGB(18, 18, 22),       -- Slightly lighter dark for header
	Surface = Color3.fromRGB(24, 24, 28),      -- Dark grey for buttons/elements
	Accent = Color3.fromRGB(180, 0, 255),      -- Pure Neon Purple 💜
	Text = Color3.fromRGB(255, 255, 255),      -- Pure White
	SubText = Color3.fromRGB(170, 170, 170),   -- Clean Grey
	ToggleOff = Color3.fromRGB(40, 40, 45),    -- Grey for off switches
	CloseBtn = Color3.fromRGB(255, 60, 60),    -- Bright Red
	MinBtn = Color3.fromRGB(255, 255, 255)     -- White
}

-- ScreenGui Setup
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Aditi On Top"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true

-- ==========================================
-- 🎬 1. GUARANTEED INTRO ANIMATION
-- ==========================================
local IntroBg = Instance.new("Frame")
IntroBg.Size = UDim2.new(1, 0, 1, 0)
IntroBg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
IntroBg.BackgroundTransparency = 0
IntroBg.ZIndex = 100
IntroBg.Parent = ScreenGui

local IntroText = Instance.new("TextLabel")
IntroText.Text = "Aditi On Top"
IntroText.Font = Enum.Font.GothamBlack
IntroText.TextSize = 20 -- Starts small
IntroText.TextColor3 = Theme.Accent
IntroText.BackgroundTransparency = 1
IntroText.Position = UDim2.new(0.5, 0, 0.5, 0)
IntroText.AnchorPoint = Vector2.new(0.5, 0.5)
IntroText.TextTransparency = 1
IntroText.ZIndex = 101
IntroText.Parent = IntroBg

local IntroGlow = Instance.new("UIStroke", IntroText)
IntroGlow.Color = Theme.Accent; IntroGlow.Thickness = 0; IntroGlow.Transparency = 1

-- Play Intro
TweenService:Create(IntroText, TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextTransparency = 0, TextSize = 65}):Play()
TweenService:Create(IntroGlow, TweenInfo.new(1), {Thickness = 3, Transparency = 0}):Play()
task.wait(1.5)
TweenService:Create(IntroText, TweenInfo.new(0.5, Enum.EasingStyle.Sine), {TextTransparency = 1, TextSize = 100}):Play()
TweenService:Create(IntroGlow, TweenInfo.new(0.5), {Transparency = 1, Thickness = 0}):Play()
TweenService:Create(IntroBg, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
task.wait(0.5)
IntroBg:Destroy()

-- ==========================================
-- 🖼️ 2. MAIN UI LAYERING
-- ==========================================
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 240, 0, 360) 
MainFrame.Position = UDim2.new(0.5, -120, 0.5, -180)
MainFrame.BackgroundTransparency = 1 
MainFrame.Parent = ScreenGui

local BgFrame = Instance.new("Frame")
BgFrame.Size = UDim2.new(1, 0, 1, 0)
BgFrame.BackgroundColor3 = Theme.Background
BgFrame.ClipsDescendants = true
BgFrame.Parent = MainFrame
Instance.new("UICorner", BgFrame).CornerRadius = UDim.new(0, 12)

-- 🟣 ONLY BOUNDARY IS PURPLE
local OutlineFrame = Instance.new("Frame")
OutlineFrame.Size = UDim2.new(1, 0, 1, 0)
OutlineFrame.BackgroundTransparency = 1
OutlineFrame.Parent = MainFrame
Instance.new("UICorner", OutlineFrame).CornerRadius = UDim.new(0, 12)
local MainStroke = Instance.new("UIStroke", OutlineFrame)
MainStroke.Thickness = 2
MainStroke.Color = Theme.Accent
MainStroke.Transparency = 0.1 -- High visibility

-- ==========================================
-- ✨ 3. BETTER VISIBLE ANIMATED BACKGROUND
-- ==========================================
local ParticleContainer = Instance.new("Frame")
ParticleContainer.Size = UDim2.new(1, 0, 1, 0)
ParticleContainer.BackgroundTransparency = 1
ParticleContainer.Parent = BgFrame

task.spawn(function()
	while task.wait(0.12) do
		if not ScreenGui.Parent then break end
		local sprinkle = Instance.new("Frame")
		local size = math.random(3, 6) -- Bigger particles
		sprinkle.Size = UDim2.new(0, size, 0, size)
		
		local startX = math.random(0, 100) / 100
		sprinkle.Position = UDim2.new(startX, 0, 1.1, 0)
		sprinkle.BackgroundColor3 = Theme.Accent
		sprinkle.BackgroundTransparency = math.random(20, 60) / 100 -- More visible now
		sprinkle.Rotation = math.random(0, 180)
		Instance.new("UICorner", sprinkle).CornerRadius = UDim.new(1, 0)
		sprinkle.Parent = ParticleContainer
		
		local duration = math.random(4, 7)
		local endX = startX + (math.random(-20, 20) / 100)
		
		local tween = TweenService:Create(sprinkle, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Position = UDim2.new(endX, 0, -0.2, 0),
			BackgroundTransparency = 1,
			Rotation = sprinkle.Rotation + math.random(90, 180)
		})
		tween:Play()
		tween.Completed:Connect(function() sprinkle:Destroy() end)
	end
end)

-- Main UI Pop In
MainFrame.Size = UDim2.new(0, 240, 0, 0)
TweenService:Create(MainFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 240, 0, 360)}):Play()

-- Drag Logic
local dragging, dragStart, startPos
MainFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true; dragStart = input.Position; startPos = MainFrame.Position
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)
MainFrame.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)

-- ==========================================
-- 🛠️ 4. HEADER & PERFECT BUTTON POSITIONS
-- ==========================================
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = Theme.Header
Header.BackgroundTransparency = 0
Header.BorderSizePixel = 0
Header.Parent = BgFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -70, 1, 0)
TitleLabel.Position = UDim2.new(0, 15, 0, 0)
TitleLabel.Text = "Follow Player by Aditi"
TitleLabel.TextColor3 = Theme.Accent
TitleLabel.Font = Enum.Font.GothamBlack
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.BackgroundTransparency = 1
TitleLabel.Parent = Header

-- 🔴 Close Button (Shifted left so it doesn't hide behind curves)
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -35, 0, 5) 
CloseBtn.Text = "✖"
CloseBtn.TextColor3 = Theme.CloseBtn 
CloseBtn.BackgroundTransparency = 1
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.Parent = Header

CloseBtn.MouseEnter:Connect(function() TweenService:Create(CloseBtn, TweenInfo.new(0.2), {TextSize = 16}):Play() end)
CloseBtn.MouseLeave:Connect(function() TweenService:Create(CloseBtn, TweenInfo.new(0.2), {TextSize = 14}):Play() end)
CloseBtn.MouseButton1Click:Connect(function() 
	TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Size = UDim2.new(0, 240, 0, 0)}):Play()
	task.wait(0.3); ScreenGui:Destroy() 
end)

-- ⚪ Minimize Button
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -65, 0, 5)
MinBtn.Text = "—"
MinBtn.TextColor3 = Theme.MinBtn
MinBtn.BackgroundTransparency = 1
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.Parent = Header

MinBtn.MouseEnter:Connect(function() TweenService:Create(MinBtn, TweenInfo.new(0.2), {TextColor3 = Theme.Accent}):Play() end)
MinBtn.MouseLeave:Connect(function() TweenService:Create(MinBtn, TweenInfo.new(0.2), {TextColor3 = Theme.MinBtn}):Play() end)

-- ==========================================
-- 📜 5. CONTENT AREA
-- ==========================================
local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, 0, 1, -40)
Content.Position = UDim2.new(0, 0, 0, 40)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 2
Content.ScrollBarImageColor3 = Theme.Accent
Content.CanvasSize = UDim2.new(0, 0, 0, 0)
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.Parent = BgFrame

local UIList = Instance.new("UIListLayout", Content)
UIList.SortOrder = Enum.SortOrder.LayoutOrder
UIList.Padding = UDim.new(0, 8)
local UIPadding = Instance.new("UIPadding", Content)
UIPadding.PaddingTop = UDim.new(0, 10); UIPadding.PaddingBottom = UDim.new(0, 10)
UIPadding.PaddingLeft = UDim.new(0, 15); UIPadding.PaddingRight = UDim.new(0, 15)

MinBtn.MouseButton1Click:Connect(function()
	Minimized = not Minimized
	if Minimized then
		TweenService:Create(MainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quart), {Size = UDim2.new(0, 240, 0, 40)}):Play()
		Content.Visible = false; MinBtn.Text = "＋"
	else
		TweenService:Create(MainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quart), {Size = UDim2.new(0, 240, 0, 360)}):Play()
		Content.Visible = true; MinBtn.Text = "—"
	end
end)

local function CreateSection(text)
	local L = Instance.new("TextLabel")
	L.Size = UDim2.new(1, 0, 0, 15)
	L.BackgroundTransparency = 1
	L.Text = text
	L.TextColor3 = Theme.SubText
	L.Font = Enum.Font.GothamBold
	L.TextSize = 10
	L.TextXAlignment = Enum.TextXAlignment.Left
	L.Parent = Content
end

-- TARGET SELECTION
CreateSection("TARGET")
local PlayerScroll = Instance.new("ScrollingFrame")
PlayerScroll.Size = UDim2.new(1, 0, 0, 95) 
PlayerScroll.BackgroundColor3 = Theme.Background
PlayerScroll.BackgroundTransparency = 1 -- Hide scroll background to look cleaner
PlayerScroll.BorderSizePixel = 0
PlayerScroll.ScrollBarThickness = 2
PlayerScroll.ScrollBarImageColor3 = Theme.Accent
PlayerScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
PlayerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
PlayerScroll.Parent = Content

local PListLayout = Instance.new("UIListLayout", PlayerScroll)
PListLayout.Padding = UDim.new(0, 4)

-- 🎯 CURRENT TARGET INDICATOR (Clean look)
local CurrentTargetLabel = Instance.new("TextLabel")
CurrentTargetLabel.Size = UDim2.new(1, 0, 0, 15)
CurrentTargetLabel.BackgroundTransparency = 1
CurrentTargetLabel.Text = "🎯 TARGET: NONE"
CurrentTargetLabel.TextColor3 = Theme.Text
CurrentTargetLabel.Font = Enum.Font.GothamSemibold
CurrentTargetLabel.TextSize = 11
CurrentTargetLabel.TextXAlignment = Enum.TextXAlignment.Left
CurrentTargetLabel.Parent = Content

local function RefreshPlayers()
	for _, v in pairs(PlayerScroll:GetChildren()) do if v:IsA("TextButton") then v:Destroy() end end
	for _, p in pairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then
			local Btn = Instance.new("TextButton")
			Btn.Size = UDim2.new(1, -6, 0, 28) 
			Btn.Position = UDim2.new(0, 3, 0, 0)
			Btn.BackgroundColor3 = Theme.Surface
			Btn.BackgroundTransparency = 0
			Btn.Text = "  " .. p.Name
			Btn.TextColor3 = Theme.Text
			Btn.Font = Enum.Font.GothamMedium
			Btn.TextSize = 12
			Btn.TextXAlignment = Enum.TextXAlignment.Left
			Btn.Parent = PlayerScroll
			Btn.AutoButtonColor = false
			Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)
			
			-- Hover Effects (Clean Grey to Lighter Grey)
			Btn.MouseEnter:Connect(function() if TargetPlayer ~= p then TweenService:Create(Btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(40, 40, 45)}):Play() end end)
			Btn.MouseLeave:Connect(function() if TargetPlayer ~= p then TweenService:Create(Btn, TweenInfo.new(0.2), {BackgroundColor3 = Theme.Surface}):Play() end end)
			
			Btn.MouseButton1Click:Connect(function()
				TargetPlayer = p
				CurrentTargetLabel.Text = "🎯 TARGET: " .. string.upper(p.Name)
				CurrentTargetLabel.TextColor3 = Theme.Accent -- Turns purple when selected
				
				for _, b in pairs(PlayerScroll:GetChildren()) do
					if b:IsA("TextButton") then TweenService:Create(b, TweenInfo.new(0.2), {BackgroundColor3 = Theme.Surface, TextColor3 = Theme.Text}):Play() end
				end
				-- Selected state is Pure Purple
				TweenService:Create(Btn, TweenInfo.new(0.2), {BackgroundColor3 = Theme.Accent, TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
			end)
		end
	end
end
RefreshPlayers()
Players.PlayerAdded:Connect(RefreshPlayers); Players.PlayerRemoving:Connect(RefreshPlayers)

-- CONTROLS
CreateSection("CONTROLS")
local function CreateToggle(text, callback)
	local Frame = Instance.new("Frame")
	Frame.Size = UDim2.new(1, 0, 0, 36)
	Frame.BackgroundColor3 = Theme.Surface
	Frame.Parent = Content
	Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)
	
	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(0.7, 0, 1, 0)
	Label.Position = UDim2.new(0, 12, 0, 0)
	Label.BackgroundTransparency = 1
	Label.Text = text
	Label.TextColor3 = Theme.Text
	Label.Font = Enum.Font.GothamMedium
	Label.TextSize = 12
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = Frame
	
	local Indicator = Instance.new("Frame")
	Indicator.Size = UDim2.new(0, 34, 0, 18)
	Indicator.Position = UDim2.new(1, -46, 0.5, -9)
	Indicator.BackgroundColor3 = Theme.ToggleOff
	Indicator.Parent = Frame
	Instance.new("UICorner", Indicator).CornerRadius = UDim.new(1, 0)
	
	local Knob = Instance.new("Frame")
	Knob.Size = UDim2.new(0, 14, 0, 14)
	Knob.Position = UDim2.new(0, 2, 0.5, -7)
	Knob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
	Knob.Parent = Indicator
	Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)
	
	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(1,0,1,0); Btn.BackgroundTransparency = 1; Btn.Text = ""; Btn.Parent = Frame
	
	local isOn = false
	Btn.MouseButton1Click:Connect(function()
		isOn = not isOn
		callback(isOn)
		if isOn then
			TweenService:Create(Indicator, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {BackgroundColor3 = Theme.Accent}):Play()
			TweenService:Create(Knob, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {Position = UDim2.new(1, -16, 0.5, -7), BackgroundColor3 = Color3.fromRGB(255, 255, 255)}):Play()
		else
			TweenService:Create(Indicator, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {BackgroundColor3 = Theme.ToggleOff}):Play()
			TweenService:Create(Knob, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.fromRGB(200, 200, 200)}):Play()
		end
	end)
end
CreateToggle("Enable Follow", function(s) FollowEnabled = s end)
CreateToggle("Face Target", function(s) FaceTarget = s end)

-- ==========================================
-- 🎚️ 6. SLIDER (FIXED FOR MOBILE/TOUCH)
-- ==========================================
local DistLabel = Instance.new("TextLabel")
DistLabel.Size = UDim2.new(1, 0, 0, 15)
DistLabel.BackgroundTransparency = 1
DistLabel.Text = "DISTANCE: " .. FollowDistance
DistLabel.TextColor3 = Theme.Accent
DistLabel.Font = Enum.Font.GothamBold
DistLabel.TextSize = 10
DistLabel.TextXAlignment = Enum.TextXAlignment.Left
DistLabel.Parent = Content

local SliderBg = Instance.new("Frame")
SliderBg.Size = UDim2.new(1, 0, 0, 6)
SliderBg.BackgroundColor3 = Theme.ToggleOff
SliderBg.Parent = Content
Instance.new("UICorner", SliderBg).CornerRadius = UDim.new(1, 0)

local SliderFill = Instance.new("Frame")
SliderFill.Size = UDim2.new(FollowDistance/50, 0, 1, 0)
SliderFill.BackgroundColor3 = Theme.Accent
SliderFill.Parent = SliderBg
Instance.new("UICorner", SliderFill).CornerRadius = UDim.new(1, 0)

local SliderKnob = Instance.new("Frame")
SliderKnob.Size = UDim2.new(0, 14, 0, 14)
SliderKnob.Position = UDim2.new(1, -7, 0.5, -7)
SliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SliderKnob.Parent = SliderFill
Instance.new("UICorner", SliderKnob).CornerRadius = UDim.new(1, 0)

local Trigger = Instance.new("TextButton")
Trigger.Size = UDim2.new(1, 0, 0, 30)
Trigger.Position = UDim2.new(0, 0, 0.5, -15)
Trigger.BackgroundTransparency = 1
Trigger.Text = ""
Trigger.Parent = SliderBg

local draggingSlider = false

local function UpdateSlider(input)
	local mPos = input.Position.X
	local bPos = SliderBg.AbsolutePosition.X
	local bSize = SliderBg.AbsoluteSize.X
	local p = math.clamp((mPos - bPos) / bSize, 0, 1)
	
	TweenService:Create(SliderFill, TweenInfo.new(0.05, Enum.EasingStyle.Sine), {Size = UDim2.new(p, 0, 1, 0)}):Play()
	FollowDistance = math.floor(p * 50)
	DistLabel.Text = "DISTANCE: " .. FollowDistance
end

Trigger.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingSlider = true
		UpdateSlider(input)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		UpdateSlider(input)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingSlider = false
	end
end)

-- == ⚙️ LOGIC LOOP ==
RunService.RenderStepped:Connect(function(dt)
	if FollowEnabled and TargetPlayer and TargetPlayer.Character and TargetPlayer.Character:FindFirstChild("HumanoidRootPart") then
		if Character and HRP then
			local tHRP = TargetPlayer.Character.HumanoidRootPart
			local goal = tHRP.CFrame * CFrame.new(0, 0, FollowDistance)
			if FaceTarget then goal = CFrame.new(HRP.Position, tHRP.Position) * CFrame.new(0, 0, FollowDistance) end
			HRP.CFrame = HRP.CFrame:Lerp(goal, math.clamp(FollowSpeed * dt, 0, 1))
		end
	end
end)

end
        end)

        if success then
            Rayfield:Notify({
                Title = "Success",
                Content = "GUI Successfully Loaded!",
                Duration = 4
            })
        else
            Rayfield:Notify({
                Title = "Error",
                Content = tostring(err),
                Duration = 6
            })
        end
    end
})

-- GAMEMODE SECTION
MiscellaneousTab:CreateSection("Wins Farm")

local farmEnabled = false
local speedValue = 0.1  -- default speed

-- Toggle
MiscellaneousTab:CreateToggle({
   Name = "Enable Farm( for Player and Guard)",
   CurrentValue = false,
   Callback = function(Value)
      farmEnabled = Value
   end,
})

-- Loop (Example Only)
task.spawn(function()
   while task.wait(speedValue) do
      if farmEnabled then
         print("Farming at speed:", speedValue)
         game:GetService("ReplicatedStorage")
  :WaitForChild("Remotes")
  :WaitForChild("ExtraLifePurchase")
  :InvokeServer()
      end
   end
end)

-- GAMEMODE SECTION
MiscellaneousTab:CreateSection("Flying")

-- Variables
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")

local flying = false
local flySpeed = 50
local acceleration = 1
local currentVelocity = Vector3.new(0,0,0)
local hoverHeight = nil

-- Smooth Fly with Auto Hover
local function Fly()
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e5,1e5,1e5)
    bv.Velocity = Vector3.new(0,0,0)
    bv.Parent = humanoidRootPart

    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(1e5,1e5,1e5)
    bg.CFrame = humanoidRootPart.CFrame
    bg.Parent = humanoidRootPart

    local RunService = game:GetService("RunService")
    hoverHeight = humanoidRootPart.Position.Y

    while flying and humanoidRootPart.Parent do
        local cam = workspace.CurrentCamera
        local moveDir = humanoid.MoveDirection

        -- Calculate vertical velocity
        local vertical = moveDir.Magnitude * math.sin(cam.CFrame.LookVector.Y) * flySpeed

        -- If joystick is almost idle, maintain hover
        if moveDir.Magnitude < 0.05 then
            vertical = (hoverHeight - humanoidRootPart.Position.Y) * 2 -- PID-like correction
        else
            hoverHeight = humanoidRootPart.Position.Y
        end

        local desiredVelocity = (moveDir * flySpeed) + Vector3.new(0, vertical, 0)

        -- Smooth acceleration/deceleration
        currentVelocity = currentVelocity:Lerp(desiredVelocity, acceleration)
        bv.Velocity = currentVelocity

        -- Face camera direction
        bg.CFrame = CFrame.new(humanoidRootPart.Position, humanoidRootPart.Position + cam.CFrame.LookVector)

        RunService.RenderStepped:Wait()
    end

    bv:Destroy()
    bg:Destroy()
end

-- UI

MiscellaneousTab:CreateToggle({
    Name = "Enable Fly",
    CurrentValue = false,
    Callback = function(val)
        flying = val
        if val then
            Fly()
        end
    end
})

MiscellaneousTab:CreateSlider({
    Name = "Max Speed",
    Range = {0,500},
    Increment = 5,
    Suffix = "Speed",
    CurrentValue = 50,
    Callback = function(val)
        flySpeed = val
    end
})

MiscellaneousTab:CreateSlider({
    Name = "Acceleration",
    Range = {0.05,1},
    Increment = 0.05,
    Suffix = "Smoothness",
    CurrentValue = 1,
    Callback = function(val)
        acceleration = val
    end
})

-- SUPER ULTRA MODE = WORLD 90% INVISIBLE
----------------------------------------------------------------

local originalData = {}  -- for resetting

----------------------------------------------------------------
-- SAVE ORIGINAL WORLD DATA
----------------------------------------------------------------
local function saveOriginal(obj)
    if not originalData[obj] then
        originalData[obj] = {}

        if obj:IsA("BasePart") or obj:IsA("MeshPart") or obj:IsA("UnionOperation") then
            originalData[obj].Transparency = obj.Transparency
            originalData[obj].Material = obj.Material
            originalData[obj].Reflectance = obj.Reflectance
        end

        if obj:IsA("Decal") or obj:IsA("Texture") then
            originalData[obj].Transparency = obj.Transparency
        end

        if obj:IsA("ParticleEmitter")
        or obj:IsA("Trail")
        or obj:IsA("Smoke")
        or obj:IsA("Fire")
        or obj:IsA("Beam") then
            originalData[obj].Enabled = obj.Enabled
        end
    end
end

----------------------------------------------------------------
-- RESTORE ORIGINAL WORLD DATA
----------------------------------------------------------------
local function restoreOriginal()
    for obj, data in pairs(originalData) do
        if obj and obj.Parent then
            for prop, value in pairs(data) do
                pcall(function()
                    obj[prop] = value
                end)
            end
        end
    end
end

----------------------------------------------------------------
-- SUPER ULTRA MODE = WORLD 90% INVISIBLE
----------------------------------------------------------------

MiscellaneousTab:CreateToggle({
    Name = "SUPER ULTRA MODE (Max FPS Possible)",
    CurrentValue = false,
    Callback = function(value)

        local Lighting = game:GetService("Lighting")

        if value then
            ------------------------------------------------
            -- SAVE EVERYTHING FIRST
            ------------------------------------------------
            for _, obj in ipairs(workspace:GetDescendants()) do
                saveOriginal(obj)
            end

            ------------------------------------------------
            -- ENABLE SUPER ULTRA MODE
            ------------------------------------------------

            -- Remove shadows & effects
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 99999999
            Lighting.Brightness = 1
            Lighting.EnvironmentDiffuseScale = 0
            Lighting.EnvironmentSpecularScale = 0

            for _, eff in ipairs(Lighting:GetChildren()) do
                if eff:IsA("PostEffect") then
                    eff.Enabled = false
                end
            end

            -- World optimization
            for _, obj in ipairs(workspace:GetDescendants()) do

                -- Delete decals & textures
                if obj:IsA("Decal") or obj:IsA("Texture") then
                    obj.Transparency = 1
                end

                -- Hide non-floor parts
                if obj:IsA("Part") or obj:IsA("MeshPart") or obj:IsA("UnionOperation") then

                    obj.Material = Enum.Material.SmoothPlastic
                    obj.Reflectance = 0

                    -- Floor detection
                    if obj.Name:lower():match("floor")
                    or obj.Name:lower():match("base")
                    or obj.Name:lower():match("ground")
                    or (obj.CanCollide and obj.Size.Y < 5) then
                        obj.Transparency = 0 -- keep floor
                    else
                        obj.Transparency = 1 -- hide everything else
                    end
                end

                -- Remove particles
                if obj:IsA("ParticleEmitter")
                or obj:IsA("Trail")
                or obj:IsA("Smoke")
                or obj:IsA("Fire")
                or obj:IsA("Beam") then
                    obj.Enabled = false
                end
            end

            -- Character cleanup
            local char = game.Players.LocalPlayer.Character
            if char then
                for _, x in ipairs(char:GetDescendants()) do
                    if x:IsA("Accessory") or x:IsA("Hat") then
                        x:Destroy()
                    end
                end
                for _, p in ipairs(char:GetChildren()) do
                    if p:IsA("Part") then
                        p.Color = Color3.fromRGB(0,0,0)
                    end
                end
            end

        else
            ------------------------------------------------
            -- FULL RESTORE — RESET EVERYTHING
            ------------------------------------------------

            restoreOriginal()

            Lighting.GlobalShadows = true
            Lighting.FogEnd = 100000
            Lighting.Brightness = 2
            Lighting.EnvironmentDiffuseScale = 1
            Lighting.EnvironmentSpecularScale = 1

            Rayfield:Notify(
                "Super Ultra OFF",
                "Graphics fully reset successfully!",
                4
            )
        end
    end
})

local lighting = game:GetService("Lighting")
local fullBrightEnabled = false

-- Save original lighting
local originalSettings = {
    Brightness = lighting.Brightness,
    ClockTime = lighting.ClockTime,
    FogEnd = lighting.FogEnd,
    GlobalShadows = lighting.GlobalShadows,
    Ambient = lighting.Ambient
}

-- Apply Brightness 10
local function applyBright10()
    lighting.Brightness = 10
    lighting.ClockTime = 12
    lighting.FogEnd = 999999
    lighting.GlobalShadows = false
    lighting.Ambient = Color3.fromRGB(255,255,255)
end

-- Restore original
local function restoreOriginal()
    for prop, val in pairs(originalSettings) do
        lighting[prop] = val
    end
end

-- Toggle
MiscellaneousTab:CreateToggle({
    Name = "Full Brightness ",
    CurrentValue = false,
    Callback = function(Value)
        fullBrightEnabled = Value
        if Value then
            applyBright10()
        else
            restoreOriginal()
        end
    end,
})

-- Keep brightness locked
game:GetService("RunService").RenderStepped:Connect(function()
    if fullBrightEnabled then
        applyBright10()
    end
end)

----------------------------------------------------
-- VARIABLES
----------------------------------------------------
local player = game.Players.LocalPlayer
local RunService = game:GetService("RunService")
local originalTouch = {}
local connections = {}

----------------------------------------------------
-- CHECK IF PART IS TOOL/WEAPON
----------------------------------------------------
local function isWeapon(part)
    return part:IsDescendantOf(player.Character) and part.Parent:IsA("Tool")
end

----------------------------------------------------
-- ENABLE GODMODE
----------------------------------------------------
local function enableGodmode()
    local char = player.Character or player.CharacterAdded:Wait()
    local hum = char:WaitForChild("Humanoid")
    
    -- Infinite Health
    hum.MaxHealth = math.huge
    hum.Health = hum.MaxHealth
    connections["Health"] = hum.HealthChanged:Connect(function(h)
        if h < hum.MaxHealth then hum.Health = hum.MaxHealth end
    end)
    
    -- Block touch damage
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.CanTouch and not isWeapon(obj) then
            originalTouch[obj] = obj.CanTouch
            obj.CanTouch = false
        end
    end
    connections["DescAdded"] = workspace.DescendantAdded:Connect(function(obj)
        task.wait()
        if obj:IsA("BasePart") and obj.CanTouch and not isWeapon(obj) then
            originalTouch[obj] = true
            obj.CanTouch = false
        end
    end)
    
    -- Destroy remote events in character (block script damage)
    for _, obj in ipairs(char:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("BindableEvent") then
            obj:Destroy()
        end
    end
    connections["CharNewEvents"] = char.DescendantAdded:Connect(function(obj)
        if obj:IsA("RemoteEvent") or obj:IsA("BindableEvent") then
            obj:Destroy()
        end
    end)
    
    -- Anti Void
    connections["Void"] = RunService.Heartbeat:Connect(function()
        local root = char:FindFirstChild("HumanoidRootPart")
        if root and root.Position.Y < -10 then
            root.CFrame = CFrame.new(0,50,0)
        end
    end)
    
    -- Anti Fall Damage
    connections["Fall"] = hum.StateChanged:Connect(function(_, new)
        if new == Enum.HumanoidStateType.Freefall then
            hum:ChangeState(Enum.HumanoidStateType.Physics)
        end
    end)
    
    print("GODMODE ENABLED")
end

----------------------------------------------------
-- DISABLE GODMODE
----------------------------------------------------
local function disableGodmode()
    for part, original in pairs(originalTouch) do
        if part and part:IsDescendantOf(workspace) then
            part.CanTouch = original
        end
    end
    originalTouch = {}

    for _, conn in pairs(connections) do
        if conn then conn:Disconnect() end
    end
    connections = {}

    local char = player.Character
    if char then
        local hum = char:FindFirstChild("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            root.Velocity = Vector3.zero
            root.RotVelocity = Vector3.zero
        end
        if hum then
            hum:SetStateEnabled(Enum.HumanoidStateType.Freefall,true)
            hum:SetStateEnabled(Enum.HumanoidStateType.Running,true)
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end
    
    print("GODMODE DISABLED")
end

----------------------------------------------------
-- RAYFIELD TOGGLE
----------------------------------------------------
GamemodeTab:CreateToggle({
    Name = "Godmode (Jump one time)",
    CurrentValue = false,
    Callback = function(value)
        if value then
            enableGodmode()
        else
            disableGodmode()
        end
    end
})

-- GAMEMODE SECTION
GuardTab:CreateSection("Coffin Room Door Gui")

GuardTab:CreateButton({
    Name = "Coffin Door Remove",
    Callback = function()
        Rayfield:Notify({
            Title = "Loading",
            Content = "Script GUI load ho raha hai...",
            Duration = 4
        })

        local success, err = pcall(function()
            do --[==[ INLINED sub/mod4.lua ]==]
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

-- GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RayfieldFake"
ScreenGui.ResetOnSpawn = false
pcall(function() ScreenGui.Parent = CoreGui end)
if not ScreenGui.Parent then
    ScreenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- Main Window (Extra Small)
local MainFrame = Instance.new("Frame")
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
MainFrame.Position = UDim2.new(0.5, -100, 0.4, 0)
MainFrame.Size = UDim2.new(0, 200, 0, 95)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ZIndex = 5

local UICorner = Instance.new("UICorner", MainFrame)
UICorner.CornerRadius = UDim.new(0, 8)

-- Title
local Title = Instance.new("TextLabel")
Title.Parent = MainFrame
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 10, 0, 6)
Title.Size = UDim2.new(1, -60, 0, 20)
Title.Font = Enum.Font.GothamBold
Title.Text = "Incineration"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 6

-- Toggle Button
local ToggleButton = Instance.new("TextButton")
ToggleButton.Parent = MainFrame
ToggleButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
ToggleButton.Position = UDim2.new(0, 10, 0, 34)
ToggleButton.Size = UDim2.new(1, -20, 0, 26)
ToggleButton.Font = Enum.Font.GothamSemibold
ToggleButton.Text = "Remove Plane & Door [OFF]"
ToggleButton.TextColor3 = Color3.fromRGB(200, 200, 200)
ToggleButton.TextSize = 12
ToggleButton.ZIndex = 6

local ButtonCorner = Instance.new("UICorner", ToggleButton)
ButtonCorner.CornerRadius = UDim.new(0, 6)

-- Close Button (X)
local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = MainFrame
CloseBtn.BackgroundTransparency = 1
CloseBtn.Position = UDim2.new(1, -22, 0, 6)
CloseBtn.Size = UDim2.new(0, 16, 0, 16)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseBtn.TextSize = 14
CloseBtn.ZIndex = 7
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Minimize Button (_)
local MinBtn = Instance.new("TextButton")
MinBtn.Parent = MainFrame
MinBtn.BackgroundTransparency = 1
MinBtn.Position = UDim2.new(1, -40, 0, 6)
MinBtn.Size = UDim2.new(0, 16, 0, 16)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
MinBtn.TextSize = 18
MinBtn.ZIndex = 7

-- Script Logic
local toggled = false
local minimized = false

local storedPlane, storedDoor, planeParent = nil, nil, nil
local doorParent = workspace:WaitForChild("Data")
    :WaitForChild("IncinerationRoom")
    :WaitForChild("EntryDoor")

local misc = workspace:WaitForChild("Data")
    :WaitForChild("IncinerationRoom")
    :WaitForChild("Misc")

-- ✅ MINIMIZE (100% WORKING)
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized

    ToggleButton.Visible = not minimized

    if minimized then
        MainFrame.Size = UDim2.new(0, 200, 0, 32)
    else
        MainFrame.Size = UDim2.new(0, 200, 0, 95)
    end
end)

-- Toggle Logic
ToggleButton.MouseButton1Click:Connect(function()
    if not toggled then
        toggled = true
        ToggleButton.Text = "Remove Plane & Door [ON]"
        ToggleButton.TextColor3 = Color3.fromRGB(100, 255, 100)

        for _, child in pairs(misc:GetChildren()) do
            local plane = child:FindFirstChild("Plane.022")
            if plane then
                storedPlane = plane
                planeParent = child
                plane.Parent = nil
            end
        end

        local incinDoor = doorParent:FindFirstChild("IncinDoor")
        if incinDoor then
            storedDoor = incinDoor
            incinDoor.Parent = nil
        end
    else
        toggled = false
        ToggleButton.Text = "Remove Plane & Door [OFF]"
        ToggleButton.TextColor3 = Color3.fromRGB(200, 200, 200)

        if storedPlane and planeParent then
            storedPlane.Parent = planeParent
        end
        if storedDoor then
            storedDoor.Parent = doorParent
        end
    end
end)
end
        end)

        if success then
            Rayfield:Notify({
                Title = "Success",
                Content = "GUI Successfully Loaded!",
                Duration = 4
            })
        else
            Rayfield:Notify({
                Title = "Error",
                Content = tostring(err),
                Duration = 6
            })
        end
    end
})


-- ================== NOTIFICATION ==================
game.StarterGui:SetCore("SendNotification", {
    Title = "Squid Game X",
    Text = "FU Hackers",
    Duration = 6
})
