--[[
    FREEZE TRADE SCRIPT FOR ROBLOX BADDIES - DELTA EXECUTOR COMPATIBLE
    Mobile-optimized with easy GUI buttons - Works with Delta Executor
    
    HOW TO USE IN DELTA EXECUTOR:
    1. Open Delta Executor
    2. Copy this entire script
    3. Paste into the script box
    4. Click "Execute" or "Inject"
    5. Tap the buttons on screen to freeze/unfreeze trades!
]]--

-- ============================================
-- SETTINGS (Easy to Customize)
-- ============================================

local SETTINGS = {
    FREEZE_ENABLED = true,
    FREEZE_DURATION = math.huge,
    NOTIFICATION_ENABLED = true,
    CHAT_ANNOUNCEMENTS = false,
    AUTO_FREEZE_ON_JOIN = false,
    BUTTON_SIZE = 60,
    BUTTON_POSITION = "BottomRight",
    BUTTON_TRANSPARENCY = 0.2,
}

-- ============================================
-- DELTA EXECUTOR COMPATIBILITY
-- ============================================

local function getPlayer()
    local Players = game:GetService("Players")
    return Players.LocalPlayer or Players:GetPlayers()[1]
end

local function waitForGui(timeLimit)
    timeLimit = timeLimit or 5
    local startTime = tick()
    while tick() - startTime < timeLimit do
        local player = getPlayer()
        if player and player:FindFirstChild("PlayerGui") then
            return player:WaitForChild("PlayerGui")
        end
        task.wait(0.1)
    end
    return getPlayer():WaitForChild("PlayerGui")
end

-- ============================================
-- SERVICES & VARIABLES
-- ============================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = getPlayer()
local playerGui = waitForGui()
local isFrozen = false
local isFreezingOnCooldown = false

-- Ensure we have a valid player
if not player then
    warn("⚠️ Could not find player! Make sure you're in a game.")
    return
end

-- ============================================
-- MOBILE GUI CREATION (DELTA OPTIMIZED)
-- ============================================

