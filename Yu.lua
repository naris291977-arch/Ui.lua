--[[
    ████████╗██╗  ██╗ ██████╗ ██████╗ ██╗   ██╗███████╗███╗   ██╗
    THORVEN HUB - UI LIBRARY v1.0.0
    - วาดโลโก้ด้วย UI เอง (ไม่ต้องใช้ Asset ID) / ใส่ Logo = "rbxassetid://..." ได้ถ้ามี
    - ปุ่มเปิด/ปิดเป็นกรอบสี่เหลี่ยมสีฟ้า มีโลโก้ข้างใน ลากย้ายได้
    - หน้าโหลด, Tabs, Section พับได้, Toggle, Button, Input, Slider, Dropdown, Label
    - ค้นหา, 2 ภาษา (TH/EN), แจ้งเตือน, ปุ่มลัด RightShift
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
Library.Theme = {
	Bg = Color3.fromRGB(10, 12, 18), Panel = Color3.fromRGB(14, 17, 25),
	Card = Color3.fromRGB(19, 23, 33), Card2 = Color3.fromRGB(26, 31, 44),
	Stroke = Color3.fromRGB(38, 46, 64), Accent = Color3.fromRGB(0, 200, 255),
	AccentDark = Color3.fromRGB(0, 105, 160), Text = Color3.fromRGB(235, 242, 250),
	Sub = Color3.fromRGB(128, 141, 160), Off = Color3.fromRGB(44, 51, 70),
	Good = Color3.fromRGB(70, 220, 140), Warn = Color3.fromRGB(255, 190, 60),
	Bad = Color3.fromRGB(255, 80, 90),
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
			local r = New("Frame", {BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.78,
				AnchorPoint = Vector2.new(.5, .5), BorderSizePixel = 0,
				Position = UDim2.fromOffset((m.X - btn.AbsolutePosition.X) / s, (m.Y - btn.AbsolutePosition.Y) / s),
				Size = UDim2.fromOffset(0, 0), Parent = btn})
			Corner(r, 1000)
			local d = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) / s * 2.4
			Tween(r, .6, {Size = UDim2.fromOffset(d, d), BackgroundTransparency = 1})
			task.delay(.65, function() r:Destroy() end)
		end
	end)
end

local function Hover(o, a, b, stroke, sa, sb)
	o.MouseEnter:Connect(function()
		Tween(o, .2, a)
		if stroke then Tween(stroke, .2, sa) end
	end)
	o.MouseLeave:Connect(function()
		Tween(o, .2, b)
		if stroke then Tween(stroke, .2, sb) end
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

------------------------------------------------------------------ logo (วาดเอง)
local function Line(p, x1, y1, x2, y2, th, col)
	local dx, dy = x2 - x1, y2 - y1
	return New("Frame", {AnchorPoint = Vector2.new(.5, .5), BorderSizePixel = 0, BackgroundColor3 = col,
		Position = UDim2.fromScale((x1 + x2) / 2, (y1 + y2) / 2),
		Size = UDim2.fromScale(math.sqrt(dx * dx + dy * dy), th),
		Rotation = math.deg(math.atan2(dy, dx)), Parent = p})
end
local function Node(p, x, y, r)
	local n = New("Frame", {AnchorPoint = Vector2.new(.5, .5), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(0, 229, 255),
		Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(r * 2, r * 2), Parent = p})
	Corner(n, 1000)
	Stroke(n, Color3.fromRGB(8, 24, 44), 1.2)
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
	local line, dark, cy = Color3.fromRGB(34, 110, 150), Color3.fromRGB(8, 24, 44), Color3.fromRGB(0, 200, 255)
	local nodes = {{.15, .52}, {.30, .58}, {.24, .72}, {.36, .85}}
	for _, n in ipairs(nodes) do
		-- mirror
	end
	local function both(x1, y1, x2, y2) Line(root, x1, y1, x2, y2, .018, line); Line(root, 1 - x1, y1, 1 - x2, y2, .018, line) end
	both(.15, .52, .30, .58); both(.30, .58, .24, .72); both(.24, .72, .36, .85)
	both(.30, .58, .5, .62); both(.36, .85, .5, .82)
	-- handle
	local handle = New("Frame", {BackgroundColor3 = Color3.fromRGB(30, 110, 160), BorderSizePixel = 0,
		Position = UDim2.fromScale(.44, .33), Size = UDim2.fromScale(.12, .47), Parent = root})
	Stroke(handle, dark, 1.5); Grad(handle, Color3.fromRGB(40, 150, 200), Color3.fromRGB(14, 50, 90), 90)
	Line(root, .5, .36, .5, .77, .02, cy)
	local cap = New("Frame", {BackgroundColor3 = Color3.fromRGB(16, 70, 110), BorderSizePixel = 0,
		Position = UDim2.fromScale(.41, .78), Size = UDim2.fromScale(.18, .1), Parent = root})
	Corner(cap, 3); Stroke(cap, dark, 1.5)
	-- head
	local head = New("Frame", {BackgroundColor3 = Color3.fromRGB(30, 130, 180), BorderSizePixel = 0,
		Position = UDim2.fromScale(.17, .06), Size = UDim2.fromScale(.66, .29), Parent = root})
	Corner(head, 5); Stroke(head, dark, 2); Grad(head, Color3.fromRGB(70, 210, 250), Color3.fromRGB(14, 56, 100), 90)
	local dia = New("Frame", {AnchorPoint = Vector2.new(.5, .5), BackgroundTransparency = 1, Rotation = 45,
		Position = UDim2.fromScale(.5, .205), Size = UDim2.fromScale(.15, .15), Parent = root})
	Stroke(dia, cy, 2)
	Line(root, .24, .205, .40, .205, .02, cy); Line(root, .60, .205, .76, .205, .02, cy)
	Line(root, .24, .12, .24, .29, .02, Color3.fromRGB(10, 40, 70)); Line(root, .76, .12, .76, .29, .02, Color3.fromRGB(10, 40, 70))
	Node(root, .5, .205, .028)
	-- nodes
	for _, n in ipairs(nodes) do Node(root, n[1], n[2], .045); Node(root, 1 - n[1], n[2], .045) end
	Node(root, .5, .62, .04); Node(root, .5, .82, .04)
	return root
end

local function DrawIcon(kind, parent, col)
	col = col or T.Text
	local c = New("Frame", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = parent})
	local function bar(w, rot, pos)
		New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = pos or UDim2.fromScale(.5, .5), Size = UDim2.fromOffset(w, 2),
			Rotation = rot or 0, BackgroundColor3 = col, BorderSizePixel = 0, Parent = c})
	end
	if kind == "close" then bar(15, 45); bar(15, -45)
	elseif kind == "min" then bar(13)
	elseif kind == "search" then
		local r = New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, -2, .5, -2),
			Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, Parent = c})
		Corner(r, 1000); Stroke(r, col, 2)
		bar(7, 45, UDim2.new(.5, 6, .5, 6))
	end
	return c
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
	local c = New("Frame", {BackgroundColor3 = T.Panel, Position = UDim2.new(1.3, 0, 0, 0), Size = UDim2.fromScale(1, 1),
		ClipsDescendants = true, Parent = w})
	Corner(c, 10); Stroke(c, T.Stroke, 1)
	New("Frame", {BackgroundColor3 = col, Size = UDim2.new(0, 3, 1, 0), BorderSizePixel = 0, Parent = c})
	New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 7), Size = UDim2.new(1, -24, 0, 18),
		Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
		Text = Loc(o.Title or "THORVEN"), Parent = c})
	New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 26), Size = UDim2.new(1, -24, 0, 30),
		Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, Text = Loc(o.Content or ""), Parent = c})
	local bar = New("Frame", {BackgroundColor3 = col, Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(1, 0, 0, 2),
		BorderSizePixel = 0, Parent = c})
	Tween(c, .5, {Position = UDim2.new()}, Back)
	Tween(bar, dur, {Size = UDim2.new(0, 0, 0, 2)}, Enum.EasingStyle.Linear)
	task.delay(dur, function()
		Tween(c, .35, {Position = UDim2.new(1.3, 0, 0, 0)}, Quint, Enum.EasingDirection.In).Completed:Wait()
		w:Destroy()
	end)
