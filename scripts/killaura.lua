--[[

this is just punching aura, its slow, since they patched fast punching ig

]]--


local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local genv = getgenv()

-- Original settings
local Aura = {
    On = true,
    Range = 12,
    Delay = 0.25,
    Max = 5,
    Last = 0,
    TeamCheck = true
}

local KnifeUse = { On = true }
local MeleeEvent = ReplicatedStorage:FindFirstChild("meleeEvent")
local Unloaded = false

-- Find knife
local function FindKnife()
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")

    for _, holder in ipairs({char, backpack}) do
        if holder then
            for _, item in ipairs(holder:GetChildren()) do
                if item:IsA("Tool")
                    and item:FindFirstChild("blade")
                    and item:FindFirstChild("isHammer") then
                    return item
                end
            end
        end
    end

    return nil
end

-- Equip knife
local function EquipKnife()
    local tool = FindKnife()
    if not tool then return nil end

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if hum and tool.Parent ~= char then
        pcall(function()
            hum:EquipTool(tool)
        end)
    end

    return tool
end

-- Original melee function
local function MeleeHit(plr)
    if not MeleeEvent then return end

    local knife = KnifeUse.On and EquipKnife()

    if knife and knife.Parent == LocalPlayer.Character then
        pcall(function()
            MeleeEvent:FireServer(plr, knife)
        end)
    else
        pcall(function()
            MeleeEvent:FireServer(plr)
        end)
    end
end

local function KillRoot(char)
    return char and (
        char:FindFirstChild("HumanoidRootPart")
        or char:FindFirstChild("Torso")
    )
end

local function HasFF(plr)
    local c = plr and plr.Character
    return c ~= nil
        and c:FindFirstChildOfClass("ForceField") ~= nil
end

-- Original Kill Aura
local AuraConn = RunService.Heartbeat:Connect(function()
    if Unloaded or not Aura.On or not MeleeEvent then
        return
    end

    if os.clock() - Aura.Last < Aura.Delay then
        return
    end

    Aura.Last = os.clock()

    local mine = KillRoot(LocalPlayer.Character)
    local myHum = LocalPlayer.Character
        and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")

    if not mine or not myHum or myHum.Health <= 0 then
        return
    end

    local guard = LocalPlayer.TeamColor == BrickColor.new("Bright blue")
    local hit = 0

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and hit < Aura.Max then
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = KillRoot(char)

            if hum and root and hum.Health > 0 and not HasFF(plr)
                and (root.Position - mine.Position).Magnitude <= Aura.Range
                and not (
                    Aura.TeamCheck
                    and guard
                    and plr.TeamColor == LocalPlayer.TeamColor
                ) then

                hit = hit + 1
                MeleeHit(plr)
            end
        end
    end
end)

-- Exposed controls
genv.KillAura = Aura

genv.UnloadKillAura = function()
    Unloaded = true
    Aura.On = false
    AuraConn:Disconnect()

    genv.KillAura = nil
    genv.UnloadKillAura = nil
end