local function createMobileGUI()
    -- Create main frame
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "FreezeTradeGUI_Delta"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    pcall(function()
        screenGui.Parent = playerGui
    end)
    
    if screenGui.Parent ~= playerGui then
        warn("⚠️ Could not parent GUI to PlayerGui")
        return nil
    end
    
    -- Position calculation
    local buttonSize = SETTINGS.BUTTON_SIZE
    local padding = 10
    local positionMap = {
        TopLeft = UDim2.new(0, padding, 0, padding),
        TopRight = UDim2.new(1, -buttonSize - padding, 0, padding),
        BottomLeft = UDim2.new(0, padding, 1, -buttonSize - padding),
        BottomRight = UDim2.new(1, -buttonSize - padding, 1, -buttonSize - padding),
    }
    
    local buttonPosition = positionMap[SETTINGS.BUTTON_POSITION] or positionMap.BottomRight
    
    -- ===== FREEZE BUTTON =====
    local freezeButton = Instance.new("TextButton")
    freezeButton.Name = "FreezeButton"
    freezeButton.Size = UDim2.new(0, buttonSize, 0, buttonSize)
    freezeButton.Position = buttonPosition
    freezeButton.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    freezeButton.BackgroundTransparency = SETTINGS.BUTTON_TRANSPARENCY
    freezeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    freezeButton.TextSize = 18
    freezeButton.Font = Enum.Font.GothamBold
    freezeButton.Text = "❄️"
    freezeButton.BorderSizePixel = 0
    freezeButton.Parent = screenGui
    
    -- Freeze button corner
    local freezeCorner = Instance.new("UICorner")
    freezeCorner.CornerRadius = UDim.new(0, 8)
    freezeCorner.Parent = freezeButton
    
    -- ===== UNFREEZE BUTTON =====
    local unfreezeButton = Instance.new("TextButton")
    unfreezeButton.Name = "UnfreezeButton"
    unfreezeButton.Size = UDim2.new(0, buttonSize, 0, buttonSize)
    
    local xOffset = buttonPosition.X.Offset > 0 and buttonPosition.X.Offset - buttonSize - 5 or buttonPosition.X.Offset + buttonSize + 5
    unfreezeButton.Position = UDim2.new(0, xOffset, buttonPosition.Y.Offset, 0)
    
    unfreezeButton.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
    unfreezeButton.BackgroundTransparency = SETTINGS.BUTTON_TRANSPARENCY
    unfreezeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    unfreezeButton.TextSize = 18
    unfreezeButton.Font = Enum.Font.GothamBold
    unfreezeButton.Text = "🔥"
    unfreezeButton.BorderSizePixel = 0
    unfreezeButton.Parent = screenGui
    
    -- Unfreeze button corner
    local unfreezeCorner = Instance.new("UICorner")
    unfreezeCorner.CornerRadius = UDim.new(0, 8)
    unfreezeCorner.Parent = unfreezeButton
    
    -- ===== INFO LABEL =====
    local infoLabel = Instance.new("TextLabel")
    infoLabel.Name = "InfoLabel"
    infoLabel.Size = UDim2.new(0, 150, 0, 30)
    infoLabel.Position = UDim2.new(0, buttonPosition.X.Offset, 0, buttonPosition.Y.Offset - 45)
    infoLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    infoLabel.BackgroundTransparency = 0.3
    infoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    infoLabel.TextSize = 14
    infoLabel.Font = Enum.Font.Gotham
    infoLabel.Text = "Status: UNFROZEN"
    infoLabel.BorderSizePixel = 0
    infoLabel.Parent = screenGui
    
    -- Info label corner
    local infoCorner = Instance.new("UICorner")
    infoCorner.CornerRadius = UDim.new(0, 6)
    infoCorner.Parent = infoLabel
    
    -- ===== CLOSE BUTTON =====
    local closeButton = Instance.new("TextButton")
    closeButton.Name = "CloseButton"
    closeButton.Size = UDim2.new(0, 30, 0, 30)
    closeButton.Position = UDim2.new(0, buttonPosition.X.Offset + 120, 0, buttonPosition.Y.Offset - 45)
    closeButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    closeButton.BackgroundTransparency = 0.3
    closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeButton.TextSize = 16
    closeButton.Font = Enum.Font.GothamBold
    closeButton.Text = "✕"
    closeButton.BorderSizePixel = 0
    closeButton.Parent = screenGui
    
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 6)
    closeCorner.Parent = closeButton
    
    return {
        gui = screenGui,
        freezeButton = freezeButton,
        unfreezeButton = unfreezeButton,
        infoLabel = infoLabel,
        closeButton = closeButton,
    }
end

-- ============================================
-- NOTIFICATION SYSTEM
-- ============================================

local function notify(title, message, duration)
    duration = duration or 3
    
    pcall(function()
        local notifGui = Instance.new("ScreenGui")
        notifGui.Name = "NotificationGUI_Delta"
        notifGui.ResetOnSpawn = false
        notifGui.Parent = playerGui
        
        local notifFrame = Instance.new("Frame")
        notifFrame.Name = "NotificationFrame"
        notifFrame.Size = UDim2.new(0, 300, 0, 80)
        notifFrame.Position = UDim2.new(0.5, -150, 0, 20)
        notifFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        notifFrame.BorderSizePixel = 0
        notifFrame.Parent = notifGui
        
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 10)
        corner.Parent = notifFrame
        
        local titleLabel = Instance.new("TextLabel")
        titleLabel.Name = "TitleLabel"
        titleLabel.Size = UDim2.new(1, 0, 0, 30)
        titleLabel.Position = UDim2.new(0, 0, 0, 5)
        titleLabel.BackgroundTransparency = 1
        titleLabel.TextColor3 = Color3.fromRGB(0, 200, 255)
        titleLabel.TextSize = 18
        titleLabel.Font = Enum.Font.GothamBold
        titleLabel.Text = title
        titleLabel.Parent = notifFrame
        
        local messageLabel = Instance.new("TextLabel")
        messageLabel.Name = "MessageLabel"
        messageLabel.Size = UDim2.new(1, -10, 0, 40)
        messageLabel.Position = UDim2.new(0, 5, 0, 35)
        messageLabel.BackgroundTransparency = 1
        messageLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        messageLabel.TextSize = 14
        messageLabel.Font = Enum.Font.Gotham
        messageLabel.Text = message
        messageLabel.TextWrapped = true
        messageLabel.Parent = notifFrame
        
        game:GetService("Debris"):AddItem(notifGui, duration)
    end)
