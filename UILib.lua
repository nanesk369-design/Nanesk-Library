local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")

local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")

local Lib = {}

local Theme = {
	Bg = Color3.fromRGB(10, 24, 28),
	Panel = Color3.fromRGB(15, 36, 40),
	Sidebar = Color3.fromRGB(8, 20, 24),
	Border = Color3.fromRGB(36, 128, 124),
	Accent = Color3.fromRGB(24, 212, 188),
	Text = Color3.fromRGB(232, 248, 246),
	Muted = Color3.fromRGB(130, 175, 172),
}

local function addCorner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = inst
	return c
end

local function addStroke(inst, color, thick)
	local s = Instance.new("UIStroke")
	s.Color = color or Theme.Border
	s.Thickness = thick or 1
	s.Transparency = 0.35
	s.Parent = inst
	return s
end

local function playRipple(btn, pos, color)
	btn.ClipsDescendants = true
	local relX = pos.X - btn.AbsolutePosition.X
	local relY = pos.Y - btn.AbsolutePosition.Y
	local circle = Instance.new("Frame")
	circle.AnchorPoint = Vector2.new(0.5, 0.5)
	circle.Position = UDim2.fromOffset(relX, relY)
	circle.Size = UDim2.fromOffset(0, 0)
	circle.BackgroundColor3 = color or Theme.Accent
	circle.BackgroundTransparency = 0.45
	circle.BorderSizePixel = 0
	circle.ZIndex = (btn.ZIndex or 1) + 2
	circle.Parent = btn
	addCorner(circle, 999)

	local maxDim = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) * 2.2
	TweenService:Create(circle, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(maxDim, maxDim),
		BackgroundTransparency = 1,
	}):Play()
	Debris:AddItem(circle, 0.38)
end

local function makeDraggable(handle, target)
	local dragging, dragStart, startPos = false, nil, nil
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
		end
	end)
	handle.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

