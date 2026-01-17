dx9.ShowConsole(false) -- Hidden console, prince style

--// Damon is king 
local Lib = loadstring(dx9.Get("https://raw.githubusercontent.com/soupg/DXLibUI/main/main.lua"))()

local Window = Lib:CreateWindow({
    Title = "Prince Entities ESP - crossmyheart0551 👑",
    Size = {0,0},
    Resizable = false,
    ToggleKey = "[F5]",
    FooterMouseCoords = false
})

local Tab1 = Window:AddTab("Main")
local Groupbox1 = Tab1:AddMiddleGroupbox("Fuck you Elijah")

local espEnabled = Groupbox1:AddToggle({Default = true, Text = "ESP Enabled"}):OnChanged(function(value)
    Lib:Notify(value and "ESP Enabled on Entities" or "ESP Disabled", 1)
end)

local tracerEnabled = Groupbox1:AddToggle({Default = true, Text = "Tracers Enabled"}):OnChanged(function(value)
    Lib:Notify(value and "Tracers Enabled" or "Tracers Disabled", 1)
end)

local healthbarEnabled = Groupbox1:AddToggle({Default = true, Text = "Health Bars"}):OnChanged(function(value)
    Lib:Notify(value and "Health Bars Enabled" or "Health Bars Disabled", 1)
end)

local healthtextEnabled = Groupbox1:AddToggle({Default = true, Text = "Health Text"}):OnChanged(function(value)
    Lib:Notify(value and "Health Text Enabled" or "Health Text Disabled", 1)
end)

local dynamicHealthColor = Groupbox1:AddToggle({Default = true, Text = "Dynamic Health Color"}):OnChanged(function(value)
    Lib:Notify(value and "Dynamic Color ON" or "Dynamic Color OFF", 1)
end)

local showPlayers = Groupbox1:AddToggle({Default = false, Text = "Show Players"}):OnChanged(function(value)
    Lib:Notify(value and "Players Shown" or "Players Hidden", 1)
end)

local colorPicker = Groupbox1:AddColorPicker({Default = {255, 100, 100}, Text = "ESP Color"})

local distSlider = Groupbox1:AddSlider({Default = 5000, Text = "Distance Limit", Min = 0, Max = 10000, Rounding = 0})

--// Hardcoded path: Workspace > Entities
local workspace = dx9.FindFirstChild(dx9.GetDatamodel(), "Workspace")
local Entities_folder = dx9.FindFirstChild(workspace, "Entities")

--// Notification flag to prevent spam
local hasNotified = false

if not Entities_folder then
    if not hasNotified then
        Lib:Notify("❌ Entities folder not found in Workspace! Check game/path.", 5)
        hasNotified = true
    end
    return
end

--// Helper function to check if target is a player (based on name pattern)
function IsPlayer(target)
    local name = dx9.GetName(target) or ""
    
    -- NPCs have "Humanoid_" followed by long UUID patterns
    -- Players have clean usernames
    if string.find(name, "Humanoid_") then
        return false  -- It's an NPC
    end
    
    -- If name contains parentheses with text, it's likely an NPC format
    if string.find(name, "%(.*%)Humanoid") then
        return false  -- It's an NPC
    end
    
    -- Otherwise it's likely a player
    return true
end

--// Distance func
function GetDistanceFromPlayer(v)
    local lp = dx9.get_localplayer()
    if not lp then return 99999 end
    local v1 = lp.Position
    local a = (v1.x - v.x) ^ 2 + (v1.y - v.y) ^ 2 + (v1.z - v.z) ^ 2
    return math.floor(math.sqrt(a) + 0.5)
end

