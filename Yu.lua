--[[
    ████████╗██╗  ██╗ ██████╗ ██████╗ ██╗   ██╗███████╗███╗   ██╗
    THORVEN HUB - UI LIBRARY v2.0.0 (Monochrome Glass Edition)
    - ดีไซน์ Dark Monochrome โปร่งแสง สไตล์โมเดิร์นแบบในภาพ
    - วาดโลโก้, ไอคอน, และธงชาติ TH/EN ด้วย UI เอง (ไม่ต้องใช้ Asset ID) / ใส่ Logo = "rbxassetid://..." ได้ถ้ามี
    - ปุ่ม Toggle แบบขาว-ดำคอนทราสต์สูง (ปิด: เทา-ปุ่มขาว / เปิด: ขาว-ปุ่มดำ)
    - ปุ่มเปิด/ปิดแบบกรอบสี่เหลี่ยมมนโทนเข้มขอบขาว-เงิน ลากย้ายได้
    - หน้าโหลด, Tabs พร้อมไอคอนบนหัวข้อ, Section พับได้, Toggle, Button, Input, Slider, Dropdown, Label
    - ค้นหา, 2 ภาษา (TH/EN) พร้อมปุ่มธงชาติ, แจ้งเตือน, ปุ่มลัด RightShift
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Library = {
	Lang = "EN", UserScale = 1, Fit = 1, NotifyEnabled = true,
	_loc = {}, _hooks = {}, _conns = {}, _spin = {},
}

-- Monochrome Dark Glass Theme (โทนเข้มโปร่งแสง + ตัดสีขาว-ดำ)
Library.Theme = {
	Bg = Color3.fromRGB(11, 11, 13),
	Panel = Color3.fromRGB(13, 13, 15),
	Card = Color3.fromRGB(17, 17, 20),
	Card2 = Color3.fromRGB(24, 24, 28),
	Stroke = Color3.fromRGB(46, 46, 52),
	StrokeLight = Color3.fromRGB(110, 110, 120),
	Accent = Color3.fromRGB(245, 245, 248),
	AccentDark = Color3.fromRGB(36, 36, 42),
	Text = Color3.fromRGB(242, 242, 246),
	Sub = Color3.fromRGB(142, 142, 150),
	Off = Color3.fromRGB(58, 58, 64),
	Good = Color3.fromRGB(235, 235, 240),
	Warn = Color3.fromRGB(255, 195, 75),
	Bad = Color3.fromRGB(255, 85, 95),
}
local T = Library.Theme
local Quint, Back, Sine = Enum.EasingStyle.Quint, Enum.EasingStyle.Back, Enum.EasingStyle.Sine

------------------------------------------------------------------ helpers
local function Tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Quint, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function New(class, props, kids)
	local o = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v else o[k] = v end
	end
	if kids then for _, c in ipairs(kids) do c.Parent = o end end
	if parent then o.Parent = parent end
	return o
end

local function Corner(o, r) return New("UICorner", {CornerRadius = UDim.new(0, r), Parent = o}) end
local function Stroke(o, c, t, tr)
	return New("UIStroke", {Color = c, Thickness = t or 1, Transparency = tr or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = o})
end
local function Pad(o, l, t, r, b)
	return New("UIPadding", {PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t),
		PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b), Parent = o})
end
local function Grad(o, c0, c1, rot)
	return New("UIGradient", {Color = ColorSequence.new(c0, c1), Rotation = rot or 0, Parent = o})
end
local function List(o, pad, order)
	return New("UIListLayout", {Padding = UDim.new(0, pad or 0), SortOrder = order or Enum.SortOrder.LayoutOrder, Parent = o})
end

local function Loc(v)
	if type(v) == "table" then return v[Library.Lang] or v.EN or v[1] or "" end
	return tostring(v or "")
end
local function Bind(obj, v, prop)
	prop = prop or "Text"
	obj[prop] = Loc(v)
	table.insert(Library._loc, {obj, v, prop})
end

function Library:Connect(sig, fn)
	local c = sig:Connect(fn)
	table.insert(self._conns, c)
	return c
end
function Library:Spin(g, speed) table.insert(self._spin, {g, speed}) end

function Library:SetLanguage(l)
	self.Lang = l
	for i = #self._loc, 1, -1 do
		local e = self._loc[i]
		if e[1].Parent then e[1][e[3]] = Loc(e[2]) else table.remove(self._loc, i) end
	end
	for _, h in ipairs(self._hooks) do pcall(h) end
end

local function Ripple(btn)
	btn.ClipsDescendants = true
	btn.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			local m = UIS:GetMouseLocation()
			local s = math.max(Library.Fit, 0.1)
			local r = New("Frame", {BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.85,
				AnchorPoint = Vector2.new(.5, .5), BorderSizePixel = 0,
				Position = UDim2.fromOffset((m.X - btn.AbsolutePosition.X) / s, (m.Y - btn.AbsolutePosition.Y) / s),
				Size = UDim2.fromOffset(0, 0), Parent = btn})
			Corner(r, 1000)
			local d = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) / s * 2.4
			Tween(r, .55, {Size = UDim2.fromOffset(d, d), BackgroundTransparency = 1})
			task.delay(.6, function() r:Destroy() end)
		end
	end)
end

local function Hover(o, a, b, stroke, sa, sb)
	o.MouseEnter:Connect(function()
		Tween(o, .2, a)
		if stroke and sa then Tween(stroke, .2, sa) end
	end)
	o.MouseLeave:Connect(function()
		Tween(o, .2, b)
		if stroke and sb then Tween(stroke, .2, sb) end
	end)
end

local function Drag(handle, target, scaleFn)
	local dragging, start, sp, moved = false, nil, nil, false
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, moved, start, sp = true, false, i.Position, target.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	Library:Connect(UIS.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - start
			if d.Magnitude > 5 then moved = true end
			if moved then
				local s = math.max(scaleFn(), 0.1)
				target.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X / s, sp.Y.Scale, sp.Y.Offset + d.Y / s)
			end
		end
	end)
	return function() return moved end
end

local function GetParent()
	local ok, h = pcall(function() return gethui and gethui() end)
	if ok and h then return h end
	if pcall(function() return CoreGui.Name end) then return CoreGui end
	return LP:WaitForChild("PlayerGui")
end

------------------------------------------------------------------ logo & icons (วาดเอง โทนขาว-เทา-ดำ)
local function Line(p, x1, y1, x2, y2, th, col)
	local dx, dy = x2 - x1, y2 - y1
	return New("Frame", {AnchorPoint = Vector2.new(.5, .5), BorderSizePixel = 0, BackgroundColor3 = col,
		Position = UDim2.fromScale((x1 + x2) / 2, (y1 + y2) / 2),
		Size = UDim2.fromScale(math.sqrt(dx * dx + dy * dy), th),
		Rotation = math.deg(math.atan2(dy, dx)), Parent = p})
end

local function Node(p, x, y, r)
	local n = New("Frame", {AnchorPoint = Vector2.new(.5, .5), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(240, 240, 245),
		Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(r * 2, r * 2), Parent = p})
	Corner(n, 1000)
	Stroke(n, Color3.fromRGB(16, 16, 20), 1.2)
	return n