end

------------------------------------------------------------------ loading screen
function Library:_Loading(o)
	local root = New("CanvasGroup", {Name = "Loading", BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1), ZIndex = 200, Parent = self.Gui})
	Grad(root, Color3.fromRGB(6, 9, 15), Color3.fromRGB(8, 32, 52), 90)
	local alive = true

	-- floating particles
	for _ = 1, 24 do
		task.spawn(function()
			local x = math.random()
			local d = New("Frame", {BackgroundColor3 = T.Accent, BorderSizePixel = 0, BackgroundTransparency = .5,
				Size = UDim2.fromOffset(math.random(2, 4), math.random(2, 4)), Position = UDim2.fromScale(x, math.random()), Parent = root})
			Corner(d, 4)
			while alive and d.Parent do
				x = math.random()
				d.Position = UDim2.fromScale(x, 1.05); d.BackgroundTransparency = .4
				local tw = Tween(d, math.random(35, 70) / 10, {Position = UDim2.fromScale(x + (math.random() - .5) * .1, -.05),
					BackgroundTransparency = 1}, Enum.EasingStyle.Linear)
				tw.Completed:Wait()
			end
		end)
	end

	local c = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .4),
		Size = UDim2.fromOffset(230, 230), Parent = root})
	local function Ring(size, th, speed)
		local r = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
			Size = UDim2.fromOffset(size, size), Parent = c})
		Corner(r, 1000)
		local s = Stroke(r, T.Accent, th)
		local g = New("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(.5, 1), NumberSequenceKeypoint.new(1, 0)}), Parent = s})
		Library:Spin(g, speed)
	end
	Ring(210, 2.5, 200); Ring(176, 1.5, -310); Ring(148, 1, 120)

	local dots = {}
	for i = 1, 6 do
		local d = New("Frame", {BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, AnchorPoint = Vector2.new(.5, .5),
			Size = UDim2.fromOffset(5, 5), Parent = c})
		Corner(d, 5); dots[i] = d
	end
	local t0 = os.clock()
	local orbit = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		for i, d in ipairs(dots) do
			local a = t * 1.6 + i * (math.pi * 2 / #dots)
			d.Position = UDim2.new(.5, math.cos(a) * 105, .5, math.sin(a) * 105)
			d.BackgroundTransparency = .2 + .6 * (math.sin(a * 2) + 1) / 2
		end
	end)

	local logo = Library.MakeLogo(c, UDim2.fromOffset(104, 104), UDim2.fromOffset(63, 63), o.Logo)
	local sc = New("UIScale", {Parent = logo})
	task.spawn(function()
		while alive do
			Tween(sc, .9, {Scale = 1.1}, Sine, Enum.EasingDirection.InOut).Completed:Wait()
			Tween(sc, .9, {Scale = .95}, Sine, Enum.EasingDirection.InOut).Completed:Wait()
		end
	end)

	local title = New("TextLabel", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .64),
		Size = UDim2.fromOffset(400, 48), Font = Enum.Font.GothamBlack, TextSize = 38, RichText = true, TextColor3 = T.Text,
		Text = 'THOR<font color="rgb(0,200,255)">VEN</font>', MaxVisibleGraphemes = 0, Parent = root})
	local sub = New("TextLabel", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .64),
		Size = UDim2.fromOffset(400, 20), Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = T.Accent, TextTransparency = 1,
		Text = "H U B", Parent = root})
	sub.Position = UDim2.new(.5, 0, .64, 34)

	local bar = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .8),
		Size = UDim2.fromOffset(300, 6), Parent = root})
	local status = New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, -24), Size = UDim2.fromOffset(220, 16),
		Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Left, Text = "", Parent = bar})
	local pct = New("TextLabel", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, -24),
		Size = UDim2.fromOffset(60, 16), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.Accent,
		TextXAlignment = Enum.TextXAlignment.Right, Text = "0%", Parent = bar})
	local track = New("Frame", {BackgroundColor3 = T.Off, Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, Parent = bar})
	Corner(track, 3)
	local fill = New("Frame", {BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, Parent = track})
	Corner(fill, 3); Grad(fill, T.AccentDark, T.Accent, 0)

	task.spawn(function()
		for i = 1, 7 do title.MaxVisibleGraphemes = i; task.wait(.08) end
		Tween(sub, .6, {TextTransparency = 0})
	end)

	local steps = o.LoadingSteps or {
		{EN = "Initializing...", TH = "กำลังเริ่มระบบ..."},
		{EN = "Loading interface...", TH = "กำลังโหลดหน้าต่าง..."},
		{EN = "Building components...", TH = "กำลังสร้างส่วนประกอบ..."},
		{EN = "Connecting services...", TH = "กำลังเชื่อมต่อบริการ..."},
		{EN = "Almost ready...", TH = "ใกล้เสร็จแล้ว..."},
	}
	for i, s in ipairs(steps) do
		status.Text = Loc(s)
		local dur = .35 + math.random() * .4
		Tween(fill, dur, {Size = UDim2.fromScale(i / #steps, 1)}, Sine)
		local st = os.clock()
		while os.clock() - st < dur do
			pct.Text = math.floor(fill.Size.X.Scale * 100 + .5) .. "%"
			task.wait()
		end
	end
	pct.Text = "100%"; status.Text = Loc({EN = "Ready!", TH = "พร้อมแล้ว!"})
	Tween(fill, .3, {Size = UDim2.fromScale(1, 1)})
	task.wait(.35)
	Tween(root, .6, {GroupTransparency = 1}, Sine)
	task.wait(.65)
	alive = false
	orbit:Disconnect()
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

local function Base(sec, minH)
	local f = New("Frame", {BackgroundColor3 = T.Card2, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, minH or 38),
		AutomaticSize = Enum.AutomaticSize.Y, Parent = sec.Content})
	Corner(f, 8)
	local st = Stroke(f, T.Stroke, 1)
	Hover(f, {BackgroundColor3 = Color3.fromRGB(31, 37, 52)}, {BackgroundColor3 = T.Card2}, st,
		{Color = T.AccentDark}, {Color = T.Stroke})
	return f
end

local function Col(f)
	local c = New("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = f})
	List(c, 0)
	return c
end

local function TextArea(parent, name, desc, reserve)
	local a = New("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), LayoutOrder = 1,
		Size = UDim2.new(1, -(reserve or 24), 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = parent})
	List(a, 2); Pad(a, 0, 10, 0, 10)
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

local function Overlay(f)
	local b = New("TextButton", {Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
		ZIndex = 5, Parent = f})
	Corner(b, 8); Ripple(b)
	return b
end

function Section:_Reg(frame, ...)
	table.insert(self.Elements, {Frame = frame, Keys = {...}})
end

function Section:AddToggle(o)
	local f = Base(self)
	TextArea(f, o.Name, o.Description, 84)
	local sw = New("Frame", {AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -12, .5, 0), Size = UDim2.fromOffset(46, 24),
		BackgroundColor3 = T.Off, Parent = f})
	Corner(sw, 12)
	local knob = New("Frame", {AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 3, .5, 0), Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = Color3.fromRGB(200, 208, 220), Parent = sw})
	Corner(knob, 9)
	local btn = Overlay(f)
	local obj = {Value = false}
	function obj:Set(v, silent)
		self.Value = v and true or false
		Tween(sw, .25, {BackgroundColor3 = self.Value and T.Accent or T.Off})
		Tween(knob, .35, {Position = self.Value and UDim2.new(1, -21, .5, 0) or UDim2.new(0, 3, .5, 0),
			BackgroundColor3 = self.Value and Color3.new(1, 1, 1) or Color3.fromRGB(200, 208, 220)}, Back)
		if not silent and o.Callback then task.spawn(o.Callback, self.Value) end
	end
	function obj:Get() return self.Value end
	btn.MouseButton1Click:Connect(function() obj:Set(not obj.Value) end)
	obj:Set(o.Default or false)
	self:_Reg(f, o.Name, o.Description)
	return obj
end

function Section:AddButton(o)
	local f = Base(self, 38)
	f.AutomaticSize = Enum.AutomaticSize.None
	local lbl = New("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBold,
		TextSize = 13, TextColor3 = T.Text, Parent = f})
	Bind(lbl, o.Name)
	local sc = New("UIScale", {Parent = f})
	local btn = Overlay(f)
	btn.MouseButton1Down:Connect(function() Tween(sc, .1, {Scale = .97}) end)
	btn.MouseButton1Up:Connect(function() Tween(sc, .35, {Scale = 1}, Back) end)
	btn.MouseLeave:Connect(function() Tween(sc, .2, {Scale = 1}) end)
	btn.MouseButton1Click:Connect(function()
		f.BackgroundColor3 = T.AccentDark
		Tween(f, .4, {BackgroundColor3 = T.Card2})
		if o.Callback then task.spawn(o.Callback) end
	end)
	self:_Reg(f, o.Name)
	return {SetText = function(_, v) Bind(lbl, v) end}