function Lib:ShowLoader(opts)
	opts = opts or {}
	local badge = opts.Badge or "NK"
	local title = opts.Title or "Loading Hub..."
	local sub = opts.Sub or "Preparing modules..."
	local duration = opts.Duration or 1.4

	local old = PlayerGui:FindFirstChild("NaneskLoaderFX")
	if old then old:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "NaneskLoaderFX"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 2147483647
	gui.Parent = PlayerGui

	local center = Instance.new("Frame")
	center.AnchorPoint = Vector2.new(0.5, 0.5)
	center.Position = UDim2.fromScale(0.5, 0.46)
	center.Size = UDim2.fromOffset(220, 120)
	center.BackgroundTransparency = 1
	center.Parent = gui

	local logo = Instance.new("TextLabel")
	logo.Size = UDim2.new(1, 0, 0, 64)
	logo.BackgroundTransparency = 1
	logo.Font = Enum.Font.GothamBlack
	logo.TextSize = 54
	logo.TextColor3 = Color3.new(1, 1, 1)
	logo.Text = badge
	logo.TextTransparency = 1
	logo.Parent = center

	local lbl = Instance.new("TextLabel")
	lbl.Position = UDim2.fromOffset(0, 68)
	lbl.Size = UDim2.new(1, 0, 0, 24)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 15
	lbl.TextColor3 = Theme.Text
	lbl.Text = title
	lbl.TextTransparency = 1
	lbl.Parent = center

	local barBg = Instance.new("Frame")
	barBg.Position = UDim2.fromOffset(25, 98)
	barBg.Size = UDim2.new(1, -50, 0, 5)
	barBg.BackgroundColor3 = Color3.fromRGB(30, 55, 60)
	barBg.BorderSizePixel = 0
	barBg.Parent = center
	addCorner(barBg, 4)

	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.fromScale(0, 1)
	barFill.BackgroundColor3 = Theme.Accent
	barFill.BorderSizePixel = 0
	barFill.Parent = barBg
	addCorner(barFill, 4)

	-- Toast nhỏ góc dưới phải kiểu hình 3
	local toast = Instance.new("Frame")
	toast.AnchorPoint = Vector2.new(1, 1)
	toast.Position = UDim2.new(1, -18, 1, -18)
	toast.Size = UDim2.fromOffset(230, 58)
	toast.BackgroundColor3 = Theme.Bg
	toast.BackgroundTransparency = 0.12
	toast.Parent = gui
	addCorner(toast, 8)
	addStroke(toast, Theme.Accent, 1)

	local tTitle = Instance.new("TextLabel")
	tTitle.Position = UDim2.fromOffset(10, 6)
	tTitle.Size = UDim2.new(1, -20, 0, 20)
	tTitle.BackgroundTransparency = 1
	tTitle.TextXAlignment = Enum.TextXAlignment.Left
	tTitle.Font = Enum.Font.GothamBold
	tTitle.TextSize = 13
	tTitle.TextColor3 = Theme.Text
	tTitle.Text = badge .. " Loader"
	tTitle.Parent = toast

	local tSub = Instance.new("TextLabel")
	tSub.Position = UDim2.fromOffset(10, 28)
	tSub.Size = UDim2.new(1, -20, 0, 22)
	tSub.BackgroundTransparency = 1
	tSub.TextXAlignment = Enum.TextXAlignment.Left
	tSub.Font = Enum.Font.Gotham
	tSub.TextSize = 11
	tSub.TextColor3 = Theme.Muted
	tSub.Text = sub
	tSub.Parent = toast

	TweenService:Create(logo, TweenInfo.new(0.25), { TextTransparency = 0 }):Play()
	TweenService:Create(lbl, TweenInfo.new(0.25), { TextTransparency = 0 }):Play()
	TweenService:Create(barFill, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Size = UDim2.fromScale(1, 1) }):Play()

	task.delay(duration, function()
		if not gui.Parent then return end
		TweenService:Create(logo, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
		TweenService:Create(lbl, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
		TweenService:Create(barBg, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(barFill, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(toast, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
		task.wait(0.28)
		gui:Destroy()
	end)
end

function Lib:CreateWindow(title, opts)
	opts = opts or {}
	local accent = opts.Accent or Theme.Accent

	local old = PlayerGui:FindFirstChild("NaneskHubUI")
	if old then old:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "NaneskHubUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 2147483646
	gui.Parent = PlayerGui

	local toggleChip = Instance.new("TextButton")
	toggleChip.Size = UDim2.fromOffset(88, 34)
	toggleChip.Position = UDim2.new(0, 12, 0.2, 0)
	toggleChip.BackgroundColor3 = Theme.Panel
	toggleChip.TextColor3 = accent
	toggleChip.Font = Enum.Font.GothamBold
	toggleChip.TextSize = 12
	toggleChip.Text = opts.Badge or "MENU"
	toggleChip.Visible = false
	toggleChip.Parent = gui
	addCorner(toggleChip, 10)
	addStroke(toggleChip, accent, 1)
	makeDraggable(toggleChip, toggleChip)

	local main = Instance.new("Frame")
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.Position = UDim2.fromScale(0.5, 0.5)
	main.Size = UDim2.fromOffset(600, 360)
	main.BackgroundColor3 = Theme.Bg
	main.ClipsDescendants = true
	main.Parent = gui
	addCorner(main, 14)
	addStroke(main, Theme.Border, 1.2)

	-- Sidebar trái
	local side = Instance.new("Frame")
	side.Size = UDim2.new(0, 138, 1, 0)
	side.BackgroundColor3 = Theme.Sidebar
	side.Parent = main
	makeDraggable(side, main)

	local brand = Instance.new("TextLabel")
	brand.Position = UDim2.fromOffset(12, 14)
	brand.Size = UDim2.new(1, -24, 0, 26)
	brand.BackgroundTransparency = 1
	brand.TextXAlignment = Enum.TextXAlignment.Left
	brand.Font = Enum.Font.GothamBlack
	brand.TextSize = 14
	brand.TextColor3 = accent
	brand.Text = title or "Nanesk Hub"
	brand.Parent = side

	local navHolder = Instance.new("ScrollingFrame")
	navHolder.Position = UDim2.fromOffset(8, 48)
	navHolder.Size = UDim2.new(1, -16, 1, -96)
	navHolder.BackgroundTransparency = 1
	navHolder.ScrollBarThickness = 2
	navHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
	navHolder.CanvasSize = UDim2.fromScale(0, 0)
	navHolder.Parent = side

	local navLayout = Instance.new("UIListLayout")
	navLayout.Padding = UDim.new(0, 6)
	navLayout.Parent = navHolder

	local footer = Instance.new("TextLabel")
	footer.Position = UDim2.new(0, 12, 1, -40)
	footer.Size = UDim2.new(1, -24, 0, 30)
	footer.BackgroundTransparency = 1
	footer.TextXAlignment = Enum.TextXAlignment.Left
	footer.Font = Enum.Font.Code
	footer.TextSize = 10
	footer.TextColor3 = Theme.Muted
	footer.Text = opts.Footer or "nanesk369"
	footer.Parent = side

	-- Top bar bên phải (Search + Minimize + Close)
	local top = Instance.new("Frame")
	top.Position = UDim2.fromOffset(138, 0)
	top.Size = UDim2.new(1, -138, 0, 44)
	top.BackgroundColor3 = Theme.Panel
	top.Parent = main
	makeDraggable(top, main)

	local searchBox = Instance.new("TextBox")
	searchBox.Position = UDim2.fromOffset(12, 9)
	searchBox.Size = UDim2.new(1, -96, 0, 26)
	searchBox.BackgroundColor3 = Theme.Sidebar
	searchBox.TextColor3 = Theme.Text
	searchBox.PlaceholderText = "Search..."
	searchBox.PlaceholderColor3 = Theme.Muted
	searchBox.Font = Enum.Font.Gotham
	searchBox.TextSize = 12
	searchBox.ClearTextOnFocus = false
	searchBox.Parent = top
	addCorner(searchBox, 6)

	local minBtn = Instance.new("TextButton")
	minBtn.Position = UDim2.new(1, -74, 0, 9)
	minBtn.Size = UDim2.fromOffset(28, 26)
	minBtn.BackgroundColor3 = Theme.Sidebar
	minBtn.TextColor3 = Theme.Text
	minBtn.Text = "-"
	minBtn.Parent = top
	addCorner(minBtn, 6)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Position = UDim2.new(1, -40, 0, 9)
	closeBtn.Size = UDim2.fromOffset(28, 26)
	closeBtn.BackgroundColor3 = Color3.fromRGB(165, 52, 58)
	closeBtn.TextColor3 = Color3.new(1, 1, 1)
	closeBtn.Text = "X"
	closeBtn.Parent = top
	addCorner(closeBtn, 6)

	local pages, navBtns, firstTab = {}, {}, nil
	local allRows = {}

	local function switchTab(name)
		for k, p in pairs(pages) do p.Visible = (k == name) end
		for k, b in pairs(navBtns) do
			local active = (k == name)
			b.BackgroundColor3 = active and Theme.Panel or Color3.fromRGB(0, 0, 0)
			b.BackgroundTransparency = active and 0 or 1
			b.TextColor3 = active and accent or Theme.Muted
		end
	end

	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		local q = string.lower(searchBox.Text)
		for _, item in ipairs(allRows) do
			if q == "" then
				item.Frame.Visible = true
			else
				item.Frame.Visible = string.find(string.lower(item.Label), q, 1, true) ~= nil
			end
		end
	end)

	minBtn.MouseButton1Click:Connect(function()
		main.Visible = false
		toggleChip.Visible = true
	end)
	toggleChip.MouseButton1Click:Connect(function()
		main.Visible = true
		toggleChip.Visible = false
	end)
	closeBtn.MouseButton1Click:Connect(function()
		gui:Destroy()
	end)

	local win = {}

	function win:AddTab(name)
		local page = Instance.new("ScrollingFrame")
		page.Position = UDim2.fromOffset(148, 52)
		page.Size = UDim2.new(1, -156, 1, -60)
		page.BackgroundTransparency = 1
		page.ScrollBarThickness = 4
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.CanvasSize = UDim2.fromScale(0, 0)
		page.Visible = false
		page.Parent = main

		-- Lưới 2 cột giống card hình 4
		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.new(0.49, 0, 0, 44)
		grid.CellPadding = UDim2.fromOffset(8, 8)
		grid.Parent = page

		local navBtn = Instance.new("TextButton")
		navBtn.Size = UDim2.new(1, 0, 0, 34)
		navBtn.BackgroundTransparency = 1
		navBtn.TextXAlignment = Enum.TextXAlignment.Left
		navBtn.Font = Enum.Font.GothamBold
		navBtn.TextSize = 12
		navBtn.Text = "  " .. name
		navBtn.Parent = navHolder
		addCorner(navBtn, 8)
		navBtn.MouseButton1Click:Connect(function() switchTab(name) end)

		pages[name], navBtns[name] = page, navBtn
		if not firstTab then firstTab = name; switchTab(name) end

		local tab = {}

		function tab:AddToggle(text, default, cb)
			local card = Instance.new("Frame")
			card.BackgroundColor3 = Theme.Panel
			card.Parent = page
			addCorner(card, 8)
			addStroke(card, Theme.Border, 0.8)

			local lbl = Instance.new("TextLabel")
			lbl.Position = UDim2.fromOffset(10, 0)
			lbl.Size = UDim2.new(1, -66, 1, 0)
			lbl.BackgroundTransparency = 1
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextWrapped = true
			lbl.Font = Enum.Font.GothamMedium
			lbl.TextSize = 12
			lbl.TextColor3 = Theme.Text
			lbl.Text = text
			lbl.Parent = card

			local active = default == true
			local pill = Instance.new("TextButton")
			pill.AnchorPoint = Vector2.new(1, 0.5)
			pill.Position = UDim2.new(1, -10, 0.5, 0)
			pill.Size = UDim2.fromOffset(42, 22)
			pill.Text = ""
			pill.BackgroundColor3 = active and accent or Color3.fromRGB(58, 78, 82)
			pill.Parent = card
			addCorner(pill, 999)

			local knob = Instance.new("Frame")
			knob.Position = active and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)
			knob.Size = UDim2.fromOffset(18, 18)
			knob.BackgroundColor3 = Color3.new(1, 1, 1)
			knob.Parent = pill
			addCorner(knob, 999)

			pill.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					playRipple(pill, input.Position, Color3.new(1, 1, 1))
				end
			end)
			pill.MouseButton1Click:Connect(function()
				active = not active
				TweenService:Create(pill, TweenInfo.new(0.14), { BackgroundColor3 = active and accent or Color3.fromRGB(58, 78, 82) }):Play()
				TweenService:Create(knob, TweenInfo.new(0.14), { Position = active and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2) }):Play()
				if cb then task.spawn(cb, active) end
			end)

			table.insert(allRows, { Frame = card, Label = text })
		end

		function tab:AddButton(text, cb)
			local btn = Instance.new("TextButton")
			btn.BackgroundColor3 = Theme.Panel
			btn.TextColor3 = Theme.Text
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 12
			btn.Text = text
			btn.Parent = page
			addCorner(btn, 8)
			addStroke(btn, Theme.Border, 0.8)

			btn.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					playRipple(btn, input.Position, accent)
				end
			end)
			btn.MouseButton1Click:Connect(function()
				if cb then task.spawn(cb) end
			end)

			table.insert(allRows, { Frame = btn, Label = text })
		end

		function tab:AddSlider(text, minVal, maxVal, defaultVal, cb)
			local card = Instance.new("Frame")
			card.BackgroundColor3 = Theme.Panel
			card.Parent = page
			addCorner(card, 8)
			addStroke(card, Theme.Border, 0.8)

			local lbl = Instance.new("TextLabel")
			lbl.Position = UDim2.fromOffset(10, 4)
			lbl.Size = UDim2.new(1, -20, 0, 18)
			lbl.BackgroundTransparency = 1
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Font = Enum.Font.GothamMedium
			lbl.TextSize = 11
			lbl.TextColor3 = Theme.Text
			lbl.Text = text .. ": " .. tostring(defaultVal)
			lbl.Parent = card

			local track = Instance.new("Frame")
			track.Position = UDim2.fromOffset(10, 28)
			track.Size = UDim2.new(1, -20, 0, 6)
			track.BackgroundColor3 = Theme.Sidebar
			track.Parent = card
			addCorner(track, 4)

			local ratio = math.clamp((defaultVal - minVal) / math.max(maxVal - minVal, 1), 0, 1)
			local fill = Instance.new("Frame")
			fill.Size = UDim2.fromScale(ratio, 1)
			fill.BackgroundColor3 = accent
			fill.Parent = track
			addCorner(fill, 4)

			local dragging = false
			local function setFromX(x)
				local r = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
				local val = math.floor(minVal + (maxVal - minVal) * r + 0.5)
				fill.Size = UDim2.fromScale(r, 1)
				lbl.Text = text .. ": " .. tostring(val)
				if cb then task.spawn(cb, val) end
			end

			track.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					setFromX(input.Position.X)
				end
			end)
			UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = false
				end
			end)
			UserInputService.InputChanged:Connect(function(input)
				if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					setFromX(input.Position.X)
				end
			end)

			table.insert(allRows, { Frame = card, Label = text })
		end

		function tab:AddLabel(text)
			local l = Instance.new("TextLabel")
			l.BackgroundColor3 = Theme.Sidebar
			l.TextColor3 = accent
			l.Font = Enum.Font.Code
			l.TextSize = 11
			l.TextWrapped = true
			l.Text = text
			l.Parent = page
			addCorner(l, 8)
			table.insert(allRows, { Frame = l, Label = text })
			return { Set = function(_, v) l.Text = tostring(v) end }
		end

		return tab
	end

	return win
end

return Lib

