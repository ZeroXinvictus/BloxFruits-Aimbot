-- BLOX FRUITS AIMBOT+ESP v3.0
-- By: Xyn | Optimized for All Executors

if not game:IsLoaded() then game.Loaded:Wait() end

--====================================================--
-- 🛡️ ANTI-DETECTION CORE
--====================================================--

local function AntiKick()
    for _, v in next, getconnections(game:GetService("Players").LocalPlayer.Idled) do
        v:Disable()
    end
    
    local mt = getrawmetatable(game)
    if mt then
        local oldNamecall = mt.__namecall
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if method == "Kick" then return end
            return oldNamecall(self, ...)
        end)
        setreadonly(mt, true)
    end
end
AntiKick()

--====================================================--
-- SERVICES
--====================================================--

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local Camera = Workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

--====================================================--
-- CONFIG VARIABLES
--====================================================--

local Config = {
    -- UI
    UIVisible = true,
    UISize = "Medium", -- Small, Medium, Large
    UITheme = "Dark", -- Dark, Light
    
    -- Aimbot
    AimbotEnabled = false,
    AimbotKey = Enum.KeyCode.Q,
    AimPart = "Head",
    MaxDistance = 1000,
    FOV = 90,
    Smoothness = 1,
    
    -- Auto Attack (Kill Aura)
    AutoAttackEnabled = false,
    AutoAttackRange = 30,
    AutoAttackDelay = 0.1,
    
    -- ESP
    ESPEnabled = false,
    ESPNames = true,
    ESPDistance = true,
    ESPHealth = true,
    
    -- FPS Boost
    FPSBoostEnabled = false,
    
    -- Misc
    Theme = {
        Dark = {
            BG = Color3.fromRGB(20, 20, 20),
            Secondary = Color3.fromRGB(30, 30, 30),
            Text = Color3.fromRGB(255, 255, 255),
            Accent = Color3.fromRGB(0, 150, 255),
            ToggleOn = Color3.fromRGB(0, 200, 100),
            ToggleOff = Color3.fromRGB(80, 80, 80)
        },
        Light = {
            BG = Color3.fromRGB(240, 240, 240),
            Secondary = Color3.fromRGB(220, 220, 220),
            Text = Color3.fromRGB(0, 0, 0),
            Accent = Color3.fromRGB(0, 100, 200),
            ToggleOn = Color3.fromRGB(0, 150, 50),
            ToggleOff = Color3.fromRGB(150, 150, 150)
        }
    }
}

--====================================================--
-- SIMPLE UI LIBRARY
--====================================================--

local UI = {}
UI.Elements = {}
UI.Flags = {}