end

function Library.MakeLogo(parent, size, pos, asset)
	local root = New("Frame", {BackgroundTransparency = 1, Size = size, Position = pos or UDim2.new(), Parent = parent})
	New("UIAspectRatioConstraint", {AspectRatio = 1, Parent = root})
	if asset and asset ~= "" then
		New("ImageLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = asset,
			ScaleType = Enum.ScaleType.Fit, Parent = root})
		return root
	end
	local line, dark, hi = Color3.fromRGB(115, 115, 125), Color3.fromRGB(14, 14, 18), Color3.fromRGB(240, 240, 245)
	local nodes = {{.15, .52}, {.30, .58}, {.24, .72}, {.36, .85}}
	local function both(x1, y1, x2, y2)
		Line(root, x1, y1, x2, y2, .018, line)
		Line(root, 1 - x1, y1, 1 - x2, y2, .018, line)
	end
	both(.15, .52, .30, .58); both(.30, .58, .24, .72); both(.24, .72, .36, .85)
	both(.30, .58, .5, .62); both(.36, .85, .5, .82)
	-- handle
	local handle = New("Frame", {BackgroundColor3 = Color3.fromRGB(150, 150, 160), BorderSizePixel = 0,
		Position = UDim2.fromScale(.44, .33), Size = UDim2.fromScale(.12, .47), Parent = root})
	Stroke(handle, dark, 1.5); Grad(handle, Color3.fromRGB(215, 215, 222), Color3.fromRGB(68, 68, 76), 90)
	Line(root, .5, .36, .5, .77, .02, hi)
	local cap = New("Frame", {BackgroundColor3 = Color3.fromRGB(80, 80, 88), BorderSizePixel = 0,
		Position = UDim2.fromScale(.41, .78), Size = UDim2.fromScale(.18, .1), Parent = root})
	Corner(cap, 3); Stroke(cap, dark, 1.5)
	-- head
	local head = New("Frame", {BackgroundColor3 = Color3.fromRGB(185, 185, 195), BorderSizePixel = 0,
		Position = UDim2.fromScale(.17, .06), Size = UDim2.fromScale(.66, .29), Parent = root})
	Corner(head, 5); Stroke(head, dark, 2); Grad(head, Color3.fromRGB(245, 245, 250), Color3.fromRGB(92, 92, 102), 90)
	local dia = New("Frame", {AnchorPoint = Vector2.new(.5, .5), BackgroundTransparency = 1, Rotation = 45,
		Position = UDim2.fromScale(.5, .205), Size = UDim2.fromScale(.15, .15), Parent = root})
	Stroke(dia, hi, 2)
	Line(root, .24, .205, .40, .205, .02, hi); Line(root, .60, .205, .76, .205, .02, hi)
	Line(root, .24, .12, .24, .29, .02, Color3.fromRGB(48, 48, 54))
	Line(root, .76, .12, .76, .29, .02, Color3.fromRGB(48, 48, 54))
	Node(root, .5, .205, .028)
	for _, n in ipairs(nodes) do Node(root, n[1], n[2], .045); Node(root, 1 - n[1], n[2], .045) end
	Node(root, .5, .62, .04); Node(root, .5, .82, .04)
	return root
end

local function DrawIcon(kind, parent, col)
	col = col or T.Text
	local c = New("Frame", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = parent})
	local function bar(w, rot, pos, th)
		return New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = pos or UDim2.fromScale(.5, .5),
			Size = UDim2.fromOffset(w, th or 1.8), Rotation = rot or 0, BackgroundColor3 = col, BorderSizePixel = 0, Parent = c})
	end
	if kind == "close" then
		bar(14, 45); bar(14, -45)
	elseif kind == "min" then
		-- ไอคอนย่อหน้าต่างแบบลูกศรทแยงเข้าหากัน (↘ ↖) เหมือนในภาพ
		bar(7, -45, UDim2.new(.5, -4, .5, 4), 1.6)
		bar(4, 0, UDim2.new(.5, -2, .5, 1.5), 1.6)
		bar(4, 90, UDim2.new(.5, -1.5, .5, 2), 1.6)
		bar(7, -45, UDim2.new(.5, 4, .5, -4), 1.6)
		bar(4, 0, UDim2.new(.5, 2, .5, -1.5), 1.6)
		bar(4, 90, UDim2.new(.5, 1.5, .5, -2), 1.6)
	elseif kind == "search" then
		local r = New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, -2, .5, -2),
			Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, Parent = c})
		Corner(r, 1000); Stroke(r, col, 1.8)
		bar(6, 45, UDim2.new(.5, 5, .5, 5), 1.8)
	elseif kind == "discord" then
		-- ไอคอน Discord โทนขาวคมชัดแบบในภาพ
		local earsL = New("Frame", {BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
			Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(6, 5), Rotation = -18, Parent = c})
		Corner(earsL, 2)
		local earsR = New("Frame", {BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 2), Size = UDim2.fromOffset(6, 5), Rotation = 18, Parent = c})
		Corner(earsR, 2)
		local face = New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, 0, .5, 1),
			Size = UDim2.fromOffset(20, 14), BackgroundColor3 = Color3.new(1, 1, 1), Parent = c})
		Corner(face, 6)
		for _, x in ipairs({5, 12}) do
			local e = New("Frame", {BackgroundColor3 = Color3.fromRGB(14, 14, 16), Position = UDim2.fromOffset(x, 5),
				Size = UDim2.fromOffset(3.5, 5), BorderSizePixel = 0, Parent = face})
			Corner(e, 2)
		end
	end
	return c
end

-- วาดธงชาติ TH / EN ด้วย UI (ไม่ต้องใช้ Asset ID)
local function DrawFlag(parent, code)
	local f = New("Frame", {Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, ClipsDescendants = true, Parent = parent})
	Corner(f, 5)
	if code == "TH" then
		local stripes = {
			{0, 1/6, Color3.fromRGB(165, 25, 49)},
			{1/6, 1/6, Color3.fromRGB(244, 245, 248)},
			{2/6, 2/6, Color3.fromRGB(45, 42, 74)},
			{4/6, 1/6, Color3.fromRGB(244, 245, 248)},
			{5/6, 1/6, Color3.fromRGB(165, 25, 49)},
		}
		for _, st in ipairs(stripes) do
			New("Frame", {BackgroundColor3 = st[3], BorderSizePixel = 0,
				Position = UDim2.fromScale(0, st[1]), Size = UDim2.fromScale(1, st[2] + 0.01), Parent = f})
		end
	else
		f.BackgroundColor3 = Color3.fromRGB(1, 33, 105)
		local function diag(rot, col, h)
			New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
				Size = UDim2.new(1.5, 0, 0, h), Rotation = rot, BackgroundColor3 = col, BorderSizePixel = 0, Parent = f})
		end
		diag(31, Color3.new(1, 1, 1), 5); diag(-31, Color3.new(1, 1, 1), 5)
		diag(31, Color3.fromRGB(200, 16, 46), 2); diag(-31, Color3.fromRGB(200, 16, 46), 2)
		New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
			Size = UDim2.new(1, 0, 0, 7), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = f})
		New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
			Size = UDim2.new(0, 7, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = f})
		New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
			Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = Color3.fromRGB(200, 16, 46), BorderSizePixel = 0, Parent = f})
		New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
			Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = Color3.fromRGB(200, 16, 46), BorderSizePixel = 0, Parent = f})
	end
	return f