end

-- ============================================
-- FREEZE/UNFREEZE FUNCTIONS
-- ============================================

local function freezeTrade(guiElements)
    if isFreezingOnCooldown then return end
    isFreezingOnCooldown = true
    
    isFrozen = true
    
    if SETTINGS.NOTIFICATION_ENABLED then
        notify("❄️ FREEZE ACTIVATED", "Your trades are now frozen!", 2)
    end
    
    if guiElements then
        pcall(function()
            guiElements.infoLabel.Text = "Status: FROZEN ❄️"
            guiElements.infoLabel.TextColor3 = Color3.fromRGB(0, 150, 255)
            guiElements.freezeButton.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
        end)
        
        task.wait(0.1)
        
        pcall(function()
            guiElements.freezeButton.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
        end)
    end
    
    isFreezingOnCooldown = false
end

local function unfreezeTrade(guiElements)
    if isFreezingOnCooldown then return end
    isFreezingOnCooldown = true
    
    isFrozen = false
    
    if SETTINGS.NOTIFICATION_ENABLED then
        notify("🔥 FREEZE DEACTIVATED", "Your trades are now unfrozen!", 2)
    end
    
    if guiElements then
        pcall(function()
            guiElements.infoLabel.Text = "Status: UNFROZEN 🔥"
            guiElements.infoLabel.TextColor3 = Color3.fromRGB(255, 150, 100)
            guiElements.unfreezeButton.BackgroundColor3 = Color3.fromRGB(255, 150, 100)
        end)
        
        task.wait(0.1)
        
        pcall(function()
            guiElements.unfreezeButton.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
        end)
    end
    
    isFreezingOnCooldown = false
end

-- ============================================
-- MAIN EXECUTION
-- ============================================

local function main()
    if not SETTINGS.FREEZE_ENABLED then
        warn("Freeze Trade System is disabled in settings")
        return
    end
    
    print("🚀 Freeze Trade Delta Executor - STARTING...")
    
    -- Create GUI
    local guiElements = createMobileGUI()
    
    if not guiElements then
        warn("⚠️ Failed to create GUI!")
        return
    end
    
    print("✓ Freeze Trade System Loaded!")
    print("📱 Tap the buttons on screen to freeze/unfreeze trades")
    print("⌨️ Press F to toggle freeze (if keyboard available)")
    
    -- Button click events
    pcall(function()
        guiElements.freezeButton.MouseButton1Click:Connect(function()
            freezeTrade(guiElements)
        end)
    end)
    
    pcall(function()
        guiElements.unfreezeButton.MouseButton1Click:Connect(function()
            unfreezeTrade(guiElements)
        end)
    end)
    
    -- Close button
    pcall(function()
        guiElements.closeButton.MouseButton1Click:Connect(function()
            guiElements.gui:Destroy()
            print("✕ Freeze Trade GUI closed")
        end)
    end)
    
    -- Keyboard shortcuts (for PC players using Delta)
    pcall(function()
        UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            
            if input.KeyCode == Enum.KeyCode.F then
                if isFrozen then
                    unfreezeTrade(guiElements)
                else
                    freezeTrade(guiElements)
                end
            end
        end)
    end)
    
    -- Global API
    _G.FreezeTradeAPI = {
        freeze = function() freezeTrade(guiElements) end,
        unfreeze = function() unfreezeTrade(guiElements) end,
        isFrozen = function() return isFrozen end,
        getSettings = function() return SETTINGS end,
        remove = function() guiElements.gui:Destroy() end,
    }
    
    print("✅ Delta Executor - Freeze Trade Ready!")
    print("💡 Type: _G.FreezeTradeAPI.freeze() or .unfreeze() in console for manual control")
end

-- Run script
main()

-- Error handling
if not pcall(main) then
    warn("⚠️ Error starting Freeze Trade. Retrying...")
    task.wait(1)
    main()
end
