-- LotusLib: core UI library (blank, reusable across multiple scripts)
-- Usage:
--   local Library = loadstring(game:HttpGet("RAW_URL_OF_LotusLib.lua"))()
--   local Window = Library:Window({ Id = "MyScript", Title = "Lotus Hub", Subtitle = "My Mode", Key = Enum.KeyCode.LeftControl })
local Library = (function()
	local function fn(arg)
		return game:GetService(arg)
	end

	local UserInputService = fn("UserInputService")
	local TweenService = fn("TweenService")
	local HttpService = fn("HttpService")
	local RunService = fn("RunService")
	local localPlayer = fn("Players").LocalPlayer
	local color = Color3.fromRGB
	local udim2 = UDim2.new
	local udim = UDim.new
	local vector2 = Vector2.new

	-- Figtree, NullUI's typeface. The files are cached in NullUI/Assets so both libraries
	-- share one download; Builder Sans stands in when the executor can't load custom fonts.
	local function loadFigtree()
		local customAsset = getcustomasset or getsynasset

		if not (customAsset and writefile and isfile and readfile and makefolder and isfolder) then
			return nil
		end

		local folder = "NullUI/Assets"
		local base = "https://raw.githubusercontent.com/Skinny-yz/NullUI-Assets/main/fonts/"

		local function fetch(file)
			local path = folder .. "/" .. file

			local function looksLikeFont(data)
				local sig = type(data) == "string" and #data >= 4096 and data:sub(1, 4)
				return sig == "\0\1\0\0" or sig == "OTTO" or sig == "true" or sig == "wOFF" or sig == "wOF2"
			end

			local ok, data = pcall(readfile, path)

			if isfile(path) and ok and looksLikeFont(data) then
				return path
			end

			local got, body = pcall(game.HttpGet, game, base .. file)

			if got and looksLikeFont(body) and pcall(writefile, path, body) then
				return path
			end

			return nil
		end

		local ok, faces = pcall(function()
			for _, dir in ipairs({"NullUI", folder}) do
				if not isfolder(dir) then
					makefolder(dir)
				end
			end

			local semi = fetch("Figtree-SemiBold.ttf")

			if not semi then
				return nil
			end

			local regular = fetch("Figtree-Medium.ttf") or semi
			local familyPath = folder .. "/Figtree.font"

			writefile(familyPath, HttpService:JSONEncode({
				name = "Figtree",
				faces = {
					{name = "Regular", weight = 400, style = "normal", assetId = customAsset(regular)},
					{name = "SemiBold", weight = 600, style = "normal", assetId = customAsset(semi)},
				},
			}))

			return customAsset(familyPath)
		end)

		return ok and faces or nil
	end

	local figtree = loadFigtree()
	local family = figtree or "rbxasset://fonts/families/BuilderSans.json"
	local font = Font.new(family, Enum.FontWeight.SemiBold)
	local font2 = Font.new(family, figtree and Enum.FontWeight.SemiBold or Enum.FontWeight.Bold)
	local font3 = Font.new(family, figtree and Enum.FontWeight.SemiBold or Enum.FontWeight.ExtraBold)
	local font4 = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.SemiBold)
	local font5 = Font.new("rbxassetid://12187365977", Enum.FontWeight.Bold)

	local tbl = {
		tx = color(240, 240, 242),
		dk = color(42, 18, 0),
		mint = color(110, 255, 182),
		red = color(255, 110, 110),
		pink = color(255, 158, 207),
		vio = color(199, 166, 255),
		gold = color(255, 210, 122),
		wh = color(255, 255, 255),
		dc = color(88, 101, 242),
		gv = color(184, 255, 156),
	}

	-- NullUI's palette: the shell stays neutral and only the accent carries colour.
	-- Each theme is {name, surface, background, accent, accent2, textOnAccent}.
	local bases = {
		Dark = {color(24, 24, 24), color(16, 16, 16)},
		Darker = {color(15, 15, 17), color(8, 8, 9)},
		Slate = {color(26, 29, 36), color(18, 20, 25)},
	}

	local function preset(name, base, accent)
		local light = accent.R * 0.299 + accent.G * 0.587 + accent.B * 0.114 > 0.6
		return {name, bases[base][1], bases[base][2], accent, accent:Lerp(color(255, 255, 255), 0.3), light and color(12, 14, 18) or color(255, 255, 254)}
	end

	local tbl2 = {
		preset("Aqua", "Darker", color(0, 255, 255)),
		preset("Sky", "Darker", color(88, 166, 255)),
		preset("Ocean", "Slate", color(64, 200, 224)),
		preset("Indigo", "Darker", color(120, 130, 255)),
		preset("Amethyst", "Darker", color(176, 128, 255)),
		preset("Rose", "Darker", color(255, 118, 160)),
		preset("Crimson", "Darker", color(255, 92, 92)),
		preset("Ember", "Dark", color(255, 122, 66)),
		preset("Gold", "Dark", color(240, 205, 96)),
		preset("Emerald", "Darker", color(72, 217, 150)),
		preset("Mint", "Slate", color(128, 240, 200)),
		-- Not pure white: the theme switch remaps colours by value, and white is reserved.
		preset("Mono", "Dark", color(245, 246, 250)),
	}

	-- Every colour the theme drives, worked out from one preset.
	local function themeColors(p)
		return {
			w1 = p[2],
			w2 = p[3],
			a1 = p[4],
			a2 = p[5],
			sky = p[4]:Lerp(tbl.wh, 0.2),
			g1 = p[5]:Lerp(tbl.wh, 0.35),
			g2 = p[4],
			val = p[5]:Lerp(tbl.wh, 0.7),
			pn = p[2]:Lerp(p[3], 0.55),
			bg = p[2]:Lerp(p[3], 0.75),
			on = p[6] or color(255, 255, 254),
		}
	end

	for k, v8 in next, themeColors(tbl2[1]) do
		tbl[k] = v8
	end

	local tbl3 = {tbl.gold, tbl.mint, tbl.sky, tbl.pink, tbl.vio}

	local tbl4 = {
		LeftShift = "LShift",
		RightShift = "RShift",
		LeftControl = "LCtrl",
		RightControl = "RCtrl",
		LeftAlt = "LAlt",
		RightAlt = "RAlt",
	}

	local v = udim2(1, 0, 1, 0)
	local v2 = udim2(0.5, 0, 0.5, 0)
	local v3 = vector2(0.5, 0.5)
	local v4 = vector2(1, 0.5)
	local center = Enum.TextXAlignment.Center
	local center2 = Enum.HorizontalAlignment.Center
	local horizontal = Enum.FillDirection.Horizontal
	local y = Enum.AutomaticSize.Y
	local x = Enum.AutomaticSize.X
	local atEnd = Enum.TextTruncate.AtEnd
	local center3 = Enum.VerticalAlignment.Center
	local v5 = udim2(1, 0, 0, 0)
	local v6 = udim2(1, 0, 0.5, 0)
	local v7 = vector2(1, 0)
	local quint = Enum.EasingStyle.Quint
	local back = Enum.EasingStyle.Back
	local n = 38
	local n2 = 54

	local function fn2(arg, arg2)
		return udim2(0, arg, 0, arg2)
	end

	local tbl5 = {}

	for i, v8 in ipairs({
		"home",
		"zap",
		"egg",
		"farm",
		"leaf",
		"eye",
		"user",
		"settings",
		"search",
		"minus",
		"x",
		"shield",
		"target",
		"crosshair",
		"key",
		"palette",
		"folder",
		"star",
		"check",
		"down",
		"gauge",
		"wind",
		"ghost",
		"clock",
		"coins",
		"pin",
		"info",
		"warn",
		"ok",
		"sliders",
		"grid",
		"server",
		"flame",
		"swords",
		"trash",
		"save",
		"copy",
		"plus",
		"refresh",
		"crown",
		"gem",
		"hand",
		"wand",
		"sparkles",
		"discord",
	}) do
		tbl5[v8] = i - 1
	end

	local str = "tienkhanh1/venyx-assets@main/venyx-icons3.png"
	local png

	local function fn3(arg, arg2)
		local v8 = getcustomasset
		local v9, ok, result

		if v8 then
			v9 = v8

			if writefile then
				ok, result = pcall(function()
					if not (isfile and isfile(arg)) then
						pcall(makefolder, "Lotus")

						for _, v10 in ipairs(arg2) do
							local ok2, result2 = pcall(function()
								if v10:sub(1, 5) ~= "data:" then
									return game:HttpGet(v10)
								end
								local base64decode

								if crypt then
									base64decode = crypt.base64decode

									if not base64decode then
										if crypt.base64 then
											base64decode = crypt.base64.decode or base64_decode
										else
											base64decode = base64_decode
											return base64decode(v10:sub(6))
										end
									end
								else
									base64decode = base64_decode
									return base64decode(v10:sub(6))
								end

								return base64decode(v10:sub(6))
							end)

							if ok2 and result2:sub(2, 4) == "PNG" then
								writefile(arg, result2)
								break
							end
						end
					end

					return v9(arg)
				end)

				if ok and result then
					return result
				end
				return nil
			end
		else
			v9 = getsynasset

			if v9 then
				if writefile then
					ok, result = pcall(function()
						if not (isfile and isfile(arg)) then
							pcall(makefolder, "Lotus")

							for _, v10 in ipairs(arg2) do
								local ok2, result2 = pcall(function()
									if v10:sub(1, 5) ~= "data:" then
										return game:HttpGet(v10)
									end
									local base64decode

									if crypt then
										base64decode = crypt.base64decode

										if not base64decode then
											if crypt.base64 then
												base64decode = crypt.base64.decode or base64_decode
											else
												base64decode = base64_decode
												return base64decode(v10:sub(6))
											end
										end
									else
										base64decode = base64_decode
										return base64decode(v10:sub(6))
									end

									return base64decode(v10:sub(6))
								end)

								if ok2 and result2:sub(2, 4) == "PNG" then
									writefile(arg, result2)
									break
								end
							end
						end

						return v9(arg)
					end)

					if ok and result then
						return result
					end
					return nil
				end
			end
		end

		return nil
	end

	local function fn4()
		if png == nil then
			png = fn3("Lotus/icons3.png", {
				"https://raw.githubusercontent.com/" .. str:gsub("@", "/"),
				"https://cdn.jsdelivr.net/gh/tienkhanh1/venyx-assets@main/venyx-icons3.png",
			}) or false
		end

		return png
	end

	local tbl6 = {Opt = {}, Keys = {}, Alias = {}, th = tbl2[1][1]}
	local state = {AutoLoad = true, AutoSave = true, Active = "Default", Theme = "Aqua", Cfg = 2, Look = 0}
	tbl6.State = state
	local tbl7 = {}

	local function fn5(arg, arg2)
		tbl7[#tbl7 + 1] = arg:Connect(arg2)
	end

	local function fn6()
		local tbl8 = {}

		for i = 1, 10 do
			tbl8[i] = string.char(math.random(97, 122))
		end

		return table.concat(tbl8)
	end

	local function fn7(arg, arg2)
		local instance = Instance.new(arg)
		instance.Name = fn6()
		local parent = arg2.Parent
		arg2.Parent = nil

		for k, v8 in next, arg2 do
			if type(k) == "number" then
				v8.Parent = instance
			else
				instance[k] = v8
			end
		end

		instance.Parent = parent
		return instance
	end

	local tbl8 = {BackgroundTransparency = 1, BorderSizePixel = 0, BackgroundColor3 = tbl.wh}

	local function fn8(arg, arg2, arg3)
		local function fn9(arg4)
			for _, v8 in ipairs({arg2, tbl8}) do
				for k, v9 in next, v8 do
					if arg4[k] == nil then
						arg4[k] = v9
					end
				end
			end

			if arg3 and arg4.TextSize then
				arg4.TextSize = math.floor(arg4.TextSize + 0.5)
			end

			local textSize = arg4.TextTruncate == atEnd and not arg4.AutomaticSize and arg4.TextSize

			if textSize then
				arg4.TextTruncate = nil
			end

			local v8 = fn7(arg, arg4)

			if textSize then
				local function fn10()
					if v8.AbsoluteSize.X < 2 then
						return
					elseif v8:GetAttribute("nofit") then
						return
					elseif v8.TextSize == textSize and v8.TextBounds.X <= v8.AbsoluteSize.X then
						return
					end

					v8.TextSize = textSize
					local attribute = v8:GetAttribute("alt")
					if attribute and v8.Text ~= attribute and v8.TextBounds.X > v8.AbsoluteSize.X then
						v8.Text = attribute
						return
					end

					while true do
						if not (v8.TextBounds.X > v8.AbsoluteSize.X and v8.TextSize > 8) then
							break
						end
						v8.TextSize = v8.TextSize - 1
					end
				end

				v8:GetPropertyChangedSignal("Text"):Connect(fn10)
				v8:GetPropertyChangedSignal("AbsoluteSize"):Connect(fn10)
			end

			return v8
		end

		return fn9
	end

	local tbl9 = {FontFace = font, TextColor3 = tbl.tx, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left}
	local Frame = fn8("Frame", {})
	local Frame2 = fn8("Frame", {BackgroundTransparency = 0})
	local TextButton = fn8("TextButton", {Text = "", AutoButtonColor = false}, true)
	local TextLabel = fn8("TextLabel", tbl9, true)

	local TextBox = fn8("TextBox", {
		Text = "",
		PlaceholderColor3 = color(178, 180, 188),
		ClearTextOnFocus = false,
		FontFace = font,
		TextColor3 = tbl.tx,
		TextSize = 13,
		TextXAlignment = tbl9.TextXAlignment,
	}, true)

	local ScrollingFrame = fn8("ScrollingFrame", {
		ScrollBarThickness = 2,
		ScrollBarImageTransparency = 0.6,
		CanvasSize = udim2(),
		AutomaticCanvasSize = y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	})

	local ImageLabel = fn8("ImageLabel", {})

	local function fn9(arg)
		local v8 = tbl5[arg.Image]

		if v8 then
			local v9 = fn4()
			arg.Image = v9 or ""

			if v9 then
				arg.ImageRectOffset = vector2(v8 % 8 * 64, v8 // 8 * 64)
				arg.ImageRectSize = vector2(64, 64)
			end
		end

		return ImageLabel(arg)
	end

	local function fn10(image, arg, imageColor3, imageTransparency)
		return fn9({
			AnchorPoint = v3,
			Position = v2,
			Size = fn2(arg, arg),
			Image = image,
			ImageColor3 = imageColor3,
			ImageTransparency = imageTransparency,
		})
	end

	local function fn11(arg)
		return "rbxthumb://type=AvatarHeadShot&id=" .. localPlayer.UserId .. "&w=" .. arg .. "&h=" .. arg
	end

	local function fn12(arg)
		return fn7("UICorner", {CornerRadius = arg and udim(0, arg) or udim(1, 0)})
	end

	local function fn13(transparency, color2)
		return fn7("UIStroke", {Transparency = transparency, Color = color2 or tbl.wh, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
	end

	local function fn14(arg, arg2, rotation)
		return fn7("UIGradient", {Color = ColorSequence.new(arg, arg2), Rotation = rotation or 0})
	end

	local function fn15(rotation, ...)
		local tbl10 = {}

		for i, v8 in ipairs({...}) do
			tbl10[i] = NumberSequenceKeypoint.new(v8[1], v8[2])
		end

		return fn7("UIGradient", {Rotation = rotation, Transparency = NumberSequence.new(tbl10)})
	end

	local function fn16(arg, arg2, arg3, arg4)
		return fn7("UIPadding", {
			PaddingTop = udim(0, arg),
			PaddingRight = udim(0, arg2 or arg),
			PaddingBottom = udim(0, arg3 or arg),
			PaddingLeft = udim(0, arg4 or arg2 or arg),
		})
	end

	local function fn17(arg, horizontalAlignment, verticalAlignment, fillDirection)
		return fn7("UIListLayout", {
			Padding = udim(0, arg or 0),
			HorizontalAlignment = horizontalAlignment,
			VerticalAlignment = verticalAlignment,
			FillDirection = fillDirection,
			SortOrder = Enum.SortOrder.LayoutOrder,
		})
	end

	local function fn18(parent, position, size)
		return Frame({Parent = parent, Position = position, Size = size, BackgroundTransparency = 0.9})
	end

	local function fn19(arg, arg2, arg3, arg4, arg5, arg6)
		local n3 = arg3 or 0.25
		local v8 = arg4 or quint
		local out = arg5 or Enum.EasingDirection.Out
		local tween = TweenService:Create(arg, TweenInfo.new(n3, v8, out, 0, false, arg6 or 0), arg2)
		tween:Play()
		return tween
	end

	local function fn20(arg, backgroundTransparency, backgroundTransparency2)
		fn5(arg.MouseEnter, function()
			fn19(arg, {BackgroundTransparency = backgroundTransparency}, 0.15)
		end)

		fn5(arg.MouseLeave, function()
			fn19(arg, {BackgroundTransparency = backgroundTransparency2 or 1}, 0.25)
		end)
	end

	local function fn21(arg, arg2, arg3)
		local function fn22()
			if not arg3() then
				arg2.Visible = false
			end
		end

		arg.Completed:Connect(fn22)
	end

	local function fn22(arg, ...)
		if arg then
			pcall(arg, ...)
		end
	end

	local function fn23(arg)
		return arg.UserInputType == Enum.UserInputType.MouseButton1 or arg.UserInputType == Enum.UserInputType.Touch
	end

	local tbl10 = {p = Vector3.zero, t = 0, m = 0}

	fn5(UserInputService.InputBegan, function(arg)
		if fn23(arg) then
			tbl10.p, tbl10.t = arg.Position, os.clock()
			tbl10.m = 0
			tbl10.s = false
		end
	end)

	fn5(UserInputService.InputChanged, function(arg)
		if arg.UserInputType == Enum.UserInputType.Touch or arg.UserInputType == Enum.UserInputType.MouseMovement then
			tbl10.m = math.max(tbl10.m, (arg.Position - tbl10.p).Magnitude)
		end
	end)

	local function fn24()
		return tbl10.m < 14 and os.clock() - tbl10.t < 0.45 and not tbl10.s
	end

	local function fn25(arg, arg2)
		fn5(arg.Activated, function(...)
			if fn24() then
				arg2(...)
			end
		end)
	end

	local function fn26(arg)
		local str2 = tostring(arg)
		local match, v8 = str2:match("^(%-?%d+)(.*)$")
		if not match then
			return str2
		end
		return match:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^(%-?),", "%1") .. v8
	end

	local function fn27(parent, scale, arg, arg2)
		local anchorPoint = parent.AnchorPoint
		local position = parent.Position
		local size = parent.Size

		if not parent.Parent:FindFirstChildWhichIsA("UIGridStyleLayout") then
			parent.AnchorPoint = v3
			parent.Position = position + udim2((0.5 - anchorPoint.X) * size.X.Scale, (0.5 - anchorPoint.X) * size.X.Offset, (0.5 - anchorPoint.Y) * size.Y.Scale, (0.5 - anchorPoint.Y) * size.Y.Offset)
		end

		local UIScale = fn7("UIScale", {Parent = parent})
		arg = arg or parent

		fn5(arg.InputBegan, function(arg3)
			if not fn23(arg3) then
				return
			end
			fn19(UIScale, {Scale = scale or 0.96}, 0.12)

			if arg2 then
				arg2(true)
			end
		end)

		fn5(arg.InputEnded, function(arg3)
			if not fn23(arg3) then
				return
			end
			fn19(UIScale, {Scale = 1}, 0.4, back)

			if arg2 then
				arg2(false)
			end
		end)
	end

	local function fn28(p, a)
		return {p = p, v = vector2(), t = p, a = a}
	end

	local function fn29(arg, arg2)
		if (arg.t - arg.p).Magnitude < 0.03 and arg.v.Magnitude < 0.03 then
			return
		end
		arg2 = math.min(arg2, 0.05)
		local v8 = math.ceil(arg2 * 240)
		local n3 = arg2 / v8

		for i = 1, v8 do
			arg.v = arg.v + ((arg.t - arg.p) * 230 - arg.v * 29) * n3
			arg.p = arg.p + arg.v * n3
		end

		arg.a(arg.p)
	end

	local function fn30(arg, arg2, arg3)
		local v8, v9, v10, flag

		local function fn31()
			return v8.UserInputType == Enum.UserInputType.Touch
		end

		fn5(arg.InputBegan, function(arg4)
			if not v8 and fn23(arg4) then
				local v11 = vector2(arg4.Position.X, arg4.Position.Y)
				local t = arg2.t
				v8 = arg4
				v9 = v11
				v10 = t
				flag = false
			end
		end)

		fn5(UserInputService.InputChanged, function(arg4)
			if not v8 then
				return
			end

			if fn31() and arg4 ~= v8 then
				return
			elseif not fn31() and arg4.UserInputType ~= Enum.UserInputType.MouseMovement then
				return
			end

			local n3 = vector2(arg4.Position.X, arg4.Position.Y) - v9
			flag = flag or n3.Magnitude > 5

			if flag then
				arg2.t = arg3(v10 + n3)
			end
		end)

		fn5(UserInputService.InputEnded, function(arg4)
			if v8 then
				if arg4 == v8 then
					v8 = nil
				elseif not fn31() and arg4.UserInputType == Enum.UserInputType.MouseButton1 then
					v8 = nil
				end
			end
		end)

		local function fn32()
			return flag
		end

		return fn32
	end

	local function fn32(parent, arg5)
		arg5.Parent = parent
		arg5.Image = "rbxassetid://96365955041994"
		fn9(arg5)
	end

	local function fn33(parent, arg, arg2)
		local v8 = Frame({
			Parent = parent,
			AnchorPoint = v4,
			Position = v6,
			Size = fn2(arg, arg2),
			BackgroundTransparency = 0.84,
			fn12(),
		})

		local v9 = Frame({Parent = v8, Size = v, fn12(), fn14(tbl.a1, tbl.a2)})

		local v10 = Frame2({
			Parent = v8,
			AnchorPoint = vector2(0, 0.5),
			Position = udim2(0, 3, 0.5, 0),
			Size = fn2(arg2 - 6, arg2 - 6),
			ZIndex = 2,
			(fn12()),
		})

		local function fn34(arg3, arg4)
			local backgroundTransparency = arg3 and 0 or 1
			local v11 = udim2(0, arg3 and arg - arg2 + 3 or 3, 0.5, 0)

			if arg4 then
				v9.BackgroundTransparency = backgroundTransparency
				v10.Position = v11
				return
			end

			fn19(v9, {BackgroundTransparency = backgroundTransparency}, 0.26)
			fn19(v10, {Position = v11}, 0.26)
		end

		return fn34
	end

	local function fn34(arg, arg2, transparency, transparency2, arg3)
		fn5(arg.Focused, function()
			fn19(arg2, {Transparency = transparency, Color = tbl.a1}, 0.2)
		end)

		fn5(arg.FocusLost, function()
			fn19(arg2, {Transparency = transparency2, Color = tbl.wh}, 0.25)

			if arg3 then
				arg3()
			end
		end)
	end

	local function fn35(arg, placeholderText)
		local v8 = fn13(0.86)
		arg.BackgroundTransparency = arg.BackgroundTransparency or 0.92
		arg[1] = fn12(9)
		arg[2] = v8
		arg[3] = fn9({Position = udim2(0, 10, 0.5, -9), Size = fn2(18, 18), Image = "search", ImageTransparency = 0.3})
		arg.ClipsDescendants = true

		local v9 = TextBox({
			Parent = Frame(arg),
			Position = fn2(35, 0),
			Size = udim2(1, -43, 1, 0),
			PlaceholderText = placeholderText,
			TextSize = 14,
			ClipsDescendants = true,
		})

		fn34(v9, v8, 0.55, 0.86)
		return v9
	end

	local tbl12 = {ok = tbl.mint, warn = tbl.gold, err = tbl.red}
	local tbl13 = {ok = "ok", err = "x", warn = "warn"}

	local function fn36(arg)
		return tbl12[arg] or tbl.sky, tbl13[arg] or "info"
	end

	local function fn37(arg)
		for _, child in ipairs(arg:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
	end

	local function fn39(parent, text, arg, arg2, arg3)
		local v8

		local tbl14 = {
			Parent = parent,
			Position = udim2(arg / arg2, arg * 8 / arg2, 0, 0),
			Size = udim2(1 / arg2, 8 / arg2 - 8, 1, 0),
			BackgroundTransparency = arg3 and 0 or 0.92,
		}

		parent, v8 = fn12(13), arg3 and fn14(tbl.a1, tbl.a2, 90)
		arg, arg2 = v8 or fn13(0.84), arg3 and fn13(0.55, tbl.a1:Lerp(tbl.wh, 0.5))

		tbl14[1], tbl14[2], tbl14[3], tbl14[4] = parent, arg, arg2 or nil, TextLabel({
			Size = v,
			Text = text,
			FontFace = font2,
			TextSize = 16,
			TextColor3 = arg3 and tbl.on or tbl.wh,
			TextXAlignment = center,
		})

		local v9 = TextButton(tbl14)
		fn27(v9)
		return v9
	end

	local index = {}
	index.__index = index

	local function fn40(arg)
		if arg.bq then
			return
		elseif arg.done == #arg.list then
			return
		end

		arg.bq = true

		task.defer(function()
			arg.bq = false

			for i, v9 in ipairs(arg.list) do
				local target = v9.side == 4 and arg.cols[4] or arg.cols[1]
				if not target or not target.Parent or not v9.card then
					continue
				end
				v9.card.LayoutOrder = i

				if v9.card.Parent ~= target then
					pcall(function()
						v9.card.Parent = target
					end)
				end
			end

			arg.done = #arg.list
		end)
	end

	local function fn41(arg)
		if not pcall(function()
			arg.Parent = gethui()
		end) then
			arg.Parent = fn("CoreGui")
		end
	end

	-- Acrylic blur behind the window, the way NullUI (and Fluent) do it: a near-invisible
	-- glass part right in front of the camera, under the window, blurred by a DOF that
	-- only touches things closer than the world.
	local acrylic = {list = {}, on = false}

	local function acrylicRefresh()
		local active = false

		for _, glass in ipairs(acrylic.list) do
			active = active or glass.vis
		end

		if active and not (acrylic.dof and acrylic.dof.Parent) then
			acrylic.dof = fn7("DepthOfFieldEffect", {
				Parent = fn("Lighting"),
				FarIntensity = 0,
				FocusDistance = 0.05,
				InFocusRadius = 0.1,
				NearIntensity = 1,
			})
		end

		if acrylic.dof then
			acrylic.dof.Enabled = active
		end
	end

	local function acrylicFor(gui)
		local part = fn7("Part", {
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			CastShadow = false,
			Material = Enum.Material.Glass,
			Color = color(0, 0, 0),
			Transparency = 1,
			Size = Vector3.new(1, 1, 0.001),
		})

		local mesh = fn7("SpecialMesh", {
			Parent = part,
			MeshType = Enum.MeshType.Brick,
			Offset = Vector3.new(0, 0, -0.000001),
			Scale = Vector3.new(1, 1, 0.001),
		})

		local glass = {vis = false}

		local function drop()
			local i = table.find(acrylic.list, glass)

			if i then
				table.remove(acrylic.list, i)
			end

			part:Destroy()
			acrylicRefresh()
		end

		glass.Update = function()
			local camera = workspace.CurrentCamera
			local size = gui.AbsoluteSize
			local vis = acrylic.on and camera ~= nil and gui.Visible and size.X > 2 and size.Y > 2

			if glass.vis ~= vis then
				glass.vis = vis
				part.Transparency = vis and 0.98 or 1
				acrylicRefresh()
			end

			if not vis then
				return
			end

			if part.Parent ~= camera then
				part.Parent = camera
			end

			-- Nothing moved since the last frame: skip the projection.
			local camCF, pos = camera:GetRenderCFrame(), gui.AbsolutePosition

			if glass.cf == camCF and glass.pos == pos and glass.size == size and glass.fov == camera.FieldOfView then
				return
			end

			glass.cf, glass.pos, glass.size, glass.fov = camCF, pos, size, camera.FieldOfView

			-- Inset so the square glass stays inside the window's rounded corners.
			local inset = math.clamp(camera.ViewportSize.Y * 0.012, 8, 18)
			local topLeft = pos + vector2(inset, inset)
			local panel = vector2(math.max(1, size.X - inset * 2), math.max(1, size.Y - inset * 2))

			local function toWorld(point)
				local ray = camera:ScreenPointToRay(point.X, point.Y)
				return ray.Origin + ray.Direction * 0.001
			end

			local a, b, c = toWorld(topLeft), toWorld(topLeft + vector2(panel.X, 0)), toWorld(topLeft + panel)
			part.CFrame = CFrame.fromMatrix((a + c) / 2, camCF.XVector, camCF.YVector, camCF.ZVector)
			mesh.Scale = Vector3.new((b - a).Magnitude, (c - b).Magnitude, 0.001)
		end

		glass.Destroy = drop

		gui.AncestryChanged:Connect(function()
			if not gui:IsDescendantOf(game) then
				drop()
			end
		end)

		acrylic.list[#acrylic.list + 1] = glass
		return glass
	end

	local function fn42(lotusUI, id)
		local genv = getgenv and getgenv() or {}
		local lotusWindows = genv.LotusWindows or {}
		genv.LotusWindows = lotusWindows
		local lotusUI2 = lotusWindows[id]

		if lotusUI2 then
			pcall(lotusUI2.Destroy, lotusUI2)
		else
			lotusUI2 = genv.LotusUI
			lotusUI2 = lotusUI2 and not genv.LotusUI.Id and genv.LotusUI

			if lotusUI2 then
				pcall(lotusUI2.Destroy, lotusUI2)
			end
		end

		local v8 = tbl6
		local v9 = tbl6
		lotusWindows[id] = lotusUI
		genv.LotusUI = lotusUI
		v8.W = lotusUI
		v9.Id = id
		lotusUI.Id = id
		local tbl14 = {}

		for k, v10 in next, lotusWindows, nil do
			if k ~= id then
				tbl14[v10.slot or 0] = true
			end
		end

		lotusUI.slot = 0

		while tbl14[lotusUI.slot] do
			lotusUI.slot = lotusUI.slot + 1
		end

		local ScreenGui = fn7("ScreenGui", {
			IgnoreGuiInset = true,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = 100,
		})

		ScreenGui:SetAttribute("LotusId", id)
		fn41(ScreenGui)

		if not (genv.LotusNT and genv.LotusNT.Parent and genv.LotusNT.Parent.Parent) then
			local ScreenGui2 = fn7("ScreenGui", { IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 101 })
			fn41(ScreenGui2)

			genv.LotusNT = Frame({
				Parent = ScreenGui2,
				AnchorPoint = v7,
				Position = udim2(1, -16, 0, 16),
				Size = udim2(0, 320, 1, -32),
				fn17(8, Enum.HorizontalAlignment.Right),
			})
		end

		lotusUI.nt = genv.LotusNT
		return ScreenGui
	end

	tbl6.Window = function(arg, arg2)
		arg2 = arg2 or {}
		local w = {Tabs = {}, Key = arg2.Key or Enum.KeyCode.LeftControl, SubMode = arg2.SubMode or "inline", us = 1, open = true}
		local v8 = fn42(w, tostring(arg2.Id or "Lotus"))
		w.Gui = v8

		-- Pre-load saved theme before building UI elements so icons/accents start in the saved color
		pcall(function()
			if not readfile then
				return
			end
			local stPath = "Lotus/" .. (game.GameId ~= 0 and game.GameId or game.PlaceId) .. (tbl6.Id ~= "Lotus" and "/" .. tbl6.Id or "") .. "/" .. localPlayer.UserId .. "/_state.json"
			local decoded = HttpService:JSONDecode(readfile(stPath))
			if type(decoded) == "table" and type(decoded.Theme) == "string" then
				for _, presetRow in ipairs(tbl2) do
					if presetRow[1] == decoded.Theme then
						tbl6.th = presetRow[1]
						state.Theme = presetRow[1]
						for k, val in next, themeColors(presetRow) do
							tbl[k] = val
						end
						break
					end
				end
			end
		end)
		local n3 = 629
		local n4 = 359
		-- Smallest size the corner grip can drag the window down to.
		local minW, minH = 500, 300
		-- The tab rail shows names like NullUI's; a narrow window folds it back to icons.
		local railW = 172
		w.rail = n2
		w.dim = Frame({Parent = v8, Size = v, BackgroundColor3 = color(0, 0, 0)})

		pcall(function()
			w.dim.Interactable = false
		end)

		w.dz = 0

		local v9 = Frame({
			Parent = v8,
			Active = true,
			ZIndex = 3,
			AnchorPoint = v3,
			Position = v2,
			Size = fn2(n3, n4),
		})

		w.Main = v9
		local UIScale = fn7("UIScale", {Parent = v9})

		local CanvasGroup = fn7("CanvasGroup", {
			Parent = v9,
			Position = fn2(-3, -3),
			Size = udim2(1, 6, 1, 6),
			BackgroundTransparency = 1,
			Visible = false,
		})

		local v10 = Frame({Parent = v9, Size = v})

		-- NullUI's shell: a dark neutral pane at 70% opacity over the game.
		w.bg = Frame({
			Parent = v10,
			Size = v,
			BackgroundTransparency = 0.3,
			fn12(16),
			fn14(tbl.w1, tbl.w2, 90),
		})

		w.glass = acrylicFor(v9)

		w.tone = Frame({Parent = v10, Size = v, BackgroundColor3 = color(0, 0, 0), fn12(16)})

		w.Tint = function(arg3)
			local grad = w.bg and w.bg:FindFirstChildOfClass("UIGradient")
			if not grad then
				return
			end
			local flag = state.Theme == "Black" and color(0, 0, 0)
			grad.Color = ColorSequence.new(flag or tbl.w1, flag or tbl.w2)
		end

		w.Tone = function(arg3, arg4)
			w.tone.BackgroundColor3 = arg4 < 0 and tbl.wh or color(0, 0, 0)
			w.tone.BackgroundTransparency = 1 - math.abs(arg4) / 100 * (arg4 < 0 and 0.22 or 0.65)
		end

		w:Tone(50)
		Frame2({Parent = v10, Size = udim2(1, 0, 0.55, 0), fn12(16), (fn15(90, {0, 0.94}, {1, 1}))})

		Frame2({
			Parent = v10,
			Position = fn2(20, 1),
			Size = udim2(1, -40, 0, 1),
			(fn15(0, {0, 1}, {0.5, 0.3}, {1, 1})),
		})

		local v11 = fn13(0.88)
		Frame({Parent = v10, Size = v, ZIndex = 5, fn12(16), v11})

		local function fn43()
			local viewportSize = workspace.CurrentCamera.ViewportSize
			local n5 = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and 0.88 or 1
			return math.clamp(math.min((viewportSize.X - 60) / n3, (viewportSize.Y - 20) / n4), 0.55, 1) * w.us * n5
		end

		local function fn44()
			if w.open then
				fn19(UIScale, {Scale = fn43()}, 0.3)
			end
		end

		fn5(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), fn44)

		w.SetScale = function(arg3, us)
			w.us = us
			fn44()
		end

		local v12 = TextButton({
			Parent = v8,
			AnchorPoint = v3,
			Position = udim2(0, 44, 0, 100 + w.slot * 60),
			Size = fn2(50, 50),
			BackgroundTransparency = 0.12,
			BackgroundColor3 = tbl.bg,
			Visible = false,
			fn12(18),
			-- NullUI's launcher ring: an accent rim with a soft halo around it.
			fn7("UIStroke", {Color = tbl.a1, Thickness = 1.5, Transparency = 0.15}),
			(Frame({
				AnchorPoint = v3,
				Position = v2,
				Size = udim2(1, 8, 1, 8),
				fn12(22),
				(fn7("UIStroke", {Color = tbl.a1, Thickness = 3, Transparency = 0.75})),
			})),
		})

		local UIScale2 = fn7("UIScale", {Parent = v12, Scale = 0})

		fn32(v12, {
			AnchorPoint = v3,
			Position = v2,
			Size = fn2(42, 42),
			ScaleType = Enum.ScaleType.Fit,
		})

		local v13 = fn28(vector2(), function(arg3)
			v9.Position = udim2(0.5, arg3.X, 0.5, arg3.Y)
		end)

		local v14 = fn28(vector2(44, 100 + w.slot * 60), function(arg3)
			v12.Position = udim2(0, arg3.X, 0, arg3.Y)
		end)

		local v15 = fn6()

		RunService:BindToRenderStep(v15, Enum.RenderPriority.Camera.Value + 1, function(arg3)
			fn29(v13, arg3)
			w.glass.Update()

			if v12.Visible then
				fn29(v14, arg3)
			end
		end)

		local v16 = TextButton({
			Parent = v10,
			Size = udim2(1, 0, 0, n),
			ClipsDescendants = true,
			(Frame({Size = udim2(1, 0, 1, 16), BackgroundTransparency = 0.95, (fn12(16))})),
		})

		-- NullUI's accent hairline under the header, fading out to the right.
		Frame2({
			Parent = v10,
			Position = fn2(0, n),
			Size = udim2(1, 0, 0, 1),
			BackgroundColor3 = tbl.a1,
			BackgroundTransparency = 0.25,
			(fn15(0, {0, 1}, {0.18, 0.25}, {0.55, 0.6}, {1, 1})),
		})

		fn32(v16, {
			AnchorPoint = v3,
			Position = udim2(0, 22, 0.5, 0),
			Size = fn2(28, 28),
			ScaleType = Enum.ScaleType.Fit,
		})

		local v17 = Frame({
			Parent = v16,
			Position = fn2(42, 0),
			Size = udim2(1, -226, 1, 0),
			ClipsDescendants = true,
			(fn17(8, nil, center3, horizontal)),
		})

		local tbl14 = {
			Parent = v17,
			Size = udim2(0, 0, 1, 0),
			AutomaticSize = x,
			Text = arg2.Title or "Lotus Hub",
			FontFace = font2,
			TextSize = 16,
		}

		TextLabel(tbl14)

		local subText = arg2.Subtitle or arg2.Game or ""

		local v18 = TextLabel({
			Parent = v17,
			LayoutOrder = 1,
			Size = udim2(0, 0, 1, 0),
			AutomaticSize = x,
			Text = "/",
			TextSize = 13,
			TextTransparency = 0.6,
			Visible = subText ~= "",
		})

		local v19 = TextLabel({
			Parent = v17,
			LayoutOrder = 2,
			Size = udim2(0, 0, 1, 0),
			AutomaticSize = x,
			Text = subText,
			TextSize = 13,
			TextTransparency = 0.3,
			TextTruncate = atEnd,
			Visible = subText ~= "",
			(fn7("UISizeConstraint", {MaxSize = vector2(200, 99)})),
		})

		local v20 = Frame2({Size = fn2(7, 7), BackgroundColor3 = tbl.sky, fn12()})

		local v21 = TextLabel({
			Size = fn2(0, 22),
			AutomaticSize = x,
			TextSize = 11,
			FontFace = font2,
			TextColor3 = tbl.val,
			LayoutOrder = 1,
			TextTruncate = atEnd,
			(fn7("UISizeConstraint", {MaxSize = vector2(200, 99)})),
		})

		local v22 = Frame({
			Parent = v17,
			LayoutOrder = 4,
			Size = fn2(0, 22),
			AutomaticSize = x,
			Visible = false,
			BackgroundTransparency = 0.9,
			BackgroundColor3 = tbl.sky,
			fn12(),
			fn16(0, 10),
			fn17(6, nil, center3, horizontal),
			v20,
			v21,
		})

		w.Status = function(arg3, text, arg4)
			local v23 = fn36(arg4)
			v22.Visible = text ~= nil and text ~= ""
			if v21.Text == text and v20.BackgroundColor3 == v23 then
				return
			end
			v21.Text = text or ""
			v20.BackgroundColor3 = v23
			v22.BackgroundColor3 = v23
		end

		-- Always show "/ subtitle" whenever a subtitle is set (truncates cleanly if narrow).
		local function fitTitle()
			local show = subText ~= ""
			v18.Visible = show
			v19.Visible = show
		end

		w.SetSubtitle = function(_, text)
			subText = tostring(text or "")
			v19.Text = subText
			fitTitle()
		end

		fn5(w.Main:GetPropertyChangedSignal("Size"), fitTitle)
		fitTitle()

		local v23 = TextButton({
			Parent = v16,
			AnchorPoint = v4,
			Position = udim2(1, -10, 0.5, 0),
			Size = fn2(26, 26),
			BackgroundTransparency = 0.92,
			fn12(9),
			fn13(0.86),
			(fn10("minus", 18)),
		})

		fn27(v23)
		local search = fn35({Parent = v16, AnchorPoint = v4, Position = udim2(1, -44, 0.5, 0), Size = fn2(128, 26)}, "Search")
		local v24 = Frame

		local tbl15 = {
			Parent = v10,
			Position = fn2(0, n + 1),
			Size = udim2(0, n2, 1, -n - 1),
			ClipsDescendants = true,
		}

		local tbl16
		tbl15[1] = Frame({Position = fn2(0, -16), Size = udim2(1, 16, 1, 16), BackgroundTransparency = 0.95, (fn12(16))})
		local v25 = v24(tbl15)
		-- v25 is reused for something else further down; fitRail needs the rail itself.
		local railFrame = v25
		fn18(v25, udim2(1, -1, 0, 0), udim2(0, 1, 1, 0))

		local v26 = Frame({
			Parent = v25,
			AnchorPoint = v3,
			Position = udim2(0.5, 0, 0, 29),
			Size = udim2(1, -16, 0, 38),
			BackgroundTransparency = 0.88,
			fn12(10),
			fn13(0.9),
			(Frame2({
				AnchorPoint = vector2(0, 0.5),
				Position = udim2(0, -8, 0.5, 0),
				Size = fn2(3, 18),
				BackgroundColor3 = tbl.a1,
				BackgroundTransparency = 0.15,
				fn12(2),
			})),
		})

		local UIScale3 = fn7("UIScale", {Parent = v26})

		local v27 = ScrollingFrame({
			Parent = v25,
			ZIndex = 2,
			Position = fn2(0, 8),
			Size = udim2(1, 0, 1, -60),
			ScrollBarThickness = 0,
			fn16(2, 0),
			(fn17(4, center2)),
		})

		fn9({
			Parent = v25,
			AnchorPoint = vector2(0.5, 1),
			Position = udim2(0, n2 / 2, 1, -10),
			Size = fn2(32, 32),
			Image = fn11(48),
			BackgroundTransparency = 0,
			BackgroundColor3 = tbl.a2,
			(fn12()),
		})

		local railName = TextLabel({
			Parent = v25,
			AnchorPoint = vector2(0, 1),
			Position = udim2(0, n2 / 2 + 24, 1, -10),
			Size = udim2(1, -n2 / 2 - 32, 0, 32),
			Text = localPlayer.DisplayName,
			TextSize = 12,
			TextTransparency = 0.3,
			TextTruncate = atEnd,
		})

		local tabBarBg = Frame({
			Parent = v10,
			Position = fn2(n2, n + 1),
			Size = udim2(1, -n2, 0, 35),
			BackgroundTransparency = 0.97,
		})

		local tabBarLine = Frame2({
			Parent = v10,
			Position = fn2(n2, n + 36),
			Size = udim2(1, -n2, 0, 1),
			BackgroundTransparency = 0.9,
		})

		local v28 = TextLabel({
			Parent = v10,
			Position = fn2(n2 + 16, n + 7),
			Size = udim2(1, -n2 - 32, 0, 22),
			FontFace = font2,
			TextSize = 16,
		})
		v28:SetAttribute("nofit", true)
		v28.TextTruncate = atEnd

		local v28Measure = TextLabel({
			Parent = v10,
			Size = fn2(0, 22),
			AutomaticSize = x,
			FontFace = font2,
			TextSize = 16,
			TextTransparency = 1,
		})
		pcall(function()
			v28Measure.Interactable = false
		end)

		local fitSubBar, closeSubMenu
		local v29

		local v30 = Frame({
			Parent = v10,
			Position = fn2(n2, n + 39),
			Size = udim2(1, -n2, 1, -n - 45),
			ClipsDescendants = true,
		})

		local function fitRail()
			local wide = w.Main.Size.X.Offset >= 520
			local rail = wide and railW or n2
			w.rail = rail
			railFrame.Size = udim2(0, rail, 1, -n - 1)
			tabBarBg.Position = fn2(rail, n + 1)
			tabBarBg.Size = udim2(1, -rail, 0, 35)
			tabBarLine.Position = fn2(rail, n + 36)
			tabBarLine.Size = udim2(1, -rail, 0, 1)
			-- A tween, not a set: it replaces a tab switch's title slide that is still running.
			fn19(v28, {Position = fn2(rail + 16, n + 7)}, 0.2)
			v28.Size = udim2(1, -rail - 32, 0, 22)
			v30.Position = fn2(rail, n + 39)
			v30.Size = udim2(1, -rail, 1, -n - 45)

			for _, tab in ipairs(w.Tabs) do
				if tab.lb then
					tab.lb.Visible = wide
				end
			end

			railName.Visible = wide
			if fitSubBar and w.Cur then
				fitSubBar(w.Cur, true)
			end
		end

		fn5(v28Measure:GetPropertyChangedSignal("TextBounds"), function()
			if fitSubBar and w.Cur and w.Cur.bar then
				fitSubBar(w.Cur, true)
			end
		end)

		fn5(w.Main:GetPropertyChangedSignal("Size"), fitRail)
		fitRail()

		fn30(v16, v13, function(arg3)
			local viewportSize = workspace.CurrentCamera.ViewportSize
			local absoluteSize = v9.AbsoluteSize
			local n5 = viewportSize.X / 2 + absoluteSize.X / 2 - 90
			local n6 = viewportSize.Y / 2 + absoluteSize.Y / 2 - 60
			return vector2(math.clamp(arg3.X, -n5, n5), math.clamp(arg3.Y, -n6, n6))
		end)

		local v31 = fn30(v12, v14, function(arg3)
			local viewportSize = workspace.CurrentCamera.ViewportSize
			return vector2(math.clamp(arg3.X, 30, viewportSize.X - 30), math.clamp(arg3.Y, 30, viewportSize.Y - 30))
		end)

		local v32 = TextButton({
			Parent = v10,
			AnchorPoint = vector2(1, 1),
			Position = udim2(1, -3, 1, -3),
			Size = fn2(22, 22),
			ZIndex = 6,
		})

		for _, v33 in ipairs({{14, 11}, {7, 16}}) do
			Frame2({
				Parent = v32,
				AnchorPoint = v3,
				Position = fn2(v33[2], v33[2]),
				Size = fn2(v33[1], 2),
				Rotation = -45,
				BackgroundTransparency = 0.4,
				ZIndex = 6,
				fn12(),
			})
		end

		fn5(v32.InputBegan, function(arg3)
			if not fn23(arg3) then
				return
			end
			local position = arg3.Position
			local v33 = vector2(v9.Size.X.Offset, v9.Size.Y.Offset)
			local scale = UIScale.Scale
			local connection
			local n5 = v13.p - v33 * scale / 2
			local v34
			v34, v9.AnchorPoint, v9.Position = udim2, vector2(), udim2(0.5, n5.X, 0.5, n5.Y)

			local function fn45(input)
				if input ~= arg3 and input.UserInputType ~= Enum.UserInputType.MouseMovement then
					return
				end
				local n6 = (input.Position - position) / scale
				local n7 = workspace.CurrentCamera.ViewportSize / scale
				v9.Size = fn2(math.clamp(v33.X + n6.X, minW, math.max(minW, n7.X - 40)), math.clamp(v33.Y + n6.Y, minH, math.max(minH, n7.Y - 20)))
			end

			local connection2 = UserInputService.InputChanged:Connect(fn45)

			local function fn46(input)
				if input == arg3 or input.UserInputType == Enum.UserInputType.MouseButton1 then
					connection2:Disconnect()
					connection:Disconnect()
					local t = n5 + vector2(v9.Size.X.Offset, v9.Size.Y.Offset) * scale / 2
					v9.AnchorPoint = v3
					v13.t = t
					v13.p = t
					v13.a(t)
				end
			end

			connection = UserInputService.InputEnded:Connect(fn46)
		end)

		local n5 = 0

		w.Show = function(arg3, open)
			w.open = open
			if not open and closeSubMenu then
				closeSubMenu()
			end
			n5 += 1
			local v33 = n5
			local v34 = fn43()

			if v10.Parent ~= CanvasGroup then
				local v35
				v35, v10.Position, v10.Size = udim2, fn2(3, 3), udim2(1, -6, 1, -6)
				v10.Parent = CanvasGroup
				CanvasGroup.GroupTransparency = open and 1 or 0
			end

			UIScale.Scale = v34
			CanvasGroup.Visible = true
			v9.Visible = true
			fn19(w.dim, {BackgroundTransparency = open and 1 - w.dz or 1}, 0.3)
			fn19(CanvasGroup, {GroupTransparency = open and 0 or 1}, open and 0.28 or 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

			task.delay(open and 0.3 or 0.2, function()
				if n5 ~= v33 or not v9.Parent or not v10.Parent then
					return
				end
				CanvasGroup.Visible = false
				v10.Position = udim2()
				v10.Size = v
				v10.Parent = v9

				if not open then
					v9.Visible = false
				end
			end)

			if v12.Visible then
				UIScale2.Scale = 0.85
				fn19(UIScale2, {Scale = 1}, 0.3, back)
			else
				v12.Visible = true
				UIScale2.Scale = 0
				fn19(UIScale2, {Scale = 1}, 0.4, back)
			end
		end

		fn25(v23, function()
			w:Show(false)
		end)

		fn25(v12, function()
			if not v31() then
				w:Show(not w.open)
			end
		end)

		fn5(UserInputService.InputBegan, function(arg3)
			if not tbl6.kw and w.Key and arg3.UserInputType == Enum.UserInputType.Keyboard and arg3.KeyCode == w.Key and not UserInputService:GetFocusedTextBox() then
				w:Show(not w.open)
			end
		end)

		local v33 = TextButton({
			Parent = v10,
			Size = v,
			BackgroundColor3 = color(5, 6, 16),
			ZIndex = 20,
			Visible = false,
			ClipsDescendants = true,
			fn12(16),
		})

		local v34 = TextButton({
			Parent = v33,
			AnchorPoint = v7,
			Position = udim2(1, 420, 0, 6),
			Size = udim2(0, 390, 1, -12),
			BackgroundTransparency = 0.02,
			BackgroundColor3 = tbl.pn,
			fn12(14),
			(fn13(0.84)),
		})

		local tbl17

		local v35 = TextLabel({
			Parent = v34,
			Position = fn2(18, 14),
			Size = udim2(1, -80, 0, 20),
			FontFace = font2,
			TextSize = 15,
		})

		local v36 = TextLabel({
			Parent = v34,
			Position = fn2(18, 34),
			Size = udim2(1, -80, 0, 14),
			TextSize = 11,
			TextTransparency = 0.32,
		})

		local selectAll

		v24, tbl17, v29 = TextButton({
			Parent = v34,
			AnchorPoint = v7,
			Position = udim2(1, -12, 0, 10),
			Size = fn2(40, 40),
			BackgroundTransparency = 0.92,
			fn12(12),
			(fn10("x", 22)),
		}), {Parent = v34, Position = fn2(14, 60)}, udim2

		tbl17.Size = v29(1, -28, 0, 40)
		tbl17.BackgroundTransparency = 0.93
		local filter = fn35(tbl17, "Filter")
		tbl17, v25, v32, tbl16, selectAll = {Parent = v34, Position = fn2(12, 108)}, fn16(3), fn7, {}, udim2
		tbl16.CellSize = selectAll(0.5, -5, 0, 44)
		tbl16.CellPadding = fn2(8, 8)
		tbl16.SortOrder = Enum.SortOrder.LayoutOrder
		tbl17[1], tbl17[2] = v25, v32("UIGridLayout", tbl16)
		local v37 = ScrollingFrame(tbl17)
		local clear

		local v38 = Frame({
			Parent = v34,
			AnchorPoint = vector2(0, 1),
			Position = udim2(0, 14, 1, -14),
			Size = udim2(1, -28, 0, 44),
		})

		tbl16, clear, selectAll = fn39(v38, "Default", 0, 3), fn39(v38, "Clear", 1, 3), fn39(v38, "Select all", 2, 3, true)

		w.Dialog = function(arg3, arg4)
			local tbl18 = arg4 or {}

			if w.dlg then
				w.dlg.Close()
			end

			if not w.open then
				w:Show(true)
			end

			local v39, v40 = fn36(tbl18.Kind)
			local UIScale4 = fn7("UIScale", {Scale = 0.9})
			local v41 = TextButton({Parent = v10, Size = v, BackgroundColor3 = color(5, 6, 16), ZIndex = 30, fn12(16)})

			local tbl19 = {
				Parent = v41,
				AnchorPoint = v3,
				Position = v2,
				Size = fn2(400, 0),
				AutomaticSize = y,
				BackgroundTransparency = 0.02,
				BackgroundColor3 = tbl.pn,
			}

			local v42 = fn12(18)
			local v43 = fn13(0.8)
			local v44 = fn16(22)
			local v45 = fn17(16)
			local tbl20 = {Size = udim2(1, 0, 0, 46)}

			local v46 = Frame({
				Size = fn2(46, 46),
				BackgroundTransparency = 0.8,
				BackgroundColor3 = v39,
				fn12(14),
				fn10(tbl18.Icon or v40, 24, v39),
			})

			local n6

			tbl20[1], tbl20[2] = v46, TextLabel({
				Position = fn2(60, 0),
				Size = udim2(1, -60, 1, 0),
				Text = tbl18.Title or "",
				FontFace = font2,
				TextSize = 17,
				TextWrapped = true,
			})

			tbl19[1], tbl19[2], tbl19[3], tbl19[4], tbl19[5], tbl19[6] = v42, v43, v44, v45, UIScale4, Frame(tbl20)
			local v47 = TextButton(tbl19)

			if tbl18.Text then
				TextLabel({
					Parent = v47,
					LayoutOrder = 1,
					Size = v5,
					AutomaticSize = y,
					Text = tbl18.Text,
					TextSize = 13,
					TextTransparency = 0.25,
					TextWrapped = true,
				})
			end

			local n7
			local v48 = Frame({Parent = v47, LayoutOrder = 2, Size = udim2(1, 0, 0, 42)})
			local dlg = {}

			dlg.Close = function(arg5)
				if w.dlg == dlg then
					w.dlg = nil
				end

				fn19(UIScale4, {Scale = 0.92}, 0.18)
				local v49 = fn19(v41, {BackgroundTransparency = 1}, 0.2)

				local function fn45()
					v41:Destroy()
				end

				v49.Completed:Connect(fn45)
				v47.Visible = false
				fn22(arg5)
			end

			local buttons = tbl18.Buttons or {{"OK"}}

			for i, button in ipairs(buttons) do
				tbl19, n6, n7 = button[1], i - 1, #buttons

				fn39(v48, tbl19, n6, n7, button[3]).Activated:Connect(function()
					if fn24() then
						dlg.Close(button[2])
					end
				end)
			end

			local function fn45()
				if tbl18.Cancel ~= false then
					dlg.Close(tbl18.Cancel)
				end
			end

			v41.Activated:Connect(fn45)
			w.dlg = dlg
			fn19(v41, {BackgroundTransparency = 0.45}, 0.2)
			fn19(UIScale4, {Scale = 1}, 0.35, back)
			return dlg
		end

		local function fn45(title, text, kind, arg3, arg4, arg5)
			w:Dialog({Title = title, Text = text, Kind = kind, Buttons = {{arg5 or "Cancel"}, {arg3, arg4, true}}})
		end

		fn27(v24)
		local tbl18 = {bt = {}, sel = {}}

		local function fn48()
			tbl18.open = false
			fn19(v33, {BackgroundTransparency = 1}, 0.22)

			fn21(fn19(v34, {Position = udim2(1, 540, 0, 6)}, 0.28, quint, Enum.EasingDirection.In), v33, function()
				return tbl18.open
			end)
		end

		local function fn49()
			for k, v39 in next, tbl18.bt do
				local flag = tbl18.sel[k] ~= nil
				fn19(v39[1], {BackgroundTransparency = flag and 0.72 or 0.93, BackgroundColor3 = flag and tbl.a1 or tbl.wh}, 0.18)
				fn19(v39[2], {Transparency = flag and 0.2 or 0.82, Color = flag and tbl.a1:Lerp(tbl.wh, 0.35) or tbl.wh}, 0.18)
				fn19(v39[3], {ImageTransparency = flag and 0 or 1}, 0.18)
			end
		end

		local function fn50()
			fn49()
			local tbl19 = {}

			for _, v39 in ipairs(tbl18.o) do
				if tbl18.sel[v39] then
					tbl19[#tbl19 + 1] = v39
				end
			end

			fn22(tbl18.d, tbl19)
		end

		w.Sync = function(arg3, arg4)
			if tbl18.open then
				if not (tbl18.ob == arg4) then
					return
				end
			else
				return
			end

			tbl18.sel = {}

			for _, v39 in ipairs(arg4.Multi and arg4.Value or {arg4.Value}) do
				tbl18.sel[v39] = true
			end

			fn49()
		end

		w.Pick = function(arg3, text, arg4, arg5, arg6, d, arg7, ob)
			tbl18.ob = ob
			v35.Text = text
			v36.Text = arg6 and "Pick any" or "Pick one"
			filter.Text = ""
			fn37(v37)
			local def = arg7 or {}
			tbl18.bt = {}
			tbl18.sel = {}
			tbl18.d = d
			tbl18.o = {}
			tbl18.def = def

			for _, v39 in ipairs(arg6 and arg5 or {arg5}) do
				tbl18.sel[v39] = true
			end

			local flag = type(arg4[1]) == "table"
			local v39
			v39, v37:FindFirstChildOfClass("UIGridLayout").CellSize = udim2, udim2(0.5, -5, 0, flag and 54 or 44)
			v34.Size = udim2(0, flag and 500 or 390, 1, -12)

			for i, v40 in ipairs(arg4) do
				local v41 = flag and v40.v or v40
				tbl18.o[i] = v41
				local v42 = fn13(0.82)
				local v43 = Frame({Parent = v37, LayoutOrder = i})

				local v44 = TextButton({
					Parent = v43,
					AnchorPoint = v3,
					Position = v2,
					Size = v,
					BackgroundTransparency = 0.93,
					fn12(13),
					v42,
				})

				if flag then
					Frame({
						Parent = v44,
						Position = fn2(5, 5),
						Size = fn2(44, 44),
						BackgroundTransparency = 0.72,
						BackgroundColor3 = v40.col or tbl.a1,
						fn12(12),
						fn13(0.6, v40.col),
						(ImageLabel({
							AnchorPoint = v3,
							Position = v2,
							Size = udim2(1, 2, 1, 2),
							Image = v40.img or "",
							ScaleType = Enum.ScaleType.Fit,
						})),
					})

					TextLabel({
						Parent = v44,
						Position = fn2(56, 3),
						Size = udim2(1, -60, 0, 28),
						Text = v40.t or tostring(v41),
						FontFace = font3,
						TextSize = 17,
						TextTruncate = atEnd,
					})

					local v45 = Frame({
						Parent = v44,
						Position = fn2(57, 32),
						Size = udim2(1, -90, 0, 17),
						ClipsDescendants = true,
						(fn17(6, nil, center3, horizontal)),
					})

					local v46 = TextLabel({
						Parent = v45,
						Size = udim2(0, 0, 1, 0),
						AutomaticSize = x,
						Text = (v40.sub or ""):upper(),
						FontFace = font5,
						TextSize = 12.5,
						TextColor3 = v40.grad and tbl.wh or v40.col or tbl.val,
						(fn7("UIStroke", {Thickness = 1.2, Color = color(0, 0, 0)})),
					})

					if v40.grad then
						v40.grad:Clone().Parent = v46
					end

					if v40.note then
						local v47 = TextLabel({
							Parent = v45,
							LayoutOrder = 1,
							Size = udim2(1, -6, 1, 0),
							Text = v40.note,
							FontFace = font2,
							TextSize = 12.5,
							RichText = true,
							TextTruncate = atEnd,
							(fn7("UIStroke", {Thickness = 1.2, Color = color(0, 0, 0)})),
						})

						local function fn51()
							v47.Size = udim2(1, -v46.AbsoluteSize.X - 6, 1, 0)
						end

						v46:GetPropertyChangedSignal("AbsoluteSize"):Connect(fn51)
						fn51()
					end
				else
					TextLabel({
						Parent = v44,
						Position = fn2(14, 0),
						Size = udim2(1, -40, 1, 0),
						Text = tostring(v41),
						FontFace = font2,
						TextSize = 12,
						TextWrapped = true,
						LineHeight = 0.95,
					})
				end

				tbl18.bt[v41] = {
					v44,
					v42,
					fn9({
						Parent = v44,
						AnchorPoint = flag and vector2(1, 1) or v4,
						Position = flag and udim2(1, -9, 1, -8) or udim2(1, -12, 0.5, 0),
						Size = fn2(18, 18),
						Image = "check",
						ImageTransparency = 1,
					}),
					v43,
					((tostring(v41) .. " " .. (flag and (v40.t or "") .. " " .. (v40.sub or "") .. " " .. (v40.note or "") or "")):lower()),
				}

				fn27(v44, 0.95)

				fn25(v44, function()
					if arg6 then
						tbl18.sel[v41] = not tbl18.sel[v41] or nil
						fn50()
					else
						tbl18.sel = {[v41] = true}
						fn49()
						fn48()
						fn22(d, v41)
					end
				end)
			end

			v38.Visible = arg6 == true
			v37.Size = udim2(1, -24, 1, arg6 and -176 or -120)
			fn49()
			tbl18.open = true
			v33.Visible = true
			fn19(v33, {BackgroundTransparency = 0.45}, 0.25)
			fn19(v34, {Position = udim2(1, -6, 0, 6)}, 0.45)
		end

		fn5(filter:GetPropertyChangedSignal("Text"), function()
			local str2 = filter.Text:lower()

			for _, v39 in next, tbl18.bt do
				v39[4].Visible = v39[5]:find(str2, 1, true) ~= nil
			end
		end)

		fn25(v24, fn48)
		fn25(v33, fn48)

		local function fn51(arg3)
			tbl18.sel = {}

			for _, v39 in ipairs(arg3) do
				tbl18.sel[v39] = true
			end

			fn50()
		end

		fn25(tbl16, function()
			fn51(tbl18.def)
		end)

		fn25(clear, function()
			fn51({})
		end)

		fn25(selectAll, function()
			fn51(tbl18.o)
		end)

		local function fn52(arg3)
			return 29 + (arg3.i - 1) * 42 - v27.CanvasPosition.Y
		end

		fn5(v27:GetPropertyChangedSignal("CanvasPosition"), function()
			if w.Cur then
				v26.Position = udim2(0.5, 0, 0, fn52(w.Cur))
			end
		end)

		local function fn53(arg3, parent, layoutOrder)
			layoutOrder = Frame({Parent = parent, LayoutOrder = layoutOrder, Size = v5, AutomaticSize = y, (fn17(14))})
			local v39 = Frame({Parent = layoutOrder, LayoutOrder = 1, Size = v5, AutomaticSize = y, (fn17(14))})
			arg3.cols = {}
			arg3.list = {}
			arg3.crow = layoutOrder

			for i = 1, 2 do
				arg3.cols[i] = Frame({
					Parent = v39,
					LayoutOrder = i,
					Size = v5,
					AutomaticSize = y,
					Visible = i == 1,
					(fn17(14)),
				})
			end

			arg3.cols[3] = Frame({
				Parent = layoutOrder,
				LayoutOrder = 2,
				Size = v5,
				AutomaticSize = y,
				Visible = false,
				(fn17(14)),
			})

			arg3.cols[4] = Frame({Parent = layoutOrder, LayoutOrder = 0, Size = v5, AutomaticSize = y, Visible = false, (fn17(14))})
		end

		local subMenuTab
		local subMenuOverlay = TextButton({
			Parent = v10,
			Size = v,
			BackgroundTransparency = 1,
			ZIndex = 16,
			Visible = false,
		})

		local subMenuBox = Frame({
			Parent = v10,
			AnchorPoint = v7,
			Position = udim2(1, -18, 0, n + 35),
			Size = fn2(220, 0),
			AutomaticSize = y,
			Visible = false,
			ZIndex = 17,
			BackgroundTransparency = 0.03,
			BackgroundColor3 = tbl.pn,
			fn12(12),
			fn13(0.82),
			fn16(8),
		})
		local subMenuScale = fn7("UIScale", {Parent = subMenuBox, Scale = 1})

		closeSubMenu = function()
			if subMenuTab and subMenuTab.moreIcon then
				fn19(subMenuTab.moreIcon, {Rotation = 0}, 0.18)
			end
			subMenuTab = nil
			subMenuOverlay.Visible = false
			subMenuBox.Visible = false
		end

		fn25(subMenuOverlay, closeSubMenu)

		local function updateSubFades(arg3)
			if not (arg3 and arg3.barSc and arg3.maskGrad) then
				return
			end
			if not arg3.barSc.ScrollingEnabled then
				arg3.maskGrad.Transparency = NumberSequence.new(0)
				return
			end
			local cx = arg3.barSc.CanvasPosition.X
			local maxS = math.max(0, arg3.barSc.AbsoluteCanvasSize.X - arg3.barSc.AbsoluteWindowSize.X)
			local fadeL = cx > 3
			local fadeR = maxS - cx > 3
			if fadeL and fadeR then
				arg3.maskGrad.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.06, 0),
					NumberSequenceKeypoint.new(0.92, 0),
					NumberSequenceKeypoint.new(1, 1),
				})
			elseif fadeL then
				arg3.maskGrad.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.06, 0),
					NumberSequenceKeypoint.new(1, 0),
				})
			elseif fadeR then
				arg3.maskGrad.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.92, 0),
					NumberSequenceKeypoint.new(1, 1),
				})
			else
				arg3.maskGrad.Transparency = NumberSequence.new(0)
			end
		end

		local function scrollChipIntoView(arg3, sub, instant)
			if not (arg3 and arg3.barSc and arg3.barSc.ScrollingEnabled and sub and sub.chip and sub.chip.Visible) then
				updateSubFades(arg3)
				return
			end
			local sc = arg3.barSc
			local winW = sc.AbsoluteWindowSize.X
			local canW = sc.AbsoluteCanvasSize.X
			if winW <= 2 or canW <= winW + 1 then
				sc.CanvasPosition = vector2(0, 0)
				updateSubFades(arg3)
				return
			end
			local chipLeft = sc.CanvasPosition.X + (sub.chip.AbsolutePosition.X - sc.AbsolutePosition.X)
			local chipCenter = chipLeft + sub.chip.AbsoluteSize.X * 0.5
			local targetX = math.clamp(chipCenter - winW * 0.5, 0, math.max(0, canW - winW))
			w.subWheelGoal = targetX
			w.subWheelSc = sc
			if instant then
				sc.CanvasPosition = vector2(targetX, 0)
				updateSubFades(arg3)
			else
				fn19(sc, {CanvasPosition = vector2(targetX, 0)}, 0.32)
			end
		end

		local function fn54(arg3, arg4)
			if not (arg3 and arg3.hl and arg3.row) then
				return
			end
			local chip = arg3.on and arg3.on.chip
			if not (chip and chip.Visible) then
				arg3.hl.Visible = false
				return
			end
			if chip.AbsoluteSize.X == 0 then
				return
			end

			arg3.hl.Visible = true
			local scale = math.max(UIScale.Scale, 0.01)
			local tbl19 = {
				Position = fn2((chip.AbsolutePosition.X - arg3.row.AbsolutePosition.X) / scale, 0),
				Size = fn2(chip.AbsoluteSize.X / scale, 20),
			}

			if arg4 then
				arg3.hl.Position, arg3.hl.Size = tbl19.Position, tbl19.Size
			else
				fn19(arg3.hl, tbl19, 0.34)
			end
		end

		fitSubBar = function(arg3, instant)
			if not arg3 or arg3._fitting then
				return
			end
			if not (arg3.bar and arg3.subs and #arg3.subs > 0) then
				if arg3 == w.Cur then
					v28.Visible = true
					v28.Size = udim2(1, -w.rail - 32, 0, 22)
				end
				return
			end
			arg3._fitting = true

			local scale = math.max(UIScale.Scale, 0.01)
			local totalRowW = 0
			for idx, sub in ipairs(arg3.subs) do
				if sub.chip and sub.chip.Visible and sub.chip.AbsoluteSize.X > 2 then
					sub.w = math.ceil(sub.chip.AbsoluteSize.X / scale)
				elseif not sub.w then
					sub.w = math.ceil(#tostring(sub.Title or "") * 7 + 20)
				end
				totalRowW += sub.w + (idx > 1 and 4 or 0)
			end

			local naturalBarW = totalRowW + 6
			local paneW = math.max(200, w.Main.Size.X.Offset - w.rail)
			local measuredTitle = v28Measure.TextBounds.X > 0 and math.ceil(v28Measure.TextBounds.X / scale) or math.ceil(#(arg3.Title or arg3.Name or "") * 8.5)
			local titleNatW = math.clamp(measuredTitle + 4, 48, 136)
			local inlineMaxW = math.max(150, paneW - 16 - titleNatW - 12 - 18)
			local fullMaxW = math.max(180, paneW - 34)
			local mode = w.SubMode or "inline"
			local overInline = naturalBarW > inlineMaxW
			local hideTitle = (mode == "expand") and overInline and (w.rail == railW)
			local availBarW = hideTitle and fullMaxW or inlineMaxW
			local barW = naturalBarW

			if mode == "overflow" then
				arg3.barSc.ScrollingEnabled = false
				arg3.barSc.CanvasPosition = vector2(0, 0)
				arg3.maskGrad.Transparency = NumberSequence.new(0)

				if naturalBarW <= availBarW then
					for _, sub in ipairs(arg3.subs) do
						sub.chip.Visible = true
					end
					arg3.moreBtn.Visible = false
					arg3.moreDiv.Visible = false
					arg3.barMask.Size = udim2(1, -6, 0, 20)
					barW = naturalBarW
				else
					local activeIdx = arg3.on and arg3.on.i or 1
					local fitCount = 1
					local usedW = arg3.subs[1].w

					local function calcMoreW(k)
						local activeHidden = activeIdx > k
						if activeHidden and arg3.on then
							return math.clamp((arg3.on.w or 70) + 16, 62, 132), true
						end
						return 48, false
					end

					for k = 1, #arg3.subs do
						local wSum = 0
						for j = 1, k do
							wSum += arg3.subs[j].w + (j > 1 and 4 or 0)
						end
						local mW = calcMoreW(k)
						if wSum + 6 + mW + 5 <= availBarW then
							fitCount = k
							usedW = wSum
						else
							break
						end
					end

					fitCount = math.clamp(fitCount, 1, math.max(1, #arg3.subs - 1))
					usedW = 0
					for idx, sub in ipairs(arg3.subs) do
						local vis = idx <= fitCount
						sub.chip.Visible = vis
						if vis then
							usedW += sub.w + (idx > 1 and 4 or 0)
						end
					end

					local moreW, activeHidden = calcMoreW(fitCount)
					local hiddenCount = #arg3.subs - fitCount
					arg3.moreLbl.Visible = true
					arg3.moreLbl.Text = activeHidden and arg3.on.Title or ("+" .. tostring(hiddenCount))
					arg3.moreLbl.TextTransparency = activeHidden and 0 or 0.15
					arg3.moreBtn.Size = fn2(moreW, 20)
					arg3.moreBtn.BackgroundColor3 = activeHidden and tbl.a1 or tbl.wh
					arg3.moreBtn.BackgroundTransparency = activeHidden and 0.72 or 0.92
					arg3.moreStroke.Color = tbl.a1
					arg3.moreStroke.Transparency = activeHidden and 0.55 or 1
					arg3.moreIcon.Position = udim2(1, -5, 0.5, 0)
					arg3.moreDiv.Position = udim2(1, -moreW - 5, 0.5, 0)
					arg3.moreDiv.Visible = true
					arg3.moreBtn.Visible = true
					arg3.barMask.Size = udim2(1, -moreW - 10, 0, 20)
					barW = math.min(availBarW, usedW + moreW + 11)
				end
			else
				for _, sub in ipairs(arg3.subs) do
					sub.chip.Visible = true
				end
				local isOver = naturalBarW > availBarW
				barW = isOver and availBarW or naturalBarW
				arg3.barSc.ScrollingEnabled = isOver
				arg3.moreLbl.Visible = false
				arg3.moreBtn.Size = fn2(22, 20)
				arg3.moreBtn.BackgroundColor3 = tbl.wh
				arg3.moreBtn.BackgroundTransparency = 0.93
				arg3.moreStroke.Transparency = 1
				arg3.moreIcon.Position = udim2(0.5, 6, 0.5, 0)
				arg3.moreDiv.Position = udim2(1, -27, 0.5, 0)
				arg3.moreDiv.Visible = isOver
				arg3.moreBtn.Visible = isOver
				arg3.barMask.Size = udim2(1, isOver and -30 or -6, 0, 20)
				if not isOver then
					arg3.barSc.CanvasPosition = vector2(0, 0)
				end
			end

			arg3.bar.Size = fn2(barW, 26)

			if arg3 == w.Cur then
				v28.Visible = not hideTitle
				if not hideTitle then
					v28.Size = fn2(math.max(44, paneW - 16 - barW - 12 - 18), 22)
				end
			end
			arg3._fitting = false

			task.defer(function()
				fn54(arg3, instant)
				if arg3.on then
					scrollChipIntoView(arg3, arg3.on, instant)
				else
					updateSubFades(arg3)
				end
			end)
		end

		w.SetSubMode = function(_, mode)
			if mode == "expand" or mode == "inline" or mode == "overflow" then
				w.SubMode = mode
				closeSubMenu()
				for _, tab in ipairs(w.Tabs) do
					if tab.bar then
						fitSubBar(tab, true)
					end
				end
			end
		end

		local function fn55(arg3, on)
			if arg3.on == on then
				return
			end
			arg3.on = on

			for _, sub in ipairs(arg3.subs) do
				fn19(sub.chip, {TextTransparency = sub == on and 0 or 0.5}, 0.2)
			end

			if w.SubMode == "overflow" then
				fitSubBar(arg3, false)
			else
				fn54(arg3)
				scrollChipIntoView(arg3, on, false)
			end
		end

		local function fn56(arg3)
			if os.clock() < (arg3.lock or 0) then
				return
			end
			local scale = UIScale.Scale
			local y2 = arg3.sc.AbsolutePosition.Y
			local n6 = arg3.sc.AbsoluteCanvasSize.Y - arg3.sc.AbsoluteWindowSize.Y
			local v39 = arg3.subs[1]

			for _, sub in ipairs(arg3.subs) do
				v39 = if sub.g.AbsolutePosition.Y - y2 <= 40 * scale then sub else v39
			end

			fn55(arg3, if n6 > 0 then if arg3.sc.CanvasPosition.Y >= n6 - 2 then arg3.subs[#arg3.subs] else v39 else v39)
		end

		local function fn57(arg3, arg4, arg5)
			local n6 = arg3.CanvasPosition.Y + arg4.AbsolutePosition.Y - arg3.AbsolutePosition.Y - arg5 * UIScale.Scale

			fn19(arg3, {
				CanvasPosition = vector2(0, math.clamp(n6, 0, math.max(0, arg3.AbsoluteCanvasSize.Y - arg3.AbsoluteWindowSize.Y))),
			}, 0.45)
		end

		local function fn58(arg3, arg4)
			arg3.lock = os.clock() + 0.5
			fn57(arg3.sc, arg4.g, 4)
			fn55(arg3, arg4)
		end

		local function openSubMenu(arg3)
			if not (arg3 and arg3.subs and #arg3.subs > 0) then
				return
			end
			if subMenuTab == arg3 and subMenuBox.Visible then
				closeSubMenu()
				return
			end

			closeSubMenu()
			subMenuTab = arg3
			subMenuBox.BackgroundColor3 = tbl.pn
			fn37(subMenuBox)

			local count = #arg3.subs
			local twoCols = count > 5
			local boxW = twoCols and 316 or 196
			subMenuBox.Size = fn2(boxW, 0)

			local activeIdx = arg3.on and arg3.on.i or 1
			local head = Frame({
				Parent = subMenuBox,
				LayoutOrder = 1,
				Size = udim2(1, 0, 0, 20),
				TextLabel({
					Position = fn2(4, 0),
					Size = udim2(1, -54, 1, 0),
					Text = (arg3.Title or arg3.Name) .. " Sub-Tabs",
					FontFace = font2,
					TextSize = 11,
					TextTransparency = 0.4,
					TextTruncate = atEnd,
				}),
				TextLabel({
					AnchorPoint = vector2(1, 0),
					Position = udim2(1, -4, 0, 0),
					Size = fn2(48, 20),
					Text = tostring(activeIdx) .. " / " .. tostring(count),
					FontFace = font2,
					TextSize = 11,
					TextColor3 = tbl.a1,
					TextXAlignment = Enum.TextXAlignment.Right,
				}),
			})
			fn18(head, udim2(0, 2, 1, 2), udim2(1, -4, 0, 1))

			local maxRows = 6
			local rows = twoCols and math.ceil(count / 2) or count
			local listH = rows * 30 + math.max(0, rows - 1) * 4 + 2
			local listHolder

			if rows > maxRows then
				listHolder = ScrollingFrame({
					Parent = subMenuBox,
					Position = fn2(0, 27),
					Size = udim2(1, 0, 0, maxRows * 30 + (maxRows - 1) * 4 + 2),
					ScrollBarThickness = 2,
				})
			else
				listHolder = Frame({
					Parent = subMenuBox,
					Position = fn2(0, 27),
					Size = udim2(1, 0, 0, listH),
				})
			end

			fn7("UIGridLayout", {
				Parent = listHolder,
				CellSize = twoCols and udim2(0.5, -3, 0, 28) or udim2(1, 0, 0, 28),
				CellPadding = fn2(6, 4),
				SortOrder = Enum.SortOrder.LayoutOrder,
			})

			for idx, sub in ipairs(arg3.subs) do
				local isCur = (sub == arg3.on)
				local itemBtn = TextButton({
					Parent = listHolder,
					LayoutOrder = idx,
					BackgroundColor3 = isCur and tbl.a1 or tbl.wh,
					BackgroundTransparency = isCur and 0.76 or 0.95,
					fn12(7),
					fn13(isCur and 0.5 or 0.9, isCur and tbl.a1 or tbl.wh),
					Frame2({
						AnchorPoint = vector2(0, 0.5),
						Position = udim2(0, 9, 0.5, 0),
						Size = fn2(5, 5),
						BackgroundColor3 = isCur and tbl.a1 or tbl.wh,
						BackgroundTransparency = isCur and 0 or 0.65,
						fn12(),
					}),
					TextLabel({
						Position = fn2(20, 0),
						Size = udim2(1, -26, 1, 0),
						Text = sub.Title,
						FontFace = font2,
						TextSize = 12,
						TextTransparency = isCur and 0 or 0.2,
						TextTruncate = atEnd,
					}),
				})

				if not isCur then
					fn20(itemBtn, 0.88, 0.95)
				end

				fn25(itemBtn, function()
					closeSubMenu()
					arg3.lock = os.clock() + 0.5
					fn57(arg3.sc, sub.g, 4)
					arg3.on = nil
					fn55(arg3, sub)
				end)
			end

			if arg3.moreIcon then
				fn19(arg3.moreIcon, {Rotation = 180}, 0.2)
			end
			subMenuOverlay.Visible = true
			subMenuBox.Visible = true
			subMenuScale.Scale = 0.94
			fn19(subMenuScale, {Scale = 1}, 0.22, back)
		end

		w.Select = function(arg3, cur)
			local cur2 = w.Cur
			if cur2 == cur then
				return
			end
			closeSubMenu()
			search.Text = ""
			w.Cur = cur

			for _, v39 in ipairs(cur.subs or {}) do
				fn40(v39)
			end

			if cur.list then
				fn40(cur)
			end

			v28.Text = cur.Title or cur.Name
			v28Measure.Text = v28.Text

			for _, tab in ipairs(w.Tabs) do
				if tab.bar then
					tab.bar.Visible = tab == cur
					if tab == cur then
						task.defer(fitSubBar, tab, true)
					end
				end

				if tab.imTw then
					tab.imTw:Cancel()
				end
				tab.imTw = fn19(tab.im, {ImageTransparency = tab == cur and 0 or 0.45, ImageColor3 = tab == cur and tbl.a1 or tbl.wh}, 0.3)
				if tab.lb then
					fn19(tab.lb, {TextTransparency = tab == cur and 0 or 0.45}, 0.3)
				end
			end

			fn19(v26, {Position = udim2(0.5, 0, 0, fn52(cur))}, 0.42)
			UIScale3.Scale = 0.86
			fn19(UIScale3, {Scale = 1}, 0.5, back)
			local n6 = cur2 and (cur2.i > cur.i and -1 or 1) or 0

			if cur2 then
				cur2.k = cur2.k + 1
				local k = cur2.k

				fn21(fn19(cur2.fr, {Position = udim2(-n6, 0, 0, 0)}, 0.5), cur2.fr, function()
					return cur2.k ~= k or w.Cur == cur2
				end)
			end

			cur.k = cur.k + 1

			if not cur.fr.Visible then
				local v39
				v39, cur.fr.Position = udim2, udim2(n6, 0, 0, 0)
			end

			cur.fr.Visible = true
			fn19(cur.fr, {Position = udim2()}, 0.5)
			fitSubBar(cur, true)
			v28.Position = fn2(w.rail + 16 + n6 * 24, n + 7)
			v28.TextTransparency = 0.7
			fn19(v28, {Position = fn2(w.rail + 16, n + 7), TextTransparency = 0}, 0.45)
		end

		w.nest = {}

		w.Grip = function(arg3, gf, parent)
			local function fn59()
				return gf.AbsoluteCanvasSize.Y / math.max(gf.AbsoluteWindowSize.Y, 1)
			end

			fn30(TextButton({
				Parent = parent,
				AnchorPoint = v7,
				Position = udim2(1, 0, 0, 0),
				Size = udim2(0, 14, 1, 0),
				ZIndex = 8,
				Visible = not UserInputService.TouchEnabled,
			}), setmetatable({}, {
				__index = function()
					return vector2(0, gf.CanvasPosition.Y / fn59())
				end,
				__newindex = function(arg4, arg5, arg6)
					w.goal = math.clamp(arg6.Y * fn59(), 0, math.max(0, gf.AbsoluteCanvasSize.Y - gf.AbsoluteWindowSize.Y))
					w.gf = gf
					gf.CanvasPosition = vector2(0, w.goal)
				end,
			}), function(arg4)
				return arg4
			end)
		end

		w.Tab = function(arg3, name, image, arg4)
			local top = {Name = name, W = w, Secs = {}, i = #w.Tabs + 1, k = 0}
			top.top = top
			top.fr = Frame({Parent = v30, Size = v, Visible = false})

			if arg4 then
				top.sc = Frame({Parent = top.fr, Size = v, fn16(6, 16, 6)})
			else
				top.sc = ScrollingFrame({
					Parent = top.fr,
					Size = v,
					ScrollingEnabled = UserInputService.TouchEnabled,
					ScrollBarThickness = 3,
					ScrollBarImageColor3 = tbl.wh,
					ScrollBarImageTransparency = 0.7,
					ElasticBehavior = Enum.ElasticBehavior.Always,
					fn16(4, 0, 12),
					(fn17(12, center2)),
				})

				top.g = Frame({Parent = top.sc, Size = udim2(1, -36, 0, 0), AutomaticSize = y})

				fn5(top.sc.InputChanged, function(arg5)
					if arg5.UserInputType == Enum.UserInputType.MouseWheel then
						w:Wheel(arg5.Position.Z)
					end
				end)

				w:Grip(top.sc, top.fr)

				fn5(top.sc.MouseWheelForward, function()
					w:Wheel(1)
				end)

				fn5(top.sc.MouseWheelBackward, function()
					w:Wheel(-1)
				end)

				fn53(top, top.g, 0)
				top.subs = {}
			end

			local v39 = TextButton({Parent = v27, Size = udim2(1, -16, 0, 38), LayoutOrder = top.i})
			top.btn = v39

			-- Icon centred in the first 38px, so it sits where it did on the icon-only rail.
			top.im = fn9({
				Parent = v39,
				AnchorPoint = v3,
				Position = udim2(0, 19, 0.5, 0),
				Size = fn2(22, 22),
				Image = image or "grid",
				ImageTransparency = 0.45,
			})

			top.lb = TextLabel({
				Parent = v39,
				Position = fn2(40, 0),
				Size = udim2(1, -46, 1, 0),
				Text = name,
				TextSize = 14,
				TextTransparency = 0.45,
				Visible = w.rail ~= n2,
			})
			top.lb:SetAttribute("nofit", true)
			top.lb.TextTruncate = atEnd

			fn27(top.im, 0.8, v39, function(arg5)
				if w.Cur == top then
					fn19(UIScale3, {Scale = arg5 and 0.9 or 1}, arg5 and 0.12 or 0.45, arg5 and quint or back)
				end
			end)

			fn25(v39, function()
				w:Select(top)
			end)

			if w.SettingsTab and not top.isSettings then
				local idx = table.find(w.Tabs, w.SettingsTab) or (#w.Tabs + 1)
				table.insert(w.Tabs, idx, top)
			else
				w.Tabs[#w.Tabs + 1] = top
			end

			for idx, tab in ipairs(w.Tabs) do
				tab.i = idx
				if tab.btn then
					tab.btn.LayoutOrder = idx
				end
			end

			if w.Cur then
				v26.Position = udim2(0.5, 0, 0, fn52(w.Cur))
			end

			local function sortSubs()
				table.sort(top.subs, function(a, b)
					if a.Order ~= b.Order then
						return a.Order < b.Order
					end
					return a.seq < b.seq
				end)

				for idx, sub in ipairs(top.subs) do
					sub.i = idx
					sub.g.LayoutOrder = idx
					sub.chip.LayoutOrder = idx
				end

				if top.subs[1] and (not top.on or (top.sc and top.sc.CanvasPosition.Y <= 2)) then
					fn55(top, top.subs[1])
				end

				task.defer(fitSubBar, top, true)
			end

			top.OrderSubs = function(_, orderList)
				if type(orderList) ~= "table" then
					return
				end

				local map = {}
				for idx, item in ipairs(orderList) do
					local key = type(item) == "table" and item.Title or tostring(item)
					map[key] = idx
				end

				for _, sub in ipairs(top.subs) do
					local idx = map[sub.Title]
					if not idx and sub == w.SettingsUI then
						idx = map["UI"]
					end
					sub.Order = idx or (1000 + sub.seq)
				end

				sortSubs()
			end

			top.Section = function(arg5, arg6, arg7, arg8)
				return index.new(top, arg6, arg7, arg8)
			end

			top.Arrange = function(arg5, arg6)
				for i, v40 in ipairs(arg6) do
					for i2, v41 in ipairs(v40) do
						for _, sec in ipairs(arg5.Secs) do
							if sec.name == v41 then
								sec.side, sec.card.LayoutOrder = i, i2
							end
						end
					end
				end

				arg5.done = -1
				fn40(arg5)
			end

			top.Sub = function(arg5, text, iconOrOrder, maybeOrder)
				local icon, order
				if type(iconOrOrder) == "number" then
					order = iconOrOrder
				else
					icon = iconOrOrder
					order = type(maybeOrder) == "number" and maybeOrder or nil
				end

				top.subSeq = (top.subSeq or 0) + 1

				local tbl19 = {
					Name = name .. " / " .. text,
					Title = text,
					W = w,
					Secs = top.Secs,
					i = #top.subs + 1,
					seq = top.subSeq,
					Order = order or top.subSeq,
					sc = top.sc,
					top = top,
					isSub = true,
				}

				if #top.subs == 0 then
					top.g.Visible = #top.Secs > 0

					top.bar = Frame({
						Parent = v10,
						AnchorPoint = v7,
						Position = udim2(1, -18, 0, n + 5),
						Size = fn2(80, 26),
						Visible = w.Cur == top,
						BackgroundTransparency = 0.95,
						ClipsDescendants = true,
						fn12(),
						fn13(0.88),
					})

					top.barMask = fn7("CanvasGroup", {
						Parent = top.bar,
						Position = fn2(3, 3),
						Size = udim2(1, -6, 0, 20),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
					})

					top.maskGrad = fn7("UIGradient", {
						Parent = top.barMask,
						Transparency = NumberSequence.new(0),
					})

					top.barSc = ScrollingFrame({
						Parent = top.barMask,
						Size = v,
						ScrollBarThickness = 0,
						CanvasSize = udim2(),
						AutomaticCanvasSize = x,
						ScrollingDirection = Enum.ScrollingDirection.X,
						ClipsDescendants = true,
					})

					top.canvas = Frame({
						Parent = top.barSc,
						Size = fn2(0, 20),
						AutomaticSize = x,
					})

					top.hl = Frame2({
						Parent = top.canvas,
						Size = fn2(0, 20),
						ZIndex = 1,
						BackgroundColor3 = tbl.a1,
						BackgroundTransparency = 0.72,
						fn12(),
						fn13(0.55, tbl.a1),
					})

					top.rowLayout = fn17(4, nil, center3, horizontal)

					top.row = Frame({
						Parent = top.canvas,
						Size = fn2(0, 20),
						AutomaticSize = x,
						ZIndex = 2,
						top.rowLayout,
					})

					top.moreDiv = Frame2({
						Parent = top.bar,
						AnchorPoint = vector2(1, 0.5),
						Position = udim2(1, -27, 0.5, 0),
						Size = fn2(1, 14),
						ZIndex = 5,
						Visible = false,
						BackgroundTransparency = 0.86,
					})

					top.moreStroke = fn13(1, tbl.a1)
					top.moreLbl = TextLabel({
						Position = fn2(8, 0),
						Size = udim2(1, -22, 1, 0),
						FontFace = font2,
						TextSize = 11,
						TextColor3 = tbl.wh,
						Visible = false,
					})
					top.moreLbl:SetAttribute("nofit", true)
					top.moreLbl.TextTruncate = atEnd

					top.moreIcon = fn9({
						AnchorPoint = v4,
						Position = udim2(0.5, 6, 0.5, 0),
						Size = fn2(12, 12),
						Image = "down",
						ImageTransparency = 0.2,
					})

					top.moreBtn = TextButton({
						Parent = top.bar,
						AnchorPoint = v4,
						Position = udim2(1, -3, 0.5, 0),
						Size = fn2(22, 20),
						ZIndex = 5,
						Visible = false,
						BackgroundTransparency = 0.93,
						BackgroundColor3 = tbl.wh,
						fn12(),
						top.moreStroke,
						top.moreLbl,
						top.moreIcon,
					})

					fn25(top.moreBtn, function()
						openSubMenu(top)
					end)

					fn5(top.barSc:GetPropertyChangedSignal("CanvasPosition"), function()
						updateSubFades(top)
					end)

					fn5(top.rowLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
						fitSubBar(top, true)
					end)

					fn5(top.sc:GetPropertyChangedSignal("CanvasPosition"), function()
						fn56(top)
					end)
				end

				tbl19.g = Frame({
					Parent = top.sc,
					LayoutOrder = tbl19.i,
					Size = udim2(1, -36, 0, 0),
					AutomaticSize = y,
					fn17(10),
				})

				fn53(tbl19, tbl19.g, 1)

				tbl19.chip = TextButton({
					Parent = top.row,
					LayoutOrder = tbl19.i,
					Size = fn2(0, 20),
					AutomaticSize = x,
					Text = text,
					FontFace = font2,
					TextSize = 12,
					TextColor3 = tbl.wh,
					TextTransparency = 0.5,
					BackgroundTransparency = 1,
					fn12(),
					fn16(0, 10),
				})

				fn25(tbl19.chip, function()
					fn58(top, tbl19)
				end)

				tbl19.Go = function(arg6)
					if not w.open then
						w:Show(true)
					end

					w:Select(top)
					task.delay(0.15, fn58, top, tbl19)
				end

				tbl19.SetOrder = function(_, newOrder)
					if type(newOrder) == "number" then
						tbl19.Order = newOrder
						sortSubs()
					end
				end

				tbl19.SetHeader = function(_, newTitle)
					local hdLbl = tbl19.hd and tbl19.hd:FindFirstChildOfClass("TextLabel")
					if hdLbl then
						hdLbl.Text = tostring(newTitle or "")
					end
				end

				top.subs[#top.subs + 1] = tbl19

				tbl19.Section = function(arg6, arg7, arg8, arg9)
					return index.new(tbl19, arg7, arg8, arg9)
				end

				tbl19.Arrange = top.Arrange

				local mainCard = index.new(tbl19, text, icon)
				setmetatable(tbl19, {
					__index = function(_, k)
						local v = mainCard[k]
						if type(v) == "function" then
							return function(_, ...)
								return v(mainCard, ...)
							end
						end
						return v
					end,
				})

				sortSubs()

				return tbl19
			end

			if not w.Cur or (w.Cur == w.SettingsTab and not top.isSettings and #w.Tabs == 2) then
				w:Select(top)
			end

			return top
		end

		w.All = {}

		local v39 = Frame({
			Parent = v10,
			AnchorPoint = v7,
			Position = udim2(1, -44, 0, n - 4),
			Size = fn2(300, 0),
			AutomaticSize = y,
			Visible = false,
			ZIndex = 15,
			BackgroundTransparency = 0.02,
			BackgroundColor3 = tbl.pn,
			fn12(12),
			fn13(0.82),
			fn16(6),
			(fn17(2)),
		})

		local function fn59(arg3)
			search.Text = ""
			w:Select(arg3.tab)

			task.delay(0.55, function()
				fn57(arg3.tab.sc, arg3.r, 40)
				arg3.r.BackgroundTransparency = 0.8
				fn19(arg3.r, {BackgroundTransparency = 1}, 1.4)
			end)
		end

		fn5(search:GetPropertyChangedSignal("Text"), function()
			closeSubMenu()
			local str2 = search.Text:lower()
			fn37(v39)
			v39.Visible = str2 ~= ""
			if str2 == "" then
				return
			end
			local all = w.All
			local n6 = 0

			for _, v40 in ipairs(all) do
				if n6 < 8 and v40.n:find(str2, 1, true) then
					local layoutOrder = n6 + 1

					local v41 = TextButton({
						Parent = v39,
						LayoutOrder = layoutOrder,
						Size = udim2(1, 0, 0, 42),
						fn12(9),
						TextLabel({
							Position = fn2(10, 4),
							Size = udim2(1, -20, 0, 18),
							Text = v40.title,
							FontFace = font2,
							TextTruncate = atEnd,
						}),
						(TextLabel({
							Position = fn2(10, 22),
							Size = udim2(1, -20, 0, 15),
							Text = v40.path,
							TextSize = 11,
							TextTransparency = 0.45,
							TextTruncate = atEnd,
						})),
					})

					fn20(v41, 0.92)

					local function fn60()
						if fn24() then
							fn59(v40)
						end
					end

					v41.Activated:Connect(fn60)
					n6 = layoutOrder
				end
			end

			if n6 == 0 then
				TextLabel({
					Parent = v39,
					Size = udim2(1, 0, 0, 32),
					Text = "No results",
					TextTransparency = 0.45,
					TextXAlignment = center,
				})
			end
		end)

		local function fn60(arg3, arg4, arg5)
			return type(arg3) == "table" and arg3 or w:Tab(arg3 or arg4, arg5)
		end

		w.Settings = function(arg3, arg4)
			if w.SettingsTab then
				return w.SettingsTab, w.SettingsUI
			end

			local settings_ = fn60(arg4, "Settings", "settings")
			settings_.isSettings = true
			w.SettingsTab = settings_
			local UI = settings_:Sub("UI Settings", arg2.UIOrder or 100)
			UI:SetHeader("UI Settings")
			w.SettingsUI = UI

			w.look = {}

			local function fn61(key)
				w.Key = key
			end

			w.look[1] = UI:Key("Show / hide UI", w.Key, nil, fn61)

			w.look[2] = UI:Toggle("Blur behind the UI", false, function(on)
				acrylic.on = on
				w.glass.Update()
			end)

			w.look[3] = UI:Slider("Opacity", 50, 100, 70, function(arg5)
				w.bg.BackgroundTransparency = 1 - arg5 / 100
			end, "%")

			w.look[4] = UI:Slider("Tone", -100, 100, 50, function(arg5)
				w:Tone(arg5)
			end, "", 5)

			w.look[5] = UI:Slider("Dim the game", 0, 80, 0, function(arg5)
				w.dz = arg5 / 100

				if w.open then
					w.dim.BackgroundTransparency = 1 - w.dz
				end
			end, "%", 5)

			for _, item in ipairs(w.look) do
				tbl6.Alias["Settings / UI/UI/" .. item.Name] = item
			end

			local themeWrap = Frame({
				Parent = UI.f,
				LayoutOrder = UI.n + 1,
				Name = "LotusThemes",
				Size = v5,
				AutomaticSize = y,
			})
			UI:Add(themeWrap, "Theme", false)

			local themeGrid = Frame({
				Parent = themeWrap,
				Size = v5,
				AutomaticSize = y,
				fn16(10, 14, 10, 14),
				fn7("UIGridLayout", {
					CellSize = udim2(0.25, -8, 0, 58),
					CellPadding = fn2(10, 8),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
			})

			local marks = {}

			for idx, v43 in ipairs(tbl2) do
				local stroke = fn13(0.86)
				local swatch = Frame({
					Position = fn2(5, 5),
					Size = udim2(1, -10, 0, 28),
					BackgroundTransparency = 0,
					fn12(5),
					fn14(v43[2], v43[4], 20),
					Frame({
						AnchorPoint = vector2(0, 1),
						Position = udim2(0, 5, 1, -4),
						Size = udim2(0.45, 0, 0, 5),
						BackgroundTransparency = 0,
						BackgroundColor3 = v43[5],
						fn12(),
					}),
				})

				local tile = TextButton({
					Parent = themeGrid,
					LayoutOrder = idx,
					BackgroundTransparency = 0.95,
					fn12(8),
					stroke,
					swatch,
					TextLabel({
						Position = fn2(7, 37),
						Size = udim2(1, -24, 0, 16),
						Text = v43[1],
						FontFace = font2,
						TextSize = 12,
						TextTruncate = atEnd,
					}),
				})

				marks[v43[1]] = {
					stroke,
					fn9({
						Parent = tile,
						AnchorPoint = v4,
						Position = udim2(1, -7, 0, 45),
						Size = fn2(12, 12),
						Image = "check",
						ImageColor3 = v43[5],
						ImageTransparency = 1,
					}),
				}

				fn27(tile, 0.95)

				fn25(tile, function()
					tbl6:Theme(v43[1])
				end)
			end

			w.marks = marks

			return settings_, UI
		end

		w.Wheel = function(arg3, arg4)
			local sc = w.Cur and w.Cur.sc

			if UserInputService.TouchEnabled then
				return
			elseif w.open then
				if tbl18.open then
					return
				elseif w.dlg then
					return
				elseif os.clock() - (w.wt or 0) < 0.015 then
					return
				elseif sc then
					if not sc:IsA("ScrollingFrame") then
						return
					end
				else
					return
				end
			else
				return
			end

			w.wt = os.clock()
			local n6 = UserInputService:GetMouseLocation() - (w.Gui.IgnoreGuiInset and vector2() or vector2(0, 58))

			for k, v40 in next, w.nest do
				local absolutePosition = k.AbsolutePosition
				local absoluteSize = k.AbsoluteSize
				local y2 = k.CanvasPosition.Y
				sc = if k.Parent then if (w.Cur.top or w.Cur) == v40 then if n6.X >= absolutePosition.X then if n6.Y >= absolutePosition.Y then if n6.X <= absolutePosition.X + absoluteSize.X then if n6.Y <= absolutePosition.Y + absoluteSize.Y then if arg4 > 0 and y2 > 1 then k elseif arg4 < 0 then if y2 < k.AbsoluteCanvasSize.Y - absoluteSize.Y - 1 then k else sc else sc else sc else sc else sc else sc else sc else sc
			end

			local n7 = math.max(0, sc.AbsoluteCanvasSize.Y - sc.AbsoluteWindowSize.Y)
			local goal = w.goal
			local y2 = sc.CanvasPosition.Y
			goal = if goal then if w.gf ~= sc then y2 elseif math.abs(goal - y2) > 300 then y2 else goal else y2
			w.goal = math.clamp(goal - arg4 * 120, 0, n7)
			w.gf = sc
			fn19(sc, {CanvasPosition = vector2(0, w.goal)}, 0.4)
		end

		local subBarDrag

		fn5(UserInputService.InputBegan, function(arg3)
			if arg3.UserInputType ~= Enum.UserInputType.MouseButton1 or not w.open or subMenuBox.Visible then
				return
			end
			local cur = w.Cur
			local sc2 = cur and cur.bar and cur.bar.Visible and cur.barSc
			if not (sc2 and sc2.ScrollingEnabled) then
				return
			end
			local mPos = UserInputService:GetMouseLocation() - (w.Gui.IgnoreGuiInset and vector2() or vector2(0, 58))
			local ap, as = sc2.AbsolutePosition, sc2.AbsoluteSize
			if mPos.X >= ap.X and mPos.X <= ap.X + as.X and mPos.Y >= ap.Y and mPos.Y <= ap.Y + as.Y then
				subBarDrag = {sc = sc2, startX = arg3.Position.X, startCanvas = sc2.CanvasPosition.X}
			end
		end)

		fn5(UserInputService.InputChanged, function(arg3)
			if subBarDrag and arg3.UserInputType == Enum.UserInputType.MouseMovement then
				local dx = arg3.Position.X - subBarDrag.startX
				if math.abs(dx) > 5 then
					tbl10.s = true
					local maxS = math.max(0, subBarDrag.sc.AbsoluteCanvasSize.X - subBarDrag.sc.AbsoluteWindowSize.X)
					local nextX = math.clamp(subBarDrag.startCanvas - dx, 0, maxS)
					subBarDrag.sc.CanvasPosition = vector2(nextX, 0)
					w.subWheelGoal = nextX
					w.subWheelSc = subBarDrag.sc
				end
				return
			end

			local sc = w.Cur and w.Cur.sc

			if arg3.UserInputType ~= Enum.UserInputType.MouseWheel then
				return
			end

			local n6 = UserInputService:GetMouseLocation() - (w.Gui.IgnoreGuiInset and vector2() or vector2(0, 58))

			-- Horizontal mouse-wheel scrolling when hovering over an overflowing sub-tab bar
			local curBar = w.Cur and w.Cur.bar
			local barSc = w.Cur and w.Cur.barSc
			if w.open and not subMenuBox.Visible and curBar and curBar.Visible and barSc and barSc.ScrollingEnabled then
				local bp, bs = curBar.AbsolutePosition, curBar.AbsoluteSize
				if n6.X >= bp.X and n6.X <= bp.X + bs.X and n6.Y >= bp.Y and n6.Y <= bp.Y + bs.Y then
					local maxS = math.max(0, barSc.AbsoluteCanvasSize.X - barSc.AbsoluteWindowSize.X)
					local baseX = (w.subWheelSc == barSc and w.subWheelGoal and math.abs(w.subWheelGoal - barSc.CanvasPosition.X) < 240) and w.subWheelGoal or barSc.CanvasPosition.X
					w.subWheelGoal = math.clamp(baseX - arg3.Position.Z * 110, 0, maxS)
					w.subWheelSc = barSc
					fn19(barSc, {CanvasPosition = vector2(w.subWheelGoal, 0)}, 0.25)
					return
				end
			end

			if not sc then
				return
			end

			local absolutePosition = sc.AbsolutePosition
			local absoluteSize = sc.AbsoluteSize

			if n6.X < absolutePosition.X then
				return
			elseif n6.Y < absolutePosition.Y then
				return
			elseif n6.X > absolutePosition.X + absoluteSize.X then
				return
			elseif n6.Y > absolutePosition.Y + absoluteSize.Y then
				return
			end

			w:Wheel(arg3.Position.Z)
		end)

		fn5(UserInputService.InputEnded, function(arg3)
			if subBarDrag and arg3.UserInputType == Enum.UserInputType.MouseButton1 then
				subBarDrag = nil
			end
		end)

		w.Destroy = function(arg3)
			for _, v40 in ipairs(tbl7) do
				v40:Disconnect()
			end

			tbl7 = {}
			pcall(RunService.UnbindFromRenderStep, RunService, v15)
			w.glass.Destroy()
			v8:Destroy()
			local lotusWindows = getgenv and getgenv().LotusWindows

			if lotusWindows and lotusWindows[w.Id] == w then
				lotusWindows[w.Id] = nil
			end
		end

		w.Notify = function(arg3, ...)
			return tbl6:Notify(...)
		end

		w:Settings()
		tbl6:Boot()
		w:Show(true)
		return w
	end

	index.new = function(t, name, image, side)
		local obj = setmetatable({t = t, W = t.W, n = 0, name = name, side = side}, index)

		if t.isSub then
			obj.hd = TextButton({
				Size = udim2(1, 0, 0, 38),
				(TextLabel({
					Position = fn2(30, 0),
					Size = udim2(1, -60, 1, -2),
					Text = name,
					FontFace = font3,
					TextSize = 14,
					TextTransparency = 0.04,
					TextXAlignment = center,
					TextTruncate = atEnd,
				})),
				Frame2({
					AnchorPoint = vector2(0.5, 1),
					Position = udim2(0.5, 0, 1, -1),
					Size = udim2(0.7, 0, 0, 5),
					BackgroundColor3 = tbl.a1,
					BackgroundTransparency = 0.93,
					(fn15(0, {0, 1}, {0.2, 0.6}, {0.5, 0}, {0.8, 0.6}, {1, 1})),
				}),
				Frame2({
					AnchorPoint = vector2(0.5, 1),
					Position = udim2(0.5, 0, 1, 0),
					Size = udim2(1, -24, 0, 1),
					BackgroundColor3 = tbl.a1,
					BackgroundTransparency = 0.42,
					(fn15(0, {0, 1}, {0.18, 0.55}, {0.5, 0}, {0.82, 0.55}, {1, 1})),
				}),
			})

			obj.ch = fn9({
				Parent = obj.hd,
				AnchorPoint = v3,
				Position = udim2(1, -18, 0.5, -1),
				Size = fn2(14, 14),
				Image = "down",
				ImageTransparency = 0.45,
			})
		else
			obj.hd = TextButton({
				Size = udim2(1, 0, 0, 42),
				fn9({
					Position = fn2(14, 14),
					Size = fn2(15, 15),
					Image = image or "grid",
					ImageColor3 = tbl.a1,
				}),
				(TextLabel({
					Position = fn2(37, 12),
					Size = udim2(1, -76, 0, 18),
					Text = name,
					FontFace = font2,
					TextSize = 14,
					TextTransparency = 0.06,
					TextTruncate = atEnd,
				})),
			})

			obj.ch = fn9({
				Parent = obj.hd,
				AnchorPoint = v3,
				Position = udim2(1, -22, 0, 21),
				Size = fn2(14, 14),
				Image = "down",
				ImageTransparency = 0.5,
			})
		end

		obj.f = Frame({LayoutOrder = 1, Size = v5, AutomaticSize = y, ClipsDescendants = true, (fn17())})

		if side and side > 2 then
			t.cols[side].Visible = true
		end

		obj.card = Frame({
			Parent = t.cols[side or 1],
			Size = v5,
			AutomaticSize = y,
			BackgroundTransparency = 0.95,
			LayoutOrder = #t.Secs + 1,
			fn12(10),
			fn13(0.88),
			fn17(),
			obj.hd,
			obj.f,
		})

		fn25(obj.hd, function()
			obj:Collapse(obj.open ~= false)
		end)

		t.Secs[#t.Secs + 1] = obj
		t.list[#t.list + 1] = obj

		fn5(obj.card:GetPropertyChangedSignal("AbsoluteSize"), function()
			fn40(t)
		end)

		fn40(t)
		return obj
	end

	index.Collapse = function(arg, arg2)
		arg.open = not arg2
		local f = arg.f
		local n3 = math.max(arg.hd.AbsoluteSize.Y / math.max(arg.hd.Size.Y.Offset, 1), 0.1)
		local n4 = f:FindFirstChildOfClass("UIListLayout").AbsoluteContentSize.Y / n3
		f.Size = udim2(1, 0, 0, f.AbsoluteSize.Y / n3)
		f.AutomaticSize = Enum.AutomaticSize.None

		fn19(f, {Size = udim2(1, 0, 0, arg2 and 0 or n4)}, 0.35).Completed:Connect(function()
			if arg.open then
				f.AutomaticSize = y
			end
		end)

		fn19(arg.ch, {Rotation = arg2 and -90 or 0}, 0.3)
	end

	index.Add = function(arg, r, title, arg2)
		if arg.n > 0 then
			fn18(r, fn2(14, 0), udim2(1, -28, 0, 1))
		end

		arg.n = arg.n + 1

		if arg2 then
			local all = arg.W.All

			all[#all + 1] = {
				r = r,
				n = title:lower(),
				title = title,
				tab = arg.t.top,
				path = arg.t.Name .. " / " .. arg.name,
				k = arg.t.Name .. "/" .. arg.name .. "/" .. title,
			}
		end
	end

	index.Row = function(arg, text, text2, arg2)
		local n3 = text2 and 46 or 38
		local v8 = TextButton({Parent = arg.f, Size = udim2(1, 0, 0, n3), LayoutOrder = arg.n + 1, (fn12(7))})
		arg:Add(v8, text, true)
		fn20(v8, 0.97)

		fn5(v8.InputBegan, function(arg3)
			if fn23(arg3) then
				fn19(v8, {BackgroundTransparency = 0.94}, 0.08)
			end
		end)

		fn5(v8.InputEnded, function(arg3)
			if fn23(arg3) then
				fn19(v8, {BackgroundTransparency = 1}, 0.35)
			end
		end)

		local rowTitle = TextLabel({Size = udim2(1, 0, 0, 21), Text = text, TextSize = 14})
		rowTitle:SetAttribute("nofit", true)
		rowTitle.TextTruncate = atEnd

		local v9 = Frame({
			Parent = v8,
			AnchorPoint = vector2(0, 0.5),
			Position = udim2(0, 14, 0.5, 0),
			Size = udim2(1, -arg2 - 42, 0, text2 and 42 or 21),
			fn17(0, nil, center3),
			rowTitle,
		})

		if text2 then
			TextLabel({
				Parent = v9,
				LayoutOrder = 1,
				Size = v5,
				AutomaticSize = y,
				Text = text2,
				TextSize = 12,
				TextTransparency = 0.3,
				TextWrapped = true,
			})
		end

		return v8, Frame({Parent = v8, AnchorPoint = v4, Position = udim2(1, -14, 0.5, 0), Size = fn2(arg2, 38)}), v9
	end

	index.Reg = function(arg, name, arg2)
		local value = arg2.Value
		arg2.Key, arg2.Name, arg2.Def = arg.t.Name .. "/" .. arg.name .. "/" .. name, name, type(value) == "table" and table.clone(value) or value
		local v8
		v8, tbl6.Opt[name], tbl6.Keys[arg2.Key] = tbl6, arg2, arg2
		local set = arg2.Set

		arg2.Set = function(arg3, ...)
			set(arg3, ...)

			if state.AutoSave and not tbl6.busy and not arg2.Skip then
				tbl6:Dirty()
			end
		end

		return arg2
	end

	index.Toggle = function(arg, arg2, arg3, arg4, arg5)
		local v8, v9 = arg:Row(arg2, arg5, 44)
		local v10 = fn33(v9, 42, 22)
		local tbl14 = {Value = not not arg3, ls = {}, Tab = arg.t.Name, Kind = "toggle"}

		tbl14.Set = function(arg6, value, arg7)
			value = not not value
			tbl14.Value = value
			v10(value)

			for _, v11 in ipairs(tbl14.ls) do
				v11(value)
			end

			if not arg7 then
				fn22(arg4, value)
			end
		end

		fn25(v8, function()
			tbl14:Set(not tbl14.Value)
		end)

		v10(tbl14.Value, true)

		if arg3 then
			fn22(arg4, true)
		end

		return arg:Reg(arg2, tbl14)
	end

	local tbl14 = {K = 1000, M = 1000000, B = 1000000000, T = 1000000000000}

	index.Slider = function(arg, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9)
		local flag = arg7 == "log"
		local n3, n4

		if flag then
			n3 = 0
			n4 = 1000
		else
			n3 = arg3
			n4 = arg4
		end

		local n5 = arg8 or 1
		local v8, v9, v10 = arg:Row(arg2, arg9, 200)
		local textLabel = v10:FindFirstChildOfClass("TextLabel")
		textLabel:SetAttribute("nofit", true)
		textLabel.TextSize = 14
		local tbl15 = {w = 0}

		local function fn43()
			v10.Size = udim2(0, tbl15.w, v10.Size.Y.Scale, v10.Size.Y.Offset)
			v9.Size = udim2(1, -tbl15.w - 46, 0, 36)
		end

		tbl15[#tbl15 + 1] = fn43

		local function fn44()
			local n6 = textLabel.AbsoluteSize.Y / 21

			if n6 <= 0 then
				return
			elseif textLabel.TextBounds.X <= 0 then
				return
			end

			local w = math.max(math.ceil(textLabel.TextBounds.X / n6) + 6, arg9 and math.min(150, #arg9 * 6.3 + 6) or 0)
			if w <= tbl15.w then
				return fn43()
			end
			tbl15.w = w

			for _, v11 in ipairs(tbl15) do
				v11()
			end
		end

		fn5(textLabel:GetPropertyChangedSignal("TextBounds"), fn44)
		task.defer(fn44)

		local v11 = Frame({
			Parent = v9,
			Position = udim2(0, 8, 0.5, -2),
			Size = udim2(1, -78, 0, 4),
			BackgroundTransparency = 0.88,
			(fn12()),
		})

		local v12 = Frame2({Parent = v11, Size = udim2(0, 0, 1, 0), fn12(), (fn14(tbl.a1, tbl.a2))})

		local v13 = Frame2({
			Parent = v11,
			AnchorPoint = v3,
			Position = udim2(0, 0, 0.5, 0),
			Size = fn2(13, 13),
			ZIndex = 2,
			fn12(),
			(fn13(0.65, color(0, 0, 0))),
		})

		local UIScale = fn7("UIScale", {Parent = v13})
		local v14 = fn13(0.8)

		local v15 = TextBox({
			Parent = v9,
			AnchorPoint = v4,
			Position = v6,
			Size = fn2(52, 26),
			FontFace = font3,
			TextSize = 13,
			TextTruncate = atEnd,
			TextColor3 = tbl.val,
			TextXAlignment = center,
			BackgroundTransparency = 0.72,
			BackgroundColor3 = color(0, 0, 0),
			fn12(6),
			fn16(2, 4),
			v14,
		})

		local function fn45(arg10)
			if arg10 <= 0 then
				return 0
			end
			local n6 = 10 ^ (3 + 9 * arg10 / 1000)
			local n7 = 10 ^ (math.floor(math.log10(n6)) - 2)
			return math.floor(n6 / n7 + 0.5) * n7
		end

		local function fn46(arg10)
			return flag and (arg10 <= 0 and 0 or math.clamp((math.log10(arg10) - 3) / 9 * 1000, 0, 1000)) or arg10
		end

		local function fn47(arg10, arg11)
			local str2 = string.format(arg10 >= 100 and "%.0f" or arg10 >= 10 and "%.1f" or "%.2f", arg10)
			return (str2:find("%.") and str2:gsub("0+$", ""):gsub("%.$", "") or str2) .. arg11
		end

		local function txt(arg10, arg11)
			if not flag then
				return type(arg7) == "function" and arg7(arg10) or fn26(arg10) .. (arg7 or "")
			end

			if arg10 <= 0 then
				return arg11 and "0" or "Off"
			end
			local n6 = arg10 < 1000000 and 1000 or arg10 < 1000000000 and 1000000 or 1000000000
			return fn47(arg10 / n6, (n6 == 1000 and "K" or n6 == 1000000 and "M" or "B") .. (arg11 and "" or "/s"))
		end

		local v16 = TextButton({Parent = v9, Position = fn2(-4, -2), Size = udim2(1, -62, 1, 4), ZIndex = 3})
		local drag = {ls = {}, Kind = "slider"}

		drag.Set = function(arg10, value, arg11, arg12)
			if type(value) ~= "number" then
				local match, v17 = tostring(value):upper():match("^([%d%.]+)(%a?)")
				value = (tonumber(match) or 0) * (tbl14[v17] or (flag and 1000000 or 1))
			end

			value = flag and fn45(fn46(value)) or math.clamp(math.floor((value - n3) / n5 + 0.5) * n5 + n3, n3, n4)
			local flag2 = value ~= drag.Value
			drag.Value = value
			local n6 = (fn46(value) - n3) / (n4 - n3)
			fn19(v12, {Size = udim2(n6, 0, 1, 0)}, arg12 and 0.08 or 0.3)
			fn19(v13, {Position = udim2(n6, 0, 0.5, 0)}, arg12 and 0.08 or 0.3)

			if not v15:IsFocused() then
				v15.Text = txt(value)
			end

			for _, v17 in ipairs(drag.ls) do
				v17(value)
			end

			if arg11 then
			elseif flag2 then
				fn22(arg6, value)
			end
		end

		local v17

		local function fn48(arg10)
			local n6 = n3 + (n4 - n3) * math.clamp((arg10 - v11.AbsolutePosition.X) / v11.AbsoluteSize.X, 0, 1)
			drag:Set(flag and fn45(n6) or n6, false, true)
		end

		local function fn49(arg10)
			v17 = arg10

			if arg.t.cols and UserInputService.TouchEnabled then
				arg.t.sc.ScrollingEnabled = not arg10
			end

			fn19(UIScale, {Scale = arg10 and 1.18 or 1}, 0.22, back)
		end

		fn5(v16.InputBegan, function(d)
			local drag2 = tbl6.drag

			if fn23(d) then
				if drag2 and drag2 ~= drag and drag2.d and drag2.d.UserInputState ~= Enum.UserInputState.End then
					return
				end
			else
				return
			end

			tbl6.drag = drag
			drag.d = d
			tbl10.s = true
			fn49(d)
			fn48(d.Position.X)
		end)

		local function fn50()
			return v17.UserInputType == Enum.UserInputType.MouseButton1
		end

		fn5(UserInputService.InputChanged, function(arg10)
			if v17 and (arg10 == v17 or fn50() and arg10.UserInputType == Enum.UserInputType.MouseMovement) then
				fn48(arg10.Position.X)
			end
		end)

		fn5(UserInputService.InputEnded, function(arg10)
			if v17 and (arg10 == v17 or fn50() and arg10.UserInputType == Enum.UserInputType.MouseButton1) then
				tbl6.drag = nil
				fn49(nil)
			end
		end)

		fn5(v15.Focused, function()
			v15.Text = flag and txt(drag.Value, true) or tostring(drag.Value)
			fn19(v15, {BackgroundTransparency = 0.75}, 0.15)
		end)

		fn34(v15, v14, 0.5, 0.8, function()
			fn19(v15, {BackgroundTransparency = 0.9}, 0.2)
			local str2 = v15.Text:gsub("[%s,/]", ""):gsub("[sS]$", "")
			str2 = if flag then if str2:lower() == "off" then "0" else str2 else str2

			if str2:match("^%-?[%d%.]+%a?$") then
				drag:Set(flag and str2 or tonumber(str2))
			end

			v15.Text = txt(drag.Value)
		end)

		drag.Frac = function(arg10)
			return (fn46(arg10) - n3) / (n4 - n3)
		end

		drag.Txt = txt

		drag.From = function(arg10)
			arg10 = n3 + (n4 - n3) * arg10
			return flag and fn45(arg10) or arg10
		end

		drag:Set(arg5, true)
		return arg:Reg(arg2, drag)
	end

	index.Dropdown = function(arg, arg2, options, arg3, arg4, multi, arg5)
		local v8, v9 = arg:Row(arg2, arg5, 148)

		local v10 = Frame({
			Parent = v9,
			AnchorPoint = vector2(0, 0.5),
			Position = udim2(0, 0, 0.5, 0),
			Size = udim2(1, 0, 0, 26),
			BackgroundTransparency = 0.93,
			fn12(6),
			fn13(0.87),
			(fn9({AnchorPoint = v4, Position = udim2(1, -8, 0.5, 0), Size = fn2(12, 12), Image = "down"})),
		})

		local v11 = TextLabel({
			Parent = v10,
			Position = fn2(9, 0),
			Size = udim2(1, -34, 1, 0),
			FontFace = font2,
			TextSize = 13,
			TextTruncate = atEnd,
		})

		local v12 = TextLabel({
			Parent = v10,
			AnchorPoint = v4,
			Position = udim2(1, -26, 0.5, 0),
			Size = fn2(0, 18),
			AutomaticSize = x,
			FontFace = font2,
			TextSize = 11,
			TextColor3 = color(226, 229, 255),
			BackgroundTransparency = 0.72,
			BackgroundColor3 = tbl.a1,
			TextXAlignment = center,
			fn12(),
			(fn16(0, 6)),
		})

		local w = arg.W
		local tbl15 = {Options = options, Multi = multi}

		tbl15.Set = function(arg6, arg7, arg8)
			tbl15.Value = multi and (type(arg7) == "table" and arg7 or {arg7}) or arg7
			local options2 = multi and type(tbl15.Options) == "table" and tbl15.Options

			if options2 then
				local tbl16 = {}

				for i, v13 in ipairs(options2) do
					tbl16[type(v13) == "table" and v13.v or v13] = i
				end

				tbl15.Value = table.clone(tbl15.Value)

				table.sort(tbl15.Value, function(arg9, arg10)
					return (tbl16[arg9] or 1000000000) < (tbl16[arg10] or 1000000000)
				end)
			end

			local n3 = multi and #tbl15.Value or 0
			v11:SetAttribute("alt", n3 > 1 and tbl15.Value[1] .. "..." or nil)
			v11.Text = multi and (n3 == 0 and "None" or tostring(tbl15.Value[1])) or tostring(tbl15.Value or "None")
			v12.Text = "+" .. n3 - 1
			v12.Visible = n3 > 1
			v11.Size = udim2(1, n3 > 1 and -70 or -34, 1, 0)
			v11.TextTransparency = 0.6
			fn19(v11, {TextTransparency = 0}, 0.3)
			w:Sync(tbl15)

			if not arg8 then
				fn22(arg4, tbl15.Value)
			end
		end

		tbl15.Refresh = function(arg6, options2)
			tbl15.Options = options2
		end

		fn25(v8, function()
			local options2 = type(tbl15.Options) == "function" and tbl15.Options() or tbl15.Options

			arg.W:Pick(arg2, options2, tbl15.Value, multi, function(arg6)
				tbl15:Set(arg6)
			end, tbl15.Default, tbl15)
		end)

		tbl15.Default = multi and table.clone(arg3 or {}) or nil
		tbl15:Set(multi and (arg3 or {}) or arg3, true)
		return arg:Reg(arg2, tbl15)
	end

	index.Input = function(arg, arg2, placeholderText, arg3, arg4)
		local v8, v9 = arg:Row(arg2, arg4, 148)
		local v10 = fn13(0.87)

		local v11 = TextBox({
			Parent = v9,
			AnchorPoint = vector2(0, 0.5),
			Position = udim2(0, 0, 0.5, 0),
			Size = udim2(1, 0, 0, 26),
			BackgroundTransparency = 0.8,
			BackgroundColor3 = color(0, 0, 0),
			PlaceholderText = placeholderText or "",
			TextSize = 13,
			TextTruncate = atEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClipsDescendants = true,
			fn12(6),
			fn16(0, 10),
			v10,
		})

		local tbl15 = {Value = "", ls = {}, Kind = "input"}

		tbl15.Set = function(arg5, arg6, arg7)
			tbl15.Value = tostring(arg6 or "")
			v11.Text = tbl15.Value

			for _, v12 in ipairs(tbl15.ls) do
				v12(tbl15.Value)
			end

			if not arg7 then
				fn22(arg3, tbl15.Value)
			end
		end


		fn34(v11, v10, 0.5, 0.87, function()
			tbl15:Set(v11.Text)
		end)

		fn25(v8, function()
			v11:CaptureFocus()
		end)

		return arg:Reg(arg2, tbl15)
	end

	index.Key = function(arg, arg2, arg3, arg4, arg5, arg6)
		local v8, v9 = arg:Row(arg2, arg6, 60)
		local v10 = fn13(0.82)

		local v11 = TextLabel({
			Parent = v9,
			AnchorPoint = v4,
			Position = v6,
			Size = fn2(0, 26),
			AutomaticSize = x,
			FontFace = font4,
			TextXAlignment = center,
			BackgroundTransparency = 0.92,
			fn12(6),
			fn16(0, 12),
			v10,
			(fn7("UISizeConstraint", {MinSize = vector2(44, 26)})),
		})

		local flag
		local tbl15 = {}

		tbl15.Set = function(arg7, value, arg8)
			tbl15.Value = value
			local name = value and value.Name or "None"
			v11.Text = tbl4[name] or name
			fn19(v10, {Transparency = 0.82, Color = tbl.wh}, 0.2)

			if not arg8 then
				fn22(arg5, value)
			end
		end

		fn25(v8, function()
			flag = true
			tbl6.kw = true
			v11.Text = "..."
			fn19(v10, {Transparency = 0.4, Color = tbl.a1}, 0.2)
		end)

		fn5(UserInputService.InputBegan, function(arg7, arg8)
			if flag and arg7.UserInputType == Enum.UserInputType.Keyboard then
				flag = false

				task.defer(function()
					tbl6.kw = nil
				end)

				tbl15:Set(arg7.KeyCode ~= Enum.KeyCode.Escape and arg7.KeyCode or nil)
			elseif UserInputService:GetFocusedTextBox() then
			elseif tbl15.Value and arg7.UserInputType == Enum.UserInputType.Keyboard and arg7.KeyCode == tbl15.Value then
				fn22(arg4)
			end
		end)

		tbl15:Set(arg3, true)
		return arg:Reg(arg2, tbl15)
	end

	index.Button = function(arg, name, text, arg2, arg3, arg4)
		local sky = ({danger = tbl.red, gold = tbl.gold, mint = tbl.mint, pink = tbl.pink})[arg3] or tbl.sky
		local v8, v9 = arg:Row(name, arg4, 110)

		local v10 = TextLabel({
			Parent = v9,
			AnchorPoint = v4,
			Position = v6,
			Size = fn2(0, 26),
			AutomaticSize = x,
			Text = text or "Run",
			FontFace = font2,
			TextSize = 13,
			TextTransparency = 1,
			fn16(0, 14),
		})

		local v11 = TextLabel({
			Parent = v10,
			AnchorPoint = v3,
			Position = v2,
			Size = udim2(1, 28, 1, 0),
			Text = v10.Text,
			FontFace = font2,
			TextSize = 13,
			TextColor3 = sky:Lerp(tbl.wh, 0.55),
			TextXAlignment = center,
			BackgroundTransparency = 0.85,
			BackgroundColor3 = sky,
			fn12(6),
			(fn13(0.5, sky)),
			(fn7("UISizeConstraint", {MinSize = vector2(56, 26)})),
		})

		fn27(v11, 0.93, v8, function(arg5)
			fn19(v11, {BackgroundTransparency = arg5 and 0.7 or 0.85}, 0.2)
		end)

		fn25(v8, function()
			fn22(arg2)
		end)

		local tbl15 = {
			Kind = "button",
			Skip = true,
			Text = v10.Text,
			Col = sky,
			Name = name,
			Key = arg.t.Name .. "/" .. arg.name .. "/" .. name,
			Fire = function()
				fn22(arg2)
			end,
			Set = function(arg5, text2)
				v10.Text = text2
				v11.Text = text2
				arg5.Text = text2
			end,
		}

		tbl6.Keys[tbl15.Key] = tbl15
		return tbl15
	end

	index.Text = function(arg, text)
		local v8 = TextLabel({
			Size = v5,
			AutomaticSize = y,
			Text = text,
			TextSize = 14,
			TextTransparency = 0.12,
			TextWrapped = true,
		})

		arg.tn = (arg.tn or 0) + 1

		local v9 = Frame({
			Parent = arg.f,
			Size = v5,
			AutomaticSize = y,
			LayoutOrder = -1000 + arg.tn,
			Visible = text ~= "",
			(Frame({Size = v5, AutomaticSize = y, fn16(12, 14), v8})),
		})

		if arg.n >= arg.tn then
			fn18(v9, udim2(0, 14, 1, -1), udim2(1, -28, 0, 1))
		end

		arg.n = arg.n + 1

		return {
			Set = function(arg2, text2)
				v8.Text, v9.Visible = text2, text2 ~= ""
			end,
		}
	end

	tbl6.Notify = function(arg, text, text2, arg2, arg3)
		local w = tbl6.W
		if not w then
			return
		end
		arg3 = arg3 or 4
		local v8, v9 = fn36(arg2)
		local v10 = Frame({Parent = w.nt, Size = v5, AutomaticSize = y})
		local v11 = Frame
		local tbl18 = {Position = fn2(42, 0), Size = udim2(1, -42, 0, 0), AutomaticSize = y}
		local v12 = fn17(2)
		local tbl19
		tbl18[1], tbl18[2] = v12, TextLabel({Size = udim2(1, 0, 0, 17), Text = text or "", FontFace = font2})
		local v13 = v11(tbl18)

		if text2 and text2 ~= "" then
			TextLabel({
				Parent = v13,
				LayoutOrder = 1,
				Size = v5,
				AutomaticSize = y,
				Text = text2,
				TextSize = 12,
				TextTransparency = 0.3,
				TextWrapped = true,
			})
		end

		v11, arg2, tbl19, tbl18 = Frame({
			AnchorPoint = vector2(0, 1),
			Position = udim2(0, 0, 1, 10),
			Size = udim2(1, 0, 0, 3),
			BackgroundTransparency = 0.2,
			BackgroundColor3 = v8,
			(fn12()),
		}), Frame, {
			Parent = v10,
			Position = fn2(360, 0),
			Size = v5,
			AutomaticSize = y,
			BackgroundTransparency = 0.06,
			BackgroundColor3 = color(20, 22, 46),
		}, Frame

		tbl19[1], tbl19[2], tbl19[3], tbl19[4], tbl19[5], tbl19[6] = fn12(16), fn13(0.86), fn16(14, 14, 18), v13, v11, tbl18({
			Size = fn2(30, 30),
			BackgroundTransparency = 0.8,
			BackgroundColor3 = v8,
			fn12(10),
			fn10(v9, 16, v8),
		})

		local v14 = arg2(tbl19)
		fn19(v14, {Position = udim2()}, 0.5)
		fn19(v11, {Size = fn2(0, 3)}, arg3, Enum.EasingStyle.Linear)

		task.delay(arg3, function()
			fn19(v14, {Position = fn2(360, 0)}, 0.35, quint, Enum.EasingDirection.In)
			task.delay(0.4, v10.Destroy, v10)
		end)
	end

	local function fn58()
		return "Lotus/" .. (game.GameId ~= 0 and game.GameId or game.PlaceId) .. (tbl6.Id ~= "Lotus" and "/" .. tbl6.Id or "")
	end

	local function dir()
		return fn58() .. "/" .. localPlayer.UserId
	end

	local function fn59(arg)
		return dir() .. "/" .. arg .. ".json"
	end

	local function rd(arg)
		local ok, result = pcall(function()
			return HttpService:JSONDecode(readfile(arg))
		end)

		if ok then
			if type(result) == "table" then
				if result then
					return result
				end
			end
		end

		return nil
	end

	local function wr(arg, arg2)
		local str2 = ""

		for match in arg:gsub("/[^/]*$", ""):gmatch("[^/]+") do
			local str3 = str2 .. match
			pcall(makefolder, str3)
			str2 = str3 .. "/"
		end

		return pcall(writefile, arg, HttpService:JSONEncode(arg2))
	end

	local function fn60(arg)
		if arg == nil then
			return {z = 1}
		end
		return typeof(arg) == "Color3" and {c = arg:ToHex()} or typeof(arg) == "EnumItem" and {k = arg.Name} or arg
	end

	local function fn61(arg)
		if type(arg) ~= "table" then
			return arg
		end

		if arg.z then
			return nil
		end
		return arg.c and Color3.fromHex(arg.c) or arg.k and Enum.KeyCode[arg.k] or arg
	end

	local function fn62(arg, arg2)
		return HttpService:JSONEncode(fn60(arg)) == HttpService:JSONEncode(fn60(arg2))
	end

	local function fn63(arg)
		tbl6.busy = true

		for k, v8 in next, arg do
			local v9 = tbl6.Keys[k] or tbl6.Opt[k] or tbl6.Alias[k]
			v8 = fn61(v8)

			if v9 and not v9.Skip and not fn62(v8, v9.Value) then
				pcall(v9.Set, v9, v8)
			end
		end

		tbl6.busy = false
	end

	tbl6.Persist = function(arg)
		wr(dir() .. "/_state.json", state)
	end

	tbl6.Dir = dir
	tbl6.Rd = rd
	tbl6.Wr = wr

	tbl6.Save = function(arg, arg2, arg3)
		if arg2 then
			if not arg3 then
				arg3 = {}

				for k, v8 in next, tbl6.Keys, nil do
					if not v8.Skip then
						arg3[k] = fn60(v8.Value)
					end
				end
			end
		else
			arg2 = state.Active

			if not arg3 then
				arg3 = {}

				for k, v8 in next, tbl6.Keys, nil do
					if not v8.Skip then
						arg3[k] = fn60(v8.Value)
					end
				end
			end
		end

		local v8 = fn59(arg2)

		if isfile and isfile(v8) then
			pcall(writefile, v8 .. ".bak", readfile(v8))
		end

		return wr(v8, arg3)
	end

	tbl6.Load = function(arg, active)
		local v8 = rd(fn59(active))

		if v8 then
			if v8 then
				fn63(v8)
				state.Active = active
				tbl6:Persist()
				return true
			end
		else
			v8 = rd(fn59(active) .. ".bak")

			if v8 then
				fn63(v8)
				state.Active = active
				tbl6:Persist()
				return true
			end
		end

		return false
	end

	tbl6.Dirty = function(arg)
		tbl6.tok = (tbl6.tok or 0) + 1
		local tok = tbl6.tok

		task.delay(1, function()
			if tbl6.tok == tok then
				tbl6:Save()
			end
		end)
	end

	tbl6.Reset = function(arg)
		tbl6.busy = true

		for _, v8 in next, tbl6.Keys do
			if not v8.Skip and not fn62(v8.Def, v8.Value) then
				pcall(v8.Set, v8, type(v8.Def) == "table" and table.clone(v8.Def) or v8.Def)
			end
		end

		tbl6.busy = false
		tbl6:Save()
	end

	tbl6.Off = function(arg)
		local n3 = 0

		for _, v8 in next, tbl6.Keys do
			if v8.Kind == "toggle" and v8.Value and not v8.Skip then
				v8:Set(false)
				n3 += 1
			end
		end

		return n3
	end

	tbl6.Theme = function(arg, th)
		local v8 = nil

		for _, v9 in ipairs(tbl2) do
			v8 = if v9[1] == th then v9 else v8
		end

		-- Configs saved before the NullUI palette name themes that no longer exist.
		if not v8 then
			v8 = tbl2[1]
			th = v8[1]
		end
		local w = tbl6.W

		if tbl6.th ~= th then
			tbl6.th = th

			local tbl18 = themeColors(v8)

			local tbl19 = {}

			for _, v9 in ipairs({0.35, 0.4, 0.5}) do
				tbl19[tbl.a1:Lerp(tbl.wh, v9):ToHex()] = tbl18.a1:Lerp(tbl.wh, v9)
			end

			tbl19[tbl.sky:Lerp(tbl.wh, 0.55):ToHex()] = tbl18.sky:Lerp(tbl.wh, 0.55)

			for k, v9 in next, tbl18 do
				tbl19[tbl[k]:ToHex()] = v9
				tbl[k] = v9
			end

			tbl19[tbl.wh:ToHex()], tbl19[tbl.tx:ToHex()] = nil, nil

			local function fn64(arg2)
				return tbl19[arg2:ToHex()]
			end

			for _, v9 in ipairs({w and w.Gui, w and w.nt and w.nt.Parent}) do
				for _, v10 in ipairs(v9 and v9:GetDescendants() or {}) do
					if not (v10:FindFirstAncestor("LotusThemes") or v10.Parent == w.bg) then
						if v10:IsA("GuiObject") then
							v10.BackgroundColor3 = fn64(v10.BackgroundColor3) or v10.BackgroundColor3

							if v10:IsA("TextLabel") or v10:IsA("TextButton") or v10:IsA("TextBox") then
								v10.TextColor3 = fn64(v10.TextColor3) or v10.TextColor3
							end

							if v10:IsA("ImageLabel") or v10:IsA("ImageButton") then
								v10.ImageColor3 = fn64(v10.ImageColor3) or v10.ImageColor3
							end
						elseif v10:IsA("UIStroke") then
							v10.Color = fn64(v10.Color) or v10.Color
						elseif v10:IsA("UIGradient") then
							local tbl20 = {}

							for i, keypoint in ipairs(v10.Color.Keypoints) do
								tbl20[i] = ColorSequenceKeypoint.new(keypoint.Time, fn64(keypoint.Value) or keypoint.Value)
							end

							v10.Color = ColorSequence.new(tbl20)
						end
					end
				end
			end
		end

		state.Theme = th

		if w then
			w:Tint()
			for _, tab in ipairs(w.Tabs or {}) do
				if tab.imTw then
					tab.imTw:Cancel()
					tab.imTw = nil
				end
				if tab.im then
					tab.im.ImageColor3 = tab == w.Cur and tbl.a1 or tbl.wh
				end
				if tab.hl then
					tab.hl.BackgroundColor3 = tbl.a1
					local st = tab.hl:FindFirstChildOfClass("UIStroke")
					if st then
						st.Color = tbl.a1
					end
				end
			end
		end

		for k, v9 in next, w and w.marks or {} do
			fn19(v9[1], {Transparency = k == th and 0.3 or 0.86, Color = k == th and v8[4] or tbl.wh}, 0.2)
			fn19(v9[2], {ImageTransparency = k == th and 0 or 1}, 0.2)
		end

		tbl6:Persist()
	end

	tbl6.Boot = function()
		if not rd(dir() .. "/_state.json") then
			pcall(function()
				for _, v8 in ipairs(listfiles(fn58())) do
					local match = v8:match("([^/\\]+%.json)$")
					local v9

					if match then
						v9 = rd(fn58() .. "/" .. match)
						if not v9 then
							continue
						end
					else
						v9 = match
						if not v9 then
							continue
						end
					end

					wr(dir() .. "/" .. match, v9)
				end
			end)
		end

		local v8 = rd(dir() .. "/_state.json")

		if v8 then
			for k in next, state, nil do
				if v8[k] ~= nil then
					state[k] = v8[k]
				end
			end

			if v8 then
				if v8.Cfg ~= 2 then
					local v9 = state
					local v10 = state
					state.AutoLoad = true
					v9.AutoSave = true
					v10.Cfg = 2
				end
			end
		end

		task.defer(function()
			RunService.Heartbeat:Wait()
			RunService.Heartbeat:Wait()

			if not (tbl6.W and tbl6.W.Gui and tbl6.W.Gui.Parent) then
				return
			end

			if isfile then
				if not isfile(fn59("Default")) then
					tbl6:Save("Default")
				end
			else
				tbl6:Save("Default")
			end

			if state.AutoLoad then
				tbl6:Load(state.Active)
			end

			-- One time, for every saved config: the Interface look goes back to the defaults above.
			local look = tbl6.W and tbl6.W.look

			if look and state.Look ~= 5 then
				state.Look = 5

				for _, slider in ipairs(look) do
					if type(slider) == "table" and slider.Set then
						slider:Set(slider.Def)
					end
				end

				tbl6:Persist()
			end

			tbl6:Theme(state.Theme)
		end)
	end

	return tbl6
end)()

return Library