end

function Section:AddInput(o)
	local f = Base(self)
	local col = Col(f)
	TextArea(col, o.Name, o.Description)
	local h = New("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = 2, Parent = col})
	local box = New("TextBox", {AnchorPoint = Vector2.new(.5, 0), Position = UDim2.fromScale(.5, 0), Size = UDim2.new(1, -24, 0, 30),
		BackgroundColor3 = T.Bg, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.Text, PlaceholderColor3 = T.Sub,
		ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, Text = o.Default or "", Parent = h})
	Corner(box, 7); Pad(box, 10, 0, 10, 0)
	local st = Stroke(box, T.Stroke, 1)
	Bind(box, o.Placeholder or "...", "PlaceholderText")
	box.Focused:Connect(function() Tween(st, .2, {Color = T.Accent, Thickness = 1.5}) end)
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
	local f = Base(self)
	local col = Col(f)
	TextArea(col, o.Name, o.Description, 100)
	local vl = New("TextLabel", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 10),
		Size = UDim2.fromOffset(80, 16), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.Accent,
		TextXAlignment = Enum.TextXAlignment.Right, Parent = f})
	local hit = New("TextButton", {Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26),
		LayoutOrder = 2, Parent = col})
	local track = New("Frame", {AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 4), Size = UDim2.new(1, -24, 0, 6),
		BackgroundColor3 = T.Off, BorderSizePixel = 0, Parent = hit})
	Corner(track, 3)
	local fill = New("Frame", {BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, Parent = track})
	Corner(fill, 3); Grad(fill, T.AccentDark, T.Accent, 0)
	local knob = New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(1, .5), Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.new(1, 1, 1), Parent = fill})
	Corner(knob, 7); Stroke(knob, T.Accent, 2)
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
			dragging = true; Tween(knob, .15, {Size = UDim2.fromOffset(19, 19)}, Back); upd(i.Position.X)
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
	obj:Set(o.Default or min)
	self:_Reg(f, o.Name, o.Description)
	return obj
