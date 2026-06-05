--[[
    BADDIES GAME DIAGNOSTIC SCRIPT
    This script finds all RemoteEvents and RemoteFunctions related to trading
    
    HOW TO USE:
    1. Open Delta Executor
    2. Join Baddies game
    3. Paste this script
    4. Click Execute
    5. Check console output for trade-related events
]]--

print("🔍 STARTING DIAGNOSTIC SCAN...")
print("\n" .. string.rep("=", 60))

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ============================================
-- SCAN FOR REMOTE EVENTS AND FUNCTIONS
-- ============================================

local function scanForRemotes(parent, prefix)
    prefix = prefix or ""
    local remotes = {}
    
    for _, child in pairs(parent:GetChildren()) do
        local fullPath = prefix .. child.Name
        
        -- Check if it's a RemoteEvent or RemoteFunction
        if child:IsA("RemoteEvent") then
            table.insert(remotes, {type = "RemoteEvent", name = child.Name, path = fullPath, obj = child})
        elseif child:IsA("RemoteFunction") then
            table.insert(remotes, {type = "RemoteFunction", name = child.Name, path = fullPath, obj = child})
        end
        
        -- Recursively scan folders
        if child:IsA("Folder") or child.ClassName == "Folder" then
            local subRemotes = scanForRemotes(child, fullPath .. "/")
            for _, remote in pairs(subRemotes) do
                table.insert(remotes, remote)
            end
        end
    end
    
    return remotes
end

-- ============================================
-- SCAN REPLICATED STORAGE
-- ============================================

print("📦 Scanning ReplicatedStorage...")
local replicatedRemotes = scanForRemotes(ReplicatedStorage)

print("\n✅ REMOTES FOUND IN REPLICATED STORAGE:\n")

if #replicatedRemotes > 0 then
    for i, remote in pairs(replicatedRemotes) do
        print(string.format("%d. [%s] %s", i, remote.type, remote.path))
    end
else
    print("❌ No RemoteEvents or RemoteFunctions found in ReplicatedStorage")
end

-- ============================================
-- SCAN FOR TRADE-RELATED KEYWORDS
-- ============================================

print("\n" .. string.rep("=", 60))
print("🔎 SEARCHING FOR TRADE-RELATED REMOTES...\n")

local tradeKeywords = {
    "trade", "Trade", "TRADE",
    "offer", "Offer", "OFFER",
    "request", "Request", "REQUEST",
    "accept", "Accept", "ACCEPT",
    "confirm", "Confirm", "CONFIRM",
    "deny", "Deny", "DENY",
    "cancel", "Cancel", "CANCEL",
    "item", "Item", "ITEM",
    "inventory", "Inventory", "INVENTORY",
    "exchange", "Exchange", "EXCHANGE",
}

local tradeRelatedRemotes = {}

for _, remote in pairs(replicatedRemotes) do
    for _, keyword in pairs(tradeKeywords) do
        if string.find(remote.name:lower(), keyword:lower()) then
            table.insert(tradeRelatedRemotes, remote)
            break
        end
    end
end

if #tradeRelatedRemotes > 0 then
    print("🎯 TRADE-RELATED REMOTES FOUND:\n")
    for i, remote in pairs(tradeRelatedRemotes) do
        print(string.format(">>> [%s] %s", remote.type, remote.path))
    end
else
    print("⚠️ No obvious trade-related RemoteEvents/Functions found")
    print("Trade system might use different naming convention\n")
end

-- ============================================
-- LIST ALL REMOTES (Complete Reference)
-- ============================================

print("\n" .. string.rep("=", 60))
print("📋 COMPLETE LIST OF ALL REMOTES:\n")

if #replicatedRemotes > 0 then
    for i, remote in pairs(replicatedRemotes) do
        print(string.format("[%2d] %-15s | %s", i, remote.type, remote.path))
    end
else
    print("No RemoteEvents or RemoteFunctions found")
end

-- ============================================
-- SCAN PLAYER INVENTORY/CHARACTER
-- ============================================

print("\n" .. string.rep("=", 60))
print("👤 SCANNING PLAYER DATA...\n")

if player.Character then
    print("✅ Character loaded")
    print("   Location: " .. tostring(player.Character:FindFirstChild("HumanoidRootPart")))
end

-- Check for inventory/backpack
if player:FindFirstChild("Backpack") then
    print("✅ Backpack found with " .. #player.Backpack:GetChildren() .. " items")
end

-- Check for leaderstats or similar
if player:FindFirstChild("leaderstats") then
    print("✅ Leaderstats found:")
    for _, stat in pairs(player.leaderstats:GetChildren()) do
        print("   - " .. stat.Name .. ": " .. tostring(stat.Value))
    end
end

-- ============================================
-- EXPORT FINDINGS
-- ============================================

_G.BadgiesDiagnostics = {
    allRemotes = replicatedRemotes,
    tradeRemotes = tradeRelatedRemotes,
    
    findRemoteByName = function(name)
        for _, remote in pairs(replicatedRemotes) do
            if remote.name:lower() == name:lower() then
                return remote
            end
        end
        return nil
    end,
    
    findRemotesByKeyword = function(keyword)
        local results = {}
        for _, remote in pairs(replicatedRemotes) do
            if string.find(remote.name:lower(), keyword:lower()) then
                table.insert(results, remote)
            end
        end
        return results
    end,
}

-- ============================================
-- SUMMARY
-- ============================================

print("\n" .. string.rep("=", 60))
print("📊 DIAGNOSTIC SUMMARY:\n")
print("Total RemoteEvents/Functions: " .. #replicatedRemotes)
print("Trade-Related Remotes: " .. #tradeRelatedRemotes)
print("\n✅ Diagnostics complete!")
print("💡 Access results via: _G.BadgiesDiagnostics")
print("   Example: _G.BadgiesDiagnostics.allRemotes")
print(string.rep("=", 60) .. "\n")