end

------------------------------------------------------------------ init / notify
function Library:_Init()
	if self.Gui then return end
	local parent = GetParent()
	pcall(function() for _, c in ipairs(parent:GetChildren()) do if c.Name == "ThorvenHub" then c:Destroy() end end end)
	local g = New("ScreenGui", {Name = "ThorvenHub", ResetOnSpawn = false, IgnoreGuiInset = true,
		DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(g) end end)
	g.Parent = parent
	self.Gui = g
	self:Connect(RunService.RenderStepped, function(dt)
		for i = #self._spin, 1, -1 do
			local s = self._spin[i]
			if s[1].Parent then s[1].Rotation = (s[1].Rotation + s[2] * dt) % 360 else table.remove(self._spin, i) end
		end
	end)
	self.Notifs = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16), Size = UDim2.new(0, 290, 1, -32), ZIndex = 150, Parent = g})
	New("UIListLayout", {Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder, Parent = self.Notifs})
end

function Library:Notify(o)
	if not self.NotifyEnabled or not self.Notifs then return end
	local col = ({info = T.Accent, success = T.Good, warning = T.Warn, error = T.Bad})[o.Type or "info"] or T.Accent
	local dur = o.Duration or 4
	local w = New("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 64), Parent = self.Notifs})
	local c = New("Frame", {BackgroundColor3 = T.Panel, BackgroundTransparency = 0.08, Position = UDim2.new(1.3, 0, 0, 0),
		Size = UDim2.fromScale(1, 1), ClipsDescendants = true, Parent = w})
	Corner(c, 12); Stroke(c, T.Stroke, 1)
	New("Frame", {BackgroundColor3 = col, Size = UDim2.new(0, 3, 1, 0), BorderSizePixel = 0, Parent = c})
	New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -24, 0, 18),
		Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
		Text = Loc(o.Title or "THORVEN"), Parent = c})
	New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 27), Size = UDim2.new(1, -24, 0, 28),
		Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, Text = Loc(o.Content or ""), Parent = c})
	local bar = New("Frame", {BackgroundColor3 = col, Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(1, 0, 0, 2),
		BorderSizePixel = 0, Parent = c})
	Tween(c, .45, {Position = UDim2.new()}, Back)
	Tween(bar, dur, {Size = UDim2.new(0, 0, 0, 2)}, Enum.EasingStyle.Linear)
	task.delay(dur, function()
		Tween(c, .32, {Position = UDim2.new(1.3, 0, 0, 0)}, Quint, Enum.EasingDirection.In).Completed:Wait()
		w:Destroy()
	end)
end

------------------------------------------------------------------ loading screen (โทน Monochrome Dark)
function Library:_Loading(o)
	local root = New("CanvasGroup", {Name = "Loading", BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1), ZIndex = 200, Parent = self.Gui})
	Grad(root, Color3.fromRGB(8, 8, 10), Color3.fromRGB(22, 22, 26), 90)
	local alive = true

	for _ = 1, 22 do
		task.spawn(function()
			local x = math.random()
			local d = New("Frame", {BackgroundColor3 = T.Accent, BorderSizePixel = 0, BackgroundTransparency = .6,
				Size = UDim2.fromOffset(math.random(2, 3), math.random(2, 3)), Position = UDim2.fromScale(x, math.random()), Parent = root})
			Corner(d, 4)
			while alive and d.Parent do
				x = math.random()
				d.Position = UDim2.fromScale(x, 1.05); d.BackgroundTransparency = .5
				local tw = Tween(d, math.random(35, 70) / 10, {Position = UDim2.fromScale(x + (math.random() - .5) * .08, -.05),
					BackgroundTransparency = 1}, Enum.EasingStyle.Linear)
				tw.Completed:Wait()
			end
		end)
	end

	local c = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .4),
		Size = UDim2.fromOffset(220, 220), Parent = root})
	local function Ring(size, th, speed)
		local r = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
			Size = UDim2.fromOffset(size, size), Parent = c})
		Corner(r, 1000)
		local s = Stroke(r, T.Accent, th)
		local g = New("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(.5, 1), NumberSequenceKeypoint.new(1, 0)}), Parent = s})
		Library:Spin(g, speed)
	end
	Ring(200, 2, 180); Ring(168, 1.2, -260)

	local logo = Library.MakeLogo(c, UDim2.fromOffset(100, 100), UDim2.fromOffset(60, 60), o.Logo)
	local sc = New("UIScale", {Parent = logo})
	task.spawn(function()
		while alive do
			Tween(sc, .9, {Scale = 1.08}, Sine, Enum.EasingDirection.InOut).Completed:Wait()
			Tween(sc, .9, {Scale = .96}, Sine, Enum.EasingDirection.InOut).Completed:Wait()
		end
	end)

	local title = New("TextLabel", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .64),
		Size = UDim2.fromOffset(400, 48), Font = Enum.Font.GothamBlack, TextSize = 36, RichText = true, TextColor3 = T.Text,
		Text = 'THOR<font color="rgb(175,175,185)">VEN</font>', MaxVisibleGraphemes = 0, Parent = root})
	local sub = New("TextLabel", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, 0, .64, 32),
		Size = UDim2.fromOffset(400, 20), Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = T.Sub, TextTransparency = 1,
		Text = "H U B", Parent = root})

	local bar = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .79),
		Size = UDim2.fromOffset(290, 4), Parent = root})
	local status = New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, -24), Size = UDim2.fromOffset(220, 16),
		Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Left, Text = "", Parent = bar})
	local pct = New("TextLabel", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, -24),
		Size = UDim2.fromOffset(60, 16), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Right, Text = "0%", Parent = bar})
	local track = New("Frame", {BackgroundColor3 = T.Off, Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, Parent = bar})
	Corner(track, 2)
	local fill = New("Frame", {BackgroundColor3 = T.Accent, Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, Parent = track})
	Corner(fill, 2)

	task.spawn(function()
		for i = 1, 7 do title.MaxVisibleGraphemes = i; task.wait(.07) end
		Tween(sub, .5, {TextTransparency = 0})
	end)

	local steps = o.LoadingSteps or {
		{EN = "Initializing...", TH = "กำลังเริ่มระบบ..."},
		{EN = "Loading interface...", TH = "กำลังโหลดหน้าต่าง..."},
		{EN = "Building components...", TH = "กำลังสร้างส่วนประกอบ..."},
		{EN = "Almost ready...", TH = "ใกล้เสร็จแล้ว..."},
	}
	for i, s in ipairs(steps) do
		status.Text = Loc(s)
		local dur = .3 + math.random() * .35
		Tween(fill, dur, {Size = UDim2.fromScale(i / #steps, 1)}, Sine)
		local st = os.clock()
		while os.clock() - st < dur do
			pct.Text = math.floor(fill.Size.X.Scale * 100 + .5) .. "%"
			task.wait()
		end
	end
	pct.Text = "100%"; status.Text = Loc({EN = "Ready!", TH = "พร้อมแล้ว!"})
	Tween(fill, .25, {Size = UDim2.fromScale(1, 1)})
	task.wait(.3)
	Tween(root, .55, {GroupTransparency = 1}, Sine)
	task.wait(.6)
	alive = false
	root:Destroy()
end

------------------------------------------------------------------ element building blocks
local Section, Tab, Window = {}, {}, {}
Section.__index, Tab.__index, Window.__index = Section, Tab, Window

local function Matches(keys, q)
	for _, k in ipairs(keys) do
		if type(k) == "table" then
			for _, v in pairs(k) do if tostring(v):lower():find(q, 1, true) then return true end end
		elseif tostring(k or ""):lower():find(q, 1, true) then return true end
	end
	return false
end

-- แบบโปร่งใสสะอาดตา (วางบน Section card โดยตรงเหมือนในภาพ)
local function RowBase(sec, minH)
	local f = New("Frame", {BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, minH or 46), AutomaticSize = Enum.AutomaticSize.Y, Parent = sec.Content})
	Corner(f, 10)
	Hover(f, {BackgroundTransparency = 0.96}, {BackgroundTransparency = 1})
	return f
end

-- แบบกล่องสีเข้มมีขอบบาง (ใช้กับ Button, Input, Slider, Dropdown)
local function BoxBase(sec, minH)
	local f = New("Frame", {BackgroundColor3 = T.Card2, BackgroundTransparency = 0.25, BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, minH or 42), AutomaticSize = Enum.AutomaticSize.Y, Parent = sec.Content})
	Corner(f, 10)
	local st = Stroke(f, T.Stroke, 1)
	Hover(f, {BackgroundColor3 = Color3.fromRGB(32, 32, 37), BackgroundTransparency = 0.15},
		{BackgroundColor3 = T.Card2, BackgroundTransparency = 0.25}, st,
		{Color = T.StrokeLight}, {Color = T.Stroke})
	return f
end

local function Col(f)
	local c = New("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = f})
	List(c, 0)
	return c
end

local function TextArea(parent, name, desc, reserve, padX)
	local a = New("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(padX or 6, 0), LayoutOrder = 1,
		Size = UDim2.new(1, -(reserve or 16), 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = parent})
	List(a, 4); Pad(a, 0, 9, 0, 9)
	local t = New("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Font = Enum.Font.GothamBold, TextSize = 13,
		TextColor3 = T.Text, LayoutOrder = 1, Parent = a})
	Bind(t, name)
	if desc then
		local d = New("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Font = Enum.Font.Gotham, TextSize = 11,
			TextColor3 = T.Sub, LayoutOrder = 2, Parent = a})
		Bind(d, desc)
	end
	return a