function UI:CreateWindow(title)
    -- Main GUI
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "AimbotGUI"
    ScreenGui.Parent = game:GetService("CoreGui")
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- Main Frame
    local Main = Instance.new("Frame")
    Main.Name = "Main"
    Main.Parent = ScreenGui
    Main.BackgroundColor3 = Config.Theme[Config.UITheme].BG
    Main.BorderSizePixel = 0
    Main.Position = UDim2.new(0.5, -200, 0.5, -250)
    Main.Size = UDim2.new(0, 400, 0, 500)
    Main.Active = true
    Main.Draggable = true
    Main.Visible = Config.UIVisible
    
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 8)
    UICorner.Parent = Main
    
    -- Title Bar
    local TitleBar = Instance.new("Frame")
    TitleBar.Parent = Main
    TitleBar.BackgroundColor3 = Config.Theme[Config.UITheme].Secondary
    TitleBar.BorderSizePixel = 0
    TitleBar.Size = UDim2.new(1, 0, 0, 35)
    
    local TitleCorner = Instance.new("UICorner")
    TitleCorner.CornerRadius = UDim.new(0, 8)
    TitleCorner.Parent = TitleBar
    
    local Logo = Instance.new("ImageLabel")
    Logo.Parent = TitleBar
    Logo.BackgroundTransparency = 1
    Logo.Size = UDim2.new(0, 25, 0, 25)
    Logo.Position = UDim2.new(0, 8, 0.5, -12.5)
    Logo.Image = "rbxassetid://6031090956" -- Roblox logo, ganti dengan logo custom
    Logo.ImageColor3 = Config.Theme[Config.UITheme].Accent
    
    local TitleText = Instance.new("TextLabel")
    TitleText.Parent = TitleBar
    TitleText.BackgroundTransparency = 1
    TitleText.Size = UDim2.new(1, -70, 1, 0)
    TitleText.Position = UDim2.new(0, 40, 0, 0)
    TitleText.Text = title
    TitleText.TextColor3 = Config.Theme[Config.UITheme].Text
    TitleText.TextXAlignment = Enum.TextXAlignment.Left
    TitleText.Font = Enum.Font.GothamBold
    TitleText.TextSize = 16
    
    -- Close Button
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Parent = TitleBar
    CloseBtn.BackgroundTransparency = 1
    CloseBtn.Size = UDim2.new(0, 30, 0, 30)
    CloseBtn.Position = UDim2.new(1, -35, 0, 2.5)
    CloseBtn.Text = "✕"
    CloseBtn.TextColor3 = Config.Theme[Config.UITheme].Text
    CloseBtn.TextSize = 18
    CloseBtn.Font = Enum.Font.GothamBold
    
    CloseBtn.MouseButton1Click:Connect(function()
        Main.Visible = false
        Config.UIVisible = false
    end)
    
    -- Toggle Button (to show UI)
    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Parent = ScreenGui
    ToggleBtn.BackgroundColor3 = Config.Theme[Config.UITheme].Accent
    ToggleBtn.Size = UDim2.new(0, 50, 0, 50)
    ToggleBtn.Position = UDim2.new(0, 10, 0, 10)
    ToggleBtn.Text = "⚡"
    ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ToggleBtn.TextSize = 30
    ToggleBtn.Font = Enum.Font.GothamBold
    ToggleBtn.Visible = not Config.UIVisible
    
    local ToggleCorner = Instance.new("UICorner")
    ToggleCorner.CornerRadius = UDim.new(1, 0)
    ToggleCorner.Parent = ToggleBtn
    
    ToggleBtn.MouseButton1Click:Connect(function()
        Main.Visible = true
        ToggleBtn.Visible = false
        Config.UIVisible = true
    end)
    
    -- Container for tabs
    local Container = Instance.new("Frame")
    Container.Parent = Main
    Container.BackgroundTransparency = 1
    Container.Position = UDim2.new(0, 10, 0, 45)
    Container.Size = UDim2.new(1, -20, 1, -55)
    
    local window = {
        ScreenGui = ScreenGui,
        Main = Main,
        Container = Container,
        ToggleBtn = ToggleBtn,
        Tabs = {}
    }
    
    return window
end