end

function Section:AddDropdown(o)
	local f = Base(self)
	local col = Col(f)
	TextArea(col, o.Name, o.Description, 168)
	local pill = New("TextButton", {Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 7),
		Size = UDim2.fromOffset(142, 26), BackgroundColor3 = T.Bg, Parent = f})
	Corner(pill, 8); Stroke(pill, T.Stroke, 1); Ripple(pill)
	local sel = New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -32, 1, 0),
		Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, Text = "-", Parent = pill})
	local chev = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(1, -14, .5, 0),
		Size = UDim2.fromOffset(12, 12), Parent = pill})
	for _, s in ipairs({{.3, 45}, {.7, -45}}) do
		New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(s[1], .5), Size = UDim2.fromOffset(7, 2),
			Rotation = s[2], BackgroundColor3 = T.Accent, BorderSizePixel = 0, Parent = chev})
	end
	local opts = New("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		Visible = false, LayoutOrder = 2, Parent = col})
	List(opts, 4); Pad(opts, 12, 0, 12, 10)
	local obj = {Value = nil, Options = {}}
	local open = false
	local function build()
		for _, c in ipairs(opts:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
		for i, v in ipairs(obj.Options) do
			local b = New("TextButton", {Text = tostring(v), AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 28),
				BackgroundColor3 = obj.Value == v and T.AccentDark or T.Bg, Font = Enum.Font.Gotham, TextSize = 12,
				TextColor3 = T.Text, LayoutOrder = i, Parent = opts})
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
		Tween(chev, .3, {Rotation = open and 180 or 0}, Back)
	end)
	obj.Options = o.Options or {}
	if o.Default ~= nil then obj:Set(o.Default, true) else build() end
	self:_Reg(f, o.Name, o.Description)
	return obj
