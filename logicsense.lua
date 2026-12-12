--[[
 _                 _
| |  ___    __ _  (_)  ___  ___   ___  _ __    ___   ___
| | / _ \  / _` | | | / __|/ __| / _ \| '_ \  / __| / _ \
| || (_) || (_| | | || (__ \__ \|  __/| | | | \__ \|  __/
|_| \___/  \__, | |_| \___||___/ \___||_| |_| |___/ \___|
           |___/
]]

-- logicsense: loading screen + full script in ONE file. Paste into your executor and run.

---------------------------------------------------------------- environment
local env = (getgenv and getgenv()) or _G
if env.__logicsense_loading then
	return
end
if env.__logicsense_loaded and not env.logicsense_force then
	warn("[logicsense] already loaded (set getgenv().logicsense_force = true to load again)")
	return
end
env.__logicsense_loading = true

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local function try(fn, ...)
	local ok, a, b = pcall(fn, ...)
	if ok then
		return a, b
	end
	return nil, a
end

---------------------------------------------------------------- loading screen
local ACCENT = Color3.fromRGB(150, 172, 62)
local gui, bar, status, glow

local function parentGui(g)
	local target
	if type(gethui) == "function" then
		target = try(gethui)
	end
	if not target then
		local ok = pcall(function()
			g.Parent = CoreGui
		end)
		if ok and g.Parent then
			return
		end
		target = Players.LocalPlayer:WaitForChild("PlayerGui")
	end
	g.Parent = target
end

local function buildSplash()
	gui = Instance.new("ScreenGui")
	gui.Name = "logicsense_loader"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 2000
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	if type(syn) == "table" and syn.protect_gui then
		pcall(syn.protect_gui, gui)
	end

	local card = Instance.new("Frame")
	card.Name = "Card"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Size = UDim2.fromOffset(340, 118)
	card.BackgroundColor3 = Color3.fromRGB(13, 13, 14)
	card.BorderSizePixel = 0
	card.Parent = gui
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)
	local stroke = Instance.new("UIStroke", card)
	stroke.Color = Color3.fromRGB(46, 46, 50)

	local line = Instance.new("Frame")
	line.Size = UDim2.new(1, 0, 0, 2)
	line.BackgroundColor3 = ACCENT
	line.BorderSizePixel = 0
	line.Parent = card
	local lg = Instance.new("UIGradient", line)
	lg.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.85),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(1, 0.85),
	})

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromOffset(0, 16)
	title.Size = UDim2.new(1, 0, 0, 34)
	title.Font = Enum.Font.GothamBold
	title.Text = "logicsense"
	title.TextSize = 30
	title.TextColor3 = Color3.fromRGB(238, 238, 240)
	title.Parent = card
	glow = Instance.new("UIStroke", title)
	glow.Color = ACCENT
	glow.Thickness = 1
	glow.Transparency = 0.7

	status = Instance.new("TextLabel")
	status.BackgroundTransparency = 1
	status.Position = UDim2.fromOffset(0, 58)
	status.Size = UDim2.new(1, 0, 0, 18)
	status.Font = Enum.Font.Gotham
	status.Text = "starting..."
	status.TextSize = 13
	status.TextColor3 = Color3.fromRGB(150, 150, 156)
	status.Parent = card

	local track = Instance.new("Frame")
	track.AnchorPoint = Vector2.new(0.5, 0)
	track.Position = UDim2.new(0.5, 0, 0, 90)
	track.Size = UDim2.new(1, -48, 0, 5)
	track.BackgroundColor3 = Color3.fromRGB(36, 36, 38)
	track.BorderSizePixel = 0
	track.Parent = card
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
	bar = Instance.new("Frame")
	bar.Size = UDim2.fromScale(0, 1)
	bar.BackgroundColor3 = ACCENT
	bar.BorderSizePixel = 0
	bar.Parent = track
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	card.BackgroundTransparency = 1
	stroke.Transparency = 1
	parentGui(gui)
	TweenService:Create(card, TweenInfo.new(0.25), { BackgroundTransparency = 0 }):Play()
	TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0 }):Play()
end

local shownProgress = 0
local function step(text, progress, color)
	if status then
		status.Text = text
		status.TextColor3 = color or Color3.fromRGB(150, 150, 156)
	end
	if bar then
		shownProgress = progress
		TweenService:Create(bar, TweenInfo.new(0.35, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(progress, 1) }):Play()
	end
end

local function closeSplash(delay)
	task.delay(delay or 0.4, function()
		if not gui then
			return
		end
		local card = gui:FindFirstChild("Card")
		if card then
			TweenService:Create(card, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
			for _, d in ipairs(card:GetDescendants()) do
				if d:IsA("TextLabel") then
					TweenService:Create(d, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
				elseif d:IsA("Frame") then
					TweenService:Create(d, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
				elseif d:IsA("UIStroke") then
					TweenService:Create(d, TweenInfo.new(0.3), { Transparency = 1 }):Play()
				end
			end
		end
		task.wait(0.4)
		if gui then
			gui:Destroy()
			gui = nil
		end
	end)
end

local function fail(message)
	warn("[logicsense] " .. message)
	step(message, 1, Color3.fromRGB(220, 90, 80))
	if bar then
		bar.BackgroundColor3 = Color3.fromRGB(220, 90, 80)
	end
	env.__logicsense_loading = nil
	closeSplash(5)
end

---------------------------------------------------------------- the script
local function __logicsense_main()

--[[
    Bundle.lua - SkeetUI + Graphics + demo in ONE script (no ModuleScripts needed).
    Run it with:  loadstring(<this file's source>)()
    See Loader.lua for the one-liner.
]]

local __mods, __cache = {}, {}
local function __require(name)
	if __cache[name] == nil then
		__cache[name] = __mods[name]()
	end
	return __cache[name]
end

-------------------------------------------------------------------- SkeetUI
__mods.SkeetUI = function()
--!nocheck
--[[
    SkeetUI - a gamesense/skeet-styled UI library for Roblox (Luau)

    Setup (Roblox Studio):
      1. Insert a ModuleScript named "SkeetUI" (e.g. in StarterPlayerScripts) and paste this file in it.
      2. Require it from a LocalScript (see Example.client.lua).

    API overview:
      local Window = Library:CreateWindow({ Title = "...", Size = Vector2.new(790, 560), ToggleKey = Enum.KeyCode.RightShift })
      local Tab    = Window:AddTab("Main")
      local Group  = Tab:AddGroup("General", "Left")        -- "Left" | "Right"

      Group:AddToggle(flag, { Text, Default, Callback, Color = Color3 })      -- Color adds a color picker swatch
      Group:AddSlider(flag, { Text, Min, Max, Default, Increment, Suffix, Callback })
      Group:AddDropdown(flag, { Text, Values, Default, Multi, Callback })
      Group:AddKeybind(flag, { Text, Default = "E", Mode = "Toggle"|"Hold", Callback })
      Group:AddTextbox(flag, { Text, Default, Placeholder, Callback })
      Group:AddColorPicker(flag, { Text, Default, Callback })
      Group:AddButton(text, callback)
      Group:AddLabel(text)

      Library.Flags[flag]            -- current value of any option
      Library.Options[flag]          -- the option object  (:Set(v), :OnChanged(fn), .Value)
      Library:Notify(text, seconds)
      Library:SetWatermark(text)     -- Library:SetWatermark(nil) hides it
      Library:ExportConfig() / Library:ImportConfig(json)   -- JSON string in/out
      Library:Unload()
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local Library = {
	Flags = {},
	Options = {},
	Font = Enum.Font.Arial, -- closest built-in match to gamesense's Tahoma/Verdana
	TextSize = 13,
	FPS = 60,
	FrameMs = 16.7,
	MenuVisible = true,
	_conns = {},
	_kbs = {},
	_stats = {},
}

local THEME = {
	Outer = Color3.fromRGB(7, 7, 8),
	Line = Color3.fromRGB(46, 46, 50),
	Border = Color3.fromRGB(38, 38, 41),
	Background = Color3.fromRGB(13, 13, 14),
	Sidebar = Color3.fromRGB(8, 8, 9),
	SideSel = Color3.fromRGB(19, 19, 21),
	Group = Color3.fromRGB(38, 38, 41),
	Control = Color3.fromRGB(24, 24, 26),
	ControlHover = Color3.fromRGB(32, 32, 35),
	Off = Color3.fromRGB(62, 62, 66),
	Track = Color3.fromRGB(36, 36, 38),
	Text = Color3.fromRGB(204, 204, 206),
	TextDim = Color3.fromRGB(138, 138, 142),
	TextBright = Color3.fromRGB(238, 238, 240),
	Accent = Color3.fromRGB(150, 172, 62),
	AccentDark = Color3.fromRGB(96, 112, 40),
}

local GRADIENT = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(55, 177, 218)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(201, 84, 192)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(204, 227, 53)),
})

local LEFT = Enum.TextXAlignment.Left
local RIGHT = Enum.TextXAlignment.Right
local CENTER = Enum.TextXAlignment.Center

---------------------------------------------------------------- helpers
local function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(Library._conns, c)
	return c
end

local function New(class, props, children)
	local inst = Instance.new(class)
	if inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
	end
	if class == "TextLabel" or class == "TextButton" or class == "TextBox" then
		inst.Font = Library.Font
		inst.TextSize = Library.TextSize
		inst.TextColor3 = THEME.Text
		inst.TextStrokeColor3 = Color3.new(0, 0, 0) -- gamesense-style text shadow
		inst.TextStrokeTransparency = 1
		inst.BackgroundTransparency = 1
		inst.TextXAlignment = LEFT
		if class == "TextButton" then
			inst.AutoButtonColor = false
			inst.Text = ""
		end
	end
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then
			parent = v
		else
			inst[k] = v
		end
	end
	for _, ch in ipairs(children or {}) do
		ch.Parent = inst
	end
	inst.Parent = parent
	return inst
end

local function Pad(l, t, r, b)
	return New("UIPadding", {
		PaddingLeft = UDim.new(0, l or 0),
		PaddingTop = UDim.new(0, t or 0),
		PaddingRight = UDim.new(0, r or 0),
		PaddingBottom = UDim.new(0, b or 0),
	})
end

local function GradBar(parent, height)
	-- thin accent strip under the top edge, fading out toward both ends
	return New("Frame", {
		BackgroundColor3 = THEME.Accent,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, height or 2),
		ZIndex = 5,
		Parent = parent,
	}, {
		New("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.85),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(1, 0.85),
			}),
		}),
	})
end

-- vertical accent gradient fill
local function AccentFill(parent)
	return New("Frame", {
		BackgroundColor3 = THEME.Accent,
		Size = UDim2.fromScale(1, 1),
		Parent = parent,
	})
end

-- 3-layer panel (black border, grey border, background)
local function Panel(parent, size)
	local outer = New("Frame", {
		BackgroundColor3 = THEME.Outer,
		Size = UDim2.fromOffset(size.X, size.Y),
		Parent = parent,
	})
	local mid = New("Frame", {
		BackgroundColor3 = THEME.Group,
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		Parent = outer,
	})
	local inner = New("Frame", {
		BackgroundColor3 = THEME.Background,
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		Parent = mid,
	})
	return outer, inner
end

local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end

local function isMove(i)
	return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

-- calls onMove(position) while the pointer is held on `handle`.
-- Performance: ONE shared InputChanged/InputEnded connection (made in Library:_Init)
-- instead of two per slider / color picker, so mouse movement stays cheap.
local activeDrag = nil
local activeScroll = nil
local function Dragger(handle, onMove)
	handle.InputBegan:Connect(function(i)
		if isPress(i) then
			activeDrag = onMove
			-- touch: stop the page from scrolling while a slider / picker is being dragged
			local sf = handle:FindFirstAncestorOfClass("ScrollingFrame")
			if sf then
				sf.ScrollingEnabled = false
				activeScroll = sf
			end
			onMove(i.Position)
		end
	end)
end

local function MakeDraggable(handle, target)
	local dragging, startMouse, startPos = false, nil, nil
	handle.InputBegan:Connect(function(i)
		if isPress(i) then
			dragging, startMouse, startPos = true, i.Position, target.Position
		end
	end)
	connect(UIS.InputChanged, function(i)
		if dragging and isMove(i) then
			local d = i.Position - startMouse
			target.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y
			)
		end
	end)
	connect(UIS.InputEnded, function(i)
		if isPress(i) then
			dragging = false
		end
	end)
end

---------------------------------------------------------------- popups
local function ClosePopup()
	if Library._popup then
		Library._popup.Visible = false
		Library._popup = nil
	end
	if Library.Catcher then
		Library.Catcher.Visible = false
	end
end

local function OpenPopup(frame)
	ClosePopup()
	Library._popup = frame
	frame.Visible = true
	Library.Catcher.Visible = true
end

---------------------------------------------------------------- option base
local function Fire(obj)
	if obj.Flag then
		Library.Flags[obj.Flag] = obj.Value
	end
	if obj.Callback then
		task.spawn(obj.Callback, obj.Value)
	end
	for _, fn in ipairs(obj._changed) do
		task.spawn(fn, obj.Value)
	end
end

local function Base(flag, o, value, typ)
	local obj = {
		Flag = flag,
		Value = value,
		Default = o.Default,
		Text = o.Text,
		Callback = o.Callback,
		NoConfig = o.NoConfig, -- not saved/loaded in configs (UI-only options)
		NoReset = o.NoReset, -- not touched when a config resets toggles
		_changed = {},
		Type = typ,
	}
	function obj:OnChanged(fn)
		table.insert(self._changed, fn)
	end
	if flag then
		Library.Flags[flag] = value
		Library.Options[flag] = obj
	end
	return obj
end

---------------------------------------------------------------- init
function Library:_Init()
	if self.Gui then
		return
	end
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	self.Gui = New("ScreenGui", {
		Name = "SkeetUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 1000,
		Parent = playerGui,
	})
	self.Catcher = New("TextButton", {
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 90,
		Parent = self.Gui,
	})
	self.Catcher.MouseButton1Click:Connect(ClosePopup)
	self.Catcher.MouseButton2Click:Connect(ClosePopup)

	-- shared drag dispatcher
	connect(UIS.InputChanged, function(i)
		if activeDrag and isMove(i) then
			activeDrag(i.Position)
		end
	end)
	connect(UIS.InputEnded, function(i)
		if activeDrag and isPress(i) then
			activeDrag = nil
			if activeScroll then
				activeScroll.ScrollingEnabled = true
				activeScroll = nil
			end
		end
	end)

	-- popups (dropdowns, color pickers) live in their own layer so they can be scaled with the window
	self.Touch = UIS.TouchEnabled and not UIS.KeyboardEnabled
	self.Scale = 1
	self.PopLayer = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(),
		ZIndex = 100,
		Parent = self.Gui,
	})
	self.PopScale = New("UIScale", { Parent = self.PopLayer })

	-- one stats ticker for the whole UI (watermark, live stats, auto booster all read from it)
	self._stats = {}
	local acc, frames = 0, 0
	connect(RunService.Heartbeat, function(dt)
		acc += dt
		frames += 1
		if acc >= 0.5 then
			self.FPS = math.floor(frames / acc + 0.5)
			self.FrameMs = 1000 * acc / frames
			acc, frames = 0, 0
			for _, fn in ipairs(self._stats) do
				pcall(fn, self.FPS, self.FrameMs)
			end
		end
	end)

	self.NotifyHolder = New("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(320, 400),
		ZIndex = 120,
		Parent = self.Gui,
	}, {
		New("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
end

---------------------------------------------------------------- notifications / watermark
function Library:Notify(text, duration)
	self:_Init()
	local w = TextService:GetTextSize(text, self.TextSize, self.Font, Vector2.new(1000, 100)).X + 30
	-- the row keeps its slot in the list; the panel slides in/out inside it
	local row = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(w, 26),
		ClipsDescendants = true,
		ZIndex = 120,
		Parent = self.NotifyHolder,
	})
	local outer, inner = Panel(row, Vector2.new(w, 26))
	outer.ZIndex = 120
	outer.Position = UDim2.fromOffset(-w - 8, 0)
	GradBar(inner, 2)
	New("Frame", {
		BackgroundColor3 = THEME.Accent,
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.new(0, 2, 1, -2),
		Parent = inner,
	})
	New("TextLabel", {
		Text = text,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(11, 1),
		TextColor3 = THEME.TextBright,
		Parent = inner,
	})
	TweenService:Create(outer, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.fromOffset(0, 0),
	}):Play()
	task.delay(duration or 3, function()
		if not outer.Parent then
			return
		end
		local t = TweenService:Create(outer, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = UDim2.fromOffset(-w - 8, 0),
		})
		t.Completed:Once(function()
			if row.Parent then
				row:Destroy()
			end
		end)
		t:Play()
	end)
end

-- fn(fps, frameMs) is called every 0.5s from the shared ticker
function Library:OnStats(fn)
	self:_Init()
	table.insert(self._stats, fn)
end

---------------------------------------------------------------- keybind list overlay (gamesense hotkey list)
function Library:_UpdateKeyList()
	local kl = self._keylist
	if not kl or not kl.holder.Visible then
		return
	end
	for _, c in ipairs(kl.content:GetChildren()) do
		if c:IsA("TextLabel") then
			c:Destroy()
		end
	end
	local n = 0
	for _, K in ipairs(self._kbs) do
		if K.State and K.Mode ~= "Always" then
			n += 1
			New("TextLabel", {
				Text = string.format("[%s] %s", K.Mode == "Hold" and "holding" or "toggled", K.ListText or "?"),
				TextColor3 = THEME.TextBright,
				Size = UDim2.new(1, 0, 0, 14),
				LayoutOrder = n,
				Parent = kl.content,
			})
		end
	end
end

function Library:SetKeybindList(on)
	self:_Init()
	if not on then
		if self._keylist then
			self._keylist.holder.Visible = false
		end
		return
	end
	if not self._keylist then
		local holder = New("Frame", {
			BackgroundColor3 = THEME.Outer,
			Position = UDim2.new(0, 12, 0.45, 0),
			Size = UDim2.fromOffset(170, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 110,
			Parent = self.Gui,
		}, { Pad(1, 1, 1, 1) })
		local inner = New("Frame", {
			BackgroundColor3 = THEME.Background,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Parent = holder,
		})
		GradBar(inner, 2)
		New("TextLabel", {
			Text = "keybinds",
			TextXAlignment = CENTER,
			TextColor3 = THEME.TextBright,
			Position = UDim2.fromOffset(0, 3),
			Size = UDim2.new(1, 0, 0, 16),
			Parent = inner,
		})
		local content = New("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 20),
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Parent = inner,
		}, {
			New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
			Pad(8, 0, 8, 6),
		})
		self._keylist = { holder = holder, content = content }
	end
	self._keylist.holder.Visible = true
	self:_UpdateKeyList()
end

function Library:SetWatermark(text)
	self:_Init()
	if not text then
		if self._wm then
			self._wm.Visible = false
		end
		return
	end
	self._wmText = text
	if not self._wm then
		local outer = New("Frame", {
			BackgroundColor3 = THEME.Outer,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 12),
			Size = UDim2.fromOffset(0, 24),
			AutomaticSize = Enum.AutomaticSize.X,
			ZIndex = 110,
			Parent = self.Gui,
		}, { Pad(1, 1, 1, 1) })
		local inner = New("Frame", {
			BackgroundColor3 = THEME.Background,
			Size = UDim2.fromOffset(0, 22),
			AutomaticSize = Enum.AutomaticSize.X,
			Parent = outer,
		})
		GradBar(inner, 2)
		self._wmLabel = New("TextLabel", {
			Size = UDim2.fromOffset(0, 22),
			AutomaticSize = Enum.AutomaticSize.X,
			TextColor3 = THEME.TextBright,
			Parent = inner,
		}, { Pad(9, 2, 9, 0) })
		self._wm = outer

		self:OnStats(function(fps)
			if self._wm and self._wm.Visible and self._wmLabel then
				self._wmLabel.Text = (self._wmText or "") .. " | " .. fps .. " fps"
			end
		end)
	end
	self._wm.Visible = true
	self._wmLabel.Text = text
end

---------------------------------------------------------------- config
function Library:ExportConfig()
	local data = {}
	for flag, opt in pairs(self.Options) do
		if opt.NoConfig then
			continue
		end
		local v = opt.Value
		if typeof(v) == "Color3" then
			v = { __color = v:ToHex() }
		elseif typeof(v) == "EnumItem" then
			v = { __key = v.Name }
		elseif v == nil then
			continue
		end
		data[flag] = v
	end
	return HttpService:JSONEncode(data)
end

function Library:ImportConfig(json)
	local ok, data = pcall(HttpService.JSONDecode, HttpService, json)
	if not ok or type(data) ~= "table" then
		return false
	end
	return self:ApplyConfig(data, false)
end

-- data = { flag = value }, values may be Color3 / {__color=hex} / {__key=name}.
-- reset = true switches every other toggle back to its default first.
-- Dropdowns are applied first, then sliders/colors, then toggles, so presets never overwrite explicit values.
function Library:ApplyConfig(data, reset)
	if type(data) ~= "table" then
		return false
	end
	if reset then
		for flag, opt in pairs(self.Options) do
			if opt.Type == "Toggle" and not opt.NoConfig and not opt.NoReset and data[flag] == nil and opt.Set then
				pcall(opt.Set, opt, opt.Default == true)
			end
		end
	end
	local order = { Dropdown = 1, Textbox = 2, Keybind = 2, Slider = 3, ColorPicker = 3, Toggle = 4 }
	local list = {}
	for flag, v in pairs(data) do
		local opt = self.Options[flag]
		if opt and opt.Set and not opt.NoConfig then
			if type(v) == "table" and v.__color then
				v = Color3.fromHex(v.__color)
			elseif type(v) == "table" and v.__key then
				v = v.__key
			end
			-- skip options that already hold this value (keeps config loads fast: no pointless callbacks)
			if type(v) == "table" or opt.Value ~= v then
				list[#list + 1] = { flag, opt, v }
			end
		end
	end
	table.sort(list, function(a, b)
		local oa, ob = order[a[2].Type] or 3, order[b[2].Type] or 3
		if oa ~= ob then
			return oa < ob
		end
		return a[1] < b[1]
	end)
	for _, e in ipairs(list) do
		pcall(e[2].Set, e[2], e[3])
	end
	return true
end

function Library:Unload()
	if self._restoreIcon then
		self._restoreIcon()
		self._restoreIcon = nil
	end
	for _, c in ipairs(self._conns) do
		c:Disconnect()
	end
	table.clear(self._conns)
	if self.Gui then
		self.Gui:Destroy()
	end
	self.Gui, self.Catcher, self._wm, self._wmLabel, self._popup = nil, nil, nil, nil, nil
	self.PopLayer, self.PopScale = nil, nil
	self._keylist, self._kbs, self._stats = nil, {}, {}
	activeDrag, activeScroll = nil, nil
	table.clear(self.Flags)
	table.clear(self.Options)
end

---------------------------------------------------------------- color picker
local function AddColorPicker(parent, flag, o, rightOffset)
	o = o or {}
	local P = Base(flag, o, o.Default or Color3.new(1, 1, 1), "ColorPicker")
	local h, s, v = P.Value:ToHSV()

	local swOuter = New("Frame", {
		BackgroundColor3 = THEME.Outer,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -(rightOffset or 0), 0, 3),
		Size = UDim2.fromOffset(20, 10),
		Parent = parent,
	})
	local sw = New("TextButton", {
		BackgroundColor3 = P.Value,
		BackgroundTransparency = 0,
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		Parent = swOuter,
	})

	local pop, inner = Panel(Library.PopLayer, Vector2.new(164, 132))
	pop.Visible = false
	pop.ZIndex = 100

	local sv = New("Frame", {
		BackgroundColor3 = Color3.fromHSV(h, 1, 1),
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.fromOffset(144, 90),
		Parent = inner,
	})
	local white = New("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), Parent = sv })
	New("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })
	local black = New("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), Size = UDim2.fromScale(1, 1), Parent = sv })
	New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = black })
	local svMark = New("Frame", {
		BackgroundColor3 = Color3.new(1, 1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(5, 5),
		ZIndex = 3,
		Parent = sv,
	}, { New("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1 }) })

	local hue = New("Frame", {
		BackgroundColor3 = Color3.new(1, 1, 1),
		Position = UDim2.fromOffset(8, 106),
		Size = UDim2.fromOffset(144, 12),
		Parent = inner,
	})
	New("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
			ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
			ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
			ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
			ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
			ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
			ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
		}),
		Parent = hue,
	})
	local hueMark = New("Frame", {
		BackgroundColor3 = Color3.new(1, 1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(3, 14),
		ZIndex = 3,
		Parent = hue,
	}, { New("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1 }) })

	local function update(fire)
		P.Value = Color3.fromHSV(h, s, v)
		sw.BackgroundColor3 = P.Value
		sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		svMark.Position = UDim2.fromScale(s, 1 - v)
		hueMark.Position = UDim2.fromScale(h, 0.5)
		if fire then
			Fire(P)
		end
	end
	update(false)

	Dragger(sv, function(pos)
		s = math.clamp((pos.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
		v = 1 - math.clamp((pos.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
		update(true)
	end)
	Dragger(hue, function(pos)
		h = math.clamp((pos.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 0.999)
		update(true)
	end)

	function P:Set(c)
		if typeof(c) == "string" then
			c = Color3.fromHex(c)
		end
		h, s, v = c:ToHSV()
		update(true)
	end

	sw.MouseButton1Click:Connect(function()
		local ap = sw.AbsolutePosition
		local s = Library.Scale
		local gs = Library.Gui.AbsoluteSize
		local x = math.clamp(ap.X - 142 * s, 4, math.max(4, gs.X - 168 * s))
		local y = math.clamp(ap.Y + 14 * s, 4, math.max(4, gs.Y - 136 * s))
		pop.Position = UDim2.fromOffset(x / s, y / s)
		OpenPopup(pop)
	end)
	return P
end

---------------------------------------------------------------- window
function Library:CreateWindow(opts)
	opts = opts or {}
	self:_Init()

	local size = opts.Size or Vector2.new(620, 420)
	local Window = { Tabs = {}, ToggleKey = opts.ToggleKey or Enum.KeyCode.RightShift }

	local root = New("Frame", {
		Name = "Window",
		BackgroundColor3 = THEME.Outer,
		Size = UDim2.fromOffset(size.X, size.Y),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		ZIndex = 1,
		Parent = self.Gui,
	})
	-- MOBILE / SMALL SCREENS: scale the whole window (and its popups) down to fit the viewport
	local winScale = New("UIScale", { Parent = root })
	local function fit()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local s = math.clamp(math.min((vp.X - 16) / size.X, (vp.Y - 16) / size.Y), 0.4, 1)
		Library.Scale = s
		winScale.Scale = s
		if Library.PopScale then
			Library.PopScale.Scale = s
		end
	end
	-- re-fit on viewport size changes AND if the game ever swaps CurrentCamera (rotation, some custom camera systems)
	local function bindCamera()
		local cam = workspace.CurrentCamera
		if cam then
			connect(cam:GetPropertyChangedSignal("ViewportSize"), fit)
		end
	end
	fit()
	bindCamera()
	connect(workspace:GetPropertyChangedSignal("CurrentCamera"), function()
		fit()
		bindCamera()
	end)
	local function layer(color, inset, z)
		return New("Frame", {
			BackgroundColor3 = color,
			Position = UDim2.fromOffset(inset, inset),
			Size = UDim2.new(1, -inset * 2, 1, -inset * 2),
			ZIndex = z,
			Parent = root,
		})
	end
	-- soft drop shadow: three stacked, increasingly faint frames just outside the window edge
	for i, pad in ipairs({ 5, 11, 18 }) do
		New("Frame", {
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.72 + i * 0.08,
			Position = UDim2.fromOffset(-pad, -pad + 4),
			Size = UDim2.new(1, pad * 2, 1, pad * 2),
			ZIndex = 0,
			Parent = root,
		}, { New("UICorner", { CornerRadius = UDim.new(0, pad) }) })
	end
	layer(THEME.Border, 1, 1)
	local body = layer(THEME.Background, 2, 4)
	body.ClipsDescendants = true

	local modal = New("TextButton", { Size = UDim2.new(), Modal = true, Parent = root })

	GradBar(body, 2)

	local dragZone = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), ZIndex = 3, Parent = body })
	MakeDraggable(dragZone, root)

	-- sidebar
	local sidebar = New("Frame", {
		BackgroundColor3 = THEME.Sidebar,
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.new(0, 56, 1, -2),
		Parent = body,
	}, { New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })
	New("Frame", {
		BackgroundColor3 = THEME.Border,
		Position = UDim2.new(0, 55, 0, 2),
		Size = UDim2.new(0, 1, 1, -2),
		ZIndex = 2,
		Parent = body,
	})

	local pages = New("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(56, 2),
		Size = UDim2.new(1, -56, 1, -2),
		Parent = body,
	})

	local titleLabel = New("TextLabel", {
		Text = opts.Title or "",
		TextColor3 = THEME.TextDim,
		TextXAlignment = RIGHT,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -8, 1, -4),
		Size = UDim2.fromOffset(200, 16),
		ZIndex = 2,
		Parent = pages,
	})

	function Window:SetTitle(t)
		titleLabel.Text = t
	end

	-- custom cursor: only exists while the menu is open (the normal cursor is hidden meanwhile)
	local cursor, ring, prevIcon, iconHidden
	if not Library.Touch then
		cursor = New("Frame", {
			BackgroundTransparency = 1, -- (a Frame defaults to opaque - that was the grey block)
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(30, 30),
			Visible = false,
			ZIndex = 500,
			Parent = self.Gui,
		})
		local function circle(size, z, props)
			props.AnchorPoint, props.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
			props.Size, props.ZIndex, props.Parent = UDim2.fromOffset(size, size), z, cursor
			props.BackgroundTransparency = props.BackgroundTransparency or 1
			return New("Frame", props, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		end
		local glow = circle(26, 500, {})
		New("UIStroke", { Color = THEME.Accent, Thickness = 5, Transparency = 0.86, Parent = glow }) -- soft glow
		local shadow = circle(17, 500, {})
		New("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 3, Transparency = 0.5, Parent = shadow })
		ring = circle(15, 501, {})
		New("UIStroke", { Color = THEME.Accent, Thickness = 1.5, Parent = ring })
		circle(3, 502, { BackgroundColor3 = THEME.TextBright, BackgroundTransparency = 0 })
		connect(RunService.RenderStepped, function()
			if cursor.Visible then
				local m = UIS:GetMouseLocation()
				cursor.Position = UDim2.fromOffset(m.X, m.Y)
				UIS.MouseIconEnabled = false -- some games turn it back on every frame
			end
		end)
		connect(UIS.InputBegan, function(i)
			if cursor.Visible and i.UserInputType == Enum.UserInputType.MouseButton1 then
				ring.Size = UDim2.fromOffset(9, 9)
			end
		end)
		connect(UIS.InputEnded, function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 then
				ring.Size = UDim2.fromOffset(15, 15)
			end
		end)
		Library._restoreIcon = function()
			if iconHidden then
				iconHidden = false
				UIS.MouseIconEnabled = prevIcon ~= false
			end
		end
	end
	local function setCursor(on)
		if not cursor then
			return
		end
		cursor.Visible = on
		if on then
			if not iconHidden then
				prevIcon, iconHidden = UIS.MouseIconEnabled, true
			end
			UIS.MouseIconEnabled = false
		else
			Library._restoreIcon()
		end
	end

	function Window:Toggle(v)
		if v == nil then
			v = not root.Visible
		end
		root.Visible = v
		modal.Modal = v
		Library.MenuVisible = v
		setCursor(v)
		ClosePopup()
	end
	setCursor(root.Visible)

	connect(UIS.InputBegan, function(i, gp)
		if not gp and i.KeyCode == Window.ToggleKey then
			Window:Toggle()
		end
	end)

	-- MOBILE ONLY: a small logo button that opens / closes the menu (touch devices have no menu key).
	-- Built entirely from Roblox UI instances (rounded black tile, gradient top strip, "L"/"S" wordmark) -
	-- there's no way for a script to pull in an arbitrary uploaded photo as a game asset, so this
	-- recreates the look rather than using the image directly.
	if UIS.TouchEnabled then
		local tb = New("TextButton", {
			Text = "",
			BackgroundColor3 = Color3.fromRGB(10, 10, 10),
			Position = UDim2.new(0, 14, 0.32, 0),
			Size = UDim2.fromOffset(56, 56),
			ClipsDescendants = true,
			ZIndex = 130,
			Parent = self.Gui,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 14) }),
			New("UIStroke", { Color = Color3.fromRGB(40, 40, 40), Thickness = 1 }),
			-- gradient strip: fades from blue -> purple -> orange into the black body within the first ~12%
			New("Frame", {
				BackgroundColor3 = Color3.new(1, 1, 1),
				Size = UDim2.fromScale(1, 1),
				ZIndex = 130,
			}, {
				New("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(90, 140, 255)),
						ColorSequenceKeypoint.new(0.05, Color3.fromRGB(170, 95, 230)),
						ColorSequenceKeypoint.new(0.1, Color3.fromRGB(255, 150, 95)),
						ColorSequenceKeypoint.new(0.12, Color3.fromRGB(10, 10, 10)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 10)),
					}),
				}),
			}),
			New("TextLabel", {
				Text = "L",
				Font = Enum.Font.GothamBlack,
				TextSize = 30,
				TextColor3 = Color3.fromRGB(240, 240, 240),
				TextStrokeTransparency = 0.3,
				TextXAlignment = RIGHT,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, -3, 0.58, 0),
				Size = UDim2.fromOffset(26, 34),
				ZIndex = 131,
			}),
			New("TextLabel", {
				Text = "S",
				Font = Enum.Font.GothamBlack,
				TextSize = 32,
				TextColor3 = THEME.Accent,
				TextStrokeTransparency = 0.3,
				TextXAlignment = LEFT,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 13, 0.56, 0),
				Size = UDim2.fromOffset(26, 36),
				ZIndex = 131,
			}),
		})
		-- draggable so it can be moved off whatever it happens to cover on a given game's mobile UI
		MakeDraggable(tb, tb)
		local pressPos, moved = nil, false
		tb.InputBegan:Connect(function(i)
			if isPress(i) then
				pressPos, moved = i.Position, false
			end
		end)
		connect(UIS.InputChanged, function(i)
			if pressPos and isMove(i) and (i.Position - pressPos).Magnitude > 6 then
				moved = true
			end
		end)
		tb.MouseButton1Click:Connect(function()
			if not moved then -- a drag shouldn't also toggle the menu
				Window:Toggle()
			end
		end)
	end

	---------------------------------------------------------------- tab icons
	-- drawn from plain frames (no image assets, so nothing can fail to load); 22x22 grid
	local function buildIcon(name, parent)
		local holder = New("Frame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(22, 22),
			Active = false,
			Parent = parent,
		})
		local fills, strokes, holes = {}, {}, {}
		local function rect(x, y, w, h, o)
			o = o or {}
			local f = New("Frame", {
				BackgroundColor3 = THEME.TextDim,
				BackgroundTransparency = o.outline and 1 or 0,
				AnchorPoint = o.rot and Vector2.new(0.5, 0.5) or Vector2.zero,
				Position = o.rot and UDim2.fromOffset(x + w / 2, y + h / 2) or UDim2.fromOffset(x, y),
				Size = UDim2.fromOffset(w, h),
				Rotation = o.rot or 0,
				Parent = holder,
			})
			if o.round then
				New("UICorner", { CornerRadius = o.round == true and UDim.new(1, 0) or UDim.new(0, o.round), Parent = f })
			end
			if o.outline then
				strokes[#strokes + 1] = New("UIStroke", { Thickness = o.outline, Color = THEME.TextDim, Parent = f })
			elseif o.hole then
				holes[#holes + 1] = f
			else
				fills[#fills + 1] = f
			end
			return f
		end
		if name == "Main" then
			rect(2, 2, 8, 8, { round = 2 }) rect(12, 2, 8, 8, { round = 2 })
			rect(2, 12, 8, 8, { round = 2 }) rect(12, 12, 8, 8, { round = 2 })
		elseif name == "FPS" then -- computer monitor
			rect(1, 2, 20, 13, { outline = 2, round = 3 })
			rect(9, 16, 4, 3) rect(5, 19, 12, 2, { round = 1 })
		elseif name == "Textures" then
			rect(2, 2, 18, 18, { outline = 2 }) rect(2, 2, 9, 9) rect(11, 11, 9, 9)
		elseif name == "Shaders" then
			rect(2, 2, 18, 18, { outline = 2, round = true }) rect(7, 7, 8, 8, { round = true })
		elseif name == "Sky" then -- cloud
			rect(2, 9, 9, 9, { round = true }) rect(7, 3, 11, 11, { round = true })
			rect(12, 8, 9, 10, { round = true }) rect(5, 12, 13, 6, { round = 2 })
		elseif name == "Visuals" then -- eye
			rect(1, 5, 20, 12, { outline = 2, round = true }) rect(8, 8, 6, 6, { round = true })
		elseif name == "World" then -- globe
			rect(2, 2, 18, 18, { outline = 2, round = true }) rect(7, 2, 8, 18, { outline = 1.5, round = true })
			rect(2, 10, 18, 2)
		elseif name == "Effects" then -- sparkle
			rect(10, 1, 2, 20) rect(1, 10, 20, 2)
			rect(5, 10, 12, 2, { rot = 45 }) rect(5, 10, 12, 2, { rot = -45 })
		elseif name == "Extras" then
			rect(2, 2, 18, 18, { outline = 2, round = 4 }) rect(10, 6, 2, 10) rect(6, 10, 10, 2)
		elseif name == "Configs" then -- sliders
			rect(2, 5, 18, 2) rect(2, 10, 18, 2) rect(2, 15, 18, 2)
			rect(12, 3, 6, 6, { round = true }) rect(4, 8, 6, 6, { round = true }) rect(13, 13, 6, 6, { round = true })
		elseif name == "Tools" then -- wrench
			rect(9, 7, 4, 15, { rot = 45 })
			rect(2, 2, 10, 10, { round = true })
			rect(6, 6, 6, 6, { round = true, hole = true })
		elseif name == "Settings" then -- gear
			for _, r in ipairs({ 0, 45, 90, 135 }) do
				rect(9, 1, 4, 20, { rot = r })
			end
			rect(4, 4, 14, 14, { round = true })
			rect(8, 8, 6, 6, { round = true, hole = true })
		else
			New("TextLabel", {
				Text = string.sub(name, 1, 1), TextXAlignment = CENTER, Size = UDim2.fromScale(1, 1), Parent = holder,
			})
		end
		return function(c, bg)
			for _, f in ipairs(fills) do f.BackgroundColor3 = c end
			for _, st in ipairs(strokes) do st.Color = c end
			for _, h in ipairs(holes) do h.BackgroundColor3 = bg end
		end
	end

	function Window:AddTab(name)
		local Tab = { Name = name, _n = 0 }

		local btn = New("TextButton", {
			BackgroundColor3 = THEME.SideSel,
			TextSize = 12,
			Size = UDim2.new(1, 0, 0, 52),
			LayoutOrder = #Window.Tabs + 1,
			Parent = sidebar,
		})
		local ind = New("Frame", {
			BackgroundColor3 = THEME.Accent,
			Position = UDim2.fromOffset(0, 8),
			Size = UDim2.new(0, 2, 1, -16),
			Visible = false,
			Parent = btn,
		})
		New("Frame", {
			BackgroundColor3 = THEME.Border,
			Position = UDim2.new(0, 0, 1, -1),
			Size = UDim2.new(1, 0, 0, 1),
			Parent = btn,
		})
		local topLine = New("Frame", {
			BackgroundColor3 = THEME.Border,
			Size = UDim2.new(1, 0, 0, 1),
			Visible = false,
			Parent = btn,
		})

		local setIcon = buildIcon(name, btn)
		setIcon(THEME.TextDim, THEME.Sidebar)
		-- name tooltip, shown to the right of the icon on hover
		local tip = New("TextLabel", {
			Text = name,
			BackgroundColor3 = THEME.Control,
			BackgroundTransparency = 0,
			TextColor3 = THEME.TextBright,
			Position = UDim2.fromOffset(60, 14),
			Size = UDim2.fromOffset(0, 24),
			AutomaticSize = Enum.AutomaticSize.X,
			Visible = false,
			ZIndex = 60,
			Parent = btn,
		}, { Pad(8, 0, 8, 0), New("UIStroke", { Color = THEME.Border, Thickness = 1 }) })

		local page = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Visible = false,
			Parent = pages,
		})

		local function column(pos, sz)
			return New("ScrollingFrame", {
				BackgroundTransparency = 1,
				Position = pos,
				Size = sz,
				ScrollBarThickness = 2,
				ScrollBarImageColor3 = THEME.Accent,
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Parent = page,
			}, {
				New("UIListLayout", { Padding = UDim.new(0, 16), SortOrder = Enum.SortOrder.LayoutOrder }),
				Pad(0, 10, 6, 10),
			})
		end
		Tab.Left = column(UDim2.fromOffset(10, 16), UDim2.new(0.5, -16, 1, -16))
		Tab.Right = column(UDim2.new(0.5, 6, 0, 16), UDim2.new(0.5, -16, 1, -16))

		function Tab:_SetActive(a)
			page.Visible = a
			ind.Visible = a
			topLine.Visible = a
			btn.BackgroundTransparency = a and 0 or 1
			setIcon(a and THEME.Accent or THEME.TextDim, a and THEME.SideSel or THEME.Sidebar)
		end
		function Tab:Select()
			for _, t in ipairs(Window.Tabs) do
				t:_SetActive(t == self)
			end
			ClosePopup()
		end
		btn.MouseButton1Click:Connect(function()
			Tab:Select()
		end)
		btn.MouseEnter:Connect(function()
			tip.Visible = true
			if not page.Visible then
				setIcon(THEME.TextBright, THEME.Sidebar)
			end
		end)
		btn.MouseLeave:Connect(function()
			tip.Visible = false
			if not page.Visible then
				setIcon(THEME.TextDim, THEME.Sidebar)
			end
		end)

		---------------------------------------------------------------- groups
		function Tab:AddGroup(title, side)
			local col = (side == "Right") and self.Right or self.Left
			self._n += 1

			local outer = New("Frame", {
				BackgroundColor3 = THEME.Border,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = self._n,
				Parent = col,
			}, { Pad(1, 1, 1, 1) })
			local border = New("Frame", {
				BackgroundColor3 = THEME.Border,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = outer,
			})
			local content = New("Frame", {
				BackgroundColor3 = THEME.Background,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = border,
			}, {
				Pad(12, 16, 12, 10),
				New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			New("TextLabel", {
				Text = title,
				BackgroundColor3 = THEME.Background,
				BackgroundTransparency = 0,
				TextColor3 = THEME.Text,
				Position = UDim2.fromOffset(9, -9),
				Size = UDim2.fromOffset(0, 16),
				AutomaticSize = Enum.AutomaticSize.X,
				ZIndex = 3,
				Parent = outer,
			}, { Pad(4, 0, 4, 0) })

			local Group = {}
			local order = 0
			local function row(height)
				order += 1
				return New("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, height + (Library.Touch and 8 or 0)), -- bigger tap targets on touch
					LayoutOrder = order,
					Parent = content,
				})
			end

			function Group:AddLabel(text)
				local r = row(16)
				local l = New("TextLabel", {
					Text = text,
					TextColor3 = THEME.TextDim,
					Size = UDim2.fromScale(1, 1),
					Parent = r,
				})
				return { SetText = function(_, t) l.Text = t end }
			end

			-------------------------------------------------------- toggle
			function Group:AddToggle(flag, o)
				o = o or {}
				local T = Base(flag, o, o.Default == true, "Toggle")
				local r = row(16)
				local box = New("Frame", {
					BackgroundColor3 = THEME.Off,
					Position = UDim2.fromOffset(0, 4),
					Size = UDim2.fromOffset(8, 8),
					Parent = r,
				})
				local fill = box
				local lbl = New("TextLabel", {
					Text = o.Text or tostring(flag),
					Position = UDim2.fromOffset(15, 0),
					Size = UDim2.new(1, -15, 1, 0),
					Parent = r,
				})
				local btn = New("TextButton", {
					Size = UDim2.new(1, o.Color and -26 or 0, 1, 0),
					ZIndex = 2,
					Parent = r,
				})
				local function render()
					if T.Value then
						fill.BackgroundColor3 = THEME.Accent
						lbl.TextColor3 = THEME.TextBright
					else
						fill.BackgroundColor3 = THEME.Off
						lbl.TextColor3 = THEME.Text
					end
				end
				render()
				function T:Set(val)
					self.Value = val and true or false
					render()
					Fire(self)
				end
				btn.MouseButton1Click:Connect(function()
					T:Set(not T.Value)
				end)
				if o.Color then
					T.ColorPicker = AddColorPicker(r, o.ColorFlag or (flag and (flag .. "_color")), { Default = o.Color, Callback = o.ColorCallback })
				end
				return T
			end

			-------------------------------------------------------- slider
			function Group:AddSlider(flag, o)
				o = o or {}
				local min, max = o.Min or 0, o.Max or 100
				local inc = o.Increment or 1
				local S = Base(flag, o, math.clamp(o.Default or min, min, max), "Slider")
				local r = row(36)
				New("TextLabel", { Text = o.Text or tostring(flag), Size = UDim2.new(1, 0, 0, 14), Parent = r })
				-- thin bar with the value under its right end (v5 look)
				local valLbl = New("TextLabel", {
					TextXAlignment = RIGHT,
					TextColor3 = THEME.TextBright,
					TextSize = 11,
					Position = UDim2.fromOffset(0, 24),
					Size = UDim2.new(1, 0, 0, 12),
					ZIndex = 4,
					Parent = r,
				})
				local bar = New("Frame", {
					BackgroundColor3 = THEME.Track,
					Position = UDim2.fromOffset(0, 18),
					Size = UDim2.new(1, 0, 0, 5),
					Parent = r,
				})
				local inner = New("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					Parent = bar,
				})
				local fillHolder = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(0, 1), ClipsDescendants = true, Parent = inner })
				AccentFill(fillHolder)
				local function render()
					local t = (S.Value - min) / (max - min)
					fillHolder.Size = UDim2.fromScale(t, 1)
					valLbl.Text = tostring(math.floor(S.Value * 1000 + 0.5) / 1000) .. (o.Suffix or "")
				end
				render()
				function S:Set(val, force)
					val = math.clamp(math.floor(val / inc + 0.5) * inc, min, max)
					if val == self.Value and not force then
						return
					end
					self.Value = val
					render()
					Fire(self)
				end
				-- the hit area covers the whole lower part of the row, not just the thin bar (easier on touch)
				local hit = New("TextButton", {
					Position = UDim2.fromOffset(0, 12),
					Size = UDim2.new(1, 0, 1, -12),
					ZIndex = 5,
					Parent = r,
				})
				Dragger(hit, function(pos)
					local t = math.clamp((pos.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
					S:Set(min + (max - min) * t)
				end)
				return S
			end

			-------------------------------------------------------- dropdown
			function Group:AddDropdown(flag, o)
				o = o or {}
				local multi = o.Multi == true
				local values = o.Values or {}
				local init
				if multi then
					init = {}
					for _, n in ipairs(o.Default or {}) do
						init[n] = true
					end
				else
					init = o.Default
					if type(init) == "number" then
						init = values[init]
					end
					init = init or values[1]
				end
				local D = Base(flag, o, init, "Dropdown")
				D.Values = values

				local r = row(38)
				New("TextLabel", { Text = o.Text or tostring(flag), Size = UDim2.new(1, 0, 0, 14), Parent = r })
				local box = New("Frame", {
					BackgroundColor3 = THEME.Outer,
					Position = UDim2.fromOffset(0, 17),
					Size = UDim2.new(1, 0, 0, 20),
					Parent = r,
				})
				local btn = New("TextButton", {
					BackgroundColor3 = THEME.Control,
					BackgroundTransparency = 0,
					Position = UDim2.fromOffset(1, 1),
					Size = UDim2.new(1, -2, 1, -2),
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = THEME.TextBright,
					Parent = box,
				}, { Pad(7, 0, 20, 0) })
				New("TextLabel", {
					Text = "v",
					TextSize = 11,
					TextXAlignment = CENTER,
					TextColor3 = THEME.TextDim,
					Position = UDim2.new(1, -16, 0, 0),
					Size = UDim2.new(0, 14, 1, 0),
					Parent = box,
				})
				btn.MouseEnter:Connect(function() btn.BackgroundColor3 = THEME.ControlHover end)
				btn.MouseLeave:Connect(function() btn.BackgroundColor3 = THEME.Control end)

				local pop, popInner = Panel(Library.PopLayer, Vector2.new(100, 24))
				pop.Visible = false
				pop.ZIndex = 100
				-- long lists (configs, skyboxes, shaders) scroll instead of running off screen
				local popIn = New("ScrollingFrame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ScrollBarThickness = 3,
					ScrollBarImageColor3 = THEME.Accent,
					CanvasSize = UDim2.new(),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					Parent = popInner,
				}, { New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })
				local items = {}

				local function display()
					if multi then
						local t = {}
						for _, n in ipairs(D.Values) do
							if D.Value[n] then
								t[#t + 1] = n
							end
						end
						return #t > 0 and table.concat(t, ", ") or "None"
					end
					return tostring(D.Value or "None")
				end
				local function refresh()
					btn.Text = display()
					for name, b in pairs(items) do
						local sel = multi and D.Value[name] or D.Value == name
						b.TextColor3 = sel and THEME.Accent or THEME.Text
					end
				end
				local function rebuild()
					for _, b in pairs(items) do
						b:Destroy()
					end
					items = {}
					for i, name in ipairs(D.Values) do
						local b = New("TextButton", {
							Text = name,
							BackgroundColor3 = THEME.Control,
							Size = UDim2.new(1, 0, 0, Library.Touch and 24 or 18),
							LayoutOrder = i,
							Parent = popIn,
						}, { Pad(7, 0, 0, 0) })
						b.MouseEnter:Connect(function() b.BackgroundTransparency = 0 end)
						b.MouseLeave:Connect(function() b.BackgroundTransparency = 1 end)
						b.MouseButton1Click:Connect(function()
							if multi then
								D.Value[name] = (not D.Value[name]) or nil
							else
								D.Value = name
								ClosePopup()
							end
							refresh()
							Fire(D)
						end)
						items[name] = b
					end
					refresh()
				end
				rebuild()

				function D:Set(val)
					if multi then
						local nv = {}
						if type(val) == "table" then
							for k, x in pairs(val) do
								if type(k) == "number" then nv[x] = true elseif x then nv[k] = true end
							end
						end
						self.Value = nv
					elseif table.find(self.Values, val) then
						self.Value = val
					end
					refresh()
					Fire(self)
				end
				function D:SetValues(vals)
					self.Values = vals
					if not multi and not table.find(vals, self.Value) then
						self.Value = vals[1]
					end
					rebuild()
				end

				btn.MouseButton1Click:Connect(function()
					local s = Library.Scale
					local h = math.min(#D.Values, 10) * (Library.Touch and 24 or 18) + 4
					pop.Size = UDim2.fromOffset(box.AbsoluteSize.X / s, h)
					local x, y = box.AbsolutePosition.X, box.AbsolutePosition.Y + box.AbsoluteSize.Y - 1
					if y + h * s > Library.Gui.AbsoluteSize.Y then
						y = box.AbsolutePosition.Y - h * s + 1 -- not enough room below: open upward
					end
					pop.Position = UDim2.fromOffset(x / s, math.max(y, 0) / s)
					OpenPopup(pop)
				end)
				return D
			end

			-------------------------------------------------------- keybind
			function Group:AddKeybind(flag, o)
				o = o or {}
				local default = o.Default
				if type(default) == "string" then
					default = Enum.KeyCode[default]
				end
				local K = Base(flag, o, default, "Keybind")
				K.Mode = o.Mode or "Toggle"
				K.State = K.Mode == "Always"
				K.ListText = o.Text or tostring(flag)
				if flag then
					Library.Flags[flag] = K.State
				end
				table.insert(Library._kbs, K)

				local r = row(16)
				New("TextLabel", { Text = o.Text or tostring(flag), Size = UDim2.fromScale(1, 1), Parent = r })
				local btn = New("TextButton", {
					TextXAlignment = RIGHT,
					TextColor3 = THEME.TextDim,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.fromScale(1, 0),
					Size = UDim2.fromOffset(70, 16),
					Parent = r,
				})
				local function render()
					btn.Text = K.Listening and "[...]" or ("[" .. (K.Value and K.Value.Name or "None") .. "]")
				end
				render()

				function K:Set(key)
					if type(key) == "string" then
						key = Enum.KeyCode[key]
					end
					self.Value = key
					render()
				end
				btn.MouseButton1Click:Connect(function()
					K.Listening = true
					render()
				end)

				local function setState(st)
					K.State = st
					if flag then
						Library.Flags[flag] = st
					end
					Library:_UpdateKeyList()
					if K.Callback then
						task.spawn(K.Callback, st)
					end
					for _, fn in ipairs(K._changed) do
						task.spawn(fn, st)
					end
				end

				connect(UIS.InputBegan, function(i, gp)
					if K.Listening then
						if i.UserInputType == Enum.UserInputType.Keyboard then
							K.Listening = false
							K.Value = (i.KeyCode ~= Enum.KeyCode.Escape) and i.KeyCode or nil
							render()
							if o.OnBind then
								task.spawn(o.OnBind, K.Value)
							end
						end
						return
					end
					if gp or not K.Value or i.KeyCode ~= K.Value or K.Mode == "Always" then
						return
					end
					if K.Mode == "Hold" then
						setState(true)
					else
						setState(not K.State)
					end
				end)
				connect(UIS.InputEnded, function(i)
					if K.Mode == "Hold" and K.Value and i.KeyCode == K.Value then
						setState(false)
					end
				end)
				return K
			end

			-------------------------------------------------------- textbox
			function Group:AddTextbox(flag, o)
				o = o or {}
				local X = Base(flag, o, o.Default or "", "Textbox")
				local r = row(38)
				New("TextLabel", { Text = o.Text or tostring(flag), Size = UDim2.new(1, 0, 0, 14), Parent = r })
				local box = New("Frame", {
					BackgroundColor3 = THEME.Outer,
					Position = UDim2.fromOffset(0, 17),
					Size = UDim2.new(1, 0, 0, 20),
					Parent = r,
				})
				local tb = New("TextBox", {
					BackgroundColor3 = THEME.Control,
					BackgroundTransparency = 0,
					Text = X.Value,
					PlaceholderText = o.Placeholder or "",
					PlaceholderColor3 = THEME.TextDim,
					TextColor3 = THEME.TextBright,
					ClearTextOnFocus = false,
					Position = UDim2.fromOffset(1, 1),
					Size = UDim2.new(1, -2, 1, -2),
					Parent = box,
				}, { Pad(7, 0, 7, 0) })
				function X:Set(t)
					self.Value = tostring(t)
					tb.Text = self.Value
					Fire(self)
				end
				tb.FocusLost:Connect(function()
					X.Value = tb.Text
					Fire(X)
				end)
				return X
			end

			-------------------------------------------------------- color picker (own row)
			function Group:AddColorPicker(flag, o)
				o = o or {}
				local r = row(16)
				New("TextLabel", { Text = o.Text or tostring(flag), Size = UDim2.fromScale(1, 1), Parent = r })
				return AddColorPicker(r, flag, o, 0)
			end

			-------------------------------------------------------- button
			function Group:AddButton(text, callback)
				local r = row(22)
				local box = New("Frame", { BackgroundColor3 = THEME.Outer, Size = UDim2.fromScale(1, 1), Parent = r })
				local b = New("TextButton", {
					Text = text,
					TextXAlignment = CENTER,
					TextColor3 = THEME.TextBright,
					BackgroundColor3 = THEME.Control,
					BackgroundTransparency = 0,
					Position = UDim2.fromOffset(1, 1),
					Size = UDim2.new(1, -2, 1, -2),
					Parent = box,
				})
				New("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(170, 170, 170)),
					Parent = b,
				})
				b.MouseEnter:Connect(function() b.BackgroundColor3 = THEME.ControlHover end)
				b.MouseLeave:Connect(function() b.BackgroundColor3 = THEME.Control end)
				b.MouseButton1Click:Connect(function()
					if callback then
						task.spawn(callback)
					end
				end)
				return b
			end

			return Group
		end

		table.insert(Window.Tabs, Tab)
		if #Window.Tabs == 1 then
			Tab:Select()
		end
		return Tab
	end

	return Window
end

return Library

end

-------------------------------------------------------------------- Graphics
__mods.Graphics = function()
--!nocheck
--[[
    Graphics.lua - client-side graphics settings for SkeetUI
    FPS booster, texture remover, shader presets, skyboxes.

    Everything here only changes what the LOCAL player sees (Lighting / workspace on the client)
    and every change is tracked, so turning a feature off restores the original values.

    Setup: ModuleScript named "Graphics" next to the SkeetUI ModuleScript (see Example.client.lua).

    Usage:
        local Graphics = require(script.Parent:WaitForChild("Graphics"))
        Graphics:BuildTabs(Library, Window)          -- adds the FPS / Textures / Shaders / Sky tabs

    Or use the engine directly:
        Graphics:SetFeature("Booster", "shadows", true)
        Graphics.Shaders:Apply("High Quality")
        Graphics.Sky:Apply("Sunset")
        Graphics:AddSkybox("My Sky", { Faces = { Bk = "rbxassetid://0", Dn = "...", Ft = "...", Lf = "...", Rt = "...", Up = "..." } })
        Graphics:Destroy()                           -- revert everything
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local Graphics = {}
local PREFIX = "SkeetUI_"

---------------------------------------------------------------- change tracking
local function weak()
	return setmetatable({}, { __mode = "k" })
end

local function newTracker()
	return { props = weak(), parents = weak(), conns = {}, n = 0 }
end

-- PERFORMANCE: no closures are created per call (pcall gets a shared function + arguments),
-- originals are stored raw (not boxed in a table), and nothing is touched when the value is
-- already what we want (so already-flat / already-off instances cost almost nothing).
local function getProp(inst, prop)
	return inst[prop]
end
local function setProp(inst, prop, value)
	inst[prop] = value
end

-- set a property but remember the original so restore() can undo it
local function track(tr, inst, prop, value)
	local ok, cur = pcall(getProp, inst, prop)
	if not ok or cur == value then
		return
	end
	local rec = tr.props[inst]
	if not rec then
		rec = {}
		tr.props[inst] = rec
		tr.n += 1
	end
	if rec[prop] == nil then
		rec[prop] = cur -- (false is a valid original, so only nil means "not recorded")
	end
	pcall(setProp, inst, prop, value)
end

-- remove an instance from the game but remember where it was
local function detach(tr, inst)
	local p = inst.Parent
	if p then
		tr.parents[inst] = p
		tr.n += 1
		inst.Parent = nil
	end
end

local function restoreEntries(props, parents)
	local t0, count = os.clock(), 0
	for inst, parent in pairs(parents) do
		if parent == game or parent:IsDescendantOf(game) then
			pcall(setProp, inst, "Parent", parent)
		end
		count += 1
		if count % 32 == 0 and os.clock() - t0 > 0.002 then
			task.wait()
			t0 = os.clock()
		end
	end
	for inst, rec in pairs(props) do
		for prop, original in pairs(rec) do
			pcall(setProp, inst, prop, original)
		end
		count += 1
		if count % 32 == 0 and os.clock() - t0 > 0.002 then
			task.wait()
			t0 = os.clock()
		end
	end
end

-- big trackers (thousands of parts) are restored over several frames so turning a
-- feature off can't freeze the game either
local function restore(tr)
	for _, c in ipairs(tr.conns) do
		c:Disconnect()
	end
	tr.conns = {}
	local props, parents, n = tr.props, tr.parents, tr.n
	tr.props, tr.parents, tr.n = weak(), weak(), 0
	if n > 400 then
		task.spawn(restoreEntries, props, parents)
	else
		for inst, parent in pairs(parents) do
			if parent == game or parent:IsDescendantOf(game) then
				pcall(setProp, inst, "Parent", parent)
			end
		end
		for inst, rec in pairs(props) do
			for prop, original in pairs(rec) do
				pcall(setProp, inst, prop, original)
			end
		end
	end
end

local function isOurs(d)
	return string.sub(d.Name, 1, #PREFIX) == PREFIX
end

local function isPart(d)
	return d:IsA("BasePart") and not d:IsA("Terrain")
end

---------------------------------------------------------------- feature factory
-- def.Global(tr)   : runs once when enabled
-- def.Inst(tr, d)  : runs for every existing + newly added workspace descendant
-- PERFORMANCE / STABILITY:
--  * every Inst feature shares ONE workspace.DescendantAdded connection and ONE scan of the workspace
--  * ALL work (initial scan + newly added instances) runs through a single Heartbeat pump with a
--    per-frame TIME BUDGET (Graphics.Budget, default 2.5 ms). The pump shrinks its budget further when
--    the frame rate is already low, so enabling many features at once (max FPS preset) stays smooth
--    instead of freezing the game while thousands of properties change in one frame.
Graphics.Budget = 0.0015

local activeInst = {} -- features currently enabled that have an Inst handler
local activeCount = 0
local dispatchConn = nil
local pumpConn = nil
local jobs = {} -- { feats = {...}, list = {...}, i = next index }
local incoming, inHead, inTail = {}, 1, 0 -- queue of newly added instances
local pendingFeats, flushScheduled = {}, false

local function pump(dt)
	local t0 = os.clock()
	local budget = Graphics.Budget
	if dt > 0.022 then
		budget = math.min(budget, 0.001) -- already below ~45 fps: back off
	end
	-- 1) newly added instances first, so new objects don't pop in unboosted
	while inHead <= inTail do
		local d = incoming[inHead]
		incoming[inHead] = nil
		inHead += 1
		if d.Parent then
			for f in pairs(activeInst) do
				pcall(f.def.Inst, f.tr, d)
			end
		end
		if inHead % 16 == 0 and os.clock() - t0 > budget then
			return
		end
	end
	inHead, inTail = 1, 0
	-- 2) initial scans of the existing workspace
	local job = jobs[1]
	if not job then
		if pumpConn and activeCount <= 0 then
			pumpConn:Disconnect()
			pumpConn = nil
		end
		return
	end
	local list, feats = job.list, job.feats
	local nf, n, i = #feats, #list, job.i
	while i <= n do
		local d = list[i]
		i += 1
		for k = 1, nf do
			local F = feats[k]
			if F.Enabled then
				pcall(F.def.Inst, F.tr, d)
			end
		end
		if i % 16 == 0 and os.clock() - t0 > budget then
			break
		end
	end
	job.i = i
	if i > n then
		table.remove(jobs, 1)
	end
end

local function ensurePump()
	if not pumpConn then
		pumpConn = RunService.Heartbeat:Connect(pump)
	end
end

local function flushPending()
	flushScheduled = false
	local live = {}
	for _, F in ipairs(pendingFeats) do
		if F.Enabled then
			live[#live + 1] = F
		end
	end
	pendingFeats = {}
	if #live > 0 then
		jobs[#jobs + 1] = { feats = live, list = workspace:GetDescendants(), i = 1 }
		ensurePump()
	end
end

local function stopPump()
	if pumpConn then
		pumpConn:Disconnect()
		pumpConn = nil
	end
	if dispatchConn then
		dispatchConn:Disconnect()
		dispatchConn = nil
	end
	jobs, incoming, inHead, inTail, pendingFeats = {}, {}, 1, 0, {}
	activeInst, activeCount = {}, 0
	flushScheduled = false
end

local function addActive(F)
	if activeInst[F] then
		return
	end
	activeInst[F] = true
	activeCount += 1
	if not dispatchConn then
		dispatchConn = workspace.DescendantAdded:Connect(function(d)
			inTail += 1
			incoming[inTail] = d -- just queue it; the pump does the work within its budget
			ensurePump()
		end)
	end
end

local function removeActive(F)
	if activeInst[F] then
		activeInst[F] = nil
		activeCount -= 1
		if activeCount <= 0 and dispatchConn then
			dispatchConn:Disconnect()
			dispatchConn = nil
			activeCount = 0
		end
	end
end

local function Feature(def)
	local F = { Enabled = false, tr = newTracker(), def = def }

	function F:Enable()
		if self.Enabled then
			return
		end
		self.Enabled = true
		if def.Global then
			pcall(def.Global, self.tr)
		end
		if def.Inst then
			addActive(self)
			pendingFeats[#pendingFeats + 1] = self
			if not flushScheduled then
				flushScheduled = true
				task.defer(flushPending) -- batch everything enabled this frame into ONE scan
			end
		end
	end

	function F:Disable()
		if not self.Enabled then
			return
		end
		self.Enabled = false
		removeActive(self)
		restore(self.tr)
	end

	return F
end

---------------------------------------------------------------- FPS booster features
local PARTICLE_SET = { ParticleEmitter = true, Trail = true, Beam = true, Fire = true, Smoke = true, Sparkles = true }

local BoosterDefs = {
	shadows = {
		Global = function(tr)
			track(tr, Lighting, "GlobalShadows", false)
		end,
		Inst = function(tr, d)
			if isPart(d) then
				track(tr, d, "CastShadow", false)
			elseif d:IsA("Light") then
				track(tr, d, "Shadows", false)
			end
		end,
	},
	particles = {
		Inst = function(tr, d)
			if PARTICLE_SET[d.ClassName] then
				track(tr, d, "Enabled", false)
			end
		end,
	},
	postfx = {
		Global = function(tr)
			local function handle(d)
				if d:IsA("PostEffect") and not isOurs(d) then
					track(tr, d, "Enabled", false)
				end
			end
			for _, d in ipairs(Lighting:GetChildren()) do
				handle(d)
			end
			table.insert(tr.conns, Lighting.ChildAdded:Connect(handle))
		end,
		Inst = function(tr, d)
			if d:IsA("PostEffect") and not isOurs(d) then
				track(tr, d, "Enabled", false)
			end
		end,
	},
	water = {
		Global = function(tr)
			local t = workspace.Terrain
			track(tr, t, "WaterWaveSize", 0)
			track(tr, t, "WaterWaveSpeed", 0)
			track(tr, t, "WaterReflectance", 0)
		end,
	},
	meshes = {
		Global = function(tr)
			local ok, rendering = pcall(function()
				return settings().Rendering
			end)
			if ok then
				track(tr, rendering, "MeshPartDetailLevel", Enum.MeshPartDetailLevel.Level04)
			end
		end,
		Inst = function(tr, d)
			if d:IsA("MeshPart") then
				track(tr, d, "RenderFidelity", Enum.RenderFidelity.Performance)
			end
		end,
	},
	lights = {
		Inst = function(tr, d)
			if d:IsA("Light") then
				track(tr, d, "Enabled", false)
			end
		end,
	},
	envmap = {
		Global = function(tr)
			track(tr, Lighting, "EnvironmentSpecularScale", 0)
		end,
	},
	reflect = {
		Inst = function(tr, d)
			if isPart(d) and d.Reflectance > 0 then
				track(tr, d, "Reflectance", 0)
			end
		end,
	},
	skyfx = {
		-- atmosphere + clouds cost fill-rate on every pixel of the sky
		Global = function(tr)
			for _, d in ipairs(Lighting:GetChildren()) do
				if d:IsA("Atmosphere") and not isOurs(d) then
					track(tr, d, "Density", 0)
					track(tr, d, "Haze", 0)
					track(tr, d, "Glare", 0)
				end
			end
			local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds")
			if clouds then
				track(tr, clouds, "Enabled", false)
			end
		end,
	},
	gui3d = {
		Inst = function(tr, d)
			if d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
				track(tr, d, "Enabled", false)
			end
		end,
	},
	highlights = {
		Inst = function(tr, d)
			if d:IsA("Highlight") and not isOurs(d) then
				track(tr, d, "Enabled", false)
			end
		end,
	},
	otheracc = {
		-- other players' hats / accessories are a big part of the draw cost in crowded servers
		Inst = function(tr, d)
			if d:IsA("Accessory") then
				local me = Players.LocalPlayer and Players.LocalPlayer.Character
				if me and d:IsDescendantOf(me) then
					return
				end
				for _, p in ipairs(d:GetDescendants()) do
					if p:IsA("BasePart") then
						track(tr, p, "Transparency", 1)
					end
				end
			end
		end,
	},
	otherchars = {
		-- last-resort lever for crowded servers: hides other PLAYERS' bodies entirely (not NPCs -
		-- only models Roblox itself ties to a Player). This is a visual simplification like any
		-- other "potato graphics" toggle here, not a gameplay/hit-detection change, so it's reserved
		-- for the most aggressive preset rather than turned on by Balanced/Extreme.
		Inst = function(tr, d)
			if not isPart(d) then
				return
			end
			local model = d:FindFirstAncestorOfClass("Model")
			if not model then
				return
			end
			local plr = Players:GetPlayerFromCharacter(model)
			if not plr or plr == Players.LocalPlayer then
				return
			end
			track(tr, d, "Transparency", 1)
		end,
	},
	cull = {
		-- distance culling: parts farther than Graphics.CullDistance from the camera are hidden
		-- (fully transparent parts are skipped by the renderer). Time-sliced, ~250 parts per frame.
		Global = function(tr)
			local list, culled, cursor = {}, {}, 1
			tr.cull = { list = list }
			table.insert(tr.conns, RunService.Heartbeat:Connect(function()
				local n = #list
				local cam = workspace.CurrentCamera
				if n == 0 or not cam then
					return
				end
				local cp = cam.CFrame.Position
				local D = Graphics.CullDistance
				for _ = 1, math.min(250, n) do
					if cursor > n then
						cursor = 1
					end
					local p = list[cursor]
					if not p.Parent then
						list[cursor] = list[n]
						list[n] = nil
						n -= 1
						culled[p] = nil
					else
						local far = (p.Position - cp).Magnitude > D + p.Size.Magnitude * 0.5
						if far ~= (culled[p] == true) then
							culled[p] = far or nil
							p.LocalTransparencyModifier = far and 1 or 0
						end
						cursor += 1
					end
					if n == 0 then
						break
					end
				end
			end))
			table.insert(tr.conns, {
				Disconnect = function()
					for p in pairs(culled) do
						pcall(function()
							p.LocalTransparencyModifier = 0
						end)
					end
					table.clear(culled)
				end,
			})
		end,
		Inst = function(tr, d)
			if not tr.cull or not isPart(d) or d.Size.Magnitude > 250 then
				return
			end
			local m = d:FindFirstAncestorOfClass("Model")
			if m and m:FindFirstChildOfClass("Humanoid") then
				return -- never cull characters
			end
			table.insert(tr.cull.list, d)
		end,
	},
	decor = {
		Global = function(tr)
			track(tr, workspace.Terrain, "Decoration", false)
		end,
	},
	quality = {
		Global = function(tr)
			local ok, rendering = pcall(function()
				return settings().Rendering
			end)
			if ok then
				track(tr, rendering, "QualityLevel", Enum.QualityLevel.Level01)
			end
		end,
	},
	quality2 = {
		-- the single biggest lever available to a client script: mirrors dragging the in-game
		-- Settings graphics slider all the way down (texture / shadow / draw-distance quality
		-- all drop together). Same mechanism real "FPS booster" scripts rely on most.
		Global = function(tr)
			local ok, ugs = pcall(function()
				return UserSettings():GetService("UserGameSettings")
			end)
			if ok and ugs then
				track(tr, ugs, "SavedQualityLevel", Enum.SavedQualitySetting.QualityLevel1)
			end
		end,
	},
	streaming = {
		-- only does anything in games that already use Content Streaming; shrinks how much of
		-- the world is streamed in around you, which is one of the biggest FPS levers in large
		-- open-world games. A no-op (safely) everywhere else.
		Global = function(tr)
			if workspace.StreamingEnabled then
				track(tr, workspace, "StreamingMinRadius", 64)
				track(tr, workspace, "StreamingTargetRadius", 96)
			end
		end,
	},
	lighttech = {
		-- long shot: forces the cheapest lighting engine on clients where this still applies.
		-- Harmless no-op elsewhere (track() already swallows unsupported properties).
		Global = function(tr)
			local ok, tech = pcall(function()
				return Enum.Technology.Compatibility
			end)
			if ok then
				track(tr, Lighting, "Technology", tech)
			end
		end,
	},
}

---------------------------------------------------------------- texture removal features
local TextureDefs = {
	decals = {
		Inst = function(tr, d)
			if d:IsA("Decal") then -- also covers Texture
				track(tr, d, "Transparency", 1)
			end
		end,
	},
	surface = {
		Inst = function(tr, d)
			if d:IsA("SurfaceAppearance") then
				detach(tr, d)
			end
		end,
	},
	meshtex = {
		Inst = function(tr, d)
			if d:IsA("MeshPart") then
				track(tr, d, "TextureID", "")
			elseif d:IsA("SpecialMesh") then
				track(tr, d, "TextureId", "")
			end
		end,
	},
	clothing = {
		Inst = function(tr, d)
			if d:IsA("Shirt") then
				track(tr, d, "ShirtTemplate", "")
			elseif d:IsA("Pants") then
				track(tr, d, "PantsTemplate", "")
			elseif d:IsA("ShirtGraphic") then
				track(tr, d, "Graphic", "")
			end
		end,
	},
	flat = {
		Inst = function(tr, d)
			if isPart(d) then
				track(tr, d, "Material", Enum.Material.SmoothPlastic)
			end
		end,
	},
}

-- extra FPS features
BoosterDefs.nametags = {
	-- hides every overhead name / health bar (each one is a BillboardGui the engine lays out every frame)
	Inst = function(tr, d)
		if d:IsA("Humanoid") then
			track(tr, d, "DisplayDistanceType", Enum.HumanoidDisplayDistanceType.None)
			track(tr, d, "HealthDisplayType", Enum.HumanoidHealthDisplayType.AlwaysOff)
		end
	end,
}
BoosterDefs.audio = {
	-- reverb and sound effects cost CPU on the audio thread, which shares frame time with the game
	Global = function(tr)
		pcall(function()
			track(tr, game:GetService("SoundService"), "AmbientReverb", Enum.ReverbType.NoReverb)
		end)
	end,
	Inst = function(tr, d)
		if d:IsA("SoundEffect") then
			track(tr, d, "Enabled", false)
		end
	end,
}
BoosterDefs.matvar = {
	Inst = function(tr, d)
		if d:IsA("MaterialVariant") then
			detach(tr, d)
		end
	end,
}
-- cheaper shadow / reflection settings piggyback on the existing features
do
	local baseShadows, baseEnv = BoosterDefs.shadows.Global, BoosterDefs.envmap and BoosterDefs.envmap.Global
	BoosterDefs.shadows.Global = function(tr)
		if baseShadows then
			baseShadows(tr)
		end
		pcall(function() track(tr, Lighting, "ShadowSoftness", 0) end)
	end
	if BoosterDefs.envmap then
		BoosterDefs.envmap.Global = function(tr)
			if baseEnv then
				baseEnv(tr)
			end
			pcall(function() track(tr, Lighting, "EnvironmentSpecularScale", 0) end)
			pcall(function() track(tr, Lighting, "EnvironmentDiffuseScale", 0) end)
		end
	end
end

Graphics.CullDistance = 300

Graphics.Features = { Booster = {}, Textures = {} }
for k, def in pairs(BoosterDefs) do
	Graphics.Features.Booster[k] = Feature(def)
end
for k, def in pairs(TextureDefs) do
	Graphics.Features.Textures[k] = Feature(def)
end

function Graphics:SetFeature(kind, key, on)
	local f = self.Features[kind] and self.Features[kind][key]
	if not f then
		return
	end
	if on then
		f:Enable()
	else
		f:Disable()
	end
end

---------------------------------------------------------------- shaders
local function C(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local Shaders = {
	Strength = 1,
	Current = "Off",
	tr = newTracker(),
	Order = {
		"Off", "Low Quality", "Medium Quality", "High Quality", "Ultra Quality",
		"Realistic", "Vibrant", "Cinematic", "Noir (B&W)", "Warm Sunset",
		"Cold Blue", "Dreamy", "Retro", "Night Vision",
		"Cyberpunk", "Horror", "Underwater", "Sepia", "Pastel", "Desert Heat",
		"Matrix", "Arctic", "Toxic", "Moody Fog", "Vintage Film", "Golden Glow",
		"Bright & Clean", "Anime", "Nightclub", "Autumn", "Sunrise", "Nuclear", "Lo-Fi", "Ocean Blue",
		"Ultra Realistic", "Cinematic HDR", "Crystal Clear", "Golden Cinematic", "Photo Mode",
	},
	Presets = {
		["Low Quality"] = {
			CC = { Contrast = 0.08, Saturation = 0.1 },
			Light = { ExposureCompensation = 0.1 },
		},
		["Medium Quality"] = {
			Bloom = { Intensity = 0.3, Size = 20, Threshold = 1.6 },
			CC = { Contrast = 0.1, Saturation = 0.15 },
			Rays = { Intensity = 0.08, Spread = 0.6 },
		},
		["High Quality"] = {
			Bloom = { Intensity = 0.4, Size = 30, Threshold = 1.4 },
			CC = { Contrast = 0.12, Saturation = 0.2, Brightness = 0.02, Tint = C(255, 250, 245) },
			Rays = { Intensity = 0.12, Spread = 0.7 },
			Atmo = { Density = 0.28, Offset = 0.2, Color = C(199, 205, 215), Decay = C(106, 112, 125), Glare = 0.2, Haze = 1 },
			Light = { ExposureCompensation = 0.15, ShadowSoftness = 0.2 },
		},
		["Ultra Quality"] = {
			Bloom = { Intensity = 0.55, Size = 36, Threshold = 1.2 },
			CC = { Contrast = 0.18, Saturation = 0.25, Brightness = 0.03, Tint = C(255, 248, 240) },
			Rays = { Intensity = 0.18, Spread = 0.8 },
			DOF = { FarIntensity = 0.15, NearIntensity = 0, FocusDistance = 60, InFocusRadius = 40 },
			Atmo = { Density = 0.32, Offset = 0.25, Color = C(190, 200, 215), Decay = C(100, 110, 125), Glare = 0.4, Haze = 1.4 },
			Light = { ExposureCompensation = 0.25, ShadowSoftness = 0.1 },
		},
		["Realistic"] = {
			Bloom = { Intensity = 0.2, Size = 22, Threshold = 1.8 },
			CC = { Contrast = 0.1, Saturation = -0.05, Tint = C(255, 252, 248) },
			Rays = { Intensity = 0.06, Spread = 0.5 },
			Atmo = { Density = 0.35, Offset = 0, Color = C(200, 205, 210), Decay = C(110, 115, 120), Glare = 0.1, Haze = 1.5 },
			Light = { ExposureCompensation = 0.1, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1 },
		},
		-- the best-looking set: layered bloom + sun rays + grade + depth of field + atmosphere.
		-- (more effects = more GPU work, so pair them with Sky/lighting rather than the FPS booster)
		["Ultra Realistic"] = {
			Bloom = { Intensity = 0.3, Size = 32, Threshold = 1.6 },
			CC = { Contrast = 0.14, Saturation = 0.12, Brightness = 0.01, Tint = C(255, 250, 244) },
			Rays = { Intensity = 0.1, Spread = 0.6 },
			DOF = { FarIntensity = 0.12, NearIntensity = 0, FocusDistance = 80, InFocusRadius = 55 },
			Atmo = { Density = 0.3, Offset = 0.2, Color = C(199, 208, 222), Decay = C(106, 121, 145), Glare = 0.3, Haze = 1.2 },
			Light = { ExposureCompensation = 0.2, ShadowSoftness = 0.15, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1 },
		},
		["Cinematic HDR"] = {
			Bloom = { Intensity = 0.55, Size = 42, Threshold = 1.1 },
			CC = { Contrast = 0.24, Saturation = 0.08, Brightness = -0.01, Tint = C(255, 242, 230) },
			Rays = { Intensity = 0.16, Spread = 0.7 },
			DOF = { FarIntensity = 0.2, NearIntensity = 0.05, FocusDistance = 55, InFocusRadius = 35 },
			Atmo = { Density = 0.34, Offset = 0.25, Color = C(190, 198, 214), Decay = C(95, 105, 130), Glare = 0.5, Haze = 1.6 },
			Light = { ExposureCompensation = 0.15, ShadowSoftness = 0.2 },
		},
		["Crystal Clear"] = {
			Bloom = { Intensity = 0.14, Size = 20, Threshold = 1.9 },
			CC = { Contrast = 0.13, Saturation = 0.3, Brightness = 0.02, Tint = C(252, 253, 255) },
			Rays = { Intensity = 0.05, Spread = 0.4 },
			Atmo = { Density = 0.14, Offset = 0, Color = C(205, 220, 240), Decay = C(140, 160, 190), Glare = 0, Haze = 0.4 },
			Light = { ExposureCompensation = 0.1, EnvironmentSpecularScale = 1 },
		},
		["Golden Cinematic"] = {
			Bloom = { Intensity = 0.5, Size = 38, Threshold = 1.2 },
			CC = { Contrast = 0.2, Saturation = 0.18, Brightness = 0.01, Tint = C(255, 226, 190) },
			Rays = { Intensity = 0.22, Spread = 0.8 },
			DOF = { FarIntensity = 0.14, NearIntensity = 0, FocusDistance = 70, InFocusRadius = 45 },
			Atmo = { Density = 0.3, Offset = 0.3, Color = C(255, 214, 170), Decay = C(255, 150, 90), Glare = 0.8, Haze = 1.4 },
			Light = { ExposureCompensation = 0.2, ShadowSoftness = 0.2, ColorShift_Top = C(255, 200, 140) },
		},
		["Photo Mode"] = {
			Bloom = { Intensity = 0.4, Size = 30, Threshold = 1.4 },
			CC = { Contrast = 0.2, Saturation = 0.22, Brightness = 0.02, Tint = C(255, 248, 240) },
			Rays = { Intensity = 0.14, Spread = 0.7 },
			DOF = { FarIntensity = 0.3, NearIntensity = 0.1, FocusDistance = 40, InFocusRadius = 25 },
			Atmo = { Density = 0.28, Offset = 0.2, Color = C(200, 210, 225), Decay = C(110, 120, 140), Glare = 0.4, Haze = 1 },
			Light = { ExposureCompensation = 0.2, ShadowSoftness = 0.1 },
		},
		["Vibrant"] = {
			Bloom = { Intensity = 0.35, Size = 26, Threshold = 1.5 },
			CC = { Contrast = 0.15, Saturation = 0.5, Brightness = 0.03 },
			Rays = { Intensity = 0.1, Spread = 0.6 },
		},
		["Cinematic"] = {
			Bloom = { Intensity = 0.4, Size = 30, Threshold = 1.3 },
			CC = { Contrast = 0.25, Saturation = -0.05, Brightness = -0.02, Tint = C(255, 238, 220) },
			DOF = { FarIntensity = 0.25, NearIntensity = 0, FocusDistance = 45, InFocusRadius = 25 },
			Atmo = { Density = 0.3, Offset = 0.3, Color = C(180, 195, 215), Decay = C(90, 100, 120), Glare = 0.3, Haze = 1.2 },
			Light = { ExposureCompensation = -0.1 },
		},
		["Noir (B&W)"] = {
			Bloom = { Intensity = 0.2, Size = 20, Threshold = 1.6 },
			CC = { Contrast = 0.3, Saturation = -1 },
		},
		["Warm Sunset"] = {
			Bloom = { Intensity = 0.4, Size = 30, Threshold = 1.3 },
			CC = { Contrast = 0.1, Saturation = 0.2, Tint = C(255, 210, 170) },
			Rays = { Intensity = 0.2, Spread = 0.9 },
			Light = { ColorShift_Top = C(255, 170, 100) },
		},
		["Cold Blue"] = {
			Bloom = { Intensity = 0.25, Size = 24, Threshold = 1.5 },
			CC = { Contrast = 0.1, Saturation = -0.05, Tint = C(200, 220, 255) },
			Atmo = { Density = 0.3, Offset = 0, Color = C(180, 200, 230), Decay = C(110, 125, 150), Glare = 0.1, Haze = 1.2 },
		},
		["Dreamy"] = {
			Bloom = { Intensity = 0.8, Size = 44, Threshold = 0.9 },
			CC = { Contrast = -0.05, Saturation = 0.15, Brightness = 0.05, Tint = C(255, 240, 250) },
			DOF = { FarIntensity = 0.3, NearIntensity = 0.1, FocusDistance = 30, InFocusRadius = 20 },
			Atmo = { Density = 0.35, Offset = 0.3, Color = C(230, 205, 225), Decay = C(190, 160, 190), Glare = 0.3, Haze = 1.5 },
		},
		["Retro"] = {
			CC = { Contrast = 0.2, Saturation = -0.25, Tint = C(255, 235, 200) },
			Blur = { Size = 1.5 },
		},
		["Night Vision"] = {
			Bloom = { Intensity = 0.5, Size = 24, Threshold = 1.1 },
			CC = { Contrast = 0.3, Saturation = -0.5, Brightness = 0.1, Tint = C(120, 255, 120) },
		},
		["Cyberpunk"] = {
			Bloom = { Intensity = 0.7, Size = 40, Threshold = 1.0 },
			CC = { Contrast = 0.2, Saturation = 0.4, Brightness = -0.02, Tint = C(255, 190, 255) },
			Atmo = { Density = 0.35, Offset = 0.2, Color = C(120, 60, 170), Decay = C(60, 30, 110), Glare = 0.3, Haze = 2 },
			Light = { ExposureCompensation = -0.1, ColorShift_Top = C(255, 60, 200), Ambient = C(60, 30, 90), OutdoorAmbient = C(90, 50, 130) },
		},
		["Horror"] = {
			Bloom = { Intensity = 0.15, Size = 20, Threshold = 1.8 },
			CC = { Contrast = 0.3, Saturation = -0.5, Brightness = -0.06, Tint = C(210, 230, 220) },
			DOF = { FarIntensity = 0.2, NearIntensity = 0, FocusDistance = 25, InFocusRadius = 15 },
			Atmo = { Density = 0.5, Offset = 0, Color = C(60, 70, 65), Decay = C(20, 25, 25), Glare = 0, Haze = 3 },
			Light = { ExposureCompensation = -0.5, Brightness = 0.8, Ambient = C(20, 20, 25), OutdoorAmbient = C(40, 45, 50) },
		},
		["Underwater"] = {
			Bloom = { Intensity = 0.3, Size = 28, Threshold = 1.4 },
			CC = { Contrast = 0.05, Saturation = 0.1, Tint = C(150, 220, 255) },
			Blur = { Size = 3 },
			Atmo = { Density = 0.55, Offset = 0, Color = C(40, 130, 160), Decay = C(10, 60, 90), Glare = 0, Haze = 4 },
			Light = { FogColor = C(20, 90, 120), FogStart = 0, FogEnd = 350 },
		},
		["Sepia"] = {
			CC = { Contrast = 0.15, Saturation = -0.8, Tint = C(255, 225, 170) },
			Bloom = { Intensity = 0.15, Size = 20, Threshold = 1.8 },
		},
		["Pastel"] = {
			Bloom = { Intensity = 0.45, Size = 34, Threshold = 1.1 },
			CC = { Contrast = -0.1, Saturation = -0.1, Brightness = 0.08, Tint = C(255, 235, 245) },
			Atmo = { Density = 0.25, Offset = 0.3, Color = C(240, 220, 235), Decay = C(210, 190, 220), Glare = 0.1, Haze = 1 },
		},
		["Desert Heat"] = {
			Bloom = { Intensity = 0.5, Size = 32, Threshold = 1.2 },
			CC = { Contrast = 0.12, Saturation = 0.15, Brightness = 0.03, Tint = C(255, 220, 170) },
			Rays = { Intensity = 0.25, Spread = 1 },
			Atmo = { Density = 0.3, Offset = 0.2, Color = C(235, 205, 160), Decay = C(200, 150, 100), Glare = 0.5, Haze = 2.5 },
			Light = { ExposureCompensation = 0.2, ColorShift_Top = C(255, 190, 110) },
		},
		["Matrix"] = {
			Bloom = { Intensity = 0.6, Size = 26, Threshold = 1.0 },
			CC = { Contrast = 0.3, Saturation = -0.4, Brightness = -0.03, Tint = C(110, 255, 130) },
			Atmo = { Density = 0.3, Offset = 0, Color = C(30, 80, 40), Decay = C(10, 40, 20), Glare = 0, Haze = 2 },
		},
		["Arctic"] = {
			Bloom = { Intensity = 0.35, Size = 30, Threshold = 1.3 },
			CC = { Contrast = 0.1, Saturation = -0.15, Brightness = 0.05, Tint = C(215, 235, 255) },
			Rays = { Intensity = 0.1, Spread = 0.6 },
			Atmo = { Density = 0.3, Offset = 0.2, Color = C(215, 230, 245), Decay = C(150, 170, 200), Glare = 0.2, Haze = 1.5 },
		},
		["Toxic"] = {
			Bloom = { Intensity = 0.5, Size = 30, Threshold = 1.1 },
			CC = { Contrast = 0.2, Saturation = 0.3, Tint = C(190, 255, 130) },
			Atmo = { Density = 0.45, Offset = 0, Color = C(120, 170, 60), Decay = C(60, 90, 30), Glare = 0, Haze = 3 },
			Light = { ExposureCompensation = -0.15, Ambient = C(50, 70, 30), OutdoorAmbient = C(80, 110, 50) },
		},
		["Moody Fog"] = {
			Bloom = { Intensity = 0.25, Size = 26, Threshold = 1.5 },
			CC = { Contrast = 0.1, Saturation = -0.3, Brightness = -0.02, Tint = C(225, 230, 240) },
			Atmo = { Density = 0.55, Offset = 0.1, Color = C(170, 180, 195), Decay = C(120, 130, 145), Glare = 0, Haze = 3.5 },
			Light = { ExposureCompensation = -0.1, Brightness = 1.2 },
		},
		["Vintage Film"] = {
			Bloom = { Intensity = 0.3, Size = 28, Threshold = 1.4 },
			CC = { Contrast = 0.2, Saturation = -0.2, Brightness = 0.01, Tint = C(255, 240, 215) },
			Blur = { Size = 1 },
		},
		["Golden Glow"] = {
			Bloom = { Intensity = 0.6, Size = 36, Threshold = 1.1 },
			CC = { Contrast = 0.1, Saturation = 0.25, Brightness = 0.03, Tint = C(255, 225, 180) },
			Rays = { Intensity = 0.3, Spread = 1 },
			Atmo = { Density = 0.28, Offset = 0.25, Color = C(255, 220, 170), Decay = C(230, 160, 100), Glare = 0.6, Haze = 1.8 },
			Light = { ExposureCompensation = 0.15, ColorShift_Top = C(255, 200, 120) },
		},
		["Bright & Clean"] = {
			Bloom = { Intensity = 0.25, Size = 24, Threshold = 1.7 },
			CC = { Contrast = 0.08, Saturation = 0.18, Brightness = 0.04, Tint = C(255, 253, 250) },
			Rays = { Intensity = 0.06, Spread = 0.5 },
			Light = { ExposureCompensation = 0.2, ShadowSoftness = 0.3 },
		},
		["Anime"] = {
			Bloom = { Intensity = 0.5, Size = 30, Threshold = 1.2 },
			CC = { Contrast = 0.22, Saturation = 0.55, Brightness = 0.04, Tint = C(255, 245, 250) },
			Rays = { Intensity = 0.14, Spread = 0.8 },
			Atmo = { Density = 0.2, Offset = 0.35, Color = C(200, 220, 255), Decay = C(160, 180, 230), Glare = 0.3, Haze = 0.8 },
		},
		["Nightclub"] = {
			Bloom = { Intensity = 0.9, Size = 48, Threshold = 0.8 },
			CC = { Contrast = 0.25, Saturation = 0.6, Brightness = -0.04, Tint = C(240, 200, 255) },
			Atmo = { Density = 0.4, Offset = 0, Color = C(90, 40, 150), Decay = C(40, 15, 90), Glare = 0, Haze = 2.5 },
			Light = { ExposureCompensation = -0.2, Ambient = C(50, 20, 80), OutdoorAmbient = C(70, 30, 110) },
		},
		["Autumn"] = {
			Bloom = { Intensity = 0.3, Size = 26, Threshold = 1.4 },
			CC = { Contrast = 0.12, Saturation = 0.2, Brightness = 0.01, Tint = C(255, 225, 190) },
			Rays = { Intensity = 0.14, Spread = 0.8 },
			Atmo = { Density = 0.3, Offset = 0.2, Color = C(230, 200, 170), Decay = C(180, 120, 80), Glare = 0.3, Haze = 1.5 },
			Light = { ColorShift_Top = C(255, 190, 120) },
		},
		["Sunrise"] = {
			Bloom = { Intensity = 0.5, Size = 34, Threshold = 1.2 },
			CC = { Contrast = 0.1, Saturation = 0.25, Tint = C(255, 220, 200) },
			Rays = { Intensity = 0.3, Spread = 1 },
			Atmo = { Density = 0.3, Offset = 0.3, Color = C(255, 205, 175), Decay = C(240, 140, 120), Glare = 0.7, Haze = 1.6 },
			Light = { ClockTime = 6.2, ColorShift_Top = C(255, 170, 110) },
		},
		["Nuclear"] = {
			Bloom = { Intensity = 0.8, Size = 40, Threshold = 0.9 },
			CC = { Contrast = 0.3, Saturation = 0.4, Brightness = 0.02, Tint = C(255, 240, 150) },
			Atmo = { Density = 0.5, Offset = 0, Color = C(210, 200, 90), Decay = C(120, 100, 30), Glare = 0, Haze = 3 },
			Light = { ExposureCompensation = -0.1, ColorShift_Top = C(255, 220, 80) },
		},
		["Lo-Fi"] = {
			Bloom = { Intensity = 0.4, Size = 32, Threshold = 1.2 },
			CC = { Contrast = -0.05, Saturation = -0.15, Brightness = 0.02, Tint = C(255, 230, 235) },
			Blur = { Size = 1.2 },
		},
		["Ocean Blue"] = {
			Bloom = { Intensity = 0.35, Size = 28, Threshold = 1.4 },
			CC = { Contrast = 0.1, Saturation = 0.3, Tint = C(190, 225, 255) },
			Rays = { Intensity = 0.12, Spread = 0.8 },
			Atmo = { Density = 0.32, Offset = 0.15, Color = C(150, 200, 235), Decay = C(70, 120, 180), Glare = 0.3, Haze = 1.8 },
		},
	},
}

local function make(class, name, props)
	local inst = Instance.new(class)
	inst.Name = PREFIX .. name
	for k, v in pairs(props) do
		pcall(function()
			inst[k] = v
		end)
	end
	inst.Parent = Lighting
	return inst
end

local function clearOurs(parent)
	for _, d in ipairs(parent:GetChildren()) do
		if isOurs(d) and not d:IsA("Sky") and not d:GetAttribute("Custom") then
			d:Destroy()
		end
	end
end

function Shaders:Apply(name)
	restore(self.tr)
	clearOurs(Lighting)
	self.Current = name or "Off"
	local p = self.Presets[self.Current]
	if not p then
		return
	end
	local s = self.Strength
	local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

	if p.Bloom then
		make("BloomEffect", "Bloom", {
			Intensity = (p.Bloom.Intensity or 0) * s,
			Size = p.Bloom.Size or 24,
			Threshold = p.Bloom.Threshold or 2,
		})
	end
	if p.CC then
		make("ColorCorrectionEffect", "ColorCorrection", {
			Brightness = (p.CC.Brightness or 0) * s,
			Contrast = (p.CC.Contrast or 0) * s,
			Saturation = (p.CC.Saturation or 0) * s,
			TintColor = white:Lerp(p.CC.Tint or white, s),
		})
	end
	if p.Rays then
		make("SunRaysEffect", "SunRays", {
			Intensity = (p.Rays.Intensity or 0) * s,
			Spread = p.Rays.Spread or 0.5,
		})
	end
	if p.DOF then
		make("DepthOfFieldEffect", "DepthOfField", {
			FarIntensity = (p.DOF.FarIntensity or 0) * s,
			NearIntensity = (p.DOF.NearIntensity or 0) * s,
			FocusDistance = p.DOF.FocusDistance or 50,
			InFocusRadius = p.DOF.InFocusRadius or 30,
		})
	end
	if p.Blur then
		make("BlurEffect", "Blur", { Size = (p.Blur.Size or 0) * s })
	end
	if p.Atmo then
		-- only one Atmosphere can be active, so park the game's own while ours is on
		for _, d in ipairs(Lighting:GetChildren()) do
			if d:IsA("Atmosphere") and not isOurs(d) then
				detach(self.tr, d)
			elseif d.Name == PREFIX .. "SkyAtmo" then
				d:Destroy()
			end
		end
		make("Atmosphere", "Atmosphere", {
			Density = (p.Atmo.Density or 0) * s,
			Offset = p.Atmo.Offset or 0,
			Color = p.Atmo.Color or white,
			Decay = p.Atmo.Decay or black,
			Glare = (p.Atmo.Glare or 0) * s,
			Haze = (p.Atmo.Haze or 0) * s,
		})
	end
	for k, v in pairs(p.Light or {}) do
		if k == "ExposureCompensation" then
			v = v * s
		elseif k == "ColorShift_Top" or k == "ColorShift_Bottom" then
			v = black:Lerp(v, s)
		end
		track(self.tr, Lighting, k, v)
	end
end

function Shaders:Add(name, def)
	if not self.Presets[name] then
		table.insert(self.Order, name)
	end
	self.Presets[name] = def
	if self._dropdown then
		local values = {}
		for i, n in ipairs(self.Order) do
			values[i] = (n == "Off") and "Off (none)" or n
		end
		self._dropdown:SetValues(values)
	end
end

Graphics.Shaders = Shaders

---------------------------------------------------------------- skyboxes
local DEFAULT_FACES = {
	Bk = "rbxasset://textures/sky/sky512_bk.tex",
	Dn = "rbxasset://textures/sky/sky512_dn.tex",
	Ft = "rbxasset://textures/sky/sky512_ft.tex",
	Lf = "rbxasset://textures/sky/sky512_lf.tex",
	Rt = "rbxasset://textures/sky/sky512_rt.tex",
	Up = "rbxasset://textures/sky/sky512_up.tex",
}
local BLANK_FACES = { Bk = "", Dn = "", Ft = "", Lf = "", Rt = "", Up = "" }
local FACE_KEYS = { "Bk", "Dn", "Ft", "Lf", "Rt", "Up" }

local Sky = {
	Current = "Off",
	tr = newTracker(),
	Order = {
		"Off (game default)", "Roblox Default", "Clear Noon", "Golden Hour", "Sunset", "Dawn",
		"Night", "Starry Night", "Blood Moon", "Space", "Gloomy", "Vaporwave",
		"Purple Nebula", "Aurora", "Crimson Dusk", "Emerald Dawn", "Sakura", "Neon City",
		"Storm", "Foggy Morning", "Toxic Sky", "Deep Ocean", "Midnight Blue", "Infrared",
		"Eclipse", "Twilight", "Heaven", "Candy", "Desert Noon", "Snowfall", "Lava World", "Cosmic Dust",
		"Gray Sky", "Community Sky 1",
	},
	Presets = {
		["Roblox Default"] = { Faces = DEFAULT_FACES, StarCount = 3000, Light = { ClockTime = 14 } },
		["Clear Noon"] = { Faces = DEFAULT_FACES, StarCount = 0, Light = { ClockTime = 12 } },
		["Golden Hour"] = {
			Faces = DEFAULT_FACES, StarCount = 0,
			Light = { ClockTime = 17.3, ColorShift_Top = C(255, 160, 80), OutdoorAmbient = C(150, 120, 100) },
		},
		["Sunset"] = {
			Faces = DEFAULT_FACES, StarCount = 500,
			Light = { ClockTime = 18.2, ColorShift_Top = C(255, 120, 70), OutdoorAmbient = C(120, 90, 100) },
		},
		["Dawn"] = {
			Faces = DEFAULT_FACES, StarCount = 800,
			Light = { ClockTime = 5.8, ColorShift_Top = C(255, 190, 140), OutdoorAmbient = C(110, 100, 120) },
		},
		["Night"] = {
			Faces = DEFAULT_FACES, StarCount = 5000,
			Light = { ClockTime = 0, OutdoorAmbient = C(50, 55, 90), Ambient = C(25, 25, 45) },
		},
		["Starry Night"] = {
			Faces = BLANK_FACES, StarCount = 9000, Moon = 20,
			Light = { ClockTime = 0, OutdoorAmbient = C(45, 50, 85), Ambient = C(20, 22, 40) },
		},
		["Blood Moon"] = {
			Faces = BLANK_FACES, StarCount = 3000, Moon = 24,
			Light = { ClockTime = 0, ColorShift_Top = C(255, 60, 40), OutdoorAmbient = C(90, 30, 30), Ambient = C(40, 12, 12) },
		},
		["Space"] = {
			Faces = BLANK_FACES, StarCount = 12000, Bodies = false,
			Light = { ClockTime = 0, OutdoorAmbient = C(40, 40, 70), Ambient = C(25, 25, 50) },
		},
		["Gloomy"] = {
			Faces = DEFAULT_FACES, StarCount = 0, Bodies = false,
			Light = { ClockTime = 11, Brightness = 1, Ambient = C(90, 95, 105), OutdoorAmbient = C(110, 115, 125) },
		},
		["Vaporwave"] = {
			Faces = DEFAULT_FACES, StarCount = 1500,
			Light = {
				ClockTime = 18, ColorShift_Top = C(255, 100, 200), ColorShift_Bottom = C(80, 200, 255),
				Ambient = C(120, 60, 140), OutdoorAmbient = C(140, 80, 170),
			},
		},
		-- The presets below tint the whole sky with an Atmosphere (plus stars / clouds / lighting),
		-- so they work without any image assets.
		["Purple Nebula"] = {
			Faces = BLANK_FACES, StarCount = 14000, Moon = 16,
			Atmo = { Density = 0.35, Offset = 0.5, Color = C(150, 70, 210), Decay = C(70, 20, 130), Glare = 0, Haze = 1.2 },
			Light = { ClockTime = 0, ColorShift_Top = C(190, 100, 255), OutdoorAmbient = C(90, 50, 140), Ambient = C(45, 25, 80) },
		},
		["Aurora"] = {
			Faces = BLANK_FACES, StarCount = 11000, Moon = 12,
			Atmo = { Density = 0.3, Offset = 0.6, Color = C(60, 220, 170), Decay = C(20, 110, 140), Glare = 0, Haze = 1 },
			Light = { ClockTime = 0, ColorShift_Top = C(80, 255, 190), OutdoorAmbient = C(50, 110, 120), Ambient = C(20, 50, 70) },
		},
		["Crimson Dusk"] = {
			Faces = DEFAULT_FACES, StarCount = 1000,
			Atmo = { Density = 0.38, Offset = 0.3, Color = C(255, 90, 60), Decay = C(150, 30, 40), Glare = 0.8, Haze = 2 },
			Light = { ClockTime = 18.4, ColorShift_Top = C(255, 90, 50), OutdoorAmbient = C(130, 60, 60) },
		},
		["Emerald Dawn"] = {
			Faces = DEFAULT_FACES, StarCount = 1200,
			Atmo = { Density = 0.3, Offset = 0.3, Color = C(160, 255, 200), Decay = C(60, 160, 120), Glare = 0.5, Haze = 1.5 },
			Light = { ClockTime = 5.9, ColorShift_Top = C(150, 255, 190), OutdoorAmbient = C(90, 130, 110) },
		},
		["Sakura"] = {
			Faces = DEFAULT_FACES, StarCount = 0,
			Atmo = { Density = 0.28, Offset = 0.4, Color = C(255, 200, 220), Decay = C(235, 150, 190), Glare = 0.4, Haze = 1.2 },
			Clouds = { Cover = 0.55, Density = 0.55, Color = C(255, 225, 238) },
			Light = { ClockTime = 16.5, ColorShift_Top = C(255, 190, 215), OutdoorAmbient = C(170, 130, 150) },
		},
		["Neon City"] = {
			Faces = BLANK_FACES, StarCount = 500, Bodies = false,
			Atmo = { Density = 0.4, Offset = 0.4, Color = C(255, 50, 200), Decay = C(40, 60, 200), Glare = 0, Haze = 2.5 },
			Light = { ClockTime = 0, ColorShift_Top = C(255, 60, 210), ColorShift_Bottom = C(60, 120, 255), OutdoorAmbient = C(110, 50, 150), Ambient = C(50, 25, 90) },
		},
		["Storm"] = {
			Faces = DEFAULT_FACES, StarCount = 0, Bodies = false,
			Atmo = { Density = 0.5, Offset = 0, Color = C(90, 100, 115), Decay = C(50, 58, 72), Glare = 0, Haze = 3 },
			Clouds = { Cover = 0.95, Density = 0.9, Color = C(70, 75, 85) },
			Light = { ClockTime = 13, Brightness = 1, Ambient = C(70, 75, 85), OutdoorAmbient = C(90, 95, 105) },
		},
		["Foggy Morning"] = {
			Faces = DEFAULT_FACES, StarCount = 0, Bodies = false,
			Atmo = { Density = 0.6, Offset = 0.1, Color = C(215, 220, 225), Decay = C(180, 188, 196), Glare = 0, Haze = 4 },
			Clouds = { Cover = 0.7, Density = 0.6, Color = C(225, 228, 232) },
			Light = { ClockTime = 7, Ambient = C(120, 125, 135), OutdoorAmbient = C(140, 145, 155) },
		},
		["Toxic Sky"] = {
			Faces = DEFAULT_FACES, StarCount = 0, Bodies = false,
			Atmo = { Density = 0.45, Offset = 0.2, Color = C(150, 220, 60), Decay = C(70, 120, 20), Glare = 0, Haze = 2.5 },
			Clouds = { Cover = 0.8, Density = 0.7, Color = C(130, 190, 70) },
			Light = { ClockTime = 15, ColorShift_Top = C(190, 255, 90), OutdoorAmbient = C(90, 120, 50) },
		},
		["Deep Ocean"] = {
			Faces = BLANK_FACES, StarCount = 0, Bodies = false,
			Atmo = { Density = 0.55, Offset = 0, Color = C(20, 110, 160), Decay = C(5, 40, 80), Glare = 0, Haze = 4 },
			Light = { ClockTime = 12, ColorShift_Top = C(80, 190, 230), OutdoorAmbient = C(30, 90, 130), Ambient = C(10, 40, 70) },
		},
		["Midnight Blue"] = {
			Faces = BLANK_FACES, StarCount = 8000, Moon = 18,
			Atmo = { Density = 0.3, Offset = 0.4, Color = C(40, 70, 160), Decay = C(15, 25, 80), Glare = 0, Haze = 1 },
			Light = { ClockTime = 0, OutdoorAmbient = C(40, 55, 120), Ambient = C(15, 22, 55) },
		},
		["Infrared"] = {
			Faces = BLANK_FACES, StarCount = 6000, Moon = 10,
			Atmo = { Density = 0.35, Offset = 0.3, Color = C(255, 30, 60), Decay = C(120, 0, 30), Glare = 0, Haze = 2 },
			Light = { ClockTime = 0, ColorShift_Top = C(255, 30, 50), OutdoorAmbient = C(140, 20, 40), Ambient = C(60, 5, 15) },
		},
		["Eclipse"] = {
			Faces = BLANK_FACES, StarCount = 7000, Sun = 28, Moon = 28,
			Atmo = { Density = 0.4, Offset = 0.2, Color = C(200, 110, 40), Decay = C(60, 25, 10), Glare = 1, Haze = 2 },
			Light = { ClockTime = 12, Brightness = 0.6, ExposureCompensation = -0.8, OutdoorAmbient = C(70, 50, 40), Ambient = C(35, 25, 20) },
		},
		["Twilight"] = {
			Faces = DEFAULT_FACES, StarCount = 3000, Moon = 14,
			Atmo = { Density = 0.33, Offset = 0.35, Color = C(150, 120, 200), Decay = C(70, 50, 130), Glare = 0.2, Haze = 1.6 },
			Light = { ClockTime = 18.9, ColorShift_Top = C(190, 140, 230), OutdoorAmbient = C(100, 85, 140) },
		},
		["Heaven"] = {
			Faces = DEFAULT_FACES, StarCount = 0,
			Atmo = { Density = 0.25, Offset = 0.5, Color = C(255, 245, 220), Decay = C(255, 215, 150), Glare = 1.2, Haze = 1 },
			Clouds = { Cover = 0.75, Density = 0.4, Color = C(255, 250, 240) },
			Light = { ClockTime = 12.5, Brightness = 3, ExposureCompensation = 0.3, ColorShift_Top = C(255, 235, 190), OutdoorAmbient = C(190, 180, 160) },
		},
		["Candy"] = {
			Faces = DEFAULT_FACES, StarCount = 0,
			Atmo = { Density = 0.3, Offset = 0.45, Color = C(255, 170, 230), Decay = C(150, 210, 255), Glare = 0.3, Haze = 1.3 },
			Clouds = { Cover = 0.6, Density = 0.6, Color = C(255, 205, 240) },
			Light = { ClockTime = 14, ColorShift_Top = C(255, 190, 235), OutdoorAmbient = C(200, 150, 210) },
		},
		["Desert Noon"] = {
			Faces = DEFAULT_FACES, StarCount = 0,
			Atmo = { Density = 0.3, Offset = 0.2, Color = C(245, 215, 160), Decay = C(210, 150, 90), Glare = 0.6, Haze = 2.5 },
			Light = { ClockTime = 12, Brightness = 3, ColorShift_Top = C(255, 215, 150), OutdoorAmbient = C(170, 140, 100) },
		},
		["Snowfall"] = {
			Faces = DEFAULT_FACES, StarCount = 0, Bodies = false,
			Atmo = { Density = 0.5, Offset = 0.1, Color = C(225, 232, 240), Decay = C(185, 200, 215), Glare = 0, Haze = 3.5 },
			Clouds = { Cover = 0.9, Density = 0.7, Color = C(220, 226, 235) },
			Light = { ClockTime = 11, Ambient = C(130, 140, 155), OutdoorAmbient = C(150, 160, 175) },
		},
		["Lava World"] = {
			Faces = BLANK_FACES, StarCount = 0, Bodies = false,
			Atmo = { Density = 0.5, Offset = 0, Color = C(255, 90, 20), Decay = C(120, 25, 0), Glare = 0, Haze = 3.5 },
			Clouds = { Cover = 0.85, Density = 0.8, Color = C(90, 30, 15) },
			Light = { ClockTime = 17, ColorShift_Top = C(255, 100, 30), OutdoorAmbient = C(150, 50, 20), Ambient = C(70, 20, 5) },
		},
		["Gray Sky"] = {
			-- flat, even, shadowless overcast gray: no texture needed, so it can never fail to load
			Faces = BLANK_FACES, StarCount = 0, Bodies = false,
			Atmo = { Density = 0.35, Offset = 0.05, Color = C(168, 170, 174), Decay = C(150, 152, 157), Glare = 0, Haze = 1.2 },
			Clouds = { Cover = 1, Density = 0.55, Color = C(165, 167, 172) },
			Light = { ClockTime = 13, Brightness = 2, ExposureCompensation = 0, ColorShift_Top = C(190, 190, 195),
				OutdoorAmbient = C(140, 142, 148), Ambient = C(95, 97, 103) },
		},
		-- a real six-face sky found in a public script (rbxassetid 92464157..92464250). Remote = the
		-- faces download from Roblox, so the menu checks they actually loaded and tells you if not.
		["Community Sky 1"] = {
			Remote = true, StarCount = 0, Bodies = false,
			Faces = {
				Bk = "rbxassetid://92464172", Dn = "rbxassetid://92464250", Ft = "rbxassetid://92464217",
				Lf = "rbxassetid://92464234", Rt = "rbxassetid://92464189", Up = "rbxassetid://92464157",
			},
			Light = { ClockTime = 14 },
		},
		["Cosmic Dust"] = {
			Faces = BLANK_FACES, StarCount = 20000, Bodies = false,
			Atmo = { Density = 0.22, Offset = 0.6, Color = C(110, 120, 230), Decay = C(210, 100, 200), Glare = 0, Haze = 0.8 },
			Light = { ClockTime = 0, OutdoorAmbient = C(70, 70, 140), Ambient = C(35, 35, 80) },
		},
	},
}

function Sky:_clear()
	for _, d in ipairs(Lighting:GetChildren()) do
		if isOurs(d) and (d:IsA("Sky") or d.Name == PREFIX .. "SkyAtmo") then
			d:Destroy()
		end
	end
	local terrain = workspace.Terrain
	local c = terrain:FindFirstChild(PREFIX .. "SkyClouds")
	if c then
		c:Destroy()
	end
end

function Sky:Apply(name)
	restore(self.tr)
	self:_clear()
	self.Current = name or "Off"
	local p = self.Presets[self.Current]
	if not p then
		return
	end
	for _, d in ipairs(Lighting:GetChildren()) do
		if d:IsA("Sky") and not isOurs(d) then
			detach(self.tr, d)
		end
	end
	local sky = Instance.new("Sky")
	sky.Name = PREFIX .. "Sky"
	local f = p.Faces or DEFAULT_FACES
	sky.SkyboxBk, sky.SkyboxDn, sky.SkyboxFt = f.Bk, f.Dn, f.Ft
	sky.SkyboxLf, sky.SkyboxRt, sky.SkyboxUp = f.Lf, f.Rt, f.Up
	sky.StarCount = p.StarCount or 3000
	sky.CelestialBodiesShown = p.Bodies ~= false
	sky.SunAngularSize = p.Sun or 21
	sky.MoonAngularSize = p.Moon or 11
	sky.Parent = Lighting
	for k, v in pairs(p.Light or {}) do
		track(self.tr, Lighting, k, v)
	end
	if p.Atmo then
		-- only one Atmosphere is active: park the game's own and any shader-preset one
		for _, d in ipairs(Lighting:GetChildren()) do
			if d:IsA("Atmosphere") and not isOurs(d) then
				detach(self.tr, d)
			elseif d.Name == PREFIX .. "Atmosphere" then
				d:Destroy()
			end
		end
		local a = Instance.new("Atmosphere")
		a.Name = PREFIX .. "SkyAtmo"
		a:SetAttribute("Custom", true) -- survives the shader preset cleanup
		a.Density = p.Atmo.Density or 0.3
		a.Offset = p.Atmo.Offset or 0
		a.Color = p.Atmo.Color or Color3.new(1, 1, 1)
		a.Decay = p.Atmo.Decay or Color3.new(0, 0, 0)
		a.Glare = p.Atmo.Glare or 0
		a.Haze = p.Atmo.Haze or 0
		a.Parent = Lighting
	end
	if p.Clouds then
		local terrain = workspace.Terrain
		for _, c in ipairs(terrain:GetChildren()) do
			if c:IsA("Clouds") and not isOurs(c) then
				track(self.tr, c, "Enabled", false)
			end
		end
		local c = Instance.new("Clouds")
		c.Name = PREFIX .. "SkyClouds"
		c.Cover = p.Clouds.Cover or 0.5
		c.Density = p.Clouds.Density or 0.5
		c.Color = p.Clouds.Color or Color3.new(1, 1, 1)
		c.Parent = terrain
	end
	-- re-apply any sky tweaks from the World tab (star count, sun size, ...)
	if Graphics.World then
		Graphics.World:ApplySky()
	end
end

function Sky:SetTime(t)
	track(self.tr, Lighting, "ClockTime", t)
end

-- Universal skybox input. Accepts, separated by commas / spaces / new lines:
--   * one ID, URL or rbxassetid:// string  -> a Sky asset / model, a Decal, or an image
--   * six of them in the order bk,dn,ft,lf,rt,up
--   * keyed faces:  bk=123 dn=456 ft=... up=...  (any subset, the rest reuse the first)
-- Catalog / Creator Store links work too (roblox.com/catalog/123/..., create.roblox.com/store/asset/123).
-- Every ID is resolved through GetObjects first, so a Sky model gives all six faces, and a Decal ID
-- (what the website shows) is converted to the real image ID. Anything that cannot be resolved is
-- used as a raw image ID.
local FACE_ALIAS = {
	bk = "Bk", back = "Bk", dn = "Dn", down = "Dn", bottom = "Dn", ft = "Ft", front = "Ft",
	lf = "Lf", left = "Lf", rt = "Rt", right = "Rt", up = "Up", top = "Up",
}
local SKY_PROPS = { Bk = "SkyboxBk", Dn = "SkyboxDn", Ft = "SkyboxFt", Lf = "SkyboxLf", Rt = "SkyboxRt", Up = "SkyboxUp" }

local function toAssetUrl(token)
	if not token or token == "" then
		return nil
	end
	local id = string.match(token, "^rbxassetid://(%d+)") or string.match(token, "[?&]id=(%d+)")
		or string.match(token, "/asset/?%?id=(%d+)") or string.match(token, "/catalog/(%d+)")
		or string.match(token, "/library/(%d+)") or string.match(token, "/store/asset/(%d+)")
		or string.match(token, "/marketplace/asset/(%d+)") or string.match(token, "^(%d+)$")
	if id then
		return "rbxassetid://" .. id, id
	end
	if string.match(token, "^rbxasset") or string.match(token, "^https?://") then
		return token
	end
	local digits = string.match(token, "(%d%d%d%d%d+)") -- last resort: any long number in the text
	return digits and ("rbxassetid://" .. digits) or nil, digits
end

-- Returns table of faces if the asset is a Sky (or contains one), a single image url otherwise.
local resolveCache = {}
local function resolveAsset(url)
	if resolveCache[url] then
		return resolveCache[url]
	end
	local result = { image = url }
	local ok, objs = pcall(function()
		return game:GetObjects(url)
	end)
	if ok and type(objs) == "table" then
		for _, o in ipairs(objs) do
			local sky = (o:IsA("Sky") and o) or o:FindFirstChildWhichIsA("Sky", true)
			if sky then
				local f = {}
				for k, prop in pairs(SKY_PROPS) do
					f[k] = sky[prop]
				end
				result = { faces = f, sky = sky }
				break
			end
			local img = (o:IsA("Decal") and o) or o:FindFirstChildWhichIsA("Decal", true)
			if img and img.Texture ~= "" then
				result = { image = img.Texture }
				break
			end
			local tex = o:IsA("Texture") and o or o:FindFirstChildWhichIsA("Texture", true)
			if tex and tex.Texture ~= "" then
				result = { image = tex.Texture }
				break
			end
			if o:IsA("ImageLabel") or o:IsA("ImageButton") then
				result = { image = o.Image }
				break
			end
		end
		for _, o in ipairs(objs) do
			pcall(function()
				o:Destroy()
			end)
		end
	end
	resolveCache[url] = result
	return result
end

-- parse text into an ordered list of face assignments; returns faces table or nil
local function parseSkyInput(str)
	local tokens, keyed, any = {}, {}, false
	for token in string.gmatch(str or "", "[^,%s;]+") do
		local k, v = string.match(token, "^(%a+)=(.+)$")
		if k and FACE_ALIAS[string.lower(k)] then
			keyed[FACE_ALIAS[string.lower(k)]] = v
			any = true
		else
			tokens[#tokens + 1] = token
			any = true
		end
	end
	return any and { list = tokens, keyed = keyed } or nil
end

function Sky:ApplyCustom(str, onDone)
	local parsed = parseSkyInput(str)
	if not parsed then
		return false
	end
	task.spawn(function()
		local faces = {}
		local first
		local function image(token)
			local url = toAssetUrl(token)
			if not url then
				return nil
			end
			local r = resolveAsset(url)
			if r.faces then -- a whole Sky: use all of its faces
				for _, key in ipairs(FACE_KEYS) do
					faces[key] = faces[key] or r.faces[key]
				end
				first = first or r.faces.Ft
				return nil, true
			end
			return r.image
		end
		local gotSky = false
		for i, token in ipairs(parsed.list) do
			local img, isSky = image(token)
			if isSky then
				gotSky = true
			elseif img then
				if #parsed.list == 1 then
					for _, key in ipairs(FACE_KEYS) do
						faces[key] = img
					end
				else
					local key = FACE_KEYS[i]
					if key then
						faces[key] = img
					end
				end
				first = first or img
			end
		end
		for key, token in pairs(parsed.keyed) do
			local img = image(token)
			if img then
				faces[key] = img
				first = first or img
			end
		end
		if not first then
			if onDone then
				onDone(false, "Could not read any asset ID")
			end
			return
		end
		for _, key in ipairs(FACE_KEYS) do
			faces[key] = faces[key] or first -- missing faces reuse the first one
		end
		-- preload so the faces are on screen immediately, and report any that fail
		local failed = 0
		pcall(function()
			local list = {}
			for _, key in ipairs(FACE_KEYS) do
				list[#list + 1] = faces[key]
			end
			game:GetService("ContentProvider"):PreloadAsync(list, function(_, status)
				if status == Enum.AssetFetchStatus.Failure or status == Enum.AssetFetchStatus.TimedOut then
					failed += 1
				end
			end)
		end)
		self.Presets["Custom"] = { Faces = faces, StarCount = 0, Bodies = false }
		self:Apply("Custom")
		self.CustomFaces = faces
		if onDone then
			onDone(true, failed > 0 and (failed .. " face(s) failed to load - wrong ID type or not public?") or (gotSky and "Sky asset applied" or nil))
		end
	end)
	return true
end

-- stores the current custom skybox in the dropdown list
function Sky:SaveCustom(name)
	if not self.CustomFaces then
		return false
	end
	name = (name and name ~= "") and name or ("Custom " .. (#self.Order))
	local faces = {}
	for k, v in pairs(self.CustomFaces) do
		faces[k] = v
	end
	Graphics:AddSkybox(name, { Faces = faces, StarCount = 0, Bodies = false })
	return name
end

Graphics.Sky = Sky

function Graphics:AddSkybox(name, def)
	if not Sky.Presets[name] then
		table.insert(Sky.Order, name)
	end
	Sky.Presets[name] = def
	if Sky._dropdown then
		Sky._dropdown:SetValues(Sky.Order)
	end
end

---------------------------------------------------------------- character visuals (your own character only)
local LocalPlayer = Players.LocalPlayer

-- aura styles: particle styles use a ParticleEmitter, styles with a Kind are built from glowing beads
local AURA_SOFT = "rbxasset://textures/particles/smoke_main.dds"
local AURA_SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local AURAS = {
	["Orbs"] = { Tex = AURA_SPARK, Rate = 25, Life = NumberRange.new(0.6, 1.2), Speed = NumberRange.new(1, 3), Spread = 180, S0 = 0.35, S1 = 0, A0 = 0.2, Glow = 1 },
	["Flames"] = { Tex = AURA_SOFT, Rate = 70, Life = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(3, 6), Spread = 22, S0 = 1.8, S1 = 0.2, A0 = 0.25, Glow = 1, Accel = Vector3.new(0, 7, 0) },
	["Electric"] = { Tex = AURA_SPARK, Rate = 45, Life = NumberRange.new(0.12, 0.28), Speed = NumberRange.new(8, 14), Spread = 180, S0 = 0.55, S1 = 0.1, A0 = 0, Glow = 1, Rot = 400 },
	["Smoke"] = { Tex = AURA_SOFT, Rate = 30, Life = NumberRange.new(1.5, 2.5), Speed = NumberRange.new(1, 2), Spread = 60, S0 = 1.5, S1 = 4, A0 = 0.55, Glow = 0, Accel = Vector3.new(0, 2, 0), Rot = 40 },
	["Sparkles"] = { Tex = AURA_SPARK, Rate = 35, Life = NumberRange.new(1, 1.8), Speed = NumberRange.new(1, 3), Spread = 180, S0 = 0.45, S1 = 0, A0 = 0, Glow = 1, Rot = 120 },
	["Galaxy"] = { Tex = AURA_SPARK, Rate = 70, Life = NumberRange.new(2, 3), Speed = NumberRange.new(0.5, 1.5), Spread = 180, S0 = 0.28, S1 = 0.05, A0 = 0, Glow = 1, Rot = 60, Drag = 1 },
	["Snowfall"] = { Tex = AURA_SOFT, Rate = 25, Life = NumberRange.new(2, 3), Speed = NumberRange.new(0.3, 1), Spread = 180, S0 = 0.3, S1 = 0.25, A0 = 0.1, Glow = 0.2, Accel = Vector3.new(0, -3, 0) },
	["Void"] = { Tex = AURA_SOFT, Rate = 35, Life = NumberRange.new(1, 1.6), Speed = NumberRange.new(0, 0.6), Spread = 180, S0 = 2.2, S1 = 0.4, A0 = 0.25, Glow = 0, Rot = 80 },
	["Embers"] = { Tex = AURA_SPARK, Rate = 40, Life = NumberRange.new(1.5, 2.5), Speed = NumberRange.new(2, 5), Spread = 40, S0 = 0.32, S1 = 0, A0 = 0, Glow = 1, Accel = Vector3.new(0, 5, 0) },
	["Halo"] = { Kind = "halo", Count = 24, Bead = 0.16 },
	["Orbiting Orbs"] = { Kind = "orbit", Count = 5, Bead = 0.75 },
	["Spiral"] = { Kind = "spiral", Count = 18, Bead = 0.3 },
	["Ground Ring"] = { Kind = "ground", Count = 30, Bead = 0.22 },
}
local AURA_ORDER = {
	"Orbs", "Flames", "Electric", "Smoke", "Sparkles", "Galaxy", "Snowfall", "Void", "Embers",
	"Halo", "Orbiting Orbs", "Spiral", "Ground Ring",
}

local Character = {
	tr = newTracker(),
	created = {},
	parts = {},
	AuraStyles = AURA_ORDER,
	Materials = {
		"Neon", "ForceField", "Glass", "SmoothPlastic", "Plastic", "Metal", "DiamondPlate",
		"Foil", "Ice", "Marble", "Granite", "Slate", "Wood", "Fabric",
	},
	S = {
		Enabled = false, Material = "Neon", Color = C(57, 255, 20), Transparency = 0, Reflectance = 0,
		Rainbow = false, RainbowSpeed = 0.5, Accessories = true, Strip = true,
		Outline = false, OutlineColor = C(255, 255, 255), FillColor = C(255, 255, 255), FillTransparency = 1,
		Trail = false, TrailColor = C(0, 255, 255), TrailLifetime = 0.6,
		Aura = false, AuraColor = C(255, 0, 170), AuraColor2 = C(120, 60, 255),
		AuraStyle = "Orbs", AuraIntensity = 1, AuraSize = 1,
		Glow = false, GlowColor = C(255, 255, 255), GlowRange = 14, GlowBrightness = 2,
	},
}

local function stripInst(tr, d)
	if d:IsA("SurfaceAppearance") then
		detach(tr, d)
	elseif d:IsA("Decal") then
		track(tr, d, "Transparency", 1)
	elseif d:IsA("Shirt") then
		track(tr, d, "ShirtTemplate", "")
	elseif d:IsA("Pants") then
		track(tr, d, "PantsTemplate", "")
	elseif d:IsA("ShirtGraphic") then
		track(tr, d, "Graphic", "")
	elseif d:IsA("MeshPart") then
		track(tr, d, "TextureID", "")
	elseif d:IsA("SpecialMesh") then
		track(tr, d, "TextureId", "")
	end
end

function Character:_make(class, name, props, parent)
	local inst = Instance.new(class)
	inst.Name = PREFIX .. name
	for k, v in pairs(props) do
		pcall(function()
			inst[k] = v
		end)
	end
	inst.Parent = parent
	table.insert(self.created, inst)
	return inst
end

function Character:_paint(d)
	local S = self.S
	if not isPart(d) or isOurs(d) or d.Name == "HumanoidRootPart" or d.Transparency >= 1 then
		return
	end
	if not S.Accessories and d:FindFirstAncestorWhichIsA("Accessory") then
		return
	end
	local ok, mat = pcall(function()
		return Enum.Material[S.Material]
	end)
	if ok then
		track(self.tr, d, "Material", mat)
	end
	track(self.tr, d, "Color", S.Color)
	track(self.tr, d, "Reflectance", S.Reflectance)
	if S.Transparency > 0 then
		track(self.tr, d, "Transparency", math.max(d.Transparency, S.Transparency))
	end
	table.insert(self.parts, d)
end

function Character:_handle(d)
	if not self.S.Enabled or isOurs(d) then
		return
	end
	self:_paint(d)
	if self.S.Strip then
		stripInst(self.tr, d)
	end
end

-- rebuilds every character visual from the current settings (always restores first)
function Character:Refresh()
	restore(self.tr)
	for _, inst in ipairs(self.created) do
		pcall(function()
			inst:Destroy()
		end)
	end
	self.created, self.parts = {}, {}
	self.hl, self.trail, self.aura, self.light = nil, nil, nil, nil
	self.anim, self.auraParts = nil, nil

	local char = LocalPlayer.Character
	if not char then
		self:_updateLoop()
		return
	end
	local S = self.S

	if S.Enabled then
		for _, d in ipairs(char:GetDescendants()) do
			self:_handle(d)
		end
		table.insert(self.tr.conns, char.DescendantAdded:Connect(function(d)
			task.defer(function()
				self:_handle(d)
			end)
		end))
	end

	if S.Outline then
		self.hl = self:_make("Highlight", "Outline", {
			Adornee = char,
			FillColor = S.FillColor,
			FillTransparency = S.FillTransparency,
			OutlineColor = S.OutlineColor,
			OutlineTransparency = 0,
			DepthMode = Enum.HighlightDepthMode.Occluded,
		}, char)
	end

	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hrp then
		if S.Trail then
			local a0 = self:_make("Attachment", "TrailA0", { Position = Vector3.new(0, 1, 0) }, hrp)
			local a1 = self:_make("Attachment", "TrailA1", { Position = Vector3.new(0, -1, 0) }, hrp)
			self.trail = self:_make("Trail", "Trail", {
				Attachment0 = a0,
				Attachment1 = a1,
				Lifetime = S.TrailLifetime,
				Color = ColorSequence.new(S.TrailColor),
				Transparency = NumberSequence.new(0, 1),
				LightEmission = 1,
				FaceCamera = true,
				MinLength = 0.05,
			}, hrp)
		end
		if S.Aura then
			local st = AURAS[S.AuraStyle] or AURAS["Orbs"]
			if st.Kind then
				self:_buildAuraParts(st)
			else
				local rot = st.Rot or 0
				self.aura = self:_make("ParticleEmitter", "Aura", {
					Texture = st.Tex,
					Rate = st.Rate * S.AuraIntensity,
					Lifetime = st.Life,
					Speed = st.Speed,
					SpreadAngle = Vector2.new(st.Spread, st.Spread),
					Size = NumberSequence.new({
						NumberSequenceKeypoint.new(0, st.S0 * S.AuraSize),
						NumberSequenceKeypoint.new(1, st.S1 * S.AuraSize),
					}),
					Transparency = NumberSequence.new(st.A0, 1),
					LightEmission = st.Glow,
					Color = ColorSequence.new(S.AuraColor, S.AuraColor2),
					Acceleration = st.Accel or Vector3.new(),
					Rotation = NumberRange.new(0, 360),
					RotSpeed = NumberRange.new(-rot, rot),
					Drag = st.Drag or 0,
				}, hrp)
			end
		end
		if S.Glow then
			self.light = self:_make("PointLight", "Glow", {
				Color = S.GlowColor,
				Range = S.GlowRange,
				Brightness = S.GlowBrightness,
				Shadows = false,
			}, hrp)
		end
		self.hrp = hrp
	end
	self:_updateLoop()
end

-- bead-based auras (halo / orbiting orbs / spiral / ground ring): small glowing parts that follow you.
-- They live under the camera, so only you see them.
function Character:_buildAuraParts(st)
	local S = self.S
	local folder = self:_make("Folder", "AuraParts", {}, workspace.CurrentCamera or workspace)
	local sz = S.AuraSize
	local n = st.Count
	local parts = {}
	for i = 1, n do
		local p = Instance.new("Part")
		p.Name = PREFIX .. "AuraBead"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Material = Enum.Material.Neon
		p.Shape = Enum.PartType.Ball
		p.Size = Vector3.new(st.Bead * sz, st.Bead * sz, st.Bead * sz)
		p.Color = S.AuraColor:Lerp(S.AuraColor2, (i - 1) / math.max(n - 1, 1))
		p.Parent = folder
		parts[i] = p
	end
	self.auraParts = parts
	local kind = st.Kind
	local sin, cos, pi = math.sin, math.cos, math.pi
	self.anim = function(t, root)
		local pos = root.Position
		for i = 1, n do
			local p = parts[i]
			if kind == "orbit" then
				local a = t * 1.8 + i * (2 * pi / n)
				p.Position = pos + Vector3.new(cos(a) * 3.4 * sz, sin(t * 2 + i) * 0.8, sin(a) * 3.4 * sz)
			elseif kind == "halo" then
				local a = i * (2 * pi / n) + t * 0.8
				p.Position = pos + Vector3.new(cos(a) * 1.15 * sz, 3.3 + sin(t * 2) * 0.12, sin(a) * 1.15 * sz)
			elseif kind == "spiral" then
				local a = t * 2.2 + i * 0.75
				local h = ((i - 1) / math.max(n - 1, 1)) * 6.4 - 3 + sin(t + i) * 0.15
				local r = (2.1 + sin(i * 0.5 + t) * 0.35) * sz
				p.Position = pos + Vector3.new(cos(a) * r, h, sin(a) * r)
			else -- ground ring
				local a = i * (2 * pi / n) - t * 1.2
				local r = (2.7 + sin(t * 2) * 0.35) * sz
				p.Position = pos + Vector3.new(cos(a) * r, -2.85 + sin(t * 4 + i) * 0.12, sin(a) * r)
			end
		end
	end
end

-- the render loop only exists while something needs it (rainbow colors or an animated aura)
function Character:_updateLoop()
	local need = self.S.Rainbow or self.anim ~= nil
	if need and not self._loop then
		self._loop = RunService.RenderStepped:Connect(function()
			local S = self.S
			local t = os.clock()
			local root = self.hrp
			if self.anim and root and root.Parent then
				self.anim(t, root)
			end
			if not S.Rainbow then
				return
			end
			local c = Color3.fromHSV((t * S.RainbowSpeed) % 1, 0.85, 1)
			for _, p in ipairs(self.parts) do
				if p.Parent then
					p.Color = c
				end
			end
			if self.auraParts then
				for _, p in ipairs(self.auraParts) do
					p.Color = c
				end
			end
			if self.hl and self.hl.Parent then
				self.hl.OutlineColor = c
			end
			if self.trail and self.trail.Parent then
				self.trail.Color = ColorSequence.new(c)
			end
			if self.aura and self.aura.Parent then
				self.aura.Color = ColorSequence.new(c)
			end
			if self.light and self.light.Parent then
				self.light.Color = c
			end
		end)
	elseif not need and self._loop then
		self._loop:Disconnect()
		self._loop = nil
	end
end

function Character:Init()
	if self._init then
		return
	end
	self._init = true
	self._cconn = LocalPlayer.CharacterAdded:Connect(function(char)
		char:WaitForChild("HumanoidRootPart", 10)
		task.wait(0.5) -- let the appearance load
		self:Refresh()
	end)
end

-- change a setting; rapid changes (slider drags) are coalesced into one refresh
function Character:Set(key, value)
	self.S[key] = value
	self:Init()
	if self._pending then
		return
	end
	self._pending = true
	task.defer(function()
		self._pending = false
		self:Refresh()
	end)
end

function Character:Destroy()
	for _, k in ipairs({ "Enabled", "Outline", "Trail", "Aura", "Glow", "Rainbow" }) do
		self.S[k] = false
	end
	self:Refresh()
	if self._cconn then
		self._cconn:Disconnect()
		self._cconn = nil
	end
	if self._loop then
		self._loop:Disconnect()
		self._loop = nil
	end
	self._init = false
end

Graphics.Character = Character

---------------------------------------------------------------- angel wings
-- Built like a real wing instead of a row of slats: an arched arm (shoulder -> elbow -> wrist)
-- carries six rows of feathers (scapulars, secondaries, primaries and three rows of coverts that
-- overlap them). Every feather is a flattened ellipsoid, so tips and roots are soft instead of
-- blocky, and colours blend from a base to a tip colour. The wing unfolds when enabled, breathes
-- while idle, flaps with a fast down-stroke, and the feather tips trail the motion.
-- Local-only (the parts live under your camera); nothing here replicates to other players.
local WING_STYLES = {
	["Angel"] = { Base = C(232, 238, 250), Tip = C(255, 255, 255), Glow = false },
	["Seraph Gold"] = { Base = C(255, 196, 96), Tip = C(255, 247, 205), Glow = true },
	["Dark Angel"] = { Base = C(22, 22, 32), Tip = C(128, 54, 200), Glow = false },
	["Phoenix"] = { Base = C(255, 64, 22), Tip = C(255, 222, 76), Glow = true },
	["Ice"] = { Base = C(130, 198, 255), Tip = C(238, 251, 255), Glow = true },
	["Custom"] = nil,
}
local WING_STYLE_ORDER = { "Angel", "Seraph Gold", "Dark Angel", "Phoenix", "Ice", "Custom" }

-- s0/s1: where on the arm the feathers attach (0 = shoulder, 1 = wrist)
-- a0/a1: feather angle in degrees (0 = straight out, 90 = hanging straight down, negative = up)
-- l0/l1: length in studs at size 1      wr: width / length      z: how far toward the viewer the row sits
-- c: colour blend (0 = base colour, 1 = tip colour)
local WING_ROWS = {
	{ count = 5, s0 = 0.04, s1 = 0.30, a0 = 118, a1 = 104, l0 = 1.25, l1 = 1.70, wr = 0.30, z = 0.000, c = 0.00 }, -- scapulars
	{ count = 9, s0 = 0.32, s1 = 0.90, a0 = 100, a1 = 70, l0 = 2.00, l1 = 2.85, wr = 0.17, z = 0.010, c = 0.30 }, -- secondaries
	{ count = 10, s0 = 0.93, s1 = 1.00, a0 = 62, a1 = -16, l0 = 2.60, l1 = 3.90, wr = 0.145, z = 0.020, c = 0.62 }, -- primaries
	{ count = 9, s0 = 0.32, s1 = 0.90, a0 = 96, a1 = 68, l0 = 1.10, l1 = 1.55, wr = 0.26, z = 0.045, c = 0.12 }, -- secondary coverts
	{ count = 10, s0 = 0.93, s1 = 1.00, a0 = 60, a1 = -14, l0 = 1.30, l1 = 2.10, wr = 0.24, z = 0.055, c = 0.45 }, -- primary coverts
	{ count = 12, s0 = 0.08, s1 = 0.98, a0 = 88, a1 = 40, l0 = 0.55, l1 = 0.80, wr = 0.42, z = 0.085, c = 0.08 }, -- lesser coverts
}

-- the arm is a quadratic curve in the wing plane (u = outward, v = up), in studs at size 1
local ARM_U1, ARM_V1, ARM_U2, ARM_V2 = 0.45, 1.70, 2.10, 2.55
local function armPoint(s)
	local b, c = 2 * (1 - s) * s, s * s
	return b * ARM_U1 + c * ARM_U2, b * ARM_V1 + c * ARM_V2
end

local Wings = {
	tr = newTracker(),
	created = {},
	feathers = {},
	parts = {},
	cfs = {},
	Styles = WING_STYLES,
	StyleOrder = WING_STYLE_ORDER,
	S = {
		Enabled = false,
		Style = "Angel",
		ColorL = WING_STYLES["Angel"].Base, ColorR = WING_STYLES["Angel"].Base, -- left / right wing colour
		Tip = WING_STYLES["Angel"].Tip, TipBlend = 1, -- feather tips fade toward this colour
		Halo = false, HaloColor = C(255, 232, 150),
		Size = 1, Spread = 55,
		Flap = true, FlapSpeed = 1, FlapAmount = 22,
		Glow = false, Sparkles = false,
	},
}

function Wings:_build()
	local S = self.S
	local tip = S.Tip
	local material = S.Glow and Enum.Material.Neon or Enum.Material.SmoothPlastic
	local parent = workspace.CurrentCamera or workspace
	local feathers, parts = {}, {}
	for sideIdx, mirror in ipairs({ -1, 1 }) do
		for rowIdx, row in ipairs(WING_ROWS) do
			for i = 1, row.count do
				local t = (i - 1) / math.max(row.count - 1, 1)
				local rng = Random.new(rowIdx * 131 + i * 17 + sideIdx)
				local len = (row.l0 + (row.l1 - row.l0) * t) * S.Size * (1 + rng:NextNumber(-0.05, 0.05))
				local wid = len * row.wr
				local blend = math.clamp(row.c + t * 0.25 + rng:NextNumber(-0.06, 0.06), 0, 1)
				local base = mirror < 0 and S.ColorL or S.ColorR
				blend = math.clamp(blend * S.TipBlend, 0, 1)
				local part = Instance.new("Part")
				part.Name = PREFIX .. "WingFeather"
				part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
				part.Massless = true
				part.Material = material
				part.Color = base:Lerp(tip, blend)
				part.Size = Vector3.new(math.max(0.04, 0.05 * S.Size), math.max(0.05, wid), math.max(0.1, len))
				local mesh = Instance.new("SpecialMesh")
				mesh.MeshType = Enum.MeshType.Sphere -- an ellipsoid sized by the part: soft pointed feather
				mesh.Parent = part
				if S.Sparkles and rowIdx == 3 and i >= row.count - 2 then
					local e = Instance.new("ParticleEmitter")
					e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
					e.Rate = 4
					e.Lifetime = NumberRange.new(0.7, 1.3)
					e.Speed = NumberRange.new(0.2, 0.8)
					e.SpreadAngle = Vector2.new(180, 180)
					e.LightEmission = 1
					e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.28), NumberSequenceKeypoint.new(1, 0) })
					e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
					e.Color = ColorSequence.new(tip)
					e.Parent = part
				end
				part.Parent = parent
				parts[#parts + 1] = part
				feathers[#feathers + 1] = {
					i = #parts,
					mirror = mirror,
					s = row.s0 + (row.s1 - row.s0) * t,
					a = math.rad(row.a0 + (row.a1 - row.a0) * t + rng:NextNumber(-2.5, 2.5)),
					len = len,
					z = row.z * S.Size + rng:NextNumber(0, 0.004),
				}
			end
		end
	end
	self.parts, self.feathers = parts, feathers
	self.cfs = table.create(#parts, CFrame.new())
	local created = table.clone(parts)
	-- halo: a ring of small glowing beads floating over the head
	local halo = {}
	if S.Halo then
		for k = 1, 18 do
			local bead = Instance.new("Part")
			bead.Name = PREFIX .. "WingHalo"
			bead.Shape = Enum.PartType.Ball
			bead.Anchored, bead.CanCollide, bead.CanQuery, bead.CanTouch, bead.CastShadow = true, false, false, false, false
			bead.Material = Enum.Material.Neon
			bead.Color = S.HaloColor
			bead.Size = Vector3.one * math.max(0.12, 0.2 * S.Size)
			bead.Parent = parent
			halo[k] = bead
			created[#created + 1] = bead
		end
	end
	self.halo, self.haloCfs, self.created = halo, table.create(#halo, CFrame.new()), created
end

-- rebuilds the feather parts from the current settings (colour / size / glow / sparkles need new
-- parts; flap / open angle / speed are read live by the loop below, no rebuild needed)
function Wings:Refresh()
	for _, inst in ipairs(self.created) do
		pcall(function()
			inst:Destroy()
		end)
	end
	self.created, self.parts, self.feathers, self.cfs = {}, {}, {}, {}
	self.halo, self.haloCfs = {}, {}
	self.anchor, self.hrp, self.head = nil, nil, nil
	if not self.S.Enabled then
		self._built = false
		return
	end
	self:_build()
	if not self._built then
		self._built = true
		self._born = os.clock() -- the wing unfolds the first time it appears
	end

	-- Anchor to the rig's own back-attachment point - the same one Roblox back accessories /
	-- capes use - so the wings sit flush on the back regardless of body type or R6 vs R15.
	-- Falls back to a hand-placed offset from HumanoidRootPart if a custom rig lacks one.
	local char = LocalPlayer.Character
	if char then
		local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
		self.anchor = torso and torso:FindFirstChild("BodyBackAttachment")
		self.hrp = char:FindFirstChild("HumanoidRootPart")
		self.head = char:FindFirstChild("Head")
	end
end

function Wings:_updateLoop()
	local need = self.S.Enabled
	if need and not self._loop then
		self._loop = RunService.RenderStepped:Connect(function()
			local feathers, parts, cfs = self.feathers, self.parts, self.cfs
			if #feathers == 0 then
				return
			end
			local base
			local anchor = self.anchor
			if anchor and anchor.Parent then
				base = anchor.WorldCFrame * CFrame.new(0, 0, 0.15) -- small nudge off the back surface
			else
				local hrp = self.hrp
				if not (hrp and hrp.Parent) then
					return
				end
				base = hrp.CFrame * CFrame.new(0, 0.9, 0.5)
			end
			local S = self.S
			local now = os.clock()
			local size = S.Size

			-- unfold animation (ease-out cubic over 0.8 s)
			local born = math.clamp((now - (self._born or now)) / 0.8, 0, 1)
			local open = 1 - (1 - born) ^ 3

			-- flap: fast down-stroke, slower up-stroke, plus a small idle "breathing" motion
			local x = now * S.FlapSpeed * 3
			local flap, vel = 0, 0
			if S.Flap then
				flap = math.sin(x) + 0.22 * math.sin(2 * x)
				vel = math.cos(x) + 0.44 * math.cos(2 * x)
			end
			local flapRad = math.rad(flap * S.FlapAmount * 0.85 + math.sin(now * 1.1) * 1.6)
			local cosF, sinF = math.cos(flapRad), math.sin(flapRad)
			-- how far the wing plane sweeps back from the spine (0 = flat against the back)
			local psi = math.rad(S.Spread * 0.7) * (0.4 + 0.6 * open)
			local cosP, sinP = math.cos(psi), math.sin(psi)
			local lag = vel * math.rad(7) -- feather tips trail behind the flap

			local right, up, back = base.RightVector, base.UpVector, -base.LookVector
			local root = base.Position + up * (0.15 * size) + back * (0.05 * size)
			local k = 0.4 + 0.6 * open
			local maxLen = 3.9 * size

			-- per-side basis: (o2, uF) span the wing plane, n2 is its normal (all unit, mutually perpendicular)
			local bo, bu, bn = {}, {}, {}
			for side = 1, 2 do
				local outward = right * (side == 1 and -1 or 1)
				local oF = outward * cosF + up * sinF
				local uF = up * cosF - outward * sinF
				bo[side] = oF * cosP + back * sinP
				bu[side] = uF
				bn[side] = back * cosP - oF * sinP
			end

			for _, f in ipairs(feathers) do
				local side = f.mirror < 0 and 1 or 2
				local o2, uF, n2 = bo[side], bu[side], bn[side]
				local ang = (f.a + lag * (0.35 + f.len / maxLen)) * open + math.rad(105) * (1 - open)
				local dir = o2 * math.cos(ang) - uF * math.sin(ang)
				local au, av = armPoint(f.s)
				local pos = root + o2 * (au * size * k) + uF * (av * size * k) + n2 * f.z
				local center = pos + dir * (f.len * 0.5)
				cfs[f.i] = CFrame.fromMatrix(center, n2, dir:Cross(n2), dir)
			end
			if not pcall(workspace.BulkMoveTo, workspace, parts, cfs, Enum.BulkMoveMode.FireCFrameChanged) then
				for i, p in ipairs(parts) do
					p.CFrame = cfs[i]
				end
			end

			local halo = self.halo or {}
			local head = self.head
			if #halo > 0 and head and head.Parent then
				local hc = head.CFrame * CFrame.new(0, head.Size.Y * 0.5 + (0.75 + math.sin(now * 2) * 0.05) * size, 0)
				local r, n, hcfs = 0.8 * size, #halo, self.haloCfs
				for k = 1, n do
					local a = k / n * math.pi * 2 + now * 0.7
					hcfs[k] = hc * CFrame.new(math.cos(a) * r, 0, math.sin(a) * r)
				end
				if not pcall(workspace.BulkMoveTo, workspace, halo, hcfs, Enum.BulkMoveMode.FireCFrameChanged) then
					for k, b in ipairs(halo) do
						b.CFrame = hcfs[k]
					end
				end
			end
		end)
	elseif not need and self._loop then
		self._loop:Disconnect()
		self._loop = nil
	end
end

function Wings:Init()
	if self._init then
		return
	end
	self._init = true
	self._cconn = LocalPlayer.CharacterAdded:Connect(function()
		task.wait(0.5)
		self._born = os.clock()
		self:Refresh()
	end)
end

-- change a setting; rapid changes (slider drags) are coalesced into one rebuild
function Wings:Set(key, value)
	local S = self.S
	S[key] = value
	if key == "Style" then
		local st = WING_STYLES[value]
		if st then
			S.ColorL, S.ColorR, S.Tip, S.Glow = st.Base, st.Base, st.Tip, st.Glow
		end
	end
	self:Init()
	self:_updateLoop()
	if self._pending then
		return
	end
	self._pending = true
	task.defer(function()
		self._pending = false
		self:Refresh()
	end)
end

function Wings:Destroy()
	self.S.Enabled = false
	self:Refresh()
	self:_updateLoop()
	if self._cconn then
		self._cconn:Disconnect()
		self._cconn = nil
	end
	self._init = false
end

Graphics.Wings = Wings

---------------------------------------------------------------- world / sky visuals
local World = {
	tr = newTracker(),
	created = {},
	skyProps = {},
	cloudProps = {},
	_ens = {},
	cycle = false,
	cycleSpeed = 0.25,
	rainbow = false,
	rainbowSpeed = 0.3,
}

function World:SetLighting(prop, value)
	track(self.tr, Lighting, prop, value)
end

function World:ApplySky()
	if next(self.skyProps) == nil then
		return
	end
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if not sky then
		sky = Instance.new("Sky")
		sky.Name = PREFIX .. "WorldSky"
		sky.Parent = Lighting
		table.insert(self.created, sky)
	end
	for k, v in pairs(self.skyProps) do
		track(self.tr, sky, k, v)
	end
end

function World:SetSky(prop, value)
	self.skyProps[prop] = value
	self:ApplySky()
end

function World:SetClouds(prop, value)
	self.cloudProps[prop] = value
	local terrain = workspace.Terrain
	local clouds = terrain:FindFirstChildOfClass("Clouds")
	if not clouds then
		clouds = Instance.new("Clouds")
		clouds.Name = PREFIX .. "Clouds"
		clouds.Parent = terrain
		table.insert(self.created, clouds)
	end
	for k, v in pairs(self.cloudProps) do
		track(self.tr, clouds, k, v)
	end
end

function World:_ensure(prop)
	if not self._ens[prop] then
		self._ens[prop] = true
		track(self.tr, Lighting, prop, Lighting[prop])
	end
end

function World:_updateLoop()
	local need = self.cycle or self.rainbow
	if need and not self._conn then
		self._conn = RunService.Heartbeat:Connect(function(dt)
			if self.cycle then
				self:_ensure("ClockTime")
				Lighting.ClockTime = (Lighting.ClockTime + dt * self.cycleSpeed) % 24
			end
			if self.rainbow then
				local c = Color3.fromHSV((os.clock() * self.rainbowSpeed) % 1, 0.7, 1)
				self:_ensure("OutdoorAmbient")
				self:_ensure("ColorShift_Top")
				Lighting.OutdoorAmbient = c
				Lighting.ColorShift_Top = c
			end
		end)
	elseif not need and self._conn then
		self._conn:Disconnect()
		self._conn = nil
	end
end

function World:SetCycle(on)
	self.cycle = on
	self:_updateLoop()
end

function World:SetRainbow(on)
	self.rainbow = on
	self:_updateLoop()
end

function World:SetTerrain(prop, value)
	track(self.tr, workspace.Terrain, prop, value)
end

-- fullbright uses its own tracker so it can be switched off without touching other World tweaks
function World:Fullbright(on)
	self.fb = self.fb or newTracker()
	restore(self.fb)
	if not on then
		return
	end
	local grey = C(178, 178, 178)
	track(self.fb, Lighting, "Brightness", 2)
	track(self.fb, Lighting, "ClockTime", 14)
	track(self.fb, Lighting, "FogEnd", 100000)
	track(self.fb, Lighting, "GlobalShadows", false)
	track(self.fb, Lighting, "Ambient", grey)
	track(self.fb, Lighting, "OutdoorAmbient", grey)
	for _, d in ipairs(Lighting:GetChildren()) do
		if d:IsA("Atmosphere") then
			track(self.fb, d, "Density", 0)
			track(self.fb, d, "Haze", 0)
		end
	end
end

function World:Reset()
	self.cycle, self.rainbow = false, false
	self:_updateLoop()
	restore(self.tr)
	if self.fb then
		restore(self.fb)
	end
	for _, inst in ipairs(self.created) do
		pcall(function()
			inst:Destroy()
		end)
	end
	self.created, self.skyProps, self.cloudProps, self._ens = {}, {}, {}, {}
end

Graphics.World = World

---------------------------------------------------------------- custom shader effects (manual controls)
local Custom = {
	tr = newTracker(),
	inst = {},
	On = { Bloom = false, CC = false, Rays = false, Blur = false, DOF = false, Atmo = false, Vignette = false },
	V = {
		Bloom = { Intensity = 0.4, Size = 24, Threshold = 1.5 },
		CC = { Brightness = 0, Contrast = 0.1, Saturation = 0.2, TintColor = Color3.new(1, 1, 1) },
		Rays = { Intensity = 0.15, Spread = 0.7 },
		Blur = { Size = 4 },
		DOF = { FarIntensity = 0.3, NearIntensity = 0, FocusDistance = 50, InFocusRadius = 30 },
		Atmo = { Density = 0.3, Offset = 0.2, Haze = 1.5, Glare = 0.3, Color = C(199, 205, 215), Decay = C(106, 112, 125) },
		Vignette = { Strength = 0.6, Color = Color3.new(0, 0, 0) },
	},
}

local EFFECT_CLASS = {
	Bloom = "BloomEffect",
	CC = "ColorCorrectionEffect",
	Rays = "SunRaysEffect",
	Blur = "BlurEffect",
	DOF = "DepthOfFieldEffect",
	Atmo = "Atmosphere",
}

function Custom:_vignette()
	if not self.On.Vignette then
		if self.vig then
			self.vig:Destroy()
			self.vig, self.vigGradients, self.vigFrames = nil, nil, nil
		end
		return
	end
	if not self.vig then
		local gui = Instance.new("ScreenGui")
		gui.Name = PREFIX .. "Vignette"
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = 5
		gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
		self.vig, self.vigGradients, self.vigFrames = gui, {}, {}
		local edges = {
			{ UDim2.fromScale(1, 0.28), UDim2.fromScale(0, 0), Vector2.new(0, 0), 90 },
			{ UDim2.fromScale(1, 0.28), UDim2.fromScale(0, 1), Vector2.new(0, 1), 270 },
			{ UDim2.fromScale(0.28, 1), UDim2.fromScale(0, 0), Vector2.new(0, 0), 0 },
			{ UDim2.fromScale(0.28, 1), UDim2.fromScale(1, 0), Vector2.new(1, 0), 180 },
		}
		for _, e in ipairs(edges) do
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.BackgroundColor3 = Color3.new(0, 0, 0)
			f.Size, f.Position, f.AnchorPoint = e[1], e[2], e[3]
			f.Active = false
			f.Parent = gui
			local g = Instance.new("UIGradient")
			g.Rotation = e[4]
			g.Parent = f
			table.insert(self.vigGradients, g)
			table.insert(self.vigFrames, f)
		end
	end
	local v = self.V.Vignette
	for _, g in ipairs(self.vigGradients) do
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1 - v.Strength),
			NumberSequenceKeypoint.new(1, 1),
		})
	end
	for _, f in ipairs(self.vigFrames) do
		f.BackgroundColor3 = v.Color
	end
end

function Custom:Update(key)
	if key == "Vignette" then
		return self:_vignette()
	end
	local inst = self.inst[key]
	if not self.On[key] then
		if inst then
			inst:Destroy()
			self.inst[key] = nil
		end
		if key == "Atmo" then
			restore(self.tr) -- put the game's own atmosphere back
		end
		return
	end
	if not inst or not inst.Parent then
		inst = Instance.new(EFFECT_CLASS[key])
		inst.Name = PREFIX .. "C_" .. key
		inst:SetAttribute("Custom", true)
		inst.Parent = Lighting
		self.inst[key] = inst
		if key == "Atmo" then
			local presetAtmo = Lighting:FindFirstChild(PREFIX .. "Atmosphere")
			if presetAtmo then
				presetAtmo:Destroy()
			end
			for _, d in ipairs(Lighting:GetChildren()) do
				if d:IsA("Atmosphere") and d ~= inst then
					detach(self.tr, d)
				end
			end
		end
	end
	for k, v in pairs(self.V[key]) do
		pcall(function()
			inst[k] = v
		end)
	end
end

function Custom:Destroy()
	for key in pairs(self.V) do
		self.On[key] = false
		self:Update(key)
	end
	restore(self.tr)
end

Graphics.Custom = Custom

---------------------------------------------------------------- weather (particles that follow your camera)
local TEX_SOFT = "rbxasset://textures/particles/smoke_main.dds"
local TEX_SPARK = "rbxasset://textures/particles/sparkles_main.dds"

local WEATHER = {
	["Rain"] = {
		Height = 32, Area = Vector3.new(90, 1, 90), Dir = Enum.NormalId.Bottom, Texture = TEX_SPARK,
		Rate = 450, Life = NumberRange.new(0.5, 0.7), Speed = NumberRange.new(70, 90), Size = 0.2,
		Color = C(175, 195, 225), Alpha = 0.45, Accel = Vector3.new(0, -50, 0), Spread = 2, Parallel = true,
	},
	["Heavy Rain"] = {
		Height = 32, Area = Vector3.new(90, 1, 90), Dir = Enum.NormalId.Bottom, Texture = TEX_SPARK,
		Rate = 1100, Life = NumberRange.new(0.45, 0.65), Speed = NumberRange.new(85, 110), Size = 0.22,
		Color = C(160, 180, 215), Alpha = 0.4, Accel = Vector3.new(0, -60, 0), Spread = 2, Parallel = true,
	},
	["Snow"] = {
		Height = 34, Area = Vector3.new(90, 1, 90), Dir = Enum.NormalId.Bottom, Texture = TEX_SOFT,
		Rate = 260, Life = NumberRange.new(5, 7), Speed = NumberRange.new(4, 8), Size = 0.3,
		Color = C(255, 255, 255), Alpha = 0.15, Accel = Vector3.new(0, -2, 0), Spread = 25,
	},
	["Blizzard"] = {
		Height = 30, Area = Vector3.new(100, 1, 100), Dir = Enum.NormalId.Bottom, Texture = TEX_SOFT,
		Rate = 700, Life = NumberRange.new(2, 3), Speed = NumberRange.new(20, 30), Size = 0.35,
		Color = C(240, 246, 255), Alpha = 0.2, Accel = Vector3.new(28, -4, 6), Spread = 15,
	},
	["Ash"] = {
		Height = 30, Area = Vector3.new(90, 1, 90), Dir = Enum.NormalId.Bottom, Texture = TEX_SOFT,
		Rate = 180, Life = NumberRange.new(5, 8), Speed = NumberRange.new(2, 5), Size = 0.25,
		Color = C(120, 120, 125), Alpha = 0.3, Accel = Vector3.new(3, -1.5, 1), Spread = 30,
	},
	["Embers"] = {
		Height = -4, Area = Vector3.new(80, 1, 80), Dir = Enum.NormalId.Top, Texture = TEX_SPARK,
		Rate = 120, Life = NumberRange.new(3, 5), Speed = NumberRange.new(4, 9), Size = 0.3,
		Color = C(255, 140, 40), Alpha = 0, Accel = Vector3.new(2, 3, 0), Spread = 25, Glow = 1,
	},
	["Fireflies"] = {
		Height = 5, Area = Vector3.new(60, 14, 60), Dir = Enum.NormalId.Top, Texture = TEX_SOFT,
		Rate = 14, Life = NumberRange.new(4, 6), Speed = NumberRange.new(0.5, 2), Size = 0.45,
		Color = C(210, 255, 90), Alpha = 0.1, Accel = Vector3.new(0, 0.3, 0), Spread = 180, Glow = 1,
	},
	["Sakura Petals"] = {
		Height = 28, Area = Vector3.new(80, 1, 80), Dir = Enum.NormalId.Bottom, Texture = TEX_SOFT,
		Rate = 70, Life = NumberRange.new(5, 8), Speed = NumberRange.new(3, 6), Size = 0.45,
		Color = C(255, 175, 205), Alpha = 0.1, Accel = Vector3.new(4, -1, 2), Spread = 40,
	},
	["Sandstorm"] = {
		Height = 10, Area = Vector3.new(30, 24, 90), Dir = Enum.NormalId.Left, Texture = TEX_SOFT,
		Rate = 500, Life = NumberRange.new(1.5, 2.5), Speed = NumberRange.new(40, 60), Size = 1.2,
		Color = C(210, 170, 110), Alpha = 0.55, Accel = Vector3.new(30, 0, 0), Spread = 12,
	},
	["Stars"] = {
		Height = 6, Area = Vector3.new(70, 24, 70), Dir = Enum.NormalId.Top, Texture = TEX_SPARK,
		Rate = 30, Life = NumberRange.new(2, 4), Speed = NumberRange.new(0.2, 1), Size = 0.4,
		Color = C(255, 255, 255), Alpha = 0, Accel = Vector3.new(0, 0, 0), Spread = 180, Glow = 1,
	},
}

local WEATHER_ORDER = {
	"Off", "Rain", "Heavy Rain", "Snow", "Blizzard", "Ash", "Embers", "Fireflies", "Sakura Petals", "Sandstorm", "Stars",
}

local Weather = { Type = "Off", Intensity = 1, Wind = 0, Order = WEATHER_ORDER, Override = nil }

function Weather:Clear()
	if self.conn then
		self.conn:Disconnect()
		self.conn = nil
	end
	if self.part then
		self.part:Destroy()
		self.part, self.emitter = nil, nil
	end
end

function Weather:Apply()
	local p = WEATHER[self.Type]
	if not p then
		return self:Clear()
	end
	if not self.part or not self.part.Parent then
		self:Clear()
		local part = Instance.new("Part")
		part.Name = PREFIX .. "Weather"
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
		part.Transparency = 1
		part.Parent = workspace.CurrentCamera or workspace
		local em = Instance.new("ParticleEmitter")
		em.Parent = part
		self.part, self.emitter = part, em
		self.conn = RunService.Heartbeat:Connect(function()
			local cam = workspace.CurrentCamera
			local cur = WEATHER[self.Type]
			if cam and cur and self.part then
				self.part.CFrame = CFrame.new(cam.CFrame.Position + Vector3.new(0, cur.Height, 0))
			end
		end)
	end
	self.part.Size = p.Area
	local em = self.emitter
	local col = self.Override or p.Color
	em.Texture = p.Texture
	em.Rate = p.Rate * self.Intensity
	em.Lifetime = p.Life
	em.Speed = p.Speed
	em.Size = NumberSequence.new(p.Size)
	em.Color = ColorSequence.new(col)
	em.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.1, p.Alpha),
		NumberSequenceKeypoint.new(0.9, p.Alpha),
		NumberSequenceKeypoint.new(1, 1),
	})
	em.Acceleration = p.Accel + Vector3.new(self.Wind, 0, self.Wind * 0.3)
	em.SpreadAngle = Vector2.new(p.Spread, p.Spread)
	em.EmissionDirection = p.Dir
	em.LightEmission = p.Glow or 0
	em.Orientation = p.Parallel and Enum.ParticleOrientation.VelocityParallel or Enum.ParticleOrientation.FacingCamera
	em.LockedToPart = false
	em.Enabled = true
end

function Weather:Set(key, value)
	self[key] = value
	self:Apply()
end

Graphics.Weather = Weather

---------------------------------------------------------------- screen overlay (tint, cinematic bars)
local Overlay = {
	On = { Tint = false, Bars = false },
	V = { TintColor = C(255, 140, 60), TintAlpha = 0.88, Bars = 0.11 },
}

function Overlay:Update()
	if not (self.On.Tint or self.On.Bars) then
		if self.gui then
			self.gui:Destroy()
			self.gui, self.tint, self.top, self.bottom = nil, nil, nil, nil
		end
		return
	end
	if not self.gui then
		local gui = Instance.new("ScreenGui")
		gui.Name = PREFIX .. "Overlay"
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = 4
		gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
		local function frame(color)
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.BackgroundColor3 = color
			f.Active = false
			f.Parent = gui
			return f
		end
		self.gui = gui
		self.tint = frame(Color3.new(1, 1, 1))
		self.tint.Size = UDim2.fromScale(1, 1)
		self.top = frame(Color3.new(0, 0, 0))
		self.top.Size = UDim2.fromScale(1, 0)
		self.bottom = frame(Color3.new(0, 0, 0))
		self.bottom.AnchorPoint = Vector2.new(0, 1)
		self.bottom.Position = UDim2.fromScale(0, 1)
		self.bottom.Size = UDim2.fromScale(1, 0)
	end
	self.tint.Visible = self.On.Tint
	self.tint.BackgroundColor3 = self.V.TintColor
	self.tint.BackgroundTransparency = self.V.TintAlpha
	local h = self.On.Bars and self.V.Bars or 0
	self.top.Size = UDim2.fromScale(1, h)
	self.bottom.Size = UDim2.fromScale(1, h)
end

function Overlay:Destroy()
	self.On.Tint, self.On.Bars = false, false
	self:Update()
end

Graphics.Overlay = Overlay

---------------------------------------------------------------- camera (FOV, hold-to-zoom, zoom distance)
local CAM_BIND = PREFIX .. "Camera"
local CameraMod = {
	tr = newTracker(),
	FovOn = false, Fov = 90,
	ZoomOn = false, ZoomFov = 30, Zooming = false,
}

function CameraMod:_update()
	local need = self.FovOn or self.ZoomOn
	if need and not self.bound then
		local cam = workspace.CurrentCamera
		self.orig = cam and cam.FieldOfView or 70
		self.cur = nil
		self.bound = true
		-- runs right AFTER Roblox's own camera step so games can't overwrite the value
		RunService:BindToRenderStep(CAM_BIND, Enum.RenderPriority.Camera.Value + 1, function(dt)
			local c = workspace.CurrentCamera
			if not c then
				return
			end
			local target = (self.ZoomOn and self.Zooming) and self.ZoomFov or (self.FovOn and self.Fov or self.orig)
			self.cur = self.cur and (self.cur + (target - self.cur) * math.min(1, dt * 14)) or target
			c.FieldOfView = self.cur
		end)
	elseif not need and self.bound then
		self.bound = false
		RunService:UnbindFromRenderStep(CAM_BIND)
		local c = workspace.CurrentCamera
		if c and self.orig then
			c.FieldOfView = self.orig
		end
	end
end

function CameraMod:SetZoomDistance(max)
	if max then
		track(self.tr, LocalPlayer, "CameraMaxZoomDistance", max)
		track(self.tr, LocalPlayer, "CameraMinZoomDistance", 0)
	else
		restore(self.tr)
	end
end

function CameraMod:Destroy()
	self.FovOn, self.ZoomOn, self.Zooming = false, false, false
	self:_update()
	restore(self.tr)
end

Graphics.CameraMod = CameraMod

---------------------------------------------------------------- tools (HUD, crosshair, utilities)
-- Quality-of-life features that don't touch the game world: a performance HUD, an on-screen
-- crosshair (cosmetic overlay), anti-AFK, a clean screenshot mode, a time-of-day lock, Roblox UI
-- hiding and rejoin buttons. Own ScreenGui + own connections, fully removed on Destroy.
local Tools = {
	tr = newTracker(),
	S = {
		Crosshair = false, CrossStyle = "Cross", CrossColor = C(150, 172, 62), CrossSize = 8, CrossThick = 2,
		CrossGap = 4, CrossAlpha = 1, CrossOutline = true,
		HUD = false, HUDPos = "Top Right",
		AntiAFK = false,
		TimeLock = false, TimeHour = 14,
		Clean = false,
	},
	_hist = {},
	_hidden = {},
}
Tools.CrossStyles = { "Cross", "T-Cross", "Dot", "Circle", "Cross + Dot", "Square" }
Tools.HUDPositions = { "Top Right", "Top Left", "Bottom Right", "Bottom Left" }

function Tools:_gui()
	if self._screen and self._screen.Parent then
		return self._screen
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = PREFIX .. "Tools"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 20
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	self._screen = gui
	return gui
end

------------------------------------------------ crosshair
function Tools:RefreshCrosshair()
	if self._cross then
		self._cross:Destroy()
		self._cross = nil
	end
	local S = self.S
	if not S.Crosshair then
		return
	end
	local root = Instance.new("Frame")
	root.Name = "Crosshair"
	root.BackgroundTransparency = 1
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.Size = UDim2.fromOffset(0, 0)
	root.Parent = self:_gui()
	self._cross = root

	local col, t, g, sz, alpha = S.CrossColor, S.CrossThick, S.CrossGap, S.CrossSize, 1 - S.CrossAlpha
	local function piece(x, y, w, h, round, outline)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromOffset(x, y)
		f.Size = UDim2.fromOffset(w, h)
		f.BorderSizePixel = 0
		f.BackgroundColor3 = col
		f.BackgroundTransparency = outline and 1 or alpha
		if round then
			local uc = Instance.new("UICorner")
			uc.CornerRadius = UDim.new(1, 0)
			uc.Parent = f
		end
		if S.CrossOutline or outline then
			local st = Instance.new("UIStroke")
			st.Thickness = outline and t or 1
			st.Color = outline and col or Color3.new(0, 0, 0)
			st.Transparency = alpha
			st.Parent = f
		end
		f.Parent = root
		return f
	end
	local style = S.CrossStyle
	local reach = g + sz / 2
	if style == "Cross" or style == "Cross + Dot" or style == "T-Cross" then
		if style ~= "T-Cross" then
			piece(0, -reach, t, sz) -- top
		end
		piece(0, reach, t, sz) -- bottom
		piece(-reach, 0, sz, t) -- left
		piece(reach, 0, sz, t) -- right
	end
	if style == "Dot" or style == "Cross + Dot" or style == "T-Cross" then
		local d = math.max(2, t + 1)
		piece(0, 0, d, d, true)
	end
	if style == "Circle" then
		piece(0, 0, sz * 2 + g, sz * 2 + g, true, true)
		piece(0, 0, math.max(2, t), math.max(2, t), true)
	elseif style == "Square" then
		piece(0, 0, sz * 2 + g, sz * 2 + g, false, true)
	end
end

------------------------------------------------ performance HUD
local HUD_BARS = 40
function Tools:RefreshHUD()
	if self._hud then
		self._hud:Destroy()
		self._hud, self._hudLabel, self._bars = nil, nil, nil
	end
	local S = self.S
	if not S.HUD then
		return
	end
	local right = string.find(S.HUDPos, "Right") ~= nil
	local bottom = string.find(S.HUDPos, "Bottom") ~= nil
	local acc = C(150, 172, 62)
	local f = Instance.new("Frame")
	f.Name = "HUD"
	f.BackgroundColor3 = C(13, 13, 14)
	f.BackgroundTransparency = 0.12
	f.BorderSizePixel = 0
	f.AnchorPoint = Vector2.new(right and 1 or 0, bottom and 1 or 0)
	f.Position = UDim2.new(right and 1 or 0, right and -12 or 12, bottom and 1 or 0, bottom and -12 or 12)
	f.Size = UDim2.fromOffset(196, 112)
	local st = Instance.new("UIStroke")
	st.Color = C(46, 46, 50)
	st.Parent = f
	local line = Instance.new("Frame")
	line.BackgroundColor3 = acc
	line.BorderSizePixel = 0
	line.Size = UDim2.new(1, 0, 0, 2)
	line.Parent = f
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Position = UDim2.fromOffset(8, 6)
	lbl.Size = UDim2.new(1, -16, 0, 56)
	lbl.Font = Enum.Font.Code
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextYAlignment = Enum.TextYAlignment.Top
	lbl.TextColor3 = C(220, 220, 224)
	lbl.Text = "..."
	lbl.Parent = f
	local graph = Instance.new("Frame")
	graph.BackgroundColor3 = C(24, 24, 26)
	graph.BorderSizePixel = 0
	graph.Position = UDim2.fromOffset(8, 66)
	graph.Size = UDim2.new(1, -16, 0, 38)
	graph.ClipsDescendants = true
	graph.Parent = f
	local bars = {}
	local w = 1 / HUD_BARS
	for i = 1, HUD_BARS do
		local b = Instance.new("Frame")
		b.BorderSizePixel = 0
		b.AnchorPoint = Vector2.new(0, 1)
		b.Position = UDim2.new(w * (i - 1), 1, 1, 0)
		b.Size = UDim2.new(w, -1, 0, 0)
		b.BackgroundColor3 = acc
		b.Parent = graph
		bars[i] = b
	end
	f.Parent = self:_gui()
	self._hud, self._hudLabel, self._bars = f, lbl, bars
end

-- called every 0.5 s with the current FPS / frame time
function Tools:Tick(fps, ms)
	local h = self._hist
	h[#h + 1] = fps
	if #h > HUD_BARS then
		table.remove(h, 1)
	end
	local lbl = self._hudLabel
	if not (self._hud and lbl) then
		return
	end
	local lo, hi, sum = math.huge, 0, 0
	for _, v in ipairs(h) do
		lo, hi, sum = math.min(lo, v), math.max(hi, v), sum + v
	end
	local ping = "n/a"
	pcall(function()
		ping = string.format("%d ms", math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()))
	end)
	local mem = "n/a"
	pcall(function()
		mem = string.format("%d MB", math.floor(Stats:GetTotalMemoryUsageMb()))
	end)
	lbl.Text = string.format(
		"FPS %d  (min %d  avg %d  max %d)\nFrame %.1f ms\nPing %s\nMemory %s",
		fps, lo, math.floor(sum / #h), hi, ms, ping, mem
	)
	local scale = math.max(hi, 60) * 1.1
	local bars = self._bars
	for i = 1, HUD_BARS do
		local v = h[#h - HUD_BARS + i]
		local b = bars[i]
		if v then
			b.Size = UDim2.new(1 / HUD_BARS, -1, math.clamp(v / scale, 0.04, 1), 0)
			b.BackgroundColor3 = v >= 60 and C(150, 172, 62) or (v >= 30 and C(220, 180, 60) or C(210, 70, 60))
		else
			b.Size = UDim2.new(1 / HUD_BARS, -1, 0, 0)
		end
	end
end

------------------------------------------------ anti-AFK
function Tools:SetAntiAFK(on)
	self.S.AntiAFK = on
	if on and not self._afk then
		self._afk = LocalPlayer.Idled:Connect(function()
			pcall(function()
				local vu = game:GetService("VirtualUser")
				vu:CaptureController()
				vu:ClickButton2(Vector2.new())
			end)
		end)
	elseif not on and self._afk then
		self._afk:Disconnect()
		self._afk = nil
	end
end

------------------------------------------------ time lock
function Tools:SetTimeLock(on, hour)
	local S = self.S
	S.TimeLock = on
	if hour then
		S.TimeHour = hour
	end
	if on and not self._timeConn then
		self._origTime = Lighting.ClockTime
		self._timeConn = RunService.Heartbeat:Connect(function()
			if Lighting.ClockTime ~= S.TimeHour then
				Lighting.ClockTime = S.TimeHour -- the game's own day/night cycle keeps fighting this, so it is re-applied
			end
		end)
	elseif not on and self._timeConn then
		self._timeConn:Disconnect()
		self._timeConn = nil
		if self._origTime then
			Lighting.ClockTime = self._origTime
		end
	end
end

------------------------------------------------ roblox UI hiding / clean screenshot mode
local CORE_TYPES = {
	Chat = Enum.CoreGuiType.Chat,
	PlayerList = Enum.CoreGuiType.PlayerList,
	Backpack = Enum.CoreGuiType.Backpack,
	Health = Enum.CoreGuiType.Health,
	EmotesMenu = Enum.CoreGuiType.EmotesMenu,
}
function Tools:HideCore(key, hide)
	local t = CORE_TYPES[key]
	if not t then
		return
	end
	local sg = game:GetService("StarterGui")
	if hide then
		if self._hidden[key] == nil then
			local ok, cur = pcall(sg.GetCoreGuiEnabled, sg, t)
			self._hidden[key] = ok and cur or true
		end
		pcall(sg.SetCoreGuiEnabled, sg, t, false)
	elseif self._hidden[key] ~= nil then
		pcall(sg.SetCoreGuiEnabled, sg, t, self._hidden[key])
		self._hidden[key] = nil
	end
end

function Tools:SetClean(on)
	self.S.Clean = on
	if on then
		for _, g in ipairs(LocalPlayer:WaitForChild("PlayerGui"):GetChildren()) do
			if g:IsA("ScreenGui") and not isOurs(g) and g.Name ~= "SkeetUI" then
				track(self.tr, g, "Enabled", false)
			end
		end
		for key in pairs(CORE_TYPES) do
			self:HideCore(key, true)
		end
	else
		restore(self.tr)
		for key in pairs(CORE_TYPES) do
			self:HideCore(key, false)
		end
	end
end

------------------------------------------------ rejoin
function Tools:Rejoin(sameServer)
	local ts = game:GetService("TeleportService")
	if sameServer and game.JobId ~= "" then
		pcall(ts.TeleportToPlaceInstance, ts, game.PlaceId, game.JobId, LocalPlayer)
	else
		pcall(ts.Teleport, ts, game.PlaceId, LocalPlayer)
	end
end

function Tools:Destroy()
	self:SetAntiAFK(false)
	self:SetTimeLock(false)
	self:SetClean(false)
	for key in pairs(CORE_TYPES) do
		self:HideCore(key, false)
	end
	if self._screen then
		self._screen:Destroy()
		self._screen, self._cross, self._hud = nil, nil, nil
	end
end

Graphics.Tools = Tools

---------------------------------------------------------------- teardown
function Graphics:Destroy()
	Tools:Destroy()
	Character:Destroy()
	Wings:Destroy()
	Custom:Destroy()
	World:Reset()
	Weather:Clear()
	Overlay:Destroy()
	CameraMod:Destroy()
	for _, group in pairs(self.Features) do
		for _, f in pairs(group) do
			f:Disable()
		end
	end
	stopPump()
	Shaders:Apply("Off")
	Sky:Apply("Off (game default)")
end

---------------------------------------------------------------- UI
function Graphics:BuildTabs(Library, Window)
	local self_ = self
	local O = Library.Options

	local boosterToggles = {
		{ "shadows", "Disable shadows" },
		{ "particles", "Disable particles & trails" },
		{ "postfx", "Disable game post-processing" },
		{ "water", "Flatten water" },
		{ "meshes", "Low mesh detail" },
		{ "decor", "Hide terrain decoration" },
		{ "quality", "Lowest graphics quality" },
		{ "lights", "Disable point / spot lights" },
		{ "envmap", "Disable environment reflections" },
		{ "reflect", "Remove part reflections" },
		{ "skyfx", "Disable atmosphere & clouds" },
		{ "gui3d", "Disable billboard / surface GUIs" },
		{ "highlights", "Disable highlights" },
		{ "otheracc", "Hide other players' accessories" },
		{ "otherchars", "Hide other players entirely (last resort)" },
		{ "nametags", "Hide overhead names & health bars" },
		{ "matvar", "Remove material variants" },
		{ "audio", "Disable reverb & sound effects" },
		{ "cull", "Distance culling" },
		{ "lighttech", "Cheapest lighting engine (huge gain)" },
		{ "quality2", "Force lowest graphics setting (persists until Unload)" },
		{ "streaming", "Shrink streaming radius (open-world games)" },
	}
	local textureToggles = {
		{ "decals", "Decals & textures" },
		{ "surface", "PBR surface appearance" },
		{ "meshtex", "Mesh textures" },
		{ "clothing", "Clothing textures" },
	}

	local allFlags = {}
	for _, t in ipairs(boosterToggles) do table.insert(allFlags, "fps_" .. t[1]) end
	for _, t in ipairs(textureToggles) do table.insert(allFlags, "tex_" .. t[1]) end
	table.insert(allFlags, "tex_flat")

	local function setFlags(map)
		for _, flag in ipairs(allFlags) do
			if O[flag] then
				O[flag]:Set(map[flag] == true)
			end
		end
	end

	---------------------------------------------------------------- FPS guard
	-- Every change is measured: FPS averaged before vs. after. If the average drops more than 12%,
	-- the change is undone and you are told, so a "booster" can never leave you slower than before.
	local guardState = { skip = false, pending = nil }
	local hist = {}
	Library:OnStats(function(f)
		hist[#hist + 1] = f
		if #hist > 12 then
			table.remove(hist, 1)
		end
	end)
	local function avgLast(n)
		local sum, c = 0, 0
		for i = math.max(1, #hist - n + 1), #hist do
			sum += hist[i]
			c += 1
		end
		return c > 0 and sum / c or 0, c
	end
	local function armGuard(label, undo)
		if guardState.skip or Library.Flags["fps_guard"] == false then
			return
		end
		local g = guardState.pending
		if g then
			g.undo[#g.undo + 1] = undo -- changes made while a check is running are judged together
			return
		end
		local base, n = avgLast(6)
		if n < 4 then
			return -- not enough samples yet to judge fairly
		end
		g = { undo = { undo }, label = label }
		guardState.pending = g
		task.delay(9, function() -- give the time-sliced scan a few seconds to finish first
			guardState.pending = nil
			local after, m = avgLast(6)
			if m >= 4 and base > 0 and after < base * 0.88 then
				guardState.skip = true
				for _, u in ipairs(g.undo) do
					pcall(u)
				end
				guardState.skip = false
				Library:Notify(string.format("FPS guard: %s lowered FPS (%d -> %d), undone", g.label, math.floor(base), math.floor(after)), 5)
			end
		end)
	end

	local presets = {
		["Off"] = {},
		["Light"] = { fps_shadows = true, fps_particles = true, fps_postfx = true },
		["Balanced"] = {
			fps_shadows = true, fps_particles = true, fps_postfx = true, fps_water = true,
			fps_decor = true, fps_meshes = true, fps_lights = true, fps_skyfx = true,
			fps_reflect = true, fps_highlights = true, fps_streaming = true, tex_flat = true,
		},
		["Extreme"] = {
			fps_shadows = true, fps_particles = true, fps_postfx = true, fps_water = true,
			fps_meshes = true, fps_decor = true, fps_quality = true, fps_lights = true,
			fps_envmap = true, fps_reflect = true, fps_skyfx = true, fps_gui3d = true,
			fps_highlights = true, fps_otheracc = true, fps_cull = true, fps_nametags = true,
			fps_audio = true, fps_matvar = true, fps_lighttech = true, fps_quality2 = true,
			fps_streaming = true,
			tex_decals = true, tex_surface = true, tex_meshtex = true, tex_clothing = true, tex_flat = true,
		},
		["Max FPS (165+)"] = {
			fps_shadows = true, fps_particles = true, fps_postfx = true, fps_water = true,
			fps_meshes = true, fps_decor = true, fps_quality = true, fps_lights = true,
			fps_envmap = true, fps_reflect = true, fps_skyfx = true, fps_gui3d = true,
			fps_highlights = true, fps_otheracc = true, fps_cull = true, fps_nametags = true,
			fps_audio = true, fps_matvar = true, fps_lighttech = true, fps_quality2 = true,
			fps_streaming = true,
			tex_decals = true, tex_surface = true, tex_meshtex = true, tex_clothing = true, tex_flat = true,
			fps_otherchars = true,
		},
	}

	-- order the auto booster switches things on, cheapest-looking / biggest-win first.
	-- lighttech (switches to the cheapest lighting engine) is pulled near the front: on the games
	-- where it applies it is the single biggest lever available to a client script. otherchars
	-- (hides other players entirely) is the most visually drastic, so it's the very last resort.
	local autoLevels = {
		"fps_shadows", "fps_particles", "fps_postfx", "fps_lights", "fps_lighttech", "fps_skyfx", "fps_water",
		"fps_decor", "fps_reflect", "fps_meshes", "fps_envmap", "fps_highlights", "fps_streaming", "tex_flat",
		"fps_gui3d", "fps_quality", "fps_quality2", "tex_decals", "tex_surface", "tex_meshtex", "tex_clothing",
		"fps_nametags", "fps_audio", "fps_matvar", "fps_otheracc", "fps_cull", "fps_otherchars",
	}

	---------------------------------------------------------------- FPS tab
	local fps = Window:AddTab("FPS")
	local g = fps:AddGroup("FPS Booster", "Left")
	g:AddDropdown("fps_preset", {
		Text = "Preset",
		NoConfig = true, -- an action, not state: configs set the individual toggles instead
		Values = { "Off", "Light", "Balanced", "Extreme", "Max FPS (165+)" },
		Default = 1,
		Callback = function(v)
			if v ~= "Off" then
				armGuard("preset " .. v, function()
					setFlags({})
				end)
			end
			setFlags(presets[v])
			if (v == "Extreme" or v == "Max FPS (165+)") and O["fps_cap"] then
				O["fps_cap"]:Set("Unlimited") -- a booster is pointless under a 60 fps cap
			end
			Library:Notify("FPS booster: " .. v .. ((v == "Extreme" or v == "Max FPS (165+)") and " (cap unlocked)" or ""), 2)
		end,
	})
	for _, t in ipairs(boosterToggles) do
		g:AddToggle("fps_" .. t[1], {
			Text = t[2],
			Callback = function(v)
				if v then
					armGuard(t[2], function()
						if O["fps_" .. t[1]] then
							O["fps_" .. t[1]]:Set(false)
						end
					end)
				end
				self_:SetFeature("Booster", t[1], v)
			end,
		})
	end
	g:AddToggle("fps_guard", { Text = "FPS guard (undo changes that cost FPS)", Default = true })
	g:AddSlider("fps_cull_dist", {
		Text = "Culling distance", Min = 50, Max = 1500, Default = 300, Increment = 10, Suffix = " studs",
		Callback = function(v)
			self_.CullDistance = v
		end,
	})
	g:AddSlider("fps_budget", {
		Text = "Apply speed (lower = smoother)", Min = 0.5, Max = 10, Default = 2.5, Increment = 0.5, Suffix = " ms",
		NoConfig = true,
		Callback = function(v)
			self_.Budget = v / 1000
		end,
	})

	---------------- FPS cap + auto booster
	local cap = fps:AddGroup("FPS cap & auto boost", "Right")
	local capValues = { "Game default", "60", "144", "165", "200", "240", "360", "Unlimited" }
	self_.Cap = nil
	cap:AddDropdown("fps_cap", {
		Text = "FPS cap (needs executor setfpscap)",
		Values = capValues,
		Default = 1,
		Callback = function(v)
			if v == "Game default" then
				self_.Cap = nil
				return
			end
			local n = (v == "Unlimited") and 9999 or tonumber(v)
			self_.Cap = n
			local env = (getgenv and getgenv()) or {}
			local fn = env.setfpscap or setfpscap
			local done = false
			if type(fn) == "function" then
				done = pcall(fn, n)
			end
			-- second route some executors expose: the scheduler's own target-FPS flag
			local ff = env.setfflag or setfflag
			if type(ff) == "function" then
				pcall(ff, "DFIntTaskSchedulerTargetFps", tostring(n))
				done = true
			end
			if not done and Library.Flags["fps_cap_warned"] ~= true then
				Library.Flags["fps_cap_warned"] = true
				Library:Notify("Your executor has no setfpscap - Roblox keeps its own cap", 4)
			end
		end,
	})
	local autoOn, autoIdx, autoWait, autoEnabled = false, 0, 0, {}
	cap:AddToggle("fps_auto", {
		Text = "Auto booster (reaches target FPS)",
		Callback = function(v)
			autoOn = v
			guardState.skip = v -- the auto booster does its own measuring
			if not v then
				for _, flag in ipairs(autoEnabled) do
					if O[flag] then
						O[flag]:Set(false)
					end
				end
				autoEnabled, autoIdx, autoWait = {}, 0, 0
			end
		end,
	})
	cap:AddSlider("fps_target", {
		Text = "Target FPS", Min = 60, Max = 360, Default = 165, Increment = 5,
	})
	Library:OnStats(function(cur)
		if not autoOn then
			return
		end
		if autoWait > 0 then
			autoWait -= 1 -- let the frame rate settle after each change
			return
		end
		local target = Library.Flags["fps_target"] or 165
		if self_.Cap then
			target = math.min(target, self_.Cap * 0.95) -- never chase a number the cap makes impossible
		end
		if cur < target and autoIdx < #autoLevels then
			autoIdx += 1
			local flag = autoLevels[autoIdx]
			local o = O[flag]
			if o and not o.Value then
				o:Set(true)
				autoEnabled[#autoEnabled + 1] = flag
				Library:Notify(string.format("Auto boost: %s (%d fps)", o.Text or flag, cur), 2)
			end
			autoWait = 4
		end
	end)

	local stats = fps:AddGroup("Live stats", "Right")
	local fpsLabel = stats:AddLabel("FPS: ...")
	local frameLabel = stats:AddLabel("Frame time: ...")
	local memLabel = stats:AddLabel("Memory: ...")
	Library:OnStats(function(f, ms)
		if not Library.MenuVisible then
			return -- no UI work while the menu is closed
		end
		fpsLabel:SetText(string.format("FPS: %d", f))
		frameLabel:SetText(string.format("Frame time: %.1f ms", ms))
		local ok, mem = pcall(function()
			return Stats:GetTotalMemoryUsageMb()
		end)
		memLabel:SetText(ok and string.format("Memory: %d MB", mem) or "Memory: n/a")
	end)

	local actions = fps:AddGroup("Quick actions", "Right")
	actions:AddButton("MAX FPS NOW", function()
		O["fps_preset"]:Set("Max FPS (165+)") -- every booster feature + uncapped FPS
		O["fps_cull_dist"]:Set(350)
		pcall(function()
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
		end)
		collectgarbage("collect") -- drop the menu's own garbage so the first frames after are smooth
		Library:Notify("MAX FPS applied - cap unlocked", 3)
	end)
	actions:AddButton("Revert everything", function()
		O["fps_auto"]:Set(false)
		setFlags({})
		O["fps_preset"]:Set("Off")
		O["shader_preset"]:Set("Off (none)")
		O["sky_preset"]:Set("Off (game default)")
		self_:RevertVisuals()
		Library:Notify("All graphics changes reverted", 3)
	end)

	---------------------------------------------------------------- Textures tab
	local tex = Window:AddTab("Textures")
	local tg = tex:AddGroup("Remove textures", "Left")
	for _, t in ipairs(textureToggles) do
		tg:AddToggle("tex_" .. t[1], {
			Text = t[2],
			Callback = function(v)
				self_:SetFeature("Textures", t[1], v)
			end,
		})
	end
	local mg = tex:AddGroup("Materials", "Left")
	mg:AddToggle("tex_flat", {
		Text = "Flat materials (SmoothPlastic)",
		Callback = function(v)
			self_:SetFeature("Textures", "flat", v)
		end,
	})
	local qg = tex:AddGroup("Quick", "Right")
	qg:AddButton("Remove all textures", function()
		for _, t in ipairs(textureToggles) do O["tex_" .. t[1]]:Set(true) end
		O["tex_flat"]:Set(true)
	end)
	qg:AddButton("Restore all textures", function()
		for _, t in ipairs(textureToggles) do O["tex_" .. t[1]]:Set(false) end
		O["tex_flat"]:Set(false)
	end)
	qg:AddLabel("Only affects your own client.")

	---------------------------------------------------------------- Shaders tab
	local sh = Window:AddTab("Shaders")
	local sg = sh:AddGroup("Shaders", "Left")
	local shaderValues = {}
	for i, n in ipairs(Shaders.Order) do
		shaderValues[i] = (n == "Off") and "Off (none)" or n
	end
	local function fromLabel(v)
		return (v == "Off (none)") and "Off" or v
	end
	Shaders._dropdown = sg:AddDropdown("shader_preset", {
		Text = "Preset",
		Values = shaderValues,
		Default = 1,
		Callback = function(v)
			Shaders:Apply(fromLabel(v))
		end,
	})
	sg:AddSlider("shader_strength", {
		Text = "Strength",
		Min = 0, Max = 100, Default = 100, Suffix = "%", Increment = 5,
		Callback = function(v)
			Shaders.Strength = v / 100
			-- debounced: dragging the slider re-applies once it settles, not on every step
			Shaders._tok = (Shaders._tok or 0) + 1
			local my = Shaders._tok
			task.delay(0.12, function()
				if my == Shaders._tok and Shaders.Current ~= "Off" then
					Shaders:Apply(Shaders.Current)
				end
			end)
		end,
	})
	local tiers = sh:AddGroup("Quality tiers", "Right")
	tiers:AddLabel("Low: color grading only")
	tiers:AddLabel("Medium: + bloom, sun rays")
	tiers:AddLabel("High: + atmosphere")
	tiers:AddLabel("Ultra: + depth of field")
	tiers:AddLabel("Others are style looks.")

	---------------------------------------------------------------- Sky tab
	local sk = Window:AddTab("Sky")
	local kg = sk:AddGroup("Skybox", "Left")
	Sky._dropdown = kg:AddDropdown("sky_preset", {
		Text = "Skybox",
		Values = Sky.Order,
		Default = 1,
		Callback = function(v)
			Sky:Apply(v)
			local p = Sky.Presets[v]
			if p and p.Remote then
				task.spawn(function()
					local failed, list = 0, {}
					for _, k in ipairs(FACE_KEYS) do
						list[#list + 1] = p.Faces[k]
					end
					pcall(function()
						game:GetService("ContentProvider"):PreloadAsync(list, function(_, st)
							if st == Enum.AssetFetchStatus.Failure or st == Enum.AssetFetchStatus.TimedOut then
								failed += 1
							end
						end)
					end)
					if failed > 0 then
						Library:Notify(v .. ": " .. failed .. " face(s) did not load (asset removed or private)", 4)
					end
				end)
			end
			if p and p.Light and p.Light.ClockTime and O["sky_time"] then
				O["sky_time"]:Set(p.Light.ClockTime)
			end
		end,
	})
	kg:AddSlider("sky_time", {
		Text = "Time of day",
		Min = 0, Max = 24, Default = 14, Increment = 0.1,
		Callback = function(v)
			Sky:SetTime(v)
		end,
	})
	local cg = sk:AddGroup("Custom skybox", "Right")
	cg:AddTextbox("sky_custom", {
		NoConfig = true,
		Text = "Sky ID / link / 6 IDs",
		Placeholder = "ID, link, or bk,dn,ft,lf,rt,up",
	})
	cg:AddButton("Apply custom skybox", function()
		local ok = Sky:ApplyCustom(Library.Flags["sky_custom"], function(done, note)
			if done then
				Library:Notify(note or "Custom skybox applied", 3)
			else
				Library:Notify(note or "Failed", 3)
			end
		end)
		if not ok then
			Library:Notify("Paste a skybox ID or link first", 2)
		else
			Library:Notify("Loading skybox...", 1.5)
		end
	end)
	cg:AddTextbox("sky_save_name", { NoConfig = true, Text = "Save as", Placeholder = "name for the list" })
	cg:AddButton("Save to skybox list", function()
		local name = Sky:SaveCustom(Library.Flags["sky_save_name"])
		Library:Notify(name and ("Saved: " .. name) or "Apply a custom skybox first", 2)
	end)
	cg:AddButton("Reset sky", function()
		O["sky_preset"]:Set("Off (game default)")
	end)
	cg:AddLabel("One ID = Sky asset, Decal or image.")
	cg:AddLabel("Six IDs = bk,dn,ft,lf,rt,up.")
	cg:AddLabel("Or keyed: up=123 dn=456 ...")
	cg:AddLabel("Links from roblox.com work.")
end

---------------------------------------------------------------- Visuals / World / Effects tabs
function Graphics:RevertVisuals()
	local lib = self._lib
	if lib then
		for _, flag in ipairs(self._visToggles or {}) do
			local o = lib.Options[flag]
			if o then
				o:Set(false)
			end
		end
	end
	if lib and lib.Options["weather_type"] then
		lib.Options["weather_type"]:Set("Off")
	end
	Character:Destroy()
	Wings:Destroy()
	Custom:Destroy()
	World:Reset()
	Weather:Clear()
	Overlay:Destroy()
	CameraMod:Destroy()
end

function Graphics:BuildVisuals(Library, Window)
	local self_ = self
	local O = Library.Options
	self._lib = Library
	self._visToggles = {}
	local fxFlags = {}

	-- toggles that count as "a visual is on" (switched off by the revert buttons)
	local function toggle(group, flag, o)
		table.insert(self_._visToggles, flag)
		return group:AddToggle(flag, o)
	end
	local function lget(prop, fallback)
		local ok, v = pcall(function()
			return Lighting[prop]
		end)
		if ok and v ~= nil then
			return v
		end
		return fallback
	end
	local function char(key)
		return function(v)
			Character:Set(key, v)
		end
	end

	---------------------------------------------------------------- Visuals tab (character)
	local vis = Window:AddTab("Visuals")

	local cg = vis:AddGroup("Character material", "Left")
	toggle(cg, "char_enabled", { Text = "Enable character material", Callback = char("Enabled") })
	cg:AddDropdown("char_material", {
		Text = "Material",
		Values = Character.Materials,
		Default = 1,
		Callback = char("Material"),
	})
	cg:AddColorPicker("char_color", { Text = "Color", Default = Character.S.Color, Callback = char("Color") })
	cg:AddSlider("char_transparency", {
		Text = "Transparency", Min = 0, Max = 1, Default = 0, Increment = 0.05, Callback = char("Transparency"),
	})
	cg:AddSlider("char_reflectance", {
		Text = "Reflectance", Min = 0, Max = 1, Default = 0, Increment = 0.05, Callback = char("Reflectance"),
	})
	toggle(cg, "char_rainbow", { Text = "Rainbow (all character visuals)", Callback = char("Rainbow") })
	cg:AddSlider("char_rainbow_speed", {
		Text = "Rainbow speed", Min = 0.1, Max = 3, Default = 0.5, Increment = 0.1, Callback = char("RainbowSpeed"),
	})
	cg:AddToggle("char_acc", { Text = "Include accessories", Default = true, Callback = char("Accessories") })
	cg:AddToggle("char_strip", { Text = "Strip clothing & textures", Default = true, Callback = char("Strip") })

	local charPresets = {
		["Neon Green"] = { "Neon", C(57, 255, 20), 0, 0 },
		["Neon Pink"] = { "Neon", C(255, 40, 180), 0, 0 },
		["Cyber Cyan"] = { "Neon", C(0, 240, 255), 0, 0 },
		["Lava"] = { "Neon", C(255, 80, 0), 0, 0 },
		["Hologram"] = { "ForceField", C(0, 200, 255), 0, 0 },
		["Ghost"] = { "Glass", C(200, 230, 255), 0.5, 0.2 },
		["Gold"] = { "Metal", C(255, 200, 50), 0, 0.4 },
		["Chrome"] = { "Metal", C(205, 205, 215), 0, 0.8 },
		["Ice"] = { "Ice", C(160, 220, 255), 0, 0.2 },
		["Void"] = { "SmoothPlastic", C(8, 8, 8), 0, 0 },
	}
	local presetNames = { "Custom", "Neon Green", "Neon Pink", "Cyber Cyan", "Lava", "Hologram", "Ghost", "Gold", "Chrome", "Ice", "Void" }
	local pg = vis:AddGroup("Character presets", "Left")
	pg:AddDropdown("char_preset", {
		Text = "Preset",
		NoConfig = true,
		Values = presetNames,
		Default = 1,
		Callback = function(v)
			local p = charPresets[v]
			if not p then
				return
			end
			O["char_enabled"]:Set(true)
			O["char_rainbow"]:Set(false)
			O["char_material"]:Set(p[1])
			O["char_color"]:Set(p[2])
			O["char_transparency"]:Set(p[3])
			O["char_reflectance"]:Set(p[4])
		end,
	})
	pg:AddLabel("Only changes how YOU see your character.")

	local og = vis:AddGroup("Outline", "Right")
	toggle(og, "char_outline", {
		Text = "Outline",
		Color = Character.S.OutlineColor,
		ColorCallback = char("OutlineColor"),
		Callback = char("Outline"),
	})
	og:AddColorPicker("char_fill", { Text = "Fill color", Default = Character.S.FillColor, Callback = char("FillColor") })
	og:AddSlider("char_fill_transparency", {
		Text = "Fill transparency", Min = 0, Max = 1, Default = 1, Increment = 0.05, Callback = char("FillTransparency"),
	})

	local tg = vis:AddGroup("Trail", "Right")
	toggle(tg, "char_trail", {
		Text = "Movement trail",
		Color = Character.S.TrailColor,
		ColorCallback = char("TrailColor"),
		Callback = char("Trail"),
	})
	tg:AddSlider("char_trail_life", {
		Text = "Trail length", Min = 0.1, Max = 3, Default = 0.6, Increment = 0.1, Suffix = "s", Callback = char("TrailLifetime"),
	})

	local ag = vis:AddGroup("Aura", "Right")
	toggle(ag, "char_aura", {
		Text = "Aura particles",
		Color = Character.S.AuraColor,
		ColorCallback = char("AuraColor"),
		Callback = char("Aura"),
	})
	ag:AddDropdown("char_aura_style", {
		Text = "Style",
		Values = Character.AuraStyles,
		Default = 1,
		Callback = char("AuraStyle"),
	})
	ag:AddColorPicker("char_aura_color2", {
		Text = "Color 2 (gradient / bead fade)", Default = Character.S.AuraColor2, Callback = char("AuraColor2"),
	})
	ag:AddSlider("char_aura_intensity", {
		Text = "Intensity", Min = 0.2, Max = 3, Default = 1, Increment = 0.1, Callback = char("AuraIntensity"),
	})
	ag:AddSlider("char_aura_size", {
		Text = "Size", Min = 0.3, Max = 3, Default = 1, Increment = 0.1, Callback = char("AuraSize"),
	})
	ag:AddLabel("Halo / Orbiting Orbs / Spiral / Ground Ring use color 1 -> color 2.")

	local gg = vis:AddGroup("Glow", "Right")
	toggle(gg, "char_glow", {
		Text = "Glow light",
		Color = Character.S.GlowColor,
		ColorCallback = char("GlowColor"),
		Callback = char("Glow"),
	})
	gg:AddSlider("char_glow_range", {
		Text = "Glow range", Min = 4, Max = 60, Default = 14, Increment = 1, Callback = char("GlowRange"),
	})
	gg:AddSlider("char_glow_brightness", {
		Text = "Glow brightness", Min = 0.5, Max = 10, Default = 2, Increment = 0.5, Callback = char("GlowBrightness"),
	})

	local function wings(key)
		return function(v)
			Wings:Set(key, v)
		end
	end
	local wg = vis:AddGroup("Angel wings", "Left")
	toggle(wg, "wings_enabled", { Text = "Enable angel wings", Callback = wings("Enabled") })
	local syncing = false
	wg:AddDropdown("wings_style", {
		Text = "Style",
		Values = Wings.StyleOrder,
		Default = 1,
		Callback = function(v)
			Wings:Set("Style", v)
			local st = Wings.Styles[v]
			if st then
				syncing = true
				pcall(function() O["wings_color_l"]:Set(st.Base) end)
				pcall(function() O["wings_color_r"]:Set(st.Base) end)
				pcall(function() O["wings_tip"]:Set(st.Tip) end)
				pcall(function() O["wings_glow"]:Set(st.Glow) end)
				syncing = false
			end
		end,
	})
	wg:AddColorPicker("wings_color_l", {
		Text = "Left wing color", Default = Wings.S.ColorL,
		Callback = function(v)
			if not syncing then
				Wings:Set("ColorL", v)
			end
		end,
	})
	wg:AddColorPicker("wings_color_r", {
		Text = "Right wing color", Default = Wings.S.ColorR,
		Callback = function(v)
			if not syncing then
				Wings:Set("ColorR", v)
			end
		end,
	})
	wg:AddColorPicker("wings_tip", {
		Text = "Feather tip color", Default = Wings.S.Tip,
		Callback = function(v)
			if not syncing then
				Wings:Set("Tip", v)
			end
		end,
	})
	wg:AddSlider("wings_tip_blend", {
		Text = "Tip fade", Min = 0, Max = 1.5, Default = 1, Increment = 0.05, Callback = wings("TipBlend"),
	})
	wg:AddSlider("wings_size", {
		Text = "Size", Min = 0.5, Max = 3, Default = 1, Increment = 0.1, Callback = wings("Size"),
	})
	wg:AddSlider("wings_spread", {
		Text = "Open angle", Min = 20, Max = 90, Default = 55, Increment = 5, Callback = wings("Spread"),
	})
	toggle(wg, "wings_flap", { Text = "Flap animation", Default = true, Callback = wings("Flap") })
	wg:AddSlider("wings_flap_speed", {
		Text = "Flap speed", Min = 0.2, Max = 4, Default = 1, Increment = 0.1, Callback = wings("FlapSpeed"),
	})
	wg:AddSlider("wings_flap_amount", {
		Text = "Flap strength", Min = 4, Max = 45, Default = 22, Increment = 1, Callback = wings("FlapAmount"),
	})
	toggle(wg, "wings_glow", { Text = "Neon glow", Callback = wings("Glow") })
	toggle(wg, "wings_sparkles", { Text = "Sparkles", Callback = wings("Sparkles") })
	toggle(wg, "wings_halo", { Text = "Halo", Callback = wings("Halo") })
	wg:AddColorPicker("wings_halo_color", {
		Text = "Halo color", Default = Wings.S.HaloColor, Callback = wings("HaloColor"),
	})
	wg:AddLabel("70 soft ellipsoid feathers, 6 rows.")

	local rg = vis:AddGroup("Reset", "Right")
	rg:AddButton("Reset character visuals", function()
		for _, flag in ipairs({
			"char_enabled", "char_rainbow", "char_outline", "char_trail", "char_aura", "char_glow", "wings_enabled", "wings_sparkles", "wings_halo",
		}) do
			O[flag]:Set(false)
		end
	end)

	---------------------------------------------------------------- World tab (sky, lighting, fog, clouds)
	local world = Window:AddTab("World")

	local function lslider(group, prop, text, min, max, inc)
		group:AddSlider("world_" .. string.lower(prop), {
			Text = text, Min = min, Max = max, Increment = inc, Default = lget(prop, min),
			Callback = function(v)
				World:SetLighting(prop, v)
			end,
		})
	end
	local function lcolor(group, prop, text)
		group:AddColorPicker("world_" .. string.lower(prop), {
			Text = text, Default = lget(prop, Color3.new(1, 1, 1)),
			Callback = function(c)
				World:SetLighting(prop, c)
			end,
		})
	end

	local lg = world:AddGroup("Lighting", "Left")
	toggle(lg, "world_fullbright", {
		Text = "Fullbright",
		Callback = function(v)
			World:Fullbright(v)
		end,
	})
	lslider(lg, "Brightness", "Brightness", 0, 10, 0.1)
	lslider(lg, "ExposureCompensation", "Exposure", -3, 3, 0.05)
	lslider(lg, "ShadowSoftness", "Shadow softness", 0, 1, 0.05)
	lslider(lg, "EnvironmentDiffuseScale", "Environment diffuse", 0, 1, 0.05)
	lslider(lg, "EnvironmentSpecularScale", "Environment specular", 0, 1, 0.05)
	lslider(lg, "GeographicLatitude", "Sun angle (latitude)", 0, 90, 1)
	lcolor(lg, "Ambient", "Ambient color")
	lcolor(lg, "OutdoorAmbient", "Outdoor ambient")
	lcolor(lg, "ColorShift_Top", "Sun tint")
	lcolor(lg, "ColorShift_Bottom", "Ground tint")

	local fg = world:AddGroup("Fog", "Left")
	fg:AddSlider("world_fogend", {
		Text = "Fog distance (max = off)", Min = 50, Max = 3000, Default = 3000, Increment = 10,
		Callback = function(v)
			World:SetLighting("FogEnd", v >= 3000 and 100000 or v)
		end,
	})
	lslider(fg, "FogStart", "Fog start", 0, 1500, 10)
	lcolor(fg, "FogColor", "Fog color")

	local terrain = workspace.Terrain
	local wg = world:AddGroup("Water", "Left")
	local function wslider(prop, text, min, max, inc)
		wg:AddSlider("water_" .. string.lower(prop), {
			Text = text, Min = min, Max = max, Increment = inc, Default = terrain[prop],
			Callback = function(v)
				World:SetTerrain(prop, v)
			end,
		})
	end
	wslider("WaterTransparency", "Transparency", 0, 1, 0.05)
	wslider("WaterReflectance", "Reflectance", 0, 1, 0.05)
	wslider("WaterWaveSize", "Wave size", 0, 1, 0.05)
	wslider("WaterWaveSpeed", "Wave speed", 0, 100, 1)
	wg:AddColorPicker("water_watercolor", {
		Text = "Water color", Default = terrain.WaterColor,
		Callback = function(c)
			World:SetTerrain("WaterColor", c)
		end,
	})

	local sky0 = Lighting:FindFirstChildOfClass("Sky")
	local sg = world:AddGroup("Sky", "Right")
	sg:AddSlider("world_stars", {
		Text = "Stars", Min = 0, Max = 20000, Increment = 100, Default = sky0 and sky0.StarCount or 3000,
		Callback = function(v)
			World:SetSky("StarCount", v)
		end,
	})
	sg:AddSlider("world_sun", {
		Text = "Sun size", Min = 0, Max = 60, Increment = 1, Default = sky0 and sky0.SunAngularSize or 21,
		Callback = function(v)
			World:SetSky("SunAngularSize", v)
		end,
	})
	sg:AddSlider("world_moon", {
		Text = "Moon size", Min = 0, Max = 60, Increment = 1, Default = sky0 and sky0.MoonAngularSize or 11,
		Callback = function(v)
			World:SetSky("MoonAngularSize", v)
		end,
	})
	sg:AddToggle("world_bodies", {
		Text = "Show sun & moon", Default = sky0 == nil or sky0.CelestialBodiesShown,
		Callback = function(v)
			World:SetSky("CelestialBodiesShown", v)
		end,
	})
	toggle(sg, "world_cycle", {
		Text = "Day / night cycle",
		Callback = function(v)
			World:SetCycle(v)
		end,
	})
	sg:AddSlider("world_cycle_speed", {
		Text = "Cycle speed (hours/sec)", Min = 0.05, Max = 3, Default = 0.25, Increment = 0.05,
		Callback = function(v)
			World.cycleSpeed = v
		end,
	})
	toggle(sg, "world_rainbow", {
		Text = "Rainbow sky tint",
		Callback = function(v)
			World:SetRainbow(v)
		end,
	})
	sg:AddSlider("world_rainbow_speed", {
		Text = "Rainbow speed", Min = 0.05, Max = 2, Default = 0.3, Increment = 0.05,
		Callback = function(v)
			World.rainbowSpeed = v
		end,
	})

	local clouds0 = workspace.Terrain:FindFirstChildOfClass("Clouds")
	local cl = world:AddGroup("Clouds", "Right")
	cl:AddToggle("world_clouds", {
		Text = "Clouds", Default = clouds0 ~= nil and clouds0.Enabled,
		Callback = function(v)
			World:SetClouds("Enabled", v)
		end,
	})
	cl:AddSlider("world_clouds_cover", {
		Text = "Cover", Min = 0, Max = 1, Increment = 0.05, Default = clouds0 and clouds0.Cover or 0.5,
		Callback = function(v)
			World:SetClouds("Cover", v)
		end,
	})
	cl:AddSlider("world_clouds_density", {
		Text = "Density", Min = 0, Max = 1, Increment = 0.05, Default = clouds0 and clouds0.Density or 0.7,
		Callback = function(v)
			World:SetClouds("Density", v)
		end,
	})
	cl:AddColorPicker("world_clouds_color", {
		Text = "Color", Default = clouds0 and clouds0.Color or Color3.new(1, 1, 1),
		Callback = function(c)
			World:SetClouds("Color", c)
		end,
	})
	cl:AddButton("Reset world tweaks", function()
		for _, flag in ipairs({ "world_cycle", "world_rainbow" }) do
			O[flag]:Set(false)
		end
		World:Reset()
		Library:Notify("World tweaks reset", 2)
	end)

	---------------------------------------------------------------- Effects tab (manual shader controls)
	local fx = Window:AddTab("Effects")

	local function effectGroup(title, side, key, sliders, colors)
		local flagBase = "fx_" .. string.lower(key)
		local g = fx:AddGroup(title, side)
		table.insert(fxFlags, flagBase)
		toggle(g, flagBase, {
			Text = "Enable " .. string.lower(title),
			Callback = function(v)
				Custom.On[key] = v
				Custom:Update(key)
			end,
		})
		for _, s in ipairs(sliders) do
			g:AddSlider(flagBase .. "_" .. string.lower(s[1]), {
				Text = s[2], Min = s[3], Max = s[4], Increment = s[5], Default = Custom.V[key][s[1]],
				Callback = function(v)
					Custom.V[key][s[1]] = v
					Custom:Update(key)
				end,
			})
		end
		for _, c in ipairs(colors or {}) do
			g:AddColorPicker(flagBase .. "_" .. string.lower(c[1]), {
				Text = c[2], Default = Custom.V[key][c[1]],
				Callback = function(col)
					Custom.V[key][c[1]] = col
					Custom:Update(key)
				end,
			})
		end
		return g
	end

	effectGroup("Bloom", "Left", "Bloom", {
		{ "Intensity", "Intensity", 0, 3, 0.05 },
		{ "Size", "Size", 0, 56, 1 },
		{ "Threshold", "Threshold", 0, 3, 0.05 },
	})
	effectGroup("Color correction", "Left", "CC", {
		{ "Brightness", "Brightness", -0.5, 0.5, 0.01 },
		{ "Contrast", "Contrast", -1, 1, 0.01 },
		{ "Saturation", "Saturation", -1, 2, 0.05 },
	}, { { "TintColor", "Tint" } })
	effectGroup("Sun rays", "Left", "Rays", {
		{ "Intensity", "Intensity", 0, 1, 0.01 },
		{ "Spread", "Spread", 0, 1, 0.01 },
	})
	effectGroup("Blur", "Left", "Blur", {
		{ "Size", "Size", 0, 40, 1 },
	})
	effectGroup("Depth of field", "Right", "DOF", {
		{ "FarIntensity", "Far intensity", 0, 1, 0.01 },
		{ "NearIntensity", "Near intensity", 0, 1, 0.01 },
		{ "FocusDistance", "Focus distance", 0, 200, 1 },
		{ "InFocusRadius", "In-focus radius", 0, 200, 1 },
	})
	effectGroup("Atmosphere", "Right", "Atmo", {
		{ "Density", "Density", 0, 1, 0.01 },
		{ "Offset", "Offset", 0, 1, 0.01 },
		{ "Haze", "Haze", 0, 10, 0.1 },
		{ "Glare", "Glare", 0, 10, 0.1 },
	}, { { "Color", "Color" }, { "Decay", "Decay color" } })
	effectGroup("Vignette", "Right", "Vignette", {
		{ "Strength", "Strength", 0, 1, 0.05 },
	}, { { "Color", "Color" } })

	local qa = fx:AddGroup("Quick", "Right")
	qa:AddButton("Disable all effects", function()
		for _, flag in ipairs(fxFlags) do
			O[flag]:Set(false)
		end
	end)
	qa:AddLabel("Stacks on top of Shaders presets.")

	---------------------------------------------------------------- Extras tab (camera, weather, overlay)
	local ex = Window:AddTab("Extras")

	local cam = ex:AddGroup("Camera", "Left")
	toggle(cam, "cam_fov_on", {
		Text = "Custom field of view",
		Callback = function(v)
			CameraMod.FovOn = v
			CameraMod:_update()
		end,
	})
	cam:AddSlider("cam_fov", {
		Text = "Field of view", Min = 40, Max = 120, Default = 90, Increment = 1,
		Callback = function(v)
			CameraMod.Fov = v
		end,
	})
	toggle(cam, "cam_zoom_on", {
		Text = "Hold-to-zoom",
		Callback = function(v)
			CameraMod.ZoomOn = v
			if not v then
				CameraMod.Zooming = false
			end
			CameraMod:_update()
		end,
	})
	cam:AddSlider("cam_zoom_fov", {
		Text = "Zoom field of view", Min = 10, Max = 60, Default = 30, Increment = 1,
		Callback = function(v)
			CameraMod.ZoomFov = v
		end,
	})
	cam:AddKeybind("cam_zoom_key", {
		Text = "Zoom key", Default = "C", Mode = "Hold",
		Callback = function(state)
			CameraMod.Zooming = state and CameraMod.ZoomOn
		end,
	})
	toggle(cam, "cam_unlock", {
		Text = "Unlock zoom distance",
		Callback = function(v)
			CameraMod:SetZoomDistance(v and (Library.Flags["cam_maxzoom"] or 400) or nil)
		end,
	})
	cam:AddSlider("cam_maxzoom", {
		Text = "Max zoom distance", Min = 20, Max = 2000, Default = 400, Increment = 10,
		Callback = function(v)
			if Library.Flags["cam_unlock"] then
				CameraMod:SetZoomDistance(v)
			end
		end,
	})

	local wx = ex:AddGroup("Weather", "Right")
	wx:AddDropdown("weather_type", {
		Text = "Weather",
		Values = Weather.Order,
		Default = 1,
		Callback = function(v)
			Weather:Set("Type", v)
		end,
	})
	wx:AddSlider("weather_intensity", {
		Text = "Intensity", Min = 0.1, Max = 3, Default = 1, Increment = 0.1,
		Callback = function(v)
			Weather:Set("Intensity", v)
		end,
	})
	wx:AddSlider("weather_wind", {
		Text = "Wind", Min = -40, Max = 40, Default = 0, Increment = 1,
		Callback = function(v)
			Weather:Set("Wind", v)
		end,
	})
	wx:AddToggle("weather_recolor", {
		Text = "Custom particle color",
		Color = C(255, 255, 255),
		ColorCallback = function(c)
			if Library.Flags["weather_recolor"] then
				Weather:Set("Override", c)
			end
		end,
		Callback = function(v)
			local picker = O["weather_recolor_color"]
			Weather:Set("Override", v and picker and picker.Value or nil)
		end,
	})
	wx:AddLabel("Weather follows your camera.")

	local ov = ex:AddGroup("Screen overlay", "Right")
	toggle(ov, "ov_tint", {
		Text = "Screen tint",
		Color = Overlay.V.TintColor,
		ColorCallback = function(c)
			Overlay.V.TintColor = c
			Overlay:Update()
		end,
		Callback = function(v)
			Overlay.On.Tint = v
			Overlay:Update()
		end,
	})
	ov:AddSlider("ov_tint_alpha", {
		Text = "Tint transparency", Min = 0.5, Max = 1, Default = 0.88, Increment = 0.01,
		Callback = function(v)
			Overlay.V.TintAlpha = v
			Overlay:Update()
		end,
	})
	toggle(ov, "ov_bars", {
		Text = "Cinematic bars",
		Callback = function(v)
			Overlay.On.Bars = v
			Overlay:Update()
		end,
	})
	ov:AddSlider("ov_bars_size", {
		Text = "Bar size", Min = 0.02, Max = 0.25, Default = 0.11, Increment = 0.01,
		Callback = function(v)
			Overlay.V.Bars = v
			Overlay:Update()
		end,
	})
end

---------------------------------------------------------------- Tools tab
function Graphics:BuildTools(Library, Window)
	local Tools = self.Tools
	local O = Library.Options
	local tab = Window:AddTab("Tools")

	local function set(key, after)
		return function(v)
			Tools.S[key] = v
			if after then
				after()
			end
		end
	end

	-- performance HUD
	local hg = tab:AddGroup("Performance HUD", "Left")
	hg:AddToggle("tools_hud", { Text = "Show HUD (FPS, ping, memory, graph)", Callback = set("HUD", function() Tools:RefreshHUD() end) })
	hg:AddDropdown("tools_hud_pos", {
		Text = "Position", Values = Tools.HUDPositions, Default = 1,
		Callback = set("HUDPos", function() Tools:RefreshHUD() end),
	})
	hg:AddLabel("Green >= 60 FPS, yellow >= 30, red below.")
	Library:OnStats(function(fps, ms)
		Tools:Tick(fps, ms)
	end)

	-- crosshair
	local cg = tab:AddGroup("Crosshair overlay", "Left")
	local function ch()
		Tools:RefreshCrosshair()
	end
	cg:AddToggle("tools_cross", { Text = "Show crosshair", Callback = set("Crosshair", ch) })
	cg:AddDropdown("tools_cross_style", { Text = "Style", Values = Tools.CrossStyles, Default = 1, Callback = set("CrossStyle", ch) })
	cg:AddColorPicker("tools_cross_color", { Text = "Color", Default = Tools.S.CrossColor, Callback = set("CrossColor", ch) })
	cg:AddSlider("tools_cross_size", { Text = "Size", Min = 2, Max = 30, Default = 8, Increment = 1, Callback = set("CrossSize", ch) })
	cg:AddSlider("tools_cross_thick", { Text = "Thickness", Min = 1, Max = 8, Default = 2, Increment = 1, Callback = set("CrossThick", ch) })
	cg:AddSlider("tools_cross_gap", { Text = "Gap", Min = 0, Max = 20, Default = 4, Increment = 1, Callback = set("CrossGap", ch) })
	cg:AddSlider("tools_cross_alpha", { Text = "Opacity", Min = 0.2, Max = 1, Default = 1, Increment = 0.05, Callback = set("CrossAlpha", ch) })
	cg:AddToggle("tools_cross_outline", { Text = "Black outline", Default = true, Callback = set("CrossOutline", ch) })

	-- utilities
	local ug = tab:AddGroup("Utilities", "Right")
	ug:AddToggle("tools_afk", { Text = "Anti-AFK (no idle kick)", Callback = function(v) Tools:SetAntiAFK(v) end })
	ug:AddToggle("tools_timelock", { Text = "Lock time of day", Callback = function(v) Tools:SetTimeLock(v) end })
	ug:AddSlider("tools_hour", {
		Text = "Locked hour", Min = 0, Max = 24, Default = 14, Increment = 0.1,
		Callback = function(v)
			Tools.S.TimeHour = v
		end,
	})
	ug:AddToggle("tools_clean", { Text = "Clean screenshot mode", Callback = function(v) Tools:SetClean(v) end })
	ug:AddLabel("Hides every game and Roblox GUI.")
	ug:AddButton("Rejoin same server", function() Tools:Rejoin(true) end)
	ug:AddButton("Rejoin (new server)", function() Tools:Rejoin(false) end)

	-- hide individual Roblox UI parts
	local rg = tab:AddGroup("Hide Roblox UI", "Right")
	for _, it in ipairs({
		{ "Chat", "Chat" }, { "PlayerList", "Player list" }, { "Backpack", "Backpack" },
		{ "Health", "Health bar" }, { "EmotesMenu", "Emotes menu" },
	}) do
		rg:AddToggle("tools_hide_" .. string.lower(it[1]), {
			Text = "Hide " .. it[2], Callback = function(v) Tools:HideCore(it[1], v) end,
		})
	end
end

---------------------------------------------------------------- Configs tab
-- Call this AFTER every other tab is built: it snapshots the default state of all options.
function Graphics:BuildConfigs(Library, Window)
	local O = Library.Options
	local HttpService = game:GetService("HttpService")
	local FOLDER = "logicsense"
	local FREE = "[free] "

	---------------------------------------------------------------- built-in free configs
	local function on(...)
		local t = {}
		for _, k in ipairs({ ... }) do
			t[k] = true
		end
		return t
	end
	local function merge(...)
		local out = {}
		for _, t in ipairs({ ... }) do
			for k, v in pairs(t) do
				out[k] = v
			end
		end
		return out
	end
	local BOOST_ALL = on(
		"fps_shadows", "fps_particles", "fps_postfx", "fps_water", "fps_meshes", "fps_decor", "fps_quality",
		"fps_lights", "fps_envmap", "fps_reflect", "fps_skyfx", "fps_gui3d", "fps_highlights", "fps_otheracc",
		"fps_lighttech", "fps_quality2", "fps_streaming", "fps_otherchars", "fps_nametags", "fps_audio", "fps_matvar",
		"tex_decals", "tex_surface", "tex_meshtex", "tex_clothing", "tex_flat"
	)
	local BOOST_BAL = on(
		"fps_shadows", "fps_particles", "fps_postfx", "fps_water", "fps_decor", "fps_meshes",
		"fps_lights", "fps_skyfx", "fps_reflect", "fps_highlights", "fps_streaming", "tex_flat"
	)
	local UNCAP = { fps_cap = "Unlimited" }

	local BUILTIN = {
		{
			name = "FPS Max (165+)",
			desc = "Everything heavy off + culling + cheapest lighting. Ugly but fastest.",
			data = merge(BOOST_ALL, UNCAP, on("fps_cull"), { fps_cull_dist = 450, fps_target = 165 }),
		},
		{
			name = "FPS Balanced",
			desc = "Big FPS gain, game still looks fine.",
			data = merge(BOOST_BAL, UNCAP, { shader_preset = "Low Quality" }),
		},
		{
			name = "Auto 165+ FPS",
			desc = "Auto booster keeps turning things off until 165 FPS.",
			data = merge(UNCAP, { fps_auto = true, fps_target = 165 }),
		},
		{
			name = "Competitive Clean",
			desc = "Clear image, no clutter, light color boost.",
			data = merge(
				on("fps_shadows", "fps_particles", "fps_postfx", "fps_decor", "fps_water", "fps_skyfx", "fps_highlights"),
				UNCAP,
				{ shader_preset = "Bright & Clean", shader_strength = 60 }
			),
		},
		{
			name = "Cinematic Film",
			desc = "Golden hour, film grade, letterbox bars, vignette.",
			data = merge(on("ov_bars", "fx_vignette"), {
				shader_preset = "Cinematic", sky_preset = "Golden Hour", ov_bars_size = 0.11, fx_vignette_strength = 0.5,
			}),
		},
		{
			name = "Cyberpunk Night",
			desc = "Neon city sky, rain, glowing cyan character.",
			data = merge(on("char_enabled", "char_trail", "char_glow", "char_outline", "fx_vignette"), {
				shader_preset = "Cyberpunk", sky_preset = "Neon City", weather_type = "Rain",
				char_material = "Neon", char_color = C(0, 240, 255), char_trail_color = C(255, 60, 210),
				char_glow_color = C(0, 240, 255), char_outline_color = C(255, 60, 210), fx_vignette_strength = 0.55,
			}),
		},
		{
			name = "Horror Night",
			desc = "Blood moon, heavy fog, falling ash, dark vignette.",
			data = merge(on("fx_vignette"), {
				shader_preset = "Horror", sky_preset = "Blood Moon", weather_type = "Ash", weather_intensity = 1.5,
				world_fogend = 260, fx_vignette_strength = 0.8,
			}),
		},
		{
			name = "Dreamy Sakura",
			desc = "Pink sky, falling petals, soft glow.",
			data = merge(on("char_enabled", "char_aura"), {
				shader_preset = "Dreamy", sky_preset = "Sakura", weather_type = "Sakura Petals",
				char_material = "Neon", char_color = C(255, 120, 190), char_aura_color = C(255, 170, 215),
			}),
		},
		{
			name = "Winter Snowfall",
			desc = "Cold grade, overcast sky, snow, icy character.",
			data = {
				shader_preset = "Arctic", sky_preset = "Snowfall", weather_type = "Snow", weather_intensity = 1.3,
				char_enabled = true, char_material = "Ice", char_color = C(160, 220, 255), char_reflectance = 0.2,
			},
		},
		{
			name = "Realistic Day",
			desc = "Natural color, clear sky, subtle vignette.",
			data = merge(on("fx_vignette"), {
				shader_preset = "Realistic", sky_preset = "Clear Noon", fx_vignette_strength = 0.3,
			}),
		},
		{
			name = "Rainbow Gamer",
			desc = "Rainbow neon character with trail, aura, glow.",
			data = merge(on("char_enabled", "char_rainbow", "char_outline", "char_trail", "char_aura", "char_glow"), {
				shader_preset = "Vibrant", sky_preset = "Neon City", char_material = "Neon", char_rainbow_speed = 0.6,
			}),
		},
		{
			name = "Space Explorer",
			desc = "Cosmic sky, drifting stars, hologram character.",
			data = merge(on("char_enabled", "char_glow"), {
				shader_preset = "High Quality", sky_preset = "Cosmic Dust", weather_type = "Stars",
				char_material = "ForceField", char_color = C(0, 200, 255), char_glow_color = C(0, 200, 255),
			}),
		},
		{
			name = "Desert Heat",
			desc = "Hot sky, haze and a light sandstorm.",
			data = { shader_preset = "Desert Heat", sky_preset = "Desert Noon", weather_type = "Sandstorm", weather_intensity = 0.6 },
		},
		{
			name = "Lava World",
			desc = "Red sky, drifting embers, molten character.",
			data = merge(on("char_enabled", "char_glow"), {
				shader_preset = "Cinematic", sky_preset = "Lava World", weather_type = "Embers",
				char_material = "Neon", char_color = C(255, 80, 0), char_glow_color = C(255, 110, 20),
			}),
		},
		{
			name = "Guardian Angel",
			desc = "Heaven sky, glowing white wings, golden halo aura.",
			data = merge(on("char_enabled", "char_aura", "char_glow", "wings_enabled"), {
				shader_preset = "Golden Glow", sky_preset = "Heaven",
				char_material = "ForceField", char_color = C(255, 255, 255),
				char_aura_style = "Halo", char_aura_color = C(255, 245, 210), char_aura_color2 = C(255, 215, 120),
				char_glow_color = C(255, 240, 200),
				wings_style = "Angel", wings_sparkles = true,
			}),
		},
		{
			name = "Fallen Angel",
			desc = "Blood moon sky, red/black split wings, crimson aura.",
			data = merge(on("char_enabled", "char_aura", "wings_enabled"), {
				shader_preset = "Horror", sky_preset = "Blood Moon",
				char_material = "Neon", char_color = C(120, 0, 0),
				char_aura_style = "Embers", char_aura_color = C(255, 40, 0), char_aura_color2 = C(80, 0, 0),
				wings_style = "Dark Angel", wings_sparkles = true,
			}),
		},
		{
			name = "FPS Extreme Unlimited",
			desc = "Every booster feature, culling, FPS cap off. Other players stay visible.",
			data = merge(BOOST_ALL, UNCAP, on("fps_cull"), { fps_otherchars = false, fps_cull_dist = 400 }),
		},
		{
			name = "FPS Potato PC",
			desc = "For weak PCs: everything off, short draw distance.",
			data = merge(BOOST_ALL, UNCAP, on("fps_cull"), { fps_cull_dist = 220, shader_preset = "Off" }),
		},
		{
			name = "FPS Auto 240",
			desc = "Auto booster chases 240 FPS and stops once it gets there.",
			data = merge(UNCAP, { fps_auto = true, fps_target = 240 }),
		},
		{
			name = "FPS Auto 144",
			desc = "Auto booster chases 144 FPS, keeps the most detail it can.",
			data = merge(UNCAP, { fps_auto = true, fps_target = 144 }),
		},
		{
			name = "FPS Keep Looks",
			desc = "Fixes the worst offenders only (shadows, particles, nametags, audio FX).",
			data = merge(on("fps_shadows", "fps_particles", "fps_nametags", "fps_audio", "fps_postfx"), UNCAP),
		},
		{
			name = "FPS Clean Gray",
			desc = "Gray sky, no clutter, big FPS gain. Easy on the eyes.",
			data = merge(BOOST_BAL, UNCAP, { sky_preset = "Gray Sky", shader_preset = "Bright & Clean", shader_strength = 40 }),
		},
		{
			name = "Gray Sky Minimal",
			desc = "Even gray overcast sky with a soft black & white grade.",
			data = { sky_preset = "Gray Sky", shader_preset = "Noir (B&W)", shader_strength = 35 },
		},
		{
			name = "Sunset Drive",
			desc = "Warm sunset sky, warm grade, light vignette.",
			data = merge(on("fx_vignette"), { sky_preset = "Sunset", shader_preset = "Warm Sunset", fx_vignette_strength = 0.35 }),
		},
		{
			name = "Aurora Night",
			desc = "Northern lights sky, cold grade, drifting stars.",
			data = { sky_preset = "Aurora", shader_preset = "Cold Blue", weather_type = "Stars" },
		},
		{
			name = "Midnight Calm",
			desc = "Deep blue night, soft lo-fi look.",
			data = merge(on("fx_vignette"), { sky_preset = "Midnight Blue", shader_preset = "Lo-Fi", fx_vignette_strength = 0.4 }),
		},
		{
			name = "Vaporwave Dream",
			desc = "Pink and cyan sky with a retro grade.",
			data = { sky_preset = "Vaporwave", shader_preset = "Retro" },
		},
		{
			name = "Toxic Wasteland",
			desc = "Green sky, toxic grade, falling ash.",
			data = { sky_preset = "Toxic Sky", shader_preset = "Toxic", weather_type = "Ash", weather_intensity = 0.8 },
		},
		{
			name = "Ocean Depths",
			desc = "Deep blue underwater feel.",
			data = { sky_preset = "Deep Ocean", shader_preset = "Underwater" },
		},
		{
			name = "Storm Front",
			desc = "Dark clouds, heavy rain, moody fog grade.",
			data = merge(on("fx_vignette"), { sky_preset = "Storm", shader_preset = "Moody Fog", weather_type = "Rain", weather_intensity = 1.4, fx_vignette_strength = 0.45 }),
		},
		{
			name = "Anime Day",
			desc = "Bright, saturated cel-shaded style on a clear sky.",
			data = { sky_preset = "Clear Noon", shader_preset = "Anime" },
		},
		{
			name = "Heavenly Wings",
			desc = "Heaven sky with golden glowing wings and sparkles.",
			data = merge(on("wings_enabled", "wings_sparkles"), { sky_preset = "Heaven", shader_preset = "Golden Glow", wings_style = "Seraph Gold" }),
		},
		{
			name = "Phoenix Rising",
			desc = "Crimson dusk, fiery phoenix wings, embers.",
			data = merge(on("wings_enabled", "wings_sparkles"), { sky_preset = "Crimson Dusk", shader_preset = "Nuclear", wings_style = "Phoenix", weather_type = "Embers" }),
		},
		{
			name = "Ice Wings",
			desc = "Snowfall with frozen wings.",
			data = merge(on("wings_enabled", "wings_sparkles"), { sky_preset = "Snowfall", shader_preset = "Arctic", wings_style = "Ice", weather_type = "Snow" }),
		},
		{
			name = "Night Vision Raid",
			desc = "Night sky with a night-vision grade and light FPS trims.",
			data = merge(on("fps_shadows", "fps_particles"), { sky_preset = "Night", shader_preset = "Night Vision" }),
		},
		{
			name = "Community Sky Showcase",
			desc = "Shows the community skybox with a clean realistic grade.",
			data = { sky_preset = "Community Sky 1", shader_preset = "Realistic" },
		},
		{
			name = "Default (everything off)",
			desc = "Resets every option to how the menu started.",
			data = {},
		},
	}

	---------------------------------------------------------------- baseline snapshot (menu defaults)
	local baseline = {}
	for flag, opt in pairs(O) do
		local v = opt.Value
		-- sky_time is left out: picking a skybox moves it, and the reset must not undo that
		if not opt.NoConfig and v ~= nil and type(v) ~= "table" and flag ~= "sky_time" then
			baseline[flag] = v
		end
	end

	local function applyFree(b)
		Library:ApplyConfig(merge(baseline, b.data), false)
	end

	---------------------------------------------------------------- executor file system (optional)
	local function fsOK()
		return type(writefile) == "function" and type(readfile) == "function" and type(isfolder) == "function"
			and type(makefolder) == "function" and type(listfiles) == "function"
	end
	local mem = {} -- name -> json (used when there is no file system, and as a cache)
	local function path(name)
		return FOLDER .. "/" .. name .. ".json"
	end
	local function clean(name)
		name = tostring(name or ""):gsub("[^%w _%-]", ""):gsub("^%s+", ""):gsub("%s+$", "")
		return name
	end
	local function savedNames()
		local set = {}
		for n in pairs(mem) do
			set[n] = true
		end
		if fsOK() then
			pcall(function()
				if not isfolder(FOLDER) then
					makefolder(FOLDER)
				end
				for _, p in ipairs(listfiles(FOLDER)) do
					local n = string.match(p, "([^/\\]+)%.json$")
					if n then
						set[n] = true
					end
				end
			end)
		end
		local out = {}
		for n in pairs(set) do
			out[#out + 1] = n
		end
		table.sort(out)
		return out
	end
	local function readSaved(name)
		if mem[name] then
			return mem[name]
		end
		if fsOK() then
			local ok, res = pcall(function()
				return readfile(path(name))
			end)
			if ok then
				return res
			end
		end
	end
	local function writeSaved(name, json)
		mem[name] = json
		if fsOK() then
			pcall(function()
				if not isfolder(FOLDER) then
					makefolder(FOLDER)
				end
				writefile(path(name), json)
			end)
		end
	end

	---------------------------------------------------------------- UI
	local tab = Window:AddTab("Configs")
	local lg = tab:AddGroup("Configs", "Left")
	local desc

	local function values()
		local v = {}
		for _, b in ipairs(BUILTIN) do
			v[#v + 1] = FREE .. b.name
		end
		for _, n in ipairs(savedNames()) do
			v[#v + 1] = n
		end
		return v
	end
	local function builtinFor(sel)
		if string.sub(sel or "", 1, #FREE) == FREE then
			local n = string.sub(sel, #FREE + 1)
			for _, b in ipairs(BUILTIN) do
				if b.name == n then
					return b
				end
			end
		end
	end

	local list = lg:AddDropdown("cfg_list", {
		Text = "Config",
		NoConfig = true,
		Values = values(),
		Default = 1,
		Callback = function(sel)
			local b = builtinFor(sel)
			if desc then
				desc:SetText(b and b.desc or "Saved config.")
			end
		end,
	})
	desc = lg:AddLabel(BUILTIN[1].desc)

	lg:AddButton("Load selected", function()
		local sel = list.Value
		local b = builtinFor(sel)
		if b then
			applyFree(b)
			Library:Notify("Loaded config: " .. b.name, 3)
			return
		end
		local json = readSaved(sel)
		if json and Library:ImportConfig(json) then
			Library:Notify("Loaded config: " .. tostring(sel), 3)
		else
			Library:Notify("Could not load that config", 3)
		end
	end)
	lg:AddButton("Overwrite selected (saved only)", function()
		local sel = list.Value
		if builtinFor(sel) then
			Library:Notify("Free configs are read-only - use 'Save as new'", 3)
			return
		end
		writeSaved(sel, Library:ExportConfig())
		Library:Notify("Saved: " .. tostring(sel), 3)
	end)
	lg:AddButton("Delete selected (saved only)", function()
		local sel = list.Value
		if builtinFor(sel) then
			Library:Notify("Free configs can't be deleted", 3)
			return
		end
		mem[sel] = nil
		if fsOK() and type(delfile) == "function" then
			pcall(delfile, path(sel))
		end
		list:SetValues(values())
		list:Set(list.Values[1])
		Library:Notify("Deleted: " .. tostring(sel), 3)
	end)
	lg:AddButton("Refresh list", function()
		list:SetValues(values())
	end)

	local sg = tab:AddGroup("Save current settings", "Left")
	local nameBox = sg:AddTextbox("cfg_name", { Text = "Config name", Placeholder = "my config", NoConfig = true })
	sg:AddButton("Save as new", function()
		local name = clean(nameBox.Value)
		if name == "" then
			Library:Notify("Type a config name first", 3)
			return
		end
		writeSaved(name, Library:ExportConfig())
		list:SetValues(values())
		list:Set(name)
		Library:Notify("Saved config: " .. name, 3)
	end)
	sg:AddLabel(fsOK() and "Saved to your executor's workspace folder." or "No file access: configs last until you leave.")

	local rg = tab:AddGroup("Share & reset", "Right")
	local jsonBox = rg:AddTextbox("cfg_json", { Text = "Config JSON", Placeholder = "paste a config here", NoConfig = true })
	rg:AddButton("Export current (copy)", function()
		local json = Library:ExportConfig()
		jsonBox:Set(json)
		local clip = setclipboard or toclipboard
		if type(clip) == "function" and pcall(clip, json) then
			Library:Notify("Config copied to clipboard", 3)
		else
			Library:Notify("Config placed in the box above", 3)
		end
	end)
	rg:AddButton("Import from box", function()
		if Library:ImportConfig(jsonBox.Value) then
			Library:Notify("Config imported", 3)
		else
			Library:Notify("That isn't a valid config", 3)
		end
	end)
	rg:AddButton("Reset everything to default", function()
		Library:ApplyConfig(baseline, false)
		Library:Notify("Reset to defaults", 3)
	end)

	local ag = tab:AddGroup("Autoload", "Right")
	local AUTO = FOLDER .. "/autoload.txt"
	ag:AddButton("Autoload selected config", function()
		if not fsOK() then
			Library:Notify("Autoload needs file access (executor)", 3)
			return
		end
		pcall(function()
			if not isfolder(FOLDER) then
				makefolder(FOLDER)
			end
			writefile(AUTO, list.Value)
		end)
		Library:Notify("Autoload: " .. tostring(list.Value), 3)
	end)
	ag:AddButton("Clear autoload", function()
		if fsOK() and type(delfile) == "function" then
			pcall(delfile, AUTO)
		end
		Library:Notify("Autoload cleared", 3)
	end)
	ag:AddLabel("Autoload runs when the script starts.")

	-- run the autoload config (if any) once the UI is ready
	task.defer(function()
		if not fsOK() or type(isfile) ~= "function" then
			return
		end
		local ok, sel = pcall(function()
			return isfile(AUTO) and readfile(AUTO) or nil
		end)
		if ok and sel and sel ~= "" then
			local b = builtinFor(sel)
			if b then
				applyFree(b)
			else
				local json = readSaved(sel)
				if json then
					Library:ImportConfig(json)
				end
			end
			Library:Notify("Autoloaded config: " .. sel, 3)
		end
	end)
end

return Graphics

end

-------------------------------------------------------------------- Main
-- LocalScript (StarterPlayerScripts).
-- Put ModuleScripts named "SkeetUI" and "Graphics" next to it.
local Library = __require("SkeetUI")
local Graphics = __require("Graphics")

local Window = Library:CreateWindow({
	Title = "logicsense",
	Size = Vector2.new(790, 560),
	ToggleKey = Enum.KeyCode.RightShift,
})

-- STABILITY: every tab builder runs through pcall. Some games/executors lack a newer Instance
-- class (e.g. Terrain.Clouds) or override a service in a way one feature trips on; if a single
-- tab build errors, the rest of the menu still comes up instead of the whole script dying.
local function safeBuild(label, fn)
	local ok, err = pcall(fn)
	if not ok then
		warn("[logicsense] " .. label .. " failed to build: " .. tostring(err))
		task.defer(function()
			pcall(function()
				Library:Notify(label .. " tab failed to load - see console (F9)", 5)
			end)
		end)
	end
	return ok
end

-- adds the FPS / Textures / Shaders / Sky tabs
safeBuild("FPS/Shaders", function()
	Graphics:BuildTabs(Library, Window)
end)

-- adds the Visuals (character) / World (sky, lighting, clouds) / Effects (custom shaders) tabs
safeBuild("Visuals", function()
	Graphics:BuildVisuals(Library, Window)
end)

-- optional: register your own skybox (fill in your own image asset IDs)
-- Graphics:AddSkybox("My Sky", {
-- 	Faces = { Bk = "rbxassetid://0", Dn = "rbxassetid://0", Ft = "rbxassetid://0",
-- 	          Lf = "rbxassetid://0", Rt = "rbxassetid://0", Up = "rbxassetid://0" },
-- 	StarCount = 0,
-- 	Light = { ClockTime = 14 },
-- })

-- optional: register your own shader look
-- Graphics.Shaders:Add("My Look", {
-- 	Bloom = { Intensity = 0.4, Size = 28, Threshold = 1.4 },
-- 	CC = { Contrast = 0.15, Saturation = 0.3 },
-- })

safeBuild("Tools", function()
	Graphics:BuildTools(Library, Window)
end)

-- Configs tab (free configs, save / load / import / export / autoload). Must come after all other tabs.
safeBuild("Configs", function()
	Graphics:BuildConfigs(Library, Window)
end)

local Settings = Window:AddTab("Settings")
local Menu = Settings:AddGroup("Menu", "Left")
Menu:AddToggle("watermark", {
	Text = "Watermark", Default = true, NoConfig = true,
	Callback = function(on)
		Library:SetWatermark(on and "logicsense" or nil)
	end,
})
Menu:AddToggle("keylist", {
	Text = "Keybind list", Default = false, NoConfig = true,
	Callback = function(on)
		Library:SetKeybindList(on)
	end,
})
Menu:AddKeybind("menu_key", {
	Text = "Menu key", Default = "RightShift", Mode = "Always",
	OnBind = function(key)
		Window.ToggleKey = key or Enum.KeyCode.RightShift
		Library:Notify("Menu key: " .. Window.ToggleKey.Name, 2)
	end,
})
Menu:AddLabel("Click a keybind, then press any key. Esc clears.")
Menu:AddButton("Unload", function()
	Graphics:Destroy() -- reverts every graphics change
	Library:Unload()
	pcall(function()
		local e = (getgenv and getgenv()) or _G
		e.__logicsense_loaded = nil -- allows loading again
	end)
end)

local Info = Settings:AddGroup("About", "Right")
Info:AddLabel("logicsense - client-side visuals")
Info:AddLabel("Only changes what YOU see.")
Info:AddLabel("FPS depends on your PC: the booster")
Info:AddLabel("removes work, it can't add GPU power.")

Library:SetWatermark("logicsense")
Library:Notify("Loaded - press RightShift to toggle the menu", 4)
end

---------------------------------------------------------------- start
task.spawn(function()
	buildSplash()
	step("checking environment...", 0.15)
	task.wait(0.25)
	if not game:IsLoaded() then
		step("waiting for the game to load...", 0.3)
		game.Loaded:Wait()
	end
	Players.LocalPlayer:WaitForChild("PlayerGui")
	step("building menu...", 0.6)
	task.wait(0.1)
	local ok, err = pcall(__logicsense_main)
	if not ok then
		return fail("error: " .. tostring(err))
	end
	env.__logicsense_loaded = true
	env.__logicsense_loading = nil
	step("loaded", 1, ACCENT)
	closeSplash(0.7)
end)