function UI:CreateTab(window, name)
    local y = #window.Tabs * 45 + 5
    
    local TabBtn = Instance.new("TextButton")
    TabBtn.Parent = window.Main
    TabBtn.BackgroundColor3 = Config.Theme[Config.UITheme].Secondary
    TabBtn.BorderSizePixel = 0
    TabBtn.Position = UDim2.new(0, 10 + (#window.Tabs * 80), 0, 45)
    TabBtn.Size = UDim2.new(0, 70, 0, 30)
    TabBtn.Text = name
    TabBtn.TextColor3 = Config.Theme[Config.UITheme].Text
    TabBtn.TextSize = 14
    TabBtn.Font = Enum.Font.Gotham
    
    local TabCorner = Instance.new("UICorner")
    TabCorner.CornerRadius = UDim.new(0, 6)
    TabCorner.Parent = TabBtn
    
    local TabContainer = Instance.new("Frame")
    TabContainer.Parent = window.Container
    TabContainer.BackgroundTransparency = 1
    TabContainer.Size = UDim2.new(1, 0, 1, 0)
    TabContainer.Visible = #window.Tabs == 0
    
    table.insert(window.Tabs, {
        Button = TabBtn,
        Container = TabContainer
    })
    
    TabBtn.MouseButton1Click:Connect(function()
        for _, tab in pairs(window.Tabs) do
            tab.Container.Visible = false
            tab.Button.BackgroundColor3 = Config.Theme[Config.UITheme].Secondary
        end
        TabContainer.Visible = true
        TabBtn.BackgroundColor3 = Config.Theme[Config.UITheme].Accent
    end)
    
    return TabContainer
end

function UI:CreateSection(parent, name)
    local Section = Instance.new("Frame")
    Section.Parent = parent
    Section.BackgroundColor3 = Config.Theme[Config.UITheme].Secondary
    Section.BorderSizePixel = 0
    Section.Position = UDim2.new(0, 0, 0, #parent:GetChildren() * 130)
    Section.Size = UDim2.new(1, 0, 0, 120)
    
    local SectionCorner = Instance.new("UICorner")
    SectionCorner.CornerRadius = UDim.new(0, 6)
    SectionCorner.Parent = Section
    
    local Title = Instance.new("TextLabel")
    Title.Parent = Section
    Title.BackgroundTransparency = 1
    Title.Size = UDim2.new(1, 0, 0, 25)
    Title.Position = UDim2.new(0, 10, 0, 5)
    Title.Text = name
    Title.TextColor3 = Config.Theme[Config.UITheme].Accent
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 14
    
    return Section
end

function UI:CreateToggle(parent, config)
    local y = 30 + (#parent:GetChildren() - 1) * 35
    
    local Toggle = Instance.new("Frame")
    Toggle.Parent = parent
    Toggle.BackgroundTransparency = 1
    Toggle.Position = UDim2.new(0, 10, 0, y)
    Toggle.Size = UDim2.new(1, -20, 0, 30)
    
    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Parent = Toggle
    ToggleBtn.BackgroundColor3 = Config.Theme[Config.UITheme].ToggleOff
    ToggleBtn.BorderSizePixel = 0
    ToggleBtn.Size = UDim2.new(0, 50, 0, 24)
    ToggleBtn.Position = UDim2.new(1, -60, 0, 3)
    ToggleBtn.Text = ""
    
    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(1, 0)
    BtnCorner.Parent = ToggleBtn
    
    local ToggleIndicator = Instance.new("Frame")
    ToggleIndicator.Parent = ToggleBtn
    ToggleIndicator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ToggleIndicator.Size = UDim2.new(0, 20, 0, 20)
    ToggleIndicator.Position = UDim2.new(0, 2, 0.5, -10)
    
    local IndicatorCorner = Instance.new("UICorner")
    IndicatorCorner.CornerRadius = UDim.new(1, 0)
    IndicatorCorner.Parent = ToggleIndicator
    
    local Label = Instance.new("TextLabel")
    Label.Parent = Toggle
    Label.BackgroundTransparency = 1
    Label.Size = UDim2.new(1, -70, 1, 0)
    Label.Text = config.Name
    Label.TextColor3 = Config.Theme[Config.UITheme].Text
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 14
    
    local state = config.CurrentValue or false
    UI.Flags[config.Flag] = state
    
    local function UpdateToggle()
        if state then
            ToggleIndicator:TweenPosition(UDim2.new(0, 28, 0.5, -10), "Out", "Linear", 0.1)
            ToggleBtn.BackgroundColor3 = Config.Theme[Config.UITheme].ToggleOn
        else
            ToggleIndicator:TweenPosition(UDim2.new(0, 2, 0.5, -10), "Out", "Linear", 0.1)
            ToggleBtn.BackgroundColor3 = Config.Theme[Config.UITheme].ToggleOff
        end
    end
    
    UpdateToggle()
    
    ToggleBtn.MouseButton1Click:Connect(function()
        state = not state
        UI.Flags[config.Flag] = state
        UpdateToggle()
        if config.Callback then
            pcall(config.Callback, state)
        end
    end)
    
    return Toggle
end

function UI:CreateSlider(parent, config)
    local y = 30 + (#parent:GetChildren() - 1) * 45
    
    local Slider = Instance.new("Frame")
    Slider.Parent = parent
    Slider.BackgroundTransparency = 1
    Slider.Position = UDim2.new(0, 10, 0, y)
    Slider.Size = UDim2.new(1, -20, 0, 40)
    
    local Label = Instance.new("TextLabel")
    Label.Parent = Slider
    Label.BackgroundTransparency = 1
    Label.Size = UDim2.new(1, 0, 0, 20)
    Label.Text = config.Name .. ": " .. config.CurrentValue
    Label.TextColor3 = Config.Theme[Config.UITheme].Text
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 14
    
    local SliderBg = Instance.new("Frame")
    SliderBg.Parent = Slider
    SliderBg.BackgroundColor3 = Config.Theme[Config.UITheme].Secondary
    SliderBg.Position = UDim2.new(0, 0, 0, 25)
    SliderBg.Size = UDim2.new(1, 0, 0, 8)
    
    local SliderBar = Instance.new("Frame")
    SliderBar.Parent = SliderBg
    SliderBar.BackgroundColor3 = Config.Theme[Config.UITheme].Accent
    SliderBar.Size = UDim2.new((config.CurrentValue - config.Min) / (config.Max - config.Min), 0, 1, 0)
    
    local SliderBtn = Instance.new("TextButton")
    SliderBtn.Parent = SliderBg
    SliderBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    SliderBtn.Size = UDim2.new(0, 14, 0, 14)
    SliderBtn.Position = UDim2.new(SliderBar.Size.X.Scale, -7, 0, -3)
    SliderBtn.Text = ""
    
    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(1, 0)
    BtnCorner.Parent = SliderBtn
    
    UI.Flags[config.Flag] = config.CurrentValue
    local dragging = false
    
    SliderBtn.MouseButton1Down:Connect(function()
        dragging = true
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local mousePos = UserInputService:GetMouseLocation()
            local absPos = SliderBg.AbsolutePosition
            local absSize = SliderBg.AbsoluteSize
            
            local percent = math.clamp((mousePos.X - absPos.X) / absSize.X, 0, 1)
            local value = config.Min + (config.Max - config.Min) * percent
            
            SliderBar.Size = UDim2.new(percent, 0, 1, 0)
            SliderBtn.Position = UDim2.new(percent, -7, 0, -3)
            Label.Text = config.Name .. ": " .. math.floor(value)
            UI.Flags[config.Flag] = math.floor(value)
            
            if config.Callback then
                pcall(config.Callback, math.floor(value))
            end
        end
    end)
    
    return Slider
end

function UI:CreateDropdown(parent, config)
    local y = 30 + (#parent:GetChildren() - 1) * 40
    
    local Dropdown = Instance.new("Frame")
    Dropdown.Parent = parent
    Dropdown.BackgroundTransparency = 1
    Dropdown.Position = UDim2.new(0, 10, 0, y)
    Dropdown.Size = UDim2.new(1, -20, 0, 35)
    
    local Label = Instance.new("TextLabel")
    Label.Parent = Dropdown
    Label.BackgroundTransparency = 1
    Label.Size = UDim2.new(0.4, 0, 1, 0)
    Label.Text = config.Name
    Label.TextColor3 = Config.Theme[Config.UITheme].Text
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 14
    
    local DropdownBtn = Instance.new("TextButton")
    DropdownBtn.Parent = Dropdown
    DropdownBtn.BackgroundColor3 = Config.Theme[Config.UITheme].Secondary
    DropdownBtn.Position = UDim2.new(0.4, 10, 0, 0)
    DropdownBtn.Size = UDim2.new(0.6, -10, 1, 0)
    DropdownBtn.Text = config.CurrentOption
    DropdownBtn.TextColor3 = Config.Theme[Config.UITheme].Text
    DropdownBtn.Font = Enum.Font.Gotham
    DropdownBtn.TextSize = 14
    
    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 4)
    BtnCorner.Parent = DropdownBtn
    
    UI.Flags[config.Flag] = config.CurrentOption
    
    DropdownBtn.MouseButton1Click:Connect(function()
        local idx = table.find(config.Options, UI.Flags[config.Flag]) or 1
        local nextIdx = idx % #config.Options + 1
        UI.Flags[config.Flag] = config.Options[nextIdx]
        DropdownBtn.Text = UI.Flags[config.Flag]
        
        if config.Callback then
            pcall(config.Callback, UI.Flags[config.Flag])
        end
    end)
    
    return Dropdown
end

function UI:CreateButton(parent, config)
    local y = 30 + (#parent:GetChildren() - 1) * 40
    
    local Button = Instance.new("TextButton")
    Button.Parent = parent
    Button.BackgroundColor3 = Config.Theme[Config.UITheme].Accent
    Button.BorderSizePixel = 0
    Button.Position = UDim2.new(0, 10, 0, y)
    Button.Size = UDim2.new(1, -20, 0, 35)
    Button.Text = config.Name
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.Font = Enum.Font.GothamBold
    Button.TextSize = 14
    
    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = Button
    
    Button.MouseButton1Click:Connect(function()
        if config.Callback then
            pcall(config.Callback)
        end
    end)
    
    return Button
end

--====================================================--
-- CREATE WINDOW
--====================================================--

local Window = UI:CreateWindow("Aimbot+ESP v3.0")

-- General Tab
local GeneralTab = UI:CreateTab(Window, "General")

-- Aimbot Section
local AimSection = UI:CreateSection(GeneralTab, "Aimbot")

UI:CreateToggle(AimSection, {
    Name = "Enable Aimbot",
    CurrentValue = Config.AimbotEnabled,
    Flag = "AimbotToggle",
    Callback = function(state)
        Config.AimbotEnabled = state
        if state then
            StartAimbot()
        else
            StopAimbot()
        end
    end
})

UI:CreateDropdown(AimSection, {
    Name = "Aim Part",
    Options = {"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso"},
    CurrentOption = Config.AimPart,
    Flag = "AimPart",
    Callback = function(value)
        Config.AimPart = value
    end
})

UI:CreateSlider(AimSection, {
    Name = "Max Distance",
    Min = 100,
    Max = 2000,
    CurrentValue = Config.MaxDistance,
    Flag = "AimDistance",
    Callback = function(value)
        Config.MaxDistance = value
    end
})

UI:CreateSlider(AimSection, {
    Name = "FOV Size",
    Min = 30,
    Max = 360,
    CurrentValue = Config.FOV,
    Flag = "FOVSize",
    Callback = function(value)
        Config.FOV = value
    end
})

UI:CreateSlider(AimSection, {
    Name = "Smoothness",
    Min = 1,
    Max = 10,
    CurrentValue = Config.Smoothness,
    Flag = "Smoothness",
    Callback = function(value)
        Config.Smoothness = value
    end
})

-- Auto Attack Section
local AttackSection = UI:CreateSection(GeneralTab, "Auto Attack")

UI:CreateToggle(AttackSection, {
    Name = "Enable Auto Attack",
    CurrentValue = Config.AutoAttackEnabled,
    Flag = "AutoAttackToggle",
    Callback = function(state)
        Config.AutoAttackEnabled = state
        if state then
            StartAutoAttack()
        else
            StopAutoAttack()
        end
    end
})

UI:CreateSlider(AttackSection, {
    Name = "Attack Range",
    Min = 10,
    Max = 100,
    CurrentValue = Config.AutoAttackRange,
    Flag = "AttackRange",
    Callback = function(value)
        Config.AutoAttackRange = value
    end
})

UI:CreateSlider(AttackSection, {
    Name = "Attack Speed",
    Min = 1,
    Max = 20,
    CurrentValue = 10,
    Flag = "AttackSpeed",
    Callback = function(value)
        Config.AutoAttackDelay = 1 / value
    end
})

-- ESP Tab
local ESPTab = UI:CreateTab(Window, "ESP")

UI:CreateToggle(ESPTab, {
    Name = "Enable ESP",
    CurrentValue = Config.ESPEnabled,
    Flag = "ESPToggle",
    Callback = function(state)
        Config.ESPEnabled = state
        if state then
            EnableESP()
        else
            DisableESP()
        end
    end
})

UI:CreateToggle(ESPTab, {
    Name = "Show Names",
    CurrentValue = Config.ESPNames,
    Flag = "ESPNames",
    Callback = function(state)
        Config.ESPNames = state
    end
})

UI:CreateToggle(ESPTab, {
    Name = "Show Distance",
    CurrentValue = Config.ESPDistance,
    Flag = "ESPDistance",
    Callback = function(state)
        Config.ESPDistance = state
    end
})

UI:CreateToggle(ESPTab, {
    Name = "Show Health",
    CurrentValue = Config.ESPHealth,
    Flag = "ESPHealth",
    Callback = function(state)
        Config.ESPHealth = state
    end
})

-- Settings Tab
local SettingsTab = UI:CreateTab(Window, "Settings")

-- UI Settings
local UISection = UI:CreateSection(SettingsTab, "UI Settings")

UI:CreateDropdown(UISection, {
    Name = "UI Theme",
    Options = {"Dark", "Light"},
    CurrentOption = Config.UITheme,
    Flag = "UITheme",
    Callback = function(value)
        Config.UITheme = value
        UpdateTheme()
    end
})

UI:CreateDropdown(UISection, {
    Name = "UI Size",
    Options = {"Small", "Medium", "Large"},
    CurrentOption = Config.UISize,
    Flag = "UISize",
    Callback = function(value)
        Config.UISize = value
        UpdateUISize()
    end
})

-- FPS Boost
local FPSSection = UI:CreateSection(SettingsTab, "Performance")

UI:CreateToggle(FPSSection, {
    Name = "FPS Boost",
    CurrentValue = Config.FPSBoostEnabled,
    Flag = "FPSBoost",
    Callback = function(state)
        Config.FPSBoostEnabled = state
        if state then
            EnableFPSBoost()
        else
            DisableFPSBoost()
        end
    end
})

-- Server
local ServerSection = UI:CreateSection(SettingsTab, "Server")

UI:CreateButton(ServerSection, {
    Name = "Rejoin (Same Server)",
    Callback = function()
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end
})

UI:CreateButton(ServerSection, {
    Name = "Server Hop (New Server)",
    Callback = function()
        local servers = {}
        local req = request or http_request or syn.request
        if req then
            local response = req({
                Url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?limit=100",
                Method = "GET"
            })
            local data = game:GetService("HttpService"):JSONDecode(response.Body)
            for _, server in pairs(data.data) do
                if server.playing < server.maxPlayers and server.id ~= game.JobId then
                    table.insert(servers, server.id)
                end
            end
            if #servers > 0 then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], LocalPlayer)
            end
        end
    end
})

--====================================================--
-- AIMBOT FUNCTIONS
--====================================================--

local AimbotConnection = nil
local FOVCircle = Drawing.new("Circle")
FOVCircle.Transparency = 0.5
FOVCircle.Color = Config.Theme[Config.UITheme].Accent
FOVCircle.Thickness = 1
FOVCircle.NumSides = 60
FOVCircle.Visible = false

function GetClosestPlayer()
    local closest = nil
    local closestDist = math.huge
    local center = Camera.CFrame.Position
    local direction = Camera.CFrame.LookVector
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local hrp = player.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local pos = hrp.Position
                local screenPos, onScreen = Camera:WorldToScreenPoint(pos)
                
                if onScreen then
                    local distance = (center - pos).Magnitude
                    if distance <= Config.MaxDistance then
                        local vectorToTarget = (pos - center).Unit
                        local angle = math.acos(direction:Dot(vectorToTarget)) * (180 / math.pi)
                        
                        if angle <= Config.FOV / 2 then
                            if angle < closestDist then
                                closestDist = angle
                                closest = player
                            end
                        end
                    end
                end
            end
        end
    end
    
    return closest
end

function StartAimbot()
    if AimbotConnection then
        AimbotConnection:Disconnect()
    end
    
    AimbotConnection = RunService.RenderStepped:Connect(function()
        if not Config.AimbotEnabled then return end
        
        FOVCircle.Visible = true
        FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        FOVCircle.Radius = (Config.FOV / 2) * (Camera.ViewportSize.X / 120)
        
        local target = GetClosestPlayer()
        if target and target.Character and target.Character:FindFirstChild(Config.AimPart) then
            local targetPart = target.Character[Config.AimPart]
            local targetPos = targetPart.Position
            
            local currentPos = Camera.CFrame.Position
            local targetCF = CFrame.lookAt(currentPos, targetPos)
            Camera.CFrame = Camera.CFrame:Lerp(targetCF, 1 / Config.Smoothness)
        end
    end)
end

function StopAimbot()
    if AimbotConnection then
        AimbotConnection:Disconnect()
        AimbotConnection = nil
    end
    FOVCircle.Visible = false
end

--====================================================--
-- AUTO ATTACK FUNCTIONS
--====================================================--

local AutoAttackConnection = nil

function StartAutoAttack()
    if AutoAttackConnection then
        AutoAttackConnection:Disconnect()
    end
    
    AutoAttackConnection = RunService.Heartbeat:Connect(function()
        if not Config.AutoAttackEnabled then return end
        
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local distance = (HumanoidRootPart.Position - hrp.Position).Magnitude
                    if distance <= Config.AutoAttackRange then
                        VirtualUser:ClickButton1(Vector2.new())
                        task.wait(Config.AutoAttackDelay)
                        break
                    end
                end
            end
        end
    end)
end

function StopAutoAttack()
    if AutoAttackConnection then
        AutoAttackConnection:Disconnect()
        AutoAttackConnection = nil
    end
end

--====================================================--
-- ESP FUNCTIONS
--====================================================--

local ESPObjects = {}

function CreateESP(player)
    if not player.Character then return end
    
    local hrp = player.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    
    local Billboard = Instance.new("BillboardGui")
    Billboard.Name = "ESP_" .. player.Name
    Billboard.Parent = hrp
    Billboard.Adornee = hrp
    Billboard.Size = UDim2.new(0, 200, 0, 80)
    Billboard.StudsOffset = Vector3.new(0, 3, 0)
    Billboard.AlwaysOnTop = true
    
    local Frame = Instance.new("Frame")
    Frame.Parent = Billboard
    Frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    Frame.BackgroundTransparency = 0.2
    Frame.Size = UDim2.new(1, 0, 1, 0)
    Frame.Position = UDim2.new(0, -100, 0, -40)
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 4)
    Corner.Parent = Frame
    
    local NameLabel = Instance.new("TextLabel")
    NameLabel.Parent = Frame
    NameLabel.BackgroundTransparency = 1
    NameLabel.Size = UDim2.new(1, 0, 0, 25)
    NameLabel.Position = UDim2.new(0, 0, 0, 5)
    NameLabel.Text = player.Name
    NameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    NameLabel.Font = Enum.Font.GothamBold
    NameLabel.TextSize = 14
    
    local DistLabel = Instance.new("TextLabel")
    DistLabel.Parent = Frame
    DistLabel.BackgroundTransparency = 1
    DistLabel.Size = UDim2.new(1, 0, 0, 20)
    DistLabel.Position = UDim2.new(0, 0, 0, 30)
    DistLabel.Text = "Distance: 0"
    DistLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    DistLabel.Font = Enum.Font.Gotham
    DistLabel.TextSize = 12
    
    local HealthLabel = Instance.new("TextLabel")
    HealthLabel.Parent = Frame
    HealthLabel.BackgroundTransparency = 1
    HealthLabel.Size = UDim2.new(1, 0, 0, 20)
    HealthLabel.Position = UDim2.new(0, 0, 0, 50)
    HealthLabel.Text = "Health: 100/100"
    HealthLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
    HealthLabel.Font = Enum.Font.Gotham
    HealthLabel.TextSize = 12
    
    local connection = RunService.RenderStepped:Connect(function()
        if not Config.ESPEnabled or not player.Character or not hrp then
            connection:Disconnect()
            return
        end
        
        local distance = (LocalPlayer.Character.HumanoidRootPart.Position - hrp.Position).Magnitude
        DistLabel.Text = "Distance: " .. math.floor(distance)
        
        local humanoid = player.Character:FindFirstChild("Humanoid")
        if humanoid then
            local health = humanoid.Health
            local maxHealth = humanoid.MaxHealth
            HealthLabel.Text = "Health: " .. math.floor(health) .. "/" .. math.floor(maxHealth)
            
            if health / maxHealth > 0.6 then
                HealthLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
            elseif health / maxHealth > 0.3 then
                HealthLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
            else
                HealthLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
            end
        end
        
        NameLabel.Visible = Config.ESPNames
        DistLabel.Visible = Config.ESPDistance
        HealthLabel.Visible = Config.ESPHealth
    end)
    
    table.insert(ESPObjects, {gui = Billboard, connection = connection})
end

function EnableESP()
    DisableESP()
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            CreateESP(player)
        end
    end
    
    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function()
            if Config.ESPEnabled then
                CreateESP(player)
            end
        end)
    end)
end

function DisableESP()
    for _, obj in pairs(ESPObjects) do
        if obj.gui then obj.gui:Destroy() end
        if obj.connection then obj.connection:Disconnect() end
    end
    ESPObjects = {}
end

--====================================================--
-- FPS BOOST FUNCTIONS
--====================================================--

function EnableFPSBoost()
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 1e10
    workspace.Terrain.WaterWaveSize = 0
    workspace.Terrain.WaterWaveSpeed = 0
    workspace.Terrain.WaterReflectance = 0
    workspace.Terrain.WaterTransparency = 1
    
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Decal") or v:IsA("Texture") then
            v.Transparency = 1
        end
    end
    
    settings().Rendering.QualityLevel = 1
end

function DisableFPSBoost()
    Lighting.GlobalShadows = true
    Lighting.FogEnd = 1000
    workspace.Terrain.WaterWaveSize = 0.5
    workspace.Terrain.WaterWaveSpeed = 10
    workspace.Terrain.WaterReflectance = 0.5
    workspace.Terrain.WaterTransparency = 0
    
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Decal") or v:IsA("Texture") then
            v.Transparency = 0
        end
    end
    
    settings().Rendering.QualityLevel = 21
end

--====================================================--
-- UI UPDATE FUNCTIONS
--====================================================--

function UpdateTheme()
    local theme = Config.Theme[Config.UITheme]
    
    for _, gui in pairs(Window.ScreenGui:GetDescendants()) do
        if gui:IsA("Frame") and gui.Name ~= "ToggleIndicator" then
            if gui.Name == "Main" then
                gui.BackgroundColor3 = theme.BG
            elseif gui:IsA("TextButton") and gui.Text ~= "" then
                if gui.Text == "✕" or gui.Text == "⚡" then
                    -- skip
                else
                    gui.BackgroundColor3 = theme.Secondary
                    gui.TextColor3 = theme.Text
                end
            elseif gui:IsA("TextLabel") then
                gui.TextColor3 = theme.Text
            end
        end
    end
end

function UpdateUISize()
    local size = Config.UISize
    local width, height
    
    if size == "Small" then
        width, height = 300, 400
    elseif size == "Medium" then
        width, height = 400, 500
    else -- Large
        width, height = 500, 600
    end
    
    Window.Main.Size = UDim2.new(0, width, 0, height)
end

--====================================================--
-- KEYBIND
--====================================================--

UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Config.AimbotKey then
        Config.AimbotEnabled = not Config.AimbotEnabled
        if Config.AimbotEnabled then
            StartAimbot()
        else
            StopAimbot()
        end
    end
end)

--====================================================--
-- INITIAL SETUP
--====================================================--

StartAimbot()

print([[
========================================
  BLOX FRUITS AIMBOT+ESP v3.0
  Loaded Successfully!
  
  Features:
  - Aimbot with FOV Circle
  - Auto Attack (M1)
  - Full ESP System
  - FPS Boost
  - Rejoin & Server Hop
  - Customizable UI
========================================
]])