end

function Section:AddLabel(text)
	local f = New("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = self.Content})
	local l = New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 0), Size = UDim2.new(1, -8, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.Sub,
		TextXAlignment = Enum.TextXAlignment.Left, Parent = f})
	Bind(l, text)
	self:_Reg(f, text)
	return {Set = function(_, v) Bind(l, v) end}
end

------------------------------------------------------------------ tab / section
function Tab:AddSection(name)
	local s = setmetatable({Tab = self, Name = name, Open = true, Elements = {}}, Section)
	local f = New("Frame", {BackgroundColor3 = T.Card, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = #self.Sections + 1, Parent = self.Page})
	Corner(f, 12); Stroke(f, T.Stroke, 1); List(f, 0)
	local head = New("TextButton", {Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40),
		LayoutOrder = 1, Parent = f})
	local title = New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -60, 1, 0),
		Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = head})
	Bind(title, name)
	local hb = New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(1, -22, .5, 0), Size = UDim2.fromOffset(12, 2),
		BackgroundColor3 = T.Sub, BorderSizePixel = 0, Parent = head})
	local vb = New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(1, -22, .5, 0), Size = UDim2.fromOffset(12, 2),
		Rotation = 90, BackgroundColor3 = T.Sub, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = head})
	local content = New("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2, Parent = f})
	List(content, 6); Pad(content, 10, 0, 10, 10)
	s.Frame, s.Content = f, content
	head.MouseButton1Click:Connect(function()
		s.Open = not s.Open
		content.Visible = s.Open
		Tween(vb, .3, {BackgroundTransparency = s.Open and 1 or 0, Rotation = s.Open and 90 or 0}, Back)
		Tween(hb, .3, {BackgroundColor3 = s.Open and T.Sub or T.Accent})
		if s.Open then
			for i, e in ipairs(s.Elements) do
				e.Frame.Visible = true
				if e.Frame:IsA("Frame") and e.Frame.BackgroundTransparency == 0 then
					e.Frame.BackgroundTransparency = 1
					task.delay(i * .04, function() Tween(e.Frame, .3, {BackgroundTransparency = 0}) end)
				end
			end
		end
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

------------------------------------------------------------------ window
function Window:AddTab(o)
	local tab = setmetatable({Window = self, Name = o.Name, Sections = {}}, Tab)
	self._order = self._order + 1
	local btn = New("TextButton", {Text = "", AutoButtonColor = false, BackgroundColor3 = T.Card, BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 40), LayoutOrder = self._order, Parent = o.Bottom and self.BottomHolder or self.TabList})
	Corner(btn, 10); Ripple(btn)
	local bar = New("Frame", {AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 0, .5, 0), Size = UDim2.fromOffset(3, 0),
		BackgroundColor3 = T.Accent, BorderSizePixel = 0, Parent = btn})
	Corner(bar, 2)
	local ic = o.Icon
	local icon
	if type(ic) == "string" and (ic:find("rbxassetid") or ic:find("http")) then
		icon = New("ImageLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 9), Size = UDim2.fromOffset(22, 22),
			Image = ic, ImageColor3 = T.Sub, Parent = btn})
	elseif type(ic) == "string" then
		icon = New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 9), Size = UDim2.fromOffset(22, 22),
			Text = ic, TextSize = 17, Font = Enum.Font.GothamBold, TextColor3 = T.Sub, Parent = btn})
	else
		icon = New("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset(25, 20), Size = UDim2.fromOffset(11, 11),
			Rotation = 45, BackgroundTransparency = 1, Parent = btn})
		Stroke(icon, T.Sub, 2)
	end
	local lbl = New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(46, 0), Size = UDim2.new(1, -52, 1, 0),
		Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Left, Parent = btn})
	Bind(lbl, o.Name)
	local page = New("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollBarImageColor3 = T.Accent,
		Visible = false, Parent = self.Pages})
	List(page, 10); Pad(page, 0, 2, 8, 12)
	tab.Btn, tab.Page, tab.Bar, tab.Label, tab.Icon = btn, page, bar, lbl, icon
	table.insert(self.Tabs, tab)
	btn.MouseEnter:Connect(function() if self.Current ~= tab then Tween(btn, .2, {BackgroundTransparency = .6}) end end)
	btn.MouseLeave:Connect(function() if self.Current ~= tab then Tween(btn, .2, {BackgroundTransparency = 1}) end end)
	btn.MouseButton1Click:Connect(function() self:Select(tab) end)
	if not self.Current and not o.Bottom then self:Select(tab) end
	return tab