end

local function Overlay(f, r)
	local b = New("TextButton", {Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
		ZIndex = 5, Parent = f})
	Corner(b, r or 10); Ripple(b)
	return b
end

function Section:_Reg(frame, ...)
	table.insert(self.Elements, {Frame = frame, Keys = {...}})
end

-- Toggle คอนทราสต์ขาว-ดำแบบในภาพ (OFF: แทร็กเทา/ปุ่มขาว, ON: แทร็กขาว/ปุ่มดำ)
function Section:AddToggle(o)
	local f = RowBase(self, 46)
	TextArea(f, o.Name, o.Description, 78, 6)
	local sw = New("Frame", {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -6, .5, 0), Size = UDim2.fromOffset(50, 26),
		BackgroundColor3 = T.Off, Parent = f})
	Corner(sw, 13)
	local knob = New("Frame", {AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 3, .5, 0), Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = Color3.fromRGB(228, 228, 232), Parent = sw})
	Corner(knob, 10)
	local btn = Overlay(f, 10)
	local obj = {Value = false}
	function obj:Set(v, silent)
		self.Value = v and true or false
		Tween(sw, .22, {BackgroundColor3 = self.Value and Color3.fromRGB(245, 245, 248) or T.Off})
		Tween(knob, .3, {
			Position = self.Value and UDim2.new(1, -23, .5, 0) or UDim2.new(0, 3, .5, 0),
			BackgroundColor3 = self.Value and Color3.fromRGB(10, 10, 12) or Color3.fromRGB(228, 228, 232),
		}, Back)
		if not silent and o.Callback then task.spawn(o.Callback, self.Value) end
	end
	function obj:Get() return self.Value end
	btn.MouseButton1Click:Connect(function() obj:Set(not obj.Value) end)
	obj:Set(o.Default or false, true)
	self:_Reg(f, o.Name, o.Description)
	return obj
end

-- Button กล่องสีเข้มขอบบาง ตรงกลางตัวหนาขาวแบบ "Rejoin Server" ในภาพ
function Section:AddButton(o)
	local f = BoxBase(self, 44)
	f.AutomaticSize = Enum.AutomaticSize.None
	local lbl = New("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBold,
		TextSize = 13, TextColor3 = T.Text, Parent = f})
	Bind(lbl, o.Name)
	local sc = New("UIScale", {Parent = f})
	local btn = Overlay(f, 10)
	btn.MouseButton1Down:Connect(function() Tween(sc, .1, {Scale = .98}) end)
	btn.MouseButton1Up:Connect(function() Tween(sc, .3, {Scale = 1}, Back) end)
	btn.MouseLeave:Connect(function() Tween(sc, .2, {Scale = 1}) end)
	btn.MouseButton1Click:Connect(function()
		f.BackgroundColor3 = Color3.fromRGB(58, 58, 66)
		Tween(f, .35, {BackgroundColor3 = T.Card2})
		if o.Callback then task.spawn(o.Callback) end
	end)
	self:_Reg(f, o.Name)
	return {SetText = function(_, v) Bind(lbl, v) end}
end

