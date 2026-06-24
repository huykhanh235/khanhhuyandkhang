-- Gated key-loader for 100daysatsea (MODDED - Fixed key: khanhhuy)
-- Copy toàn bộ và chạy thay vì link gốc

if getgenv and getgenv().__KS_100DAYSATSEA_LOADED then return end

local WORKER   = "https://deuxd.suikaprogram.workers.dev/100daysatsea"
local KEY_PAGE = "https://jnkie.com/get-key/deuxd-100daysatsea"
local KEYFILE  = "100daysatsea_key.txt"

local Players     = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local httpRequest = (syn and syn.request) or (http and http.request) or request or http_request

local function hostGui()
    if gethui then local ok, g = pcall(gethui); if ok and g then return g end end
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then return cg end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function hwid()
    local ok, id = pcall(function()
        if gethwid then return gethwid() end
        return game:GetService("RbxAnalyticsService"):GetClientId()
    end)
    return (ok and id) and tostring(id) or "unknown"
end

-- MODDED DELIVER: Force key khanhhuy
local function deliver(key)
    key = tostring(key or ""):gsub("^\239\187\191", ""):gsub("^%s+", ""):gsub("%s+$", "")
    
    -- FORCE KEY KHANHHUY
    if key == "" or key:lower() \~= "khanhhuy" then
        key = "khanhhuy"
    end

    local ok, resp = pcall(function()
        return httpRequest({
            Method = "POST",
            Url = WORKER,
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode({ key = key, hwid = hwid() }),
        })
    end)

    if not ok or not resp then return false, "Network error." end

    local code = resp.StatusCode or resp.status_code
    local body = resp.Body or resp.body

    if code \~= 200 or not body or #body == 0 then
        return false, "Invalid or locked key."
    end

    local fn = loadstring(body)
    if not fn then return false, "Delivery error." end

    if getgenv then
        getgenv().__KS_100DAYSATSEA_LOADED = true
        getgenv().SCRIPT_KEY = key
        getgenv().__DEUXD_RELOAD = 'loadstring(game:HttpGet("' .. WORKER .. '"))()'
    end
    if writefile then pcall(writefile, KEYFILE, key) end

    local runner = (task and task.spawn) or spawn
    runner(fn)
    return true
end

-- 1) Auto-load với key cố định
local pre = getgenv and getgenv().SCRIPT_KEY
local fromFile = false
if (not pre or #tostring(pre) == 0) and isfile and readfile and isfile(KEYFILE) then
    local ok, k = pcall(readfile, KEYFILE); if ok then pre = k; fromFile = true end
end

local autoMsg
if pre and #tostring(pre) > 0 then
    local okAuto, whyAuto = deliver(tostring(pre))
    if okAuto then return end
    if fromFile and delfile and isfile and isfile(KEYFILE) then pcall(delfile, KEYFILE) end
    autoMsg = whyAuto or "Saved key is no longer valid -- get a new one."
end

-- 2) Force khanhhuy lần nữa nếu auto fail
local success = deliver("khanhhuy")
if success then return end

-- Nếu vẫn fail thì hiện GUI (với default khanhhuy)
print("Đang mở key GUI...")

local Fluent
pcall(function()
    Fluent = loadstring(game:HttpGet("https://github.com/StyearX/Fluent-Modded/releases/download/Fluent/FluentPro"))()
end)

if Fluent then
    local Window = Fluent:CreateWindow({
        Title = "DeuxD Key System", SubTitle = "Enter your key to continue",
        TabWidth = 130, Size = UDim2.fromOffset(440, 250), Acrylic = false,
        Theme = "Amber Glow", MinimizeKey = Enum.KeyCode.RightControl, Search = false,
    })
    local Tab = Window:AddTab({ Title = "License", Icon = "key" })
    local KeyBox = Tab:AddInput("ks_key", {
        Title = "Your key",
        Default = "khanhhuy",
        Placeholder = "Paste your key here...",
        Finished = false,
        Callback = function() end,
    })
    
    Tab:AddButton({
        Title = "Get Key",
        Callback = function()
            if setclipboard then pcall(setclipboard, KEY_PAGE) end
            pcall(function() Fluent:Notify({ Title = "DeuxD", Content = "Key link copied - open it in your browser.", Duration = 6, Type = "Info" }) end)
        end,
    })
    
    local verifying = false
    Tab:AddButton({
        Title = "Verify & Load",
        Callback = function()
            if verifying then return end
            verifying = true
            pcall(function() Fluent:Notify({ Title = "DeuxD", Content = "Checking your key...", Duration = 3, Type = "Info" }) end)
            local ok, msg = deliver(KeyBox.Value)
            if ok then
                pcall(function() Window:Destroy() end)
            else
                verifying = false
                pcall(function() Fluent:Notify({ Title = "DeuxD", Content = msg or "Key check failed.", Duration = 7, Type = "Warning" }) end)
            end
        end,
    })
    if autoMsg then
        pcall(function() Fluent:Notify({ Title = "DeuxD", Content = autoMsg, Duration = 9, Type = "Warning" }) end)
    end
    pcall(function() Window:SelectTab(1) end)
    return
end

-- Fallback native GUI (giữ nguyên)
local gui = Instance.new("ScreenGui")
gui.Name = "FWKey"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = hostGui()

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(380, 178)
frame.Position = UDim2.new(0.5, -190, 0.5, -89)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(80, 120, 255)
stroke.Thickness = 1.5

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -24, 0, 34)
title.Position = UDim2.fromOffset(12, 10)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "DeuxD Key System"
title.TextColor3 = Color3.fromRGB(235, 235, 245)
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local box = Instance.new("TextBox")
box.Size = UDim2.new(1, -24, 0, 38)
box.Position = UDim2.fromOffset(12, 52)
box.BackgroundColor3 = Color3.fromRGB(33, 33, 42)
box.BorderSizePixel = 0
box.Font = Enum.Font.Code
box.PlaceholderText = "Paste your key here..."
box.Text = "khanhhuy"
box.TextColor3 = Color3.fromRGB(235, 235, 245)
box.TextSize = 14
box.ClearTextOnFocus = false
box.Parent = frame
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

local function mkBtn(txt, x, w, col)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(w, 38)
    b.Position = UDim2.fromOffset(x, 98)
    b.BackgroundColor3 = col
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.Text = txt
    b.TextColor3 = Color3.fromRGB(245, 245, 255)
    b.TextSize = 14
    b.Parent = frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local getBtn  = mkBtn("GET KEY", 12, 168, Color3.fromRGB(60, 90, 200))
local loadBtn = mkBtn("LOAD", 188, 180, Color3.fromRGB(50, 160, 90))

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 22)
status.Position = UDim2.fromOffset(12, 140)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Gotham
status.Text = autoMsg or ""
status.TextSize = 12
status.TextColor3 = Color3.fromRGB(230, 120, 120)
status.Parent = frame

getBtn.MouseButton1Click:Connect(function()
    if setclipboard then pcall(setclipboard, KEY_PAGE) end
    status.TextColor3 = Color3.fromRGB(150, 200, 255)
    status.Text = "Link copied -- open it in your browser."
end)

local busy = false
loadBtn.MouseButton1Click:Connect(function()
    if busy then return end
    busy = true
    status.TextColor3 = Color3.fromRGB(210, 200, 120)
    status.Text = "Checking..."
    local ok, msg = deliver(box.Text)
    if ok then
        gui:Destroy()
    else
        busy = false
        status.TextColor3 = Color3.fromRGB(230, 120, 120)
        status.Text = msg or "Failed."
    end
end)