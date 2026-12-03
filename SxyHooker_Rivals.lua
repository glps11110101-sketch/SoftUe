--[[
    SxyHooker | Rivals Script
    UI Library: Rayfield (https://sirius.menu/rayfield)
    注意:本腳本僅供學習用途,請遵守 Roblox 使用條款。
]]

-- ===== 圖片設定(必填)=====
-- Roblox 無法讀取本機圖片,必須是「公開直連網址」(https:// 開頭,直接打開就是圖片)。
-- 可上傳到 imgur / discord CDN / github raw 等公開空間,再把網址貼到下面兩個變數。
local SXY_LOGO_URL = "https://raw.githubusercontent.com/glps11110101-sketch/SoftUe/main/65235198-99C4-49A0-AF7F-623F25AEAE35.jpeg" -- 左上角標題圖 + UI 圖
local ANIME_BG_URL = "https://raw.githubusercontent.com/glps11110101-sketch/SoftUe/main/IMG_4434.jpeg"  -- UI 背景圖

-- 把網路圖片下載並轉成 Roblox 可用的 asset
-- (需要執行器支援 writefile / getcustomasset,如 Synapse / Krnl / Fluxus / Delta / Hydrogen 等)
local function loadWebImage(url, cacheName)
    if (not url) or url == "" or (url:find("在此貼上") ~= nil) then
        return nil
    end
    local ok, asset = pcall(function()
        if not (writefile and getcustomasset) then return nil end
        local body
        local okReq, res = pcall(function() return request({Url = url, Method = "GET"}) end)
        if okReq and type(res) == "table" then
            body = res.Body or res.body
        end
        if (not body) and http_request then
            local okH, r2 = pcall(function() return http_request({Url = url, Method = "GET"}) end)
            if okH and type(r2) == "table" then body = r2.Body or r2.body end
        end
        if not body then
            local okG, b3 = pcall(function() return game:HttpGet(url) end)
            if okG then body = b3 end
        end
        if body and #body > 0 then
            writefile(cacheName, body)
            return getcustomasset(cacheName)
        end
        return nil
    end)
    if ok then return asset end
    return nil
end

local LogoAsset = loadWebImage(SXY_LOGO_URL, "SxyHooker_Logo.png")
local BgAsset   = loadWebImage(ANIME_BG_URL,  "SxyHooker_Bg.png")

-- ===== 載入 Rayfield UI 函式庫 =====
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- ===== 建立主視窗 =====
local Window = Rayfield:CreateWindow({
    Name = "SxyHooker | Rivals Script",
    LoadingTitle = "SxyHooker Hub",
    LoadingSubtitle = "by SxyHooker",
    ConfigurationSaving = {
        Enabled = false,
        FolderName = nil,
        FileName = "SxyHookerRivals"
    },
    Discord = {
        Enabled = false,
        Invite = "noinvitelink",
        RememberJoins = true
    },
    KeySystem = false
})

-- ===== 注入左上角標題圖 / UI 背景圖 =====
-- 在 Rayfield 視窗建立後,把圖片蓋到視窗裡(找不到視窗就自動放棄,不會讓腳本壞掉)。
task.spawn(function()
    task.wait(0.3)
    local ok, RayfieldGui = pcall(function()
        local cg = game:GetService("CoreGui")
        local gui = cg:FindFirstChild("Rayfield")
        if (not gui) and gethui then
            gui = gethui():FindFirstChild("Rayfield")
        end
        return gui
    end)
    if not ok or not RayfieldGui then return end

    -- 找到 Rayfield 的主視窗 Frame(優先找名字含 main 的,否則取最大那個)
    local function findMainFrame(gui)
        for _, d in ipairs(gui:GetDescendants()) do
            if d:IsA("Frame") and d.Name:lower():find("main") then return d end
        end
        local best, bestArea = nil, 0
        for _, d in ipairs(gui:GetDescendants()) do
            if d:IsA("Frame") then
                local sz = d.AbsoluteSize
                local a = sz.X * sz.Y
                if a > bestArea then bestArea, best = a, d end
            end
        end
        return best
    end
    local mainFrame = findMainFrame(RayfieldGui)
    local parent = mainFrame or RayfieldGui

    -- 背景圖:鋪滿視窗、放在最下層
    if BgAsset then
        pcall(function()
            local bg = Instance.new("ImageLabel")
            bg.Name = "SxyBackground"
            bg.Image = BgAsset
            bg.ScaleType = Enum.ScaleType.Crop
            bg.BackgroundTransparency = 1
            bg.ImageTransparency = 0.15
            bg.ZIndex = 0
            bg.Size = UDim2.new(1, 0, 1, 0)
            bg.Position = UDim2.new(0, 0, 0, 0)
            bg.Parent = parent
        end)
    end

    -- 標題圖:左上角
    if LogoAsset then
        pcall(function()
            local logo = Instance.new("ImageLabel")
            logo.Name = "SxyLogo"
            logo.Image = LogoAsset
            logo.BackgroundTransparency = 1
            logo.Size = UDim2.new(0, 40, 0, 40)
            logo.Position = UDim2.new(0, 12, 0, 12)
            logo.ZIndex = 10
            logo.Parent = parent
        end)
    end
end)

-- ===== Main 分頁 =====
local MainTab = Window:CreateTab("Main", 4483362458)

-- 範例:一個切換按鈕(Toggle)
local AimbotToggle = MainTab:CreateToggle({
    Name = "Enable Aimbot",
    CurrentValue = false,
    Flag = "AimbotToggle",
    Callback = function(Value)
        if Value then
            print("[SxyHooker] Aimbot 已開啟")
        else
            print("[SxyHooker] Aimbot 已關閉")
        end
    end,
})

-- 範例:一個滑桿(Slider)
local FOVSlider = MainTab:CreateSlider({
    Name = "Aimbot FOV",
    Range = {10, 500},
    Increment = 10,
    Suffix = " studs",
    CurrentValue = 100,
    Flag = "FOVSlider",
    Callback = function(Value)
        print("[SxyHooker] FOV 設為: " .. tostring(Value))
    end,
})

-- 範例:一個下拉選單(Dropdown)
local TargetPartDropdown = MainTab:CreateDropdown({
    Name = "Target Part",
    Options = {"Head", "Torso", "HumanoidRootPart"},
    CurrentOption = {"Head"},
    MultipleOptions = false,
    Flag = "TargetPart",
    Callback = function(Options)
        print("[SxyHooker] 目標部位: " .. tostring(Options[1]))
    end,
})

-- Unload 按鈕
local UnloadButton = MainTab:CreateButton({
    Name = "Unload Sxy script",
    Callback = function()
        Rayfield:Destroy()
    end,
})

-- ===== Visuals 分頁 =====
local VisualsTab = Window:CreateTab("Visuals", 4483362458)

local ESPToggle = VisualsTab:CreateToggle({
    Name = "Enable ESP",
    CurrentValue = false,
    Flag = "ESPToggle",
    Callback = function(Value)
        print("[SxyHooker] ESP: " .. tostring(Value))
    end,
})

local TracersToggle = VisualsTab:CreateToggle({
    Name = "Enable Tracers",
    CurrentValue = false,
    Flag = "TracersToggle",
    Callback = function(Value)
        print("[SxyHooker] Tracers: " .. tostring(Value))
    end,
})

local ESPColorInput = VisualsTab:CreateColorPicker({
    Name = "ESP Color",
    Color = Color3.fromRGB(255, 0, 0),
    Flag = "ESPColor",
    Callback = function(Color)
        print("[SxyHooker] ESP 顏色已變更")
    end,
})

-- ===== Player 分頁 =====
local PlayerTab = Window:CreateTab("Player", 4483362458)

local WalkSpeedSlider = PlayerTab:CreateSlider({
    Name = "WalkSpeed",
    Range = {16, 200},
    Increment = 1,
    Suffix = " ws",
    CurrentValue = 16,
    Flag = "WalkSpeedSlider",
    Callback = function(Value)
        local player = game.Players.LocalPlayer
        if player and player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.WalkSpeed = Value
        end
    end,
})

local JumpPowerSlider = PlayerTab:CreateSlider({
    Name = "JumpPower",
    Range = {50, 300},
    Increment = 1,
    Suffix = " jp",
    CurrentValue = 50,
    Flag = "JumpPowerSlider",
    Callback = function(Value)
        local player = game.Players.LocalPlayer
        if player and player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.UseJumpPower = true
            player.Character.Humanoid.JumpPower = Value
        end
    end,
})

local InfJumpToggle = PlayerTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Flag = "InfJump",
    Callback = function(Value)
        print("[SxyHooker] 無限跳躍: " .. tostring(Value))
    end,
})