function Section:AddInput(o)
	local f = BoxBase(self)
	local col = Col(f)
	TextArea(col, o.Name, o.Description, 24, 12)
	local h = New("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 42), LayoutOrder = 2, Parent = col})
	local box = New("TextBox", {AnchorPoint = Vector2.new(.5, 0), Position = UDim2.fromScale(.5, 0), Size = UDim2.new(1, -24, 0, 32),
		BackgroundColor3 = T.Bg, BackgroundTransparency = 0.2, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.Text,
		PlaceholderColor3 = T.Sub, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, Text = o.Default or "", Parent = h})
	Corner(box, 8); Pad(box, 10, 0, 10, 0)
	local st = Stroke(box, T.Stroke, 1)
	Bind(box, o.Placeholder or "...", "PlaceholderText")
	box.Focused:Connect(function() Tween(st, .2, {Color = T.Accent, Thickness = 1.2}) end)
	box.FocusLost:Connect(function(enter)
		Tween(st, .2, {Color = T.Stroke, Thickness = 1})
		if o.Numeric then box.Text = box.Text:gsub("[^%d%.%-]", "") end
		if o.Callback then task.spawn(o.Callback, box.Text, enter) end
	end)
	if o.Numeric then
		box:GetPropertyChangedSignal("Text"):Connect(function()
			local c = box.Text:gsub("[^%d%.%-]", "")
			if c ~= box.Text then box.Text = c end
		end)
	end
	self:_Reg(f, o.Name, o.Description)
	return {Get = function() return box.Text end, Set = function(_, v) box.Text = tostring(v) end}
end

function Section:AddSlider(o)
	local min, max, inc = o.Min or 0, o.Max or 100, o.Increment or 1
	local f = RowBase(self)
	local col = Col(f)
	TextArea(col, o.Name, o.Description, 90, 6)
	local vl = New("TextLabel", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 9),
		Size = UDim2.fromOffset(76, 16), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Right, Parent = f})
	local hit = New("TextButton", {Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26),
		LayoutOrder = 2, Parent = col})
	local track = New("Frame", {AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 4), Size = UDim2.new(1, -12, 0, 5),
		BackgroundColor3 = T.Off, BorderSizePixel = 0, Parent = hit})
	Corner(track, 3)
	local fill = New("Frame", {BackgroundColor3 = T.Accent, Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, Parent = track})
	Corner(fill, 3)
	local knob = New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(1, .5), Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.new(1, 1, 1), Parent = fill})
	Corner(knob, 7); Stroke(knob, Color3.fromRGB(16, 16, 20), 2)
	local obj = {Value = min}
	function obj:Set(v, silent)
		v = math.clamp(math.floor((v - min) / inc + .5) * inc + min, min, max)
		v = tonumber(string.format("%.3f", v))
		self.Value = v
		Tween(fill, .12, {Size = UDim2.fromScale((v - min) / (max - min), 1)})
		vl.Text = tostring(v) .. (o.Suffix or "")
		if not silent and o.Callback then task.spawn(o.Callback, v) end
	end
	function obj:Get() return self.Value end
	local dragging = false
	local function upd(x) obj:Set(min + (max - min) * math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)) end
	hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true; Tween(knob, .15, {Size = UDim2.fromOffset(18, 18)}, Back); upd(i.Position.X)
		end
	end)
	Library:Connect(UIS.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i.Position.X) end
	end)
	Library:Connect(UIS.InputEnded, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
			dragging = false; Tween(knob, .2, {Size = UDim2.fromOffset(14, 14)}, Back)
		end
	end)
	obj:Set(o.Default or min, true)
	self:_Reg(f, o.Name, o.Description)
	return obj
end

function Section:AddDropdown(o)
	local f = BoxBase(self)
	local col = Col(f)
	TextArea(col, o.Name, o.Description, 168, 12)
	local pill = New("TextButton", {Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 8),
		Size = UDim2.fromOffset(140, 28), BackgroundColor3 = T.Bg, BackgroundTransparency = 0.15, Parent = f})
	Corner(pill, 8); Stroke(pill, T.Stroke, 1); Ripple(pill)
	local sel = New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -30, 1, 0),
		Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, Text = "-", Parent = pill})
	local chev = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(1, -14, .5, 0),
		Size = UDim2.fromOffset(12, 12), Parent = pill})
	for _, s in ipairs({{.3, 45}, {.7, -45}}) do
		New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(s[1], .5), Size = UDim2.fromOffset(7, 1.8),
			Rotation = s[2], BackgroundColor3 = T.Text, BorderSizePixel = 0, Parent = chev})
	end
	local opts = New("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		Visible = false, LayoutOrder = 2, Parent = col})
	List(opts, 4); Pad(opts, 12, 0, 12, 10)
	local obj = {Value = nil, Options = {}}
	local open = false
	local function build()
		for _, c in ipairs(opts:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
		for i, v in ipairs(obj.Options) do
			local active = obj.Value == v
			local b = New("TextButton", {Text = tostring(v), AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 30),
				BackgroundColor3 = active and T.Accent or T.Bg, BackgroundTransparency = active and 0 or 0.25,
				Font = active and Enum.Font.GothamBold or Enum.Font.Gotham, TextSize = 12,
				TextColor3 = active and Color3.fromRGB(10, 10, 12) or T.Text, LayoutOrder = i, Parent = opts})
			Corner(b, 7); Ripple(b)
			b.MouseButton1Click:Connect(function() obj:Set(v) end)
		end
	end
	function obj:Set(v, silent)
		self.Value = v; sel.Text = tostring(v); build()
		if not silent and o.Callback then task.spawn(o.Callback, v) end
	end
	function obj:Get() return self.Value end
	function obj:Refresh(list) self.Options = list; build() end
	pill.MouseButton1Click:Connect(function()
		open = not open
		opts.Visible = open
		Tween(chev, .28, {Rotation = open and 180 or 0}, Back)
	end)
	obj.Options = o.Options or {}
	if o.Default ~= nil then obj:Set(o.Default, true) else build() end
	self:_Reg(f, o.Name, o.Description)
	return obj
end

function Section:AddLabel(text)
	local f = New("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = self.Content})
	local l = New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -12, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.Sub,
		TextXAlignment = Enum.TextXAlignment.Left, Parent = f})
	Bind(l, text)
	self:_Reg(f, text)
	return {Set = function(_, v) Bind(l, v) end}
end