--// BoxESP with real health bar
function BoxESP(params)
    local target = params.Target
    local box_color = colorPicker.Value

    if type(target) ~= "number" or dx9.GetChildren(target) == nil then return end
    
    -- Check if it's a player and skip if toggle is off
    local isPlayerChar = IsPlayer(target)
    if isPlayerChar and not showPlayers.Value then
        return
    end

    local hrp = dx9.FindFirstChild(target, "HumanoidRootPart") or dx9.FindFirstChild(target, "Torso") or dx9.FindFirstChild(target, "UpperTorso")
    if not hrp then return end

    local torso = dx9.GetPosition(hrp)
    if not torso then return end

    local dist = GetDistanceFromPlayer(torso)
    if dist > distSlider.Value then return end

    local HeadPosY = torso.y + 3
    local LegPosY = torso.y - 3.5
    local Top = dx9.WorldToScreen({torso.x, HeadPosY, torso.z})
    local Bottom = dx9.WorldToScreen({torso.x, LegPosY, torso.z})

    if not (Top and Bottom and Top.x > 0 and Top.y > 0 and Bottom.y > Top.y) then return end

    local height = Bottom.y - Top.y
    local width = height / 2.4

    -- Corner box
    local lines = {
        {{Top.x - width, Top.y}, {Top.x - width + (width/2), Top.y}},
        {{Top.x - width, Top.y}, {Top.x - width, Top.y + (height/4)}},
        {{Top.x + width, Top.y}, {Top.x + width - (width/2), Top.y}},
        {{Top.x + width, Top.y}, {Top.x + width, Top.y + (height/4)}},
        {{Top.x - width, Bottom.y}, {Top.x - width + (width/2), Bottom.y}},
        {{Top.x - width, Bottom.y}, {Top.x - width, Bottom.y - (height/4)}},
        {{Top.x + width, Bottom.y}, {Top.x + width - (width/2), Bottom.y}},
        {{Top.x + width, Bottom.y}, {Top.x + width, Bottom.y - (height/4)}}
    }
    for _, line in ipairs(lines) do
        dx9.DrawLine(line[1], line[2], box_color)
    end

    -- Distance text
    local dist_str = tostring(dist) .. " studs"
    dx9.DrawString({Bottom.x - (dx9.CalcTextWidth(dist_str) / 2), Bottom.y + 4}, box_color, dist_str)

    -- Name (Race + Rank for players, NPC for NPCs)
    local name
    
    if isPlayerChar then
        -- It's a player, try to get race/rank
        local raceValue = dx9.FindFirstChild(target, "Race")
        local rankValue = dx9.FindFirstChild(target, "Rank")
        
        local race = nil
        local rank = nil
        
        if raceValue then
            race = dx9.GetStringValue(raceValue) or dx9.GetValue(raceValue)
        end
        
        if rankValue then
            rank = dx9.GetStringValue(rankValue) or dx9.GetValue(rankValue)
        end
        
        if race and race ~= "" then
            name = race
            if rank and rank ~= "" then
                name = race .. " | " .. rank
            end
            name = name .. " [P]"
        else
            name = "PLAYER"
        end
    else
        -- It's an NPC
        name = "NPC"
    end
    
    dx9.DrawString({Top.x - (dx9.CalcTextWidth(name) / 2), Top.y - 20}, box_color, name)

    -- Health
    local humanoid = dx9.FindFirstChild(target, "Humanoid")
    local hp = 100
    local maxhp = 100
    if humanoid then
        hp = dx9.GetHealth(humanoid) or 100
        maxhp = dx9.GetMaxHealth(humanoid) or 100
    end

    -- Health Text (above name)
    if healthtextEnabled.Value then
        local h_str = math.floor(hp) .. "/" .. math.floor(maxhp)
        dx9.DrawString({Top.x - (dx9.CalcTextWidth(h_str) / 2), Top.y - 38}, box_color, h_str)
    end

    -- Health Bar (right side, vertical, fills from bottom)
    if healthbarEnabled.Value then
        local tl = {Top.x + width + 2, Top.y + 1}
        local br = {Top.x + width + 6, Bottom.y - 1}

        -- Outline
        dx9.DrawBox({tl[1] - 1, tl[2] - 1}, {br[1] + 1, br[2] + 1}, box_color)

        -- Black background
        dx9.DrawFilledBox({tl[1], tl[2]}, {br[1], br[2]}, {0,0,0})

        -- Fill (accurate percentage)
        if maxhp > 0 then
            local healthPercent = math.clamp(hp / maxhp, 0, 1)
            local fill_height = (br[2] - tl[2]) * healthPercent
            local fill_top = br[2] - fill_height

            local fill_color = dynamicHealthColor.Value and 
                {255 * (1 - healthPercent), 255 * healthPercent, 0} or 
                box_color

            dx9.DrawFilledBox({tl[1] + 1, fill_top}, {br[1] - 1, br[2]}, fill_color)
        end
    end

    -- Tracer to bottom center
    if tracerEnabled.Value then
        local screenCenterBottom = {dx9.size().width / 2, dx9.size().height}
        local targetBottom = {Top.x, Bottom.y}
        dx9.DrawLine(screenCenterBottom, targetBottom, box_color)
    end
end

--// Continuous loop
coroutine.wrap(function()
    while true do
        if espEnabled.Value and Entities_folder then
            local entities = dx9.GetChildren(Entities_folder)
            for _, ent in ipairs(entities) do
                pcall(BoxESP, {Target = ent})
            end
        end
        dx9.Sleep(0)
    end
end)()

--// One-time load notification
if not hasNotified then
    Lib:Notify("Prince Entities ESP Loaded! 💀", 3)
    hasNotified = true
end