-- 無限跳躍實作
game:GetService("UserInputService").JumpRequest:Connect(function()
    if InfJumpToggle.CurrentValue then
        local player = game.Players.LocalPlayer
        if player and player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid:ChangeState("Jumping")
        end
    end
end)

-- ===== Settings 分頁 =====
local SettingsTab = Window:CreateTab("Settings", 4483362458)

SettingsTab:CreateButton({
    Name = "Copy Discord Invite",
    Callback = function()
        if setclipboard then
            setclipboard("https://discord.gg/yourinvite")
        end
        print("[SxyHooker] Discord 連結已複製")
    end,
})

SettingsTab:CreateButton({
    Name = "Destroy UI",
    Callback = function()
        Rayfield:Destroy()
    end,
})

-- ===== 啟動通知 =====
Rayfield:LoadConfiguration()

task.spawn(function()
    task.wait(1)
    Rayfield:Notify({
        Title = "SxyHooker Hub",
        Content = "腳本已成功載入!歡迎使用 SxyHooker | Rivals Script",
        Duration = 6.5,
        Image = 4483362458,
    })
end)

--[[
    ===== 卸載腳本 =====
    若需要在腳本結束時自動清理資源,可呼叫:
    Window:Destroy()   -- 或 Rayfield:Destroy()
]]