------------------------------------------------------------------ tab / section
function Tab:AddSection(name)
	local s = setmetatable({Tab = self, Name = name, Open = true, Elements = {}}, Section)
	local f = New("Frame", {BackgroundColor3 = T.Card, BackgroundTransparency = 0.25, BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = #self.Sections + 1, Parent = self.Page})
	Corner(f, 14); Stroke(f, T.Stroke, 1); List(f, 0)
	local head = New("TextButton", {Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44),
		LayoutOrder = 1, Parent = f})
	local title = New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -60, 1, 0),
		Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = head})
	Bind(title, name)
	local hb = New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(1, -22, .5, 0), Size = UDim2.fromOffset(10, 1.8),
		BackgroundColor3 = T.Text, BorderSizePixel = 0, Parent = head})
	local vb = New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(1, -22, .5, 0), Size = UDim2.fromOffset(10, 1.8),
		Rotation = 90, BackgroundColor3 = T.Text, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = head})
	local content = New("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2, Parent = f})
	List(content, 8); Pad(content, 12, 2, 12, 14)
	s.Frame, s.Content = f, content
	head.MouseButton1Click:Connect(function()
		s.Open = not s.Open
		content.Visible = s.Open
		Tween(vb, .25, {BackgroundTransparency = s.Open and 1 or 0, Rotation = s.Open and 90 or 0}, Back)
		Tween(hb, .25, {BackgroundColor3 = s.Open and T.Text or T.Accent})
	end)
	table.insert(self.Sections, s)
	return s
end

function Tab:Filter(q)
	q = (q or ""):lower()
	for _, s in ipairs(self.Sections) do
		local any = false
		local sm = q ~= "" and Matches({s.Name}, q)
		for _, e in ipairs(s.Elements) do
			local m = q == "" or sm or Matches(e.Keys, q)
			e.Frame.Visible = m
			if m then any = true end
		end
		s.Frame.Visible = q == "" or any or sm
		if q ~= "" and any then s.Content.Visible = true end
	end
end

------------------------------------------------------------------ helper สร้างไอคอนแท็บ
local function MakeTabIcon(ic, parent, size, pos, col)
	if type(ic) == "string" and (ic:find("rbxassetid") or ic:find("http")) then
		return New("ImageLabel", {BackgroundTransparency = 1, Position = pos, Size = size,
			Image = ic, ImageColor3 = col, Parent = parent})
	elseif type(ic) == "string" then
		return New("TextLabel", {BackgroundTransparency = 1, Position = pos, Size = size,
			Text = ic, TextSize = math.floor(size.Y.Offset * 0.78), Font = Enum.Font.GothamBold, TextColor3 = col, Parent = parent})
	else
		local f = New("Frame", {AnchorPoint = Vector2.new(.5, .5),
			Position = UDim2.fromOffset(pos.X.Offset + size.X.Offset / 2, pos.Y.Offset + size.Y.Offset / 2),
			Size = UDim2.fromOffset(10, 10), Rotation = 45, BackgroundTransparency = 1, Parent = parent})
		Stroke(f, col, 1.8)
		return f
	end
end

------------------------------------------------------------------ window
function Window:AddTab(o)
	local tab = setmetatable({Window = self, Name = o.Name, IconRaw = o.Icon, Sections = {}}, Tab)
	self._order = self._order + 1
	local btn = New("TextButton", {Text = "", AutoButtonColor = false, BackgroundColor3 = T.AccentDark, BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 42), LayoutOrder = self._order, Parent = o.Bottom and self.BottomHolder or self.TabList})
	Corner(btn, 10); Ripple(btn)
	-- แถบสีขาวแนวตั้งด้านซ้ายของแท็บที่เลือก (เหมือนในภาพ)
	local bar = New("Frame", {AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 0, .5, 0), Size = UDim2.fromOffset(3, 0),
		BackgroundColor3 = T.Accent, BorderSizePixel = 0, Parent = btn})
	Corner(bar, 2)
	local icon = MakeTabIcon(o.Icon, btn, UDim2.fromOffset(22, 22), UDim2.fromOffset(14, 10), T.Sub)
	local lbl = New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -50, 1, 0),
		Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Left, Parent = btn})
	Bind(lbl, o.Name)
	local page = New("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, ScrollBarImageColor3 = T.StrokeLight,
		Visible = false, Parent = self.Pages})
	List(page, 12); Pad(page, 2, 2, 6, 12)
	tab.Btn, tab.Page, tab.Bar, tab.Label, tab.Icon = btn, page, bar, lbl, icon
	table.insert(self.Tabs, tab)
	btn.MouseEnter:Connect(function() if self.Current ~= tab then Tween(btn, .18, {BackgroundTransparency = .65}) end end)
	btn.MouseLeave:Connect(function() if self.Current ~= tab then Tween(btn, .18, {BackgroundTransparency = 1}) end end)
	btn.MouseButton1Click:Connect(function() self:Select(tab) end)
	if not self.Current and not o.Bottom then self:Select(tab) end
	return tab
end

function Window:Select(tab)
	if self.Current == tab then return end
	self.Current = tab
	for _, t in ipairs(self.Tabs) do
		local a = t == tab
		Tween(t.Btn, .22, {BackgroundTransparency = a and 0.2 or 1})
		Tween(t.Bar, .28, {Size = UDim2.fromOffset(3, a and 22 or 0)}, Back)
		Tween(t.Label, .22, {TextColor3 = a and T.Text or T.Sub})
		t.Label.Font = a and Enum.Font.GothamBold or Enum.Font.GothamMedium
		local prop = t.Icon:IsA("ImageLabel") and "ImageColor3" or (t.Icon:IsA("TextLabel") and "TextColor3" or nil)
		if prop then Tween(t.Icon, .22, {[prop] = a and T.Accent or T.Sub}) end
		if t.Icon:IsA("Frame") then
			local s = t.Icon:FindFirstChildOfClass("UIStroke")
			if s then Tween(s, .22, {Color = a and T.Accent or T.Sub}) end
		end
		if not a then t.Page.Visible = false end
	end
	tab.Page.Position = UDim2.fromOffset(0, 12)
	tab.Page.Visible = true
	Tween(tab.Page, .35, {Position = UDim2.new()})
	if self.SearchBox then self.SearchBox.Text = "" end
	-- อัปเดตไอคอน + ชื่อแท็บบนหัวด้านบน
	for _, c in ipairs(self.TitleIconHolder:GetChildren()) do c:Destroy() end
	MakeTabIcon(tab.IconRaw, self.TitleIconHolder, UDim2.fromOffset(22, 22), UDim2.fromOffset(0, 0), T.Accent)
	task.spawn(function()
		Tween(self.Title, .1, {TextTransparency = 1}).Completed:Wait()
		self.Title.Text = Loc(tab.Name)
		Tween(self.Title, .22, {TextTransparency = 0})
	end)
end

function Window:SetOpen(v)
	if v == self.Open then return end
	self.Open = v
	local sc, fit = self.Scale, Library.Fit
	if v then
		self.Main.Visible = true
		sc.Scale = fit * .85
		Tween(sc, .4, {Scale = fit}, Back)
		Tween(self.MainStroke, .35, {Transparency = 0.15})
	else
		Tween(sc, .2, {Scale = fit * .85}, Quint, Enum.EasingDirection.In)
		task.delay(.2, function()
			if not self.Open then self.Main.Visible = false; sc.Scale = Library.Fit end
		end)
	end
end
function Window:Toggle() self:SetOpen(not self.Open) end
function Window:Notify(o) Library:Notify(o) end
function Window:SetLanguage(l) Library:SetLanguage(l) end
function Window:Destroy()
	for _, c in ipairs(Library._conns) do pcall(function() c:Disconnect() end) end
	if Library.Gui then Library.Gui:Destroy() end
	Library.Gui = nil
end

