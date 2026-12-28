-- ตัวอย่างการใช้งาน THORVEN UI Library
-- วิธีโหลด: อัปโหลด ThorvenUI.lua ขึ้น GitHub/Pastebin แล้วใส่ลิงก์ raw แทน YOUR_RAW_LINK
-- หรือวางโค้ดไลบรารีไว้ด้านบนแล้วใช้ local Library = (โค้ดทั้งไฟล์)
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/naris291977-arch/Ui.lua/refs/heads/main/Yu.lua"))()

local Window = Library:CreateWindow({
	Name = nil,                 -- nil = ใช้ชื่อ THORVEN Hub พร้อมสีฟ้า
	Version = "1.0.0",
	Tier = "Premium",
	Discord = "https://discord.gg/yourinvite",
	Logo = nil,                 -- ถ้ามีรูป: "rbxassetid://123456" (ไม่ใส่ = ใช้โลโก้ที่วาดเอง)
	ToggleKey = Enum.KeyCode.RightShift,
	Loading = true,
})

local Home = Window:AddTab({Name = {EN = "Home", TH = "หน้าหลัก"}, Icon = "⌂"})
local Farm = Window:AddTab({Name = "Build A Boat"})

local Info = Home:AddSection({EN = "Welcome", TH = "ยินดีต้อนรับ"})
Info:AddLabel({EN = "Thanks for using THORVEN Hub!", TH = "ขอบคุณที่ใช้ THORVEN Hub!"})
Info:AddButton({
	Name = {EN = "Test Notification", TH = "ทดสอบแจ้งเตือน"},
	Callback = function()
		Window:Notify({Title = "THORVEN", Content = {EN = "It works!", TH = "ใช้งานได้แล้ว!"}, Type = "success"})
	end,
})

local S1 = Farm:AddSection("Farm")
S1:AddToggle({
	Name = "Auto Farm Gold",
	Description = "Automatically farms gold through Cave Stage 1-10.",
	Default = false,
	Callback = function(v) print("Auto Farm:", v) end,
})
S1:AddToggle({
	Name = "Auto Claim",
	Description = "Automatically presses Claim whenever the button appears.",
	Default = true,
	Callback = function(v) print("Auto Claim:", v) end,
})
S1:AddSlider({Name = "Farm Speed", Min = 1, Max = 10, Default = 5, Callback = function(v) print(v) end})
S1:AddDropdown({Name = "Stage", Options = {"Stage 1", "Stage 5", "Stage 10"}, Default = "Stage 1",
	Callback = function(v) print(v) end})
S1:AddInput({Name = "Delay (sec)", Placeholder = "0.5", Numeric = true, Callback = function(t) print(t) end})

local S2 = Farm:AddSection("Tools")
S2:AddButton({Name = "Rejoin Server", Callback = function()
	game:GetService("TeleportService"):Teleport(game.PlaceId, game.Players.LocalPlayer)
end})