end

function Window:Select(tab)
	if self.Current == tab then return end
	self.Current = tab
	for _, t in ipairs(self.Tabs) do
		local a = t == tab
		Tween(t.Btn, .25, {BackgroundTransparency = a and 0 or 1})
		Tween(t.Bar, .3, {Size = UDim2.fromOffset(3, a and 20 or 0)}, Back)
		Tween(t.Label, .25, {TextColor3 = a and T.Text or T.Sub})
		local prop = t.Icon:IsA("ImageLabel") and "ImageColor3" or (t.Icon:IsA("TextLabel") and "TextColor3" or nil)
		if prop then Tween(t.Icon, .25, {[prop] = a and T.Accent or T.Sub}) end
		if t.Icon:IsA("Frame") then
			local s = t.Icon:FindFirstChildOfClass("UIStroke")
			if s then Tween(s, .25, {Color = a and T.Accent or T.Sub}) end
		end
		if not a then t.Page.Visible = false end
	end
	tab.Page.Position = UDim2.fromOffset(0, 16)
	tab.Page.Visible = true
	Tween(tab.Page, .4, {Position = UDim2.new()})
	if self.SearchBox then self.SearchBox.Text = "" end
	task.spawn(function()
		Tween(self.Title, .12, {TextTransparency = 1}).Completed:Wait()
		self.Title.Text = Loc(tab.Name)
		Tween(self.Title, .25, {TextTransparency = 0})
	end)
end