function Library:CreateWindow(o)
	o = o or {}
	self:_Init()
	if o.Loading ~= false then self:_Loading(o) end
	local gui = self.Gui
	local W, H = 620, 385
	local win = setmetatable({Tabs = {}, _order = 0, Open = false}, Window)
	self.Version = o.Version or "1.0.0"

	local function calcFit()
		local v = Camera.ViewportSize
		return math.clamp(math.min(v.X / (W + 40), v.Y / (H + 40)), .5, 1) * self.UserScale
	end
	self.Fit = calcFit()

	-- หน้าต่างหลักโทนดำโปร่งแสง ขอบขาวบางคมชัดแบบในภาพ
	local Main = New("Frame", {Name = "Main", AnchorPoint = Vector2.new(.5, 0), BackgroundColor3 = T.Bg,
		BackgroundTransparency = 0.1, BorderSizePixel = 0,
		Position = UDim2.new(.5, 0, .5, -H / 2 * self.Fit), Size = UDim2.fromOffset(W, H), ClipsDescendants = true,
		Visible = false, Parent = gui})
	Corner(Main, 16)
	local mst = Stroke(Main, Color3.fromRGB(165, 165, 175), 1.2, 0.15)
	local Sc = New("UIScale", {Scale = self.Fit, Parent = Main})
	win.Main, win.Scale, win.MainStroke = Main, Sc, mst
	self:Connect(Camera:GetPropertyChangedSignal("ViewportSize"), function()
		self.Fit = calcFit()
		if win.Open then Sc.Scale = self.Fit end
	end)

	---------------- sidebar (ด้านซ้ายเข้มกว่าเล็กน้อย)
	local Side = New("Frame", {BackgroundColor3 = T.Panel, BackgroundTransparency = 0.04, BorderSizePixel = 0,
		Size = UDim2.new(0, 178, 1, 0), Parent = Main})
	New("Frame", {BackgroundColor3 = Color3.fromRGB(38, 38, 44), BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 1, 1, 0), Parent = Side})

	local hdr = New("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 68), Parent = Side})
	local logoBox = New("Frame", {BackgroundColor3 = Color3.fromRGB(18, 18, 22), Position = UDim2.fromOffset(14, 14),
		Size = UDim2.fromOffset(42, 42), Parent = hdr})
	Corner(logoBox, 10); Stroke(logoBox, Color3.fromRGB(95, 95, 105), 1)
	self.MakeLogo(logoBox, UDim2.fromOffset(32, 32), UDim2.fromOffset(5, 5), o.Logo)
	New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(64, 14), Size = UDim2.new(1, -68, 0, 20),
		Font = Enum.Font.GothamBlack, TextSize = 14, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, RichText = true,
		Text = o.Name or "THORVEN Hub", Parent = hdr})

	local function Pill(parent, text, pos, strokeCol, txtCol, bgCol)
		local p = New("Frame", {BackgroundColor3 = bgCol or T.Card2, Position = pos, Size = UDim2.fromOffset(0, 18),
			AutomaticSize = Enum.AutomaticSize.X, Parent = parent})
		Corner(p, 9); if strokeCol then Stroke(p, strokeCol, 1) end; Pad(p, 8, 0, 8, 0)
		local l = New("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
			Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = txtCol or T.Text, Text = text, Parent = p})
		return p, l
	end
	Pill(hdr, "v" .. self.Version, UDim2.fromOffset(64, 37), T.Stroke, T.Text, Color3.fromRGB(28, 28, 32))
	New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(118, 37), Size = UDim2.fromOffset(55, 18),
		Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Left,
		Text = o.Tier or "Premium", Parent = hdr})

	win.TabList = New("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(8, 72),
		Size = UDim2.new(1, -16, 1, -200), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0, Parent = Side})
	List(win.TabList, 5)
	win.BottomHolder = New("Frame", {BackgroundTransparency = 1, Position = UDim2.new(0, 8, 1, -50), Size = UDim2.new(1, -16, 0, 42), Parent = Side})

	-- การ์ดโปรไฟล์ผู้ใช้ (กรอบบาง จุดสถานะขาว ขอบป้าย Premium ขาวบางเหมือนในภาพ)
	local prof = New("Frame", {BackgroundColor3 = T.Card, BackgroundTransparency = 0.25, Position = UDim2.new(0, 10, 1, -122),
		Size = UDim2.new(1, -20, 0, 62), Parent = Side})
	Corner(prof, 13); Stroke(prof, T.Stroke, 1)
	local av = New("ImageLabel", {BackgroundColor3 = T.Card2, Position = UDim2.fromOffset(10, 11), Size = UDim2.fromOffset(40, 40), Parent = prof})
	Corner(av, 1000)
	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok then av.Image = img end
	end)
	local dot = New("Frame", {BackgroundColor3 = Color3.new(1, 1, 1), Position = UDim2.fromOffset(38, 39), Size = UDim2.fromOffset(11, 11), Parent = prof})
	Corner(dot, 6); Stroke(dot, T.Card, 2)
	Pill(prof, o.Tier or "Premium", UDim2.fromOffset(58, 12), Color3.fromRGB(140, 140, 150), T.Text, Color3.fromRGB(22, 22, 26))
	New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(58, 34), Size = UDim2.new(1, -62, 0, 16),
		Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, Text = LP.DisplayName, Parent = prof})

	---------------- content
	local Content = New("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(178, 0), Size = UDim2.new(1, -178, 1, 0), Parent = Main})
	local Top = New("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 60), Parent = Content})
	New("Frame", {BackgroundColor3 = Color3.fromRGB(38, 38, 44), BorderSizePixel = 0, Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1), Parent = Top})

	win.TitleIconHolder = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, .5),
		Position = UDim2.new(0, 18, .5, 0), Size = UDim2.fromOffset(22, 22), Parent = Top})
	win.Title = New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(48, 0), Size = UDim2.new(1, -300, 1, 0),
		Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = "", Parent = Top})

	local btns = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -12, .5, 0),
		Size = UDim2.fromOffset(0, 36), AutomaticSize = Enum.AutomaticSize.X, Parent = Top})
	New("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center, Parent = btns})

	-- ปุ่ม Discord โทนขาว-ดำเหมือนในภาพ
	local dc = New("TextButton", {Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(102, 36), BackgroundColor3 = T.Card,
		BackgroundTransparency = 0.2, LayoutOrder = 1, Parent = btns})
	Corner(dc, 10); local dcs = Stroke(dc, T.Stroke, 1); Ripple(dc)
	local dcIcon = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 10, .5, 0),
		Size = UDim2.fromOffset(24, 20), Parent = dc})
	DrawIcon("discord", dcIcon)
	New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(39, 0), Size = UDim2.new(1, -44, 1, 0), Font = Enum.Font.GothamBold,
		TextSize = 12, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = "Discord", Parent = dc})
	Hover(dc, {BackgroundColor3 = T.Card2}, {BackgroundColor3 = T.Card}, dcs, {Color = T.StrokeLight}, {Color = T.Stroke})
	dc.MouseButton1Click:Connect(function()
		local link = o.Discord or "https://discord.gg/"
		pcall(function() setclipboard(link) end)
		Library:Notify({Title = "Discord", Content = {EN = "Invite link copied!", TH = "คัดลอกลิงก์เชิญแล้ว!"}, Type = "success"})
	end)

	local function IconBtn(kind, order)
		local b = New("TextButton", {Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(36, 36), BackgroundColor3 = T.Card,
			BackgroundTransparency = 0.2, LayoutOrder = order, Parent = btns})
		Corner(b, 10); local s = Stroke(b, T.Stroke, 1); DrawIcon(kind, b); Ripple(b)
		Hover(b, {BackgroundColor3 = T.Card2}, {BackgroundColor3 = T.Card}, s,
			{Color = kind == "close" and T.Bad or T.StrokeLight}, {Color = T.Stroke})
		return b
	end
	local sBtn, mBtn, cBtn = IconBtn("search", 2), IconBtn("min", 3), IconBtn("close", 4)

	-- ช่องค้นหา
	local SBar = New("Frame", {BackgroundColor3 = T.Card, Position = UDim2.fromOffset(16, 12), Size = UDim2.new(0, 0, 0, 36),
		ClipsDescendants = true, Visible = false, Parent = Top})
	Corner(SBar, 10); Stroke(SBar, T.StrokeLight, 1)
	local SBox = New("TextBox", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.Gotham, TextSize = 13,
		TextColor3 = T.Text, PlaceholderColor3 = T.Sub, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, Text = "", Parent = SBar})
	Pad(SBox, 12, 0, 12, 0)
	Bind(SBox, {EN = "Search...", TH = "ค้นหา..."}, "PlaceholderText")
	win.SearchBox = SBox
	local searching = false
	local function SetSearch(v)
		searching = v
		if v then
			SBar.Visible = true
			Tween(SBar, .35, {Size = UDim2.new(1, -255, 0, 36)})
			SBox:CaptureFocus()
		else
			SBox.Text = ""
			Tween(SBar, .25, {Size = UDim2.new(0, 0, 0, 36)})
			task.delay(.26, function() if not searching then SBar.Visible = false end end)
		end
		Tween(win.Title, .18, {TextTransparency = v and 1 or 0})
		win.TitleIconHolder.Visible = not v
	end
	sBtn.MouseButton1Click:Connect(function() SetSearch(not searching) end)
	SBox:GetPropertyChangedSignal("Text"):Connect(function()
		if win.Current then win.Current:Filter(SBox.Text) end
	end)

	win.Pages = New("Frame", {BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(14, 70),
		Size = UDim2.new(1, -28, 1, -118), Parent = Content})

	-- footer (ด้านล่างขวา: Hide GUI + ปุ่มธงชาติ TH / EN แบบในภาพ)
	local foot = New("Frame", {BackgroundTransparency = 1, Position = UDim2.new(0, 0, 1, -44), Size = UDim2.new(1, 0, 0, 44), Parent = Content})
	New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 0), Size = UDim2.fromOffset(160, 44), Font = Enum.Font.Gotham,
		TextSize = 11, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Left, Text = "THORVEN Hub  v" .. self.Version, Parent = foot})

	local fr = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -14, .5, 0),
		Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, Parent = foot})
	New("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center, Parent = fr})

	local hide = New("TextButton", {Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(102, 30), BackgroundColor3 = T.Card,
		BackgroundTransparency = 0.2, LayoutOrder = 1, Parent = fr})
	Corner(hide, 9); local hs = Stroke(hide, T.Stroke, 1); Ripple(hide)
	local hIcon = New("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 7), Size = UDim2.fromOffset(16, 16), Parent = hide})
	DrawIcon("min", hIcon, T.Sub)
	local hl = New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -36, 1, 0),
		Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = hide})
	Bind(hl, {EN = "Hide GUI", TH = "ซ่อน UI"})
	Hover(hide, {BackgroundColor3 = T.Card2}, {BackgroundColor3 = T.Card}, hs, {Color = T.StrokeLight}, {Color = T.Stroke})

	local chips = {}
	local function refreshChips()
		for code, c in pairs(chips) do
			local a = code == Library.Lang
			Tween(c[2], .22, {Color = a and Color3.fromRGB(245, 245, 248) or T.Stroke, Thickness = a and 1.8 or 1})
			Tween(c[1], .22, {BackgroundTransparency = a and 0 or 0.35})
		end
	end
	for i, code in ipairs({"TH", "EN"}) do
		local b = New("TextButton", {Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(36, 26),
			BackgroundColor3 = T.Card, LayoutOrder = i + 1, Parent = fr})
		Corner(b, 6); Ripple(b)
		local inner = New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
			Size = UDim2.new(1, -4, 1, -4), BackgroundTransparency = 1, Parent = b})
		DrawFlag(inner, code)
		chips[code] = {b, Stroke(b, T.Stroke, 1)}
		b.MouseButton1Click:Connect(function() Library:SetLanguage(code) end)
	end
	table.insert(self._hooks, refreshChips)
	table.insert(self._hooks, function() if win.Current then win.Title.Text = Loc(win.Current.Name) end end)
	refreshChips()

	-- dragging
	Drag(Top, Main, function() return Sc.Scale end)
	Drag(hdr, Main, function() return Sc.Scale end)

	-- minimize / close
	local minimized = false
	mBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		Tween(Main, .4, {Size = UDim2.fromOffset(W, minimized and 60 or H)}, Back)
	end)
	cBtn.MouseButton1Click:Connect(function() win:SetOpen(false) end)
	hide.MouseButton1Click:Connect(function() win:SetOpen(false) end)

	---------------- logo toggle button (โทน Monochrome เข้มขอบขาว-เงิน ลากได้)
	local Tg = New("TextButton", {Name = "ToggleButton", Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0, .5),
		Position = UDim2.new(0, 16, .5, 0), Size = UDim2.fromOffset(54, 54), BackgroundColor3 = T.Bg,
		BackgroundTransparency = 0.08, ZIndex = 50, Parent = gui})
	Corner(Tg, 12)
	local tst = Stroke(Tg, Color3.fromRGB(205, 205, 215), 1.8)
	self.MakeLogo(Tg, UDim2.fromOffset(38, 38), UDim2.fromOffset(8, 8), o.Logo)
	local tsc = New("UIScale", {Parent = Tg})
	Tg.MouseEnter:Connect(function() Tween(tsc, .22, {Scale = 1.08}, Back) end)
	Tg.MouseLeave:Connect(function() Tween(tsc, .22, {Scale = 1}, Back) end)
	Tg.MouseButton1Down:Connect(function() Tween(tsc, .1, {Scale = .92}) end)
	Tg.MouseButton1Up:Connect(function() Tween(tsc, .28, {Scale = 1.08}, Back) end)
	local moved = Drag(Tg, Tg, function() return 1 end)
	Tg.MouseButton1Click:Connect(function() if not moved() then win:Toggle() end end)
	Tg.BackgroundTransparency = 1; tst.Transparency = 1
	Tween(Tg, .5, {BackgroundTransparency = 0.08}); Tween(tst, .5, {Transparency = 0})

	-- keybind
	local key = o.ToggleKey or Enum.KeyCode.RightShift
	self:Connect(UIS.InputBegan, function(i, gp)
		if not gp and i.KeyCode == key then win:Toggle() end
	end)

	---------------- built-in settings tab
	local st = win:AddTab({Name = {EN = "Settings", TH = "ตั้งค่า"}, Bottom = true, Icon = "⚙"})
	local sec = st:AddSection({EN = "Interface", TH = "ส่วนติดต่อผู้ใช้"})
	sec:AddDropdown({Name = {EN = "Language", TH = "ภาษา"}, Description = {EN = "Choose interface language", TH = "เลือกภาษาของหน้าต่าง"},
		Options = {"EN", "TH"}, Default = "EN", Callback = function(v) Library:SetLanguage(v) end})
	sec:AddSlider({Name = {EN = "UI Scale", TH = "ขนาด UI"}, Min = 60, Max = 110, Default = 100, Increment = 5, Suffix = "%",
		Callback = function(v)
			Library.UserScale = v / 100
			Library.Fit = calcFit()
			if win.Open then Tween(Sc, .3, {Scale = Library.Fit}) end
		end})
	sec:AddToggle({Name = {EN = "Notifications", TH = "การแจ้งเตือน"}, Default = true,
		Callback = function(v) Library.NotifyEnabled = v end})
	sec:AddLabel({EN = "Toggle key: RightShift", TH = "ปุ่มลัดเปิด/ปิด: RightShift"})
	sec:AddButton({Name = {EN = "Unload UI", TH = "ปิดและลบ UI"}, Callback = function() win:Destroy() end})

	win:SetOpen(true)
	return win
end

return Library
