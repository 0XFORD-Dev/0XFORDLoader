local OasisUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Mold53/OasisUI/v1.9.1/dist/OasisUI.lua"))()

local Window = OasisUI:CreateWindow({
    Title = "0XFORD",
    Subtitle = "Rojek Simulator",
    Tags = { { Text = "Versi 0.1", Color = Color3.fromRGB(70, 200, 120) } },
    Folder = "0XFORD",
    Theme = "Obsidian",
    Settings = true,
    AutoLoad = true,
    AutoSave = false,
    GuiName = "0XFORD_OasisUI",
    Visible = true,
})

local Overview = Window:Tab({
    Title = "Overview",
    Icon = "layout-dashboard",
    Columns = 2,
    Id = "overview",
})

local Welcome = Overview:Section({
    Title = "Welcome",
    Icon = "hand",
    Side = "Left",
})

local NameLabel = Welcome:Label({
    Title = "User",
    Text = "Player",
    Value = "—",
})

local VersionLabel = Welcome:Label({
    Title = "Build",
    Text = "0XFORD",
    Value = "0.1",
})

local GameLabel = Welcome:Label({
    Title = "Target",
    Text = "Rojek Simulator",
    Value = "Active",
})

local WelcomePara = Welcome:Paragraph({
    Title = "Selamat datang",
    Content = "Panel kontrol untuk Rojek Simulator. Semua fitur auto farm akan muncul di tab lain saat modul siap.",
    Icon = "info",
})

local LogSection = Overview:Section({
    Title = "Log",
    Icon = "scroll-text",
    Side = "Left",
})

local LogBox = LogSection:Log({
    Height = 180,
    MaxLines = 200,
    Monospace = true,
    Timestamps = true,
    AutoScroll = true,
})

LogBox:Add("0XFORD v0.1 loaded", "Success")
LogBox:Add("Waiting for modules...", "Accent")
LogBox:Add("Target: Rojek Simulator", "TextDim")

local LiveSection = Overview:Section({
    Title = "Live",
    Icon = "activity",
    Side = "Right",
})

local PlayerCount = LiveSection:Label({
    Title = "Players",
    Text = "Server",
    Value = "0",
})

local FpsLabel = LiveSection:Label({
    Title = "FPS",
    Text = "Client",
    Value = "0",
})

local PingLabel = LiveSection:Label({
    Title = "Ping",
    Text = "Latency",
    Value = "0 ms",
})

local ClockLabel = LiveSection:Label({
    Title = "Uptime",
    Text = "Session",
    Value = "00:00:00",
})

local AccentSection = Overview:Section({
    Title = "Random Accent",
    Icon = "palette",
    Side = "Right",
})

local AccentColor = AccentSection:ColorPicker({
    Title = "Accent Color",
    Default = Color3.fromRGB(66, 135, 245),
    Transparency = false,
    Rainbow = false,
    Flag = "AccentColor",
    Callback = function(color)
        OasisUI:SetAccent(color)
    end,
})

local RandomAccentBtn = AccentSection:Button({
    Title = "Randomize Accent",
    Icon = "shuffle",
    Style = "Primary",
    Callback = function()
        local color = Color3.fromHSV(math.random(), 0.65, 0.95)
        AccentColor:Set(color)
        OasisUI:SetAccent(color)
        LogBox:Add(string.format("Accent randomized #%02X%02X%02X", color.R * 255, color.G * 255, color.B * 255), "Accent")
    end,
})

local ResetAccentBtn = AccentSection:Button({
    Title = "Reset Accent",
    Icon = "rotate-ccw",
    Style = "Ghost",
    Callback = function()
        local def = Color3.fromRGB(66, 135, 245)
        AccentColor:Set(def)
        OasisUI:SetAccent(def)
        LogBox:Add("Accent reset to default", "Info")
    end,
})

local StatsSection = Overview:Section({
    Title = "Stats",
    Icon = "bar-chart-3",
    Side = "Right",
})

local MoneyLabel = StatsSection:Label({
    Title = "Balance",
    Text = "Profile",
    Value = "—",
})

local RankLabel = StatsSection:Label({
    Title = "Rank",
    Text = "Profile",
    Value = "—",
})

local OrderLabel = StatsSection:Label({
    Title = "Order",
    Text = "Active",
    Value = "None",
})

local StatusLabel = StatsSection:Label({
    Title = "Job State",
    Text = "Client",
    Value = "Idle",
})

local startTime = os.clock()

local function formatUptime(seconds)
    local h = math.floor(seconds / 3600)
    local m = math.floor((seconds % 3600) / 60)
    local s = math.floor(seconds % 60)
    return string.format("%02d:%02d:%02d", h, m, s)
end

local function readPlayerState()
    local players = game:GetService("Players")
    local lp = players.LocalPlayer
    if not lp then
        return
    end

    NameLabel:SetValue(lp.DisplayName or lp.Name)

    local gui = lp:FindFirstChild("PlayerGui")
    local bridge
    if gui then
        local rojekGui = gui:FindFirstChild("RojekGui")
        if rojekGui then
            bridge = rojekGui:FindFirstChild("ClientBridge")
        end
    end

    if bridge and bridge:IsA("BindableFunction") then
        local ok, snap = pcall(function()
            return bridge:Invoke("GetSnapshot")
        end)
        if ok and type(snap) == "table" then
            MoneyLabel:SetValue(tostring(snap.HudBalanceText or "—"))
            RankLabel:SetValue(tostring(snap.HudRankText or "—"))
            if snap.CurrentOrder then
                OrderLabel:SetValue(tostring(snap.CurrentOrder.TraitId or "Active"))
            else
                OrderLabel:SetValue("None")
            end
            StatusLabel:SetValue(tostring(snap.JobState or snap.Availability or "Idle"))
        end
    end

    local count = 0
    for _ in ipairs(players:GetPlayers()) do
        count = count + 1
    end
    PlayerCount:SetValue(tostring(count))

    local okPing, ping = pcall(function()
        return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if okPing and ping then
        PingLabel:SetValue(string.format("%.0f ms", ping))
    end

    ClockLabel:SetValue(formatUptime(os.clock() - startTime))
end

local frames = 0
local fpsTimer = 0

game:GetService("RunService").Heartbeat:Connect(function(dt)
    frames = frames + 1
    fpsTimer = fpsTimer + dt
    if fpsTimer >= 1 then
        FpsLabel:SetValue(tostring(frames))
        frames = 0
        fpsTimer = 0
    end
end)

task.spawn(function()
    while true do
        readPlayerState()
        task.wait(0.5)
    end
end)

OasisUI:Notify({
    Title = "0XFORD",
    Content = "UI v0.1 loaded. Overview ready.",
    Type = "Success",
    Duration = 4,
})

Window:SelectTab(Overview)