function Window:SetOpen(v)
	if v == self.Open then return end
	self.Open = v
	local sc, fit = self.Scale, Library.Fit
	if v then
		self.Main.Visible = true
		sc.Scale = fit * .8
		Tween(sc, .5, {Scale = fit}, Back)
		Tween(self.MainStroke, .4, {Transparency = 0})
	else
		Tween(sc, .22, {Scale = fit * .8}, Quint, Enum.EasingDirection.In)
		task.delay(.22, function()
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
	local W, H = 580, 360
	local win = setmetatable({Tabs = {}, _order = 0, Open = false}, Window)
	self.Version = o.Version or "1.0.0"

	local function calcFit()
		local v = Camera.ViewportSize
		return math.clamp(math.min(v.X / (W + 40), v.Y / (H + 40)), .5, 1) * self.UserScale
	end
	self.Fit = calcFit()

	local Main = New("Frame", {Name = "Main", AnchorPoint = Vector2.new(.5, 0), BackgroundColor3 = T.Bg, BorderSizePixel = 0,
		Position = UDim2.new(.5, 0, .5, -H / 2 * self.Fit), Size = UDim2.fromOffset(W, H), ClipsDescendants = true,
		Visible = false, Parent = gui})
	Corner(Main, 14)
	local mst = Stroke(Main, Color3.new(1, 1, 1), 1.5)
	local mg = New("UIGradient", {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, T.Accent),
		ColorSequenceKeypoint.new(.5, Color3.fromRGB(30, 38, 56)), ColorSequenceKeypoint.new(1, T.Accent)}), Parent = mst})
	self:Spin(mg, 50)
	local Sc = New("UIScale", {Scale = self.Fit, Parent = Main})
	win.Main, win.Scale, win.MainStroke = Main, Sc, mst
	self:Connect(Camera:GetPropertyChangedSignal("ViewportSize"), function()
		self.Fit = calcFit()
		if win.Open then Sc.Scale = self.Fit end
	end)

	---------------- sidebar
	local Side = New("Frame", {BackgroundColor3 = T.Panel, BorderSizePixel = 0, Size = UDim2.new(0, 170, 1, 0), Parent = Main})
	New("Frame", {BackgroundColor3 = T.Stroke, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 1, 1, 0), Parent = Side})
	local hdr = New("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 62), Parent = Side})
	local logoBox = New("Frame", {BackgroundColor3 = T.Bg, Position = UDim2.fromOffset(12, 11), Size = UDim2.fromOffset(40, 40), Parent = hdr})
	Corner(logoBox, 9); Stroke(logoBox, T.Accent, 1.5)
	self.MakeLogo(logoBox, UDim2.fromOffset(32, 32), UDim2.fromOffset(4, 4), o.Logo)
	local nm = New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(60, 10), Size = UDim2.new(1, -64, 0, 20),
		Font = Enum.Font.GothamBlack, TextSize = 15, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, RichText = true,
		Text = o.Name or 'THOR<font color="rgb(0,200,255)">VEN</font> Hub', Parent = hdr})
	local function Pill(parent, text, pos, col)
		local p = New("Frame", {BackgroundColor3 = T.Bg, Position = pos, Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, Parent = parent})
		Corner(p, 9); Stroke(p, col or T.Stroke, 1); Pad(p, 8, 0, 8, 0)
		local l = New("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
			Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = T.Text, Text = text, Parent = p})
		return p, l
	end
	Pill(hdr, "v" .. self.Version, UDim2.fromOffset(60, 33), T.Stroke)
	Pill(hdr, o.Tier or "Premium", UDim2.fromOffset(112, 33), T.Accent)

	win.TabList = New("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(8, 66),
		Size = UDim2.new(1, -16, 1, -190), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0, Parent = Side})
	List(win.TabList, 4)
	win.BottomHolder = New("Frame", {BackgroundTransparency = 1, Position = UDim2.new(0, 8, 1, -48), Size = UDim2.new(1, -16, 0, 40), Parent = Side})

	local prof = New("Frame", {BackgroundColor3 = T.Card, Position = UDim2.new(0, 8, 1, -116), Size = UDim2.new(1, -16, 0, 60), Parent = Side})
	Corner(prof, 12); Stroke(prof, T.Stroke, 1)
	local av = New("ImageLabel", {BackgroundColor3 = T.Card2, Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(40, 40), Parent = prof})
	Corner(av, 1000); Stroke(av, T.Accent, 1.5)
	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok then av.Image = img end
	end)
	local dot = New("Frame", {BackgroundColor3 = T.Good, Position = UDim2.fromOffset(38, 38), Size = UDim2.fromOffset(11, 11), Parent = prof})
	Corner(dot, 6); Stroke(dot, T.Card, 2)
	Pill(prof, o.Tier or "Premium", UDim2.fromOffset(58, 11), T.Accent)
	New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(58, 33), Size = UDim2.new(1, -62, 0, 16),
		Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, Text = LP.DisplayName, Parent = prof})

	---------------- content
	local Content = New("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(170, 0), Size = UDim2.new(1, -170, 1, 0), Parent = Main})
	local Top = New("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 56), Parent = Content})
	win.Title = New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(20, 0), Size = UDim2.new(1, -270, 1, 0),
		Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = "", Parent = Top})

	local btns = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -12, 0, 28),
		Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, Parent = Top})
	New("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center, Parent = btns})

	local dc = New("TextButton", {Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(100, 34), BackgroundColor3 = T.Card,
		LayoutOrder = 1, Parent = btns})
	Corner(dc, 9); local dcs = Stroke(dc, T.Stroke, 1); Ripple(dc)
	local face = New("Frame", {AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 10, .5, 0), Size = UDim2.fromOffset(18, 16),
		BackgroundColor3 = T.Accent, Parent = dc})
	Corner(face, 7)
	for _, x in ipairs({4, 10}) do
		local e = New("Frame", {BackgroundColor3 = T.Bg, Position = UDim2.fromOffset(x, 6), Size = UDim2.fromOffset(4, 5), Parent = face})
		Corner(e, 2)
	end
	New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -38, 1, 0), Font = Enum.Font.GothamBold,
		TextSize = 12, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = "Discord", Parent = dc})
	Hover(dc, {BackgroundColor3 = T.Card2}, {BackgroundColor3 = T.Card}, dcs, {Color = T.Accent}, {Color = T.Stroke})
	dc.MouseButton1Click:Connect(function()
		local link = o.Discord or "https://discord.gg/"
		pcall(function() setclipboard(link) end)
		Library:Notify({Title = "Discord", Content = {EN = "Invite link copied!", TH = "คัดลอกลิงก์เชิญแล้ว!"}, Type = "success"})
	end)

	local function IconBtn(kind, order)
		local b = New("TextButton", {Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(34, 34), BackgroundColor3 = T.Card,
			LayoutOrder = order, Parent = btns})
		Corner(b, 9); local s = Stroke(b, T.Stroke, 1); DrawIcon(kind, b); Ripple(b)
		Hover(b, {BackgroundColor3 = T.Card2}, {BackgroundColor3 = T.Card}, s,
			{Color = kind == "close" and T.Bad or T.Accent}, {Color = T.Stroke})
		return b
	end
	local sBtn, mBtn, cBtn = IconBtn("search", 2), IconBtn("min", 3), IconBtn("close", 4)

	-- search bar
	local SBar = New("Frame", {BackgroundColor3 = T.Card, Position = UDim2.fromOffset(16, 11), Size = UDim2.new(0, 0, 0, 34),
		ClipsDescendants = true, Visible = false, Parent = Top})
	Corner(SBar, 9); Stroke(SBar, T.Accent, 1.2)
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
			Tween(SBar, .4, {Size = UDim2.new(1, -250, 0, 34)})
			SBox:CaptureFocus()
		else
			SBox.Text = ""
			Tween(SBar, .3, {Size = UDim2.new(0, 0, 0, 34)})
			task.delay(.3, function() if not searching then SBar.Visible = false end end)
		end
		Tween(win.Title, .2, {TextTransparency = v and 1 or 0})
	end
	sBtn.MouseButton1Click:Connect(function() SetSearch(not searching) end)
	SBox:GetPropertyChangedSignal("Text"):Connect(function()
		if win.Current then win.Current:Filter(SBox.Text) end
	end)

	win.Pages = New("Frame", {BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(12, 56),
		Size = UDim2.new(1, -24, 1, -100), Parent = Content})

	-- footer
	local foot = New("Frame", {BackgroundTransparency = 1, Position = UDim2.new(0, 0, 1, -40), Size = UDim2.new(1, 0, 0, 40), Parent = Content})
	New("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 0), Size = UDim2.fromOffset(150, 40), Font = Enum.Font.Gotham,
		TextSize = 11, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Left, Text = "THORVEN Hub  v" .. self.Version, Parent = foot})
	local fr = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, -12, .5, 0),
		Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, Parent = foot})
	New("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center, Parent = fr})
	local hide = New("TextButton", {Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(96, 28), BackgroundColor3 = T.Card,
		LayoutOrder = 1, Parent = fr})
	Corner(hide, 8); local hs = Stroke(hide, T.Stroke, 1); Ripple(hide)
	local hl = New("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBold, TextSize = 12,
		TextColor3 = T.Text, Parent = hide})
	Bind(hl, {EN = "Hide GUI", TH = "ซ่อน UI"})
	Hover(hide, {BackgroundColor3 = T.Card2}, {BackgroundColor3 = T.Card}, hs, {Color = T.Accent}, {Color = T.Stroke})
	local chips = {}
	local function refreshChips()
		for code, c in pairs(chips) do
			local a = code == Library.Lang
			Tween(c[1], .25, {BackgroundColor3 = a and T.AccentDark or T.Card, TextColor3 = a and T.Text or T.Sub})
			Tween(c[2], .25, {Color = a and T.Accent or T.Stroke})
		end
	end
	for i, code in ipairs({"TH", "EN"}) do
		local b = New("TextButton", {Text = code, AutoButtonColor = false, Font = Enum.Font.GothamBold, TextSize = 11,
			Size = UDim2.fromOffset(40, 28), BackgroundColor3 = T.Card, TextColor3 = T.Sub, LayoutOrder = i + 1, Parent = fr})
		Corner(b, 8); Ripple(b)
		chips[code] = {b, Stroke(b, T.Stroke, 1.5)}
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
		Tween(Main, .45, {Size = UDim2.fromOffset(W, minimized and 56 or H)}, Back)
	end)
	cBtn.MouseButton1Click:Connect(function() win:SetOpen(false) end)
	hide.MouseButton1Click:Connect(function() win:SetOpen(false) end)

	---------------- logo toggle button (กรอบสี่เหลี่ยมสีฟ้า + โลโก้)
	local Tg = New("TextButton", {Name = "ToggleButton", Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0, .5),
		Position = UDim2.new(0, 16, .5, 0), Size = UDim2.fromOffset(58, 58), BackgroundColor3 = T.Bg, ZIndex = 50, Parent = gui})
	Corner(Tg, 10)
	local tst = Stroke(Tg, Color3.new(1, 1, 1), 2.5)
	local tg = New("UIGradient", {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, T.Accent),
		ColorSequenceKeypoint.new(.5, Color3.fromRGB(10, 70, 110)), ColorSequenceKeypoint.new(1, T.Accent)}), Parent = tst})
	self:Spin(tg, 90)
	self.MakeLogo(Tg, UDim2.fromOffset(42, 42), UDim2.fromOffset(8, 8), o.Logo)
	local tsc = New("UIScale", {Parent = Tg})
	Tg.MouseEnter:Connect(function() Tween(tsc, .25, {Scale = 1.1}, Back) end)
	Tg.MouseLeave:Connect(function() Tween(tsc, .25, {Scale = 1}, Back) end)
	Tg.MouseButton1Down:Connect(function() Tween(tsc, .1, {Scale = .92}) end)
	Tg.MouseButton1Up:Connect(function() Tween(tsc, .3, {Scale = 1.1}, Back) end)
	local moved = Drag(Tg, Tg, function() return 1 end)
	Tg.MouseButton1Click:Connect(function() if not moved() then win:Toggle() end end)
	task.spawn(function() -- ping ring
		while Tg.Parent do
			local ring = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
				Size = UDim2.fromScale(1, 1), ZIndex = 49, Parent = Tg})
			Corner(ring, 10)
			local rs = Stroke(ring, T.Accent, 2, .2)
			Tween(ring, 1.4, {Size = UDim2.fromScale(1.6, 1.6)}, Quint)
			Tween(rs, 1.4, {Transparency = 1})
			task.delay(1.5, function() ring:Destroy() end)
			task.wait(2.6)
		end
	end)
	Tg.BackgroundTransparency = 1; tst.Transparency = 1
	Tween(Tg, .6, {BackgroundTransparency = 0}); Tween(tst, .6, {Transparency = 0})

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

	-- open animation
	win:SetOpen(true)
	return win
end

return Library
