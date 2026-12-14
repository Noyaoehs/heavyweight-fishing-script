-- patches.lua: cac doan va chia theo NHOM chuc nang doc lap (tao tu dong).
-- Moi muc: group, mode (replace/before/after), find (diem bam trong script goc), text.
return {
	{
		group = "sell_full",
		mode = "replace",
		find = [[	AutoSellMethod = "Delay",
]],
		text = [[	AutoSellMethod = "Full",
]],
	},
	{
		group = "sell_full",
		mode = "after",
		find = [[	SellDelay = 1,
]],
		text = [[	BagCapacity = 0,
]],
	},
	{
		group = "sell_full",
		mode = "replace",
		find = [[if Config.AutoSellMethod ~= "Spam" and Config.AutoSellMethod ~= "Delay" then
	Config.AutoSellMethod = "Delay"
end]],
		text = [[if Config.AutoSellMethod ~= "Full" and Config.AutoSellMethod ~= "Spam" and Config.AutoSellMethod ~= "Delay" then
	Config.AutoSellMethod = "Full"
end
Config.BagCapacity = math.max(0, math.floor(tonumber(Config.BagCapacity) or 0))]],
	},
	{
		group = "sell_full",
		mode = "before",
		find = [[local lastSellTime = 0
]],
		text = [[BossState.BagSell = {}
do
	local BagSell = BossState.BagSell
	local fullFlag = false
	local lastFullSell = 0
	local lastWarn = 0
	local guiLabel = nil
	local lastGuiScan = 0
	local fishKindCache = {}
	local hooked = setmetatable({}, { __mode = "k" })

	local FullWords = { "inventory", "backpack", "bag", "storage", "capacity", "balo" }
	local DataHints = {
		"maxinventory", "inventorysize", "inventorycapacity", "inventoryslot",
		"bagsize", "bagcapacity", "maxbag", "backpacksize", "backpackcapacity",
		"maxfish", "fishcapacity", "fishlimit", "maxslot",
	}

	local function inFluent(inst)
		return Fluent and Fluent.GUI and inst:IsDescendantOf(Fluent.GUI)
	end

	local function isShown(gui)
		local cur = gui
		while cur and cur:IsA("GuiObject") do
			if not cur.Visible then
				return false
			end
			cur = cur.Parent
		end
		return true
	end

	local function isFullText(text)
		local l = string.lower(tostring(text or ""))
		if l == "" or #l > 140 or not string.find(l, "full", 1, true) then
			return false
		end
		for _, w in ipairs(FullWords) do
			if string.find(l, w, 1, true) then
				return true
			end
		end
		return false
	end

	local function wantFull()
		return Config.AutoSell and Config.AutoSellMethod == "Full"
	end

	local function hookLabel(lbl)
		if hooked[lbl] or inFluent(lbl) then
			return
		end
		hooked[lbl] = true
		local function check()
			if wantFull() and isFullText(lbl.Text) and isShown(lbl) then
				fullFlag = true
			end
		end
		lbl:GetPropertyChangedSignal("Text"):Connect(check)
		lbl:GetPropertyChangedSignal("Visible"):Connect(check)
		check()
	end

	local function scanArg(a, depth)
		if type(a) == "string" then
			if isFullText(a) and wantFull() then
				fullFlag = true
			end
		elseif type(a) == "table" and depth < 2 then
			for _, v in pairs(a) do
				scanArg(v, depth + 1)
			end
		end
	end

	local function hookRemote(ev)
		if ev:IsA("RemoteEvent") then
			ev.OnClientEvent:Connect(function(...)
				if not wantFull() then
					return
				end
				for _, a in ipairs({ ... }) do
					scanArg(a, 0)
				end
			end)
		end
	end

	local function isFishItem(rawName)
		local base = string.split(string.split(tostring(rawName), "|")[1], ",")[1]
		base = (string.gsub(base, "^%s*(.-)%s*$", "%1"))
		if base == "" then
			return false
		end
		local cached = fishKindCache[base]
		if cached ~= nil then
			return cached
		end
		local result = false
		local invInfo = Info and Info:FindFirstChild("Inventory")
		local mod = invInfo and invInfo:FindFirstChild(base)
		local data = mod and GetModuleData(mod)
		if data and data.Type ~= nil then
			result = (data.Type == "Fish")
		else
			local lower = string.lower(base)
			result = string.find(tostring(rawName), "|", 1, true) ~= nil
				and not string.find(lower, "bait", 1, true)
				and not string.find(lower, "rod", 1, true)
		end
		fishKindCache[base] = result
		return result
	end

	local function countFish()
		local total, nonFav = 0, 0
		local inv = PlayerData and PlayerData:FindFirstChild("Inventory")
		if inv then
			for _, child in ipairs(inv:GetChildren()) do
				if isFishItem(child.Name) then
					total = total + 1
					if not string.find(child.Name, "Favorite", 1, true) then
						nonFav = nonFav + 1
					end
				end
			end
		end
		local hotbar = PlayerData and PlayerData:FindFirstChild("Hotbar")
		if hotbar then
			for i = 2, 10 do
				local slot = hotbar:FindFirstChild(tostring(i))
				local vn = slot and slot:FindFirstChild("ValueName")
				local qty = slot and slot:FindFirstChild("Quantity")
				if vn and vn.Value ~= "" and (not qty or qty.Value > 0) and isFishItem(vn.Value) then
					total = total + 1
					if not string.find(vn.Value, "Favorite", 1, true) then
						nonFav = nonFav + 1
					end
				end
			end
		end
		return total, nonFav
	end

	local function parseUsage(text)
		local a, b = string.match(tostring(text or ""), "^%s*[%a%s:]-(%d[%d,]*)%s*/%s*(%d[%d,]*)%s*$")
		if not a then
			return nil, nil
		end
		return tonumber((string.gsub(a, ",", ""))), tonumber((string.gsub(b, ",", "")))
	end

	local BadPath = { "level", "exp", "xp", "bait", "hotbar", "quantity", "fishing", "quest", "dialogue" }
	local function looksLikeBagLabel(lbl)
		local full = string.lower(lbl:GetFullName())
		local ok = false
		for _, w in ipairs(FullWords) do
			if string.find(full, w, 1, true) then
				ok = true
				break
			end
		end
		if not ok then
			return false
		end
		for _, w in ipairs(BadPath) do
			if string.find(full, w, 1, true) then
				return false
			end
		end
		local c, m = parseUsage(lbl.Text)
		return c ~= nil and m ~= nil and m >= 5
	end

	local function getGuiLabel()
		if guiLabel and guiLabel.Parent and parseUsage(guiLabel.Text) then
			return guiLabel
		end
		guiLabel = nil
		local now = os.clock()
		if now - lastGuiScan < 5 then
			return nil
		end
		lastGuiScan = now
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local mg = pg and pg:FindFirstChild("MainGui")
		if not mg then
			return nil
		end
		for _, d in ipairs(mg:GetDescendants()) do
			if d:IsA("TextLabel") and not inFluent(d) and looksLikeBagLabel(d) then
				guiLabel = d
				return d
			end
		end
		lastGuiScan = now + 55 -- khong thay label thi 1 phut sau moi quet lai
		return nil
	end

	local function readDataCapacity()
		local holders = { PlayerData, LocalPlayer, LocalPlayer:FindFirstChild("leaderstats") }
		for _, h in ipairs(holders) do
			if h then
				for _, ch in ipairs(h:GetChildren()) do
					if ch:IsA("NumberValue") or ch:IsA("IntValue") then
						local n = string.lower(ch.Name)
						for _, hint in ipairs(DataHints) do
							if string.find(n, hint, 1, true) and ch.Value > 0 then
								return ch.Value
							end
						end
					end
				end
				for k, v in pairs(h:GetAttributes()) do
					if type(v) == "number" and v > 0 then
						local n = string.lower(tostring(k))
						for _, hint in ipairs(DataHints) do
							if string.find(n, hint, 1, true) then
								return v
							end
						end
					end
				end
			end
		end
		return nil
	end

	local function computeUsage()
		local total = countFish()
		local manual = math.floor(tonumber(Config.BagCapacity) or 0)
		local lbl = manual <= 0 and getGuiLabel() or nil
		local guiCur, guiMax
		if lbl then
			guiCur, guiMax = parseUsage(lbl.Text)
		end
		if manual > 0 then
			return guiCur or total, manual, guiCur and "manual+gui" or "manual"
		end
		if guiCur and guiMax then
			return guiCur, guiMax, "gui"
		end
		local cap = readDataCapacity()
		if cap then
			return total, cap, "data"
		end
		return total, nil, "unknown"
	end

	local usageCache = { t = 0, cur = nil, cap = nil, src = nil }
	function BagSell.GetUsage(fresh)
		local now = os.clock()
		if not fresh and usageCache.src and now - usageCache.t < 1.5 then
			return usageCache.cur, usageCache.cap, usageCache.src
		end
		local cur, cap, src = computeUsage()
		usageCache.t, usageCache.cur, usageCache.cap, usageCache.src = now, cur, cap, src
		return cur, cap, src
	end

	function BagSell.ShouldSell(now)
		if now - lastFullSell < 4 then
			return false
		end
		if fullFlag then
			return true
		end
		local cur, cap = BagSell.GetUsage()
		if cap and cap > 0 then
			if cur >= cap then
				local total, nonFav = countFish()
				if total > 0 and nonFav == 0 then
					return false
				end
				return true
			end
			return false
		end
		if now - lastWarn > 60 then
			lastWarn = now
			pcall(function()
				Fluent:Notify({
					Title = "Auto Sell",
					Content = "Cannot detect bag size. Set Bag Capacity in Shop tab.",
					Duration = 5,
				})
			end)
		end
		return false
	end

	function BagSell.MarkSold(now)
		lastFullSell = now
		fullFlag = false
	end

	function BagSell.Report()
		local cur, cap, src = BagSell.GetUsage(true)
		return string.format("Bag: %s/%s (%s)", tostring(cur), cap and tostring(cap) or "?", src)
	end

	pcall(function()
		for _, ev in ipairs(Events:GetChildren()) do
			hookRemote(ev)
		end
		Events.ChildAdded:Connect(hookRemote)
	end)

	task.spawn(function()
		pcall(function()
			local pg = LocalPlayer:FindFirstChild("PlayerGui")
			if not pg then
				return
			end
			pg.DescendantAdded:Connect(function(d)
				if d:IsA("TextLabel") then
					hookLabel(d)
				end
			end)
			local scanned = 0
			for _, d in ipairs(pg:GetDescendants()) do
				if d:IsA("TextLabel") and isFullText(d.Text) then
					hookLabel(d)
				end
				scanned = scanned + 1
				if scanned % 250 == 0 then
					task.wait()
				end
			end
		end)
	end)
end

]],
	},
	{
		group = "sell_full",
		mode = "replace",
		find = [[			if Config.AutoSellMethod == "Spam" then
]],
		text = [[			if Config.AutoSellMethod == "Full" then
				shouldSell = BossState.BagSell.ShouldSell(now)
			elseif Config.AutoSellMethod == "Spam" then
]],
	},
	{
		group = "sell_full",
		mode = "after",
		find = [[				lastSellTime = now
]],
		text = [[				BossState.BagSell.MarkSold(now)
]],
	},
	{
		group = "sell_full",
		mode = "replace",
		find = [[		Values = { "Spam", "Delay" },
		Default = (Config.AutoSellMethod == "Spam" or Config.AutoSellMethod == "Delay") and Config.AutoSellMethod or "Delay",
]],
		text = [[		Values = { "Full", "Spam", "Delay" },
		Default = (Config.AutoSellMethod == "Full" or Config.AutoSellMethod == "Spam" or Config.AutoSellMethod == "Delay") and Config.AutoSellMethod or "Full",
]],
	},
	{
		group = "sell_full",
		mode = "replace",
		find = [[Config.AutoSellMethod = Value or "Delay"]],
		text = [[Config.AutoSellMethod = Value or "Full"]],
	},
	{
		group = "sell_full",
		mode = "before",
		find = [[	Tabs.Shop:AddButton({
		Title = "Sell All Fish",]],
		text = [[	Tabs.Shop:AddSlider("BagCapacitySlider", {
		Title = "Bag Capacity (0 = Auto)",
		Default = Config.BagCapacity or 0,
		Min = 0,
		Max = 2000,
		Rounding = 0,
		Callback = function(Value)
			Config.BagCapacity = math.floor(tonumber(Value) or 0)
			SaveConfig()
		end,
	})

	Tabs.Shop:AddButton({
		Title = "Check Bag",
		Callback = function()
			pcall(function()
				Fluent:Notify({ Title = "Bag", Content = BossState.BagSell.Report(), Duration = 5 })
			end)
		end,
	})

]],
	},
	{
		group = "mat_craft",
		mode = "after",
		find = [[	AutoFarmMaterialBait = false,
]],
		text = [[	AutoCraftMaterialBait = true,
]],
	},
	{
		group = "mat_craft",
		mode = "before",
		find = [[	local curWeather = string.lower(tostring(workspace:GetAttribute("Weather") or ""))
	local availableList = {}
]],
		text = [[	if Config.AutoCraftMaterialBait then
		local nowCraft = os.clock()
		if nowCraft - (BossState.lastMatCraftTick or 0) >= 3 then
			local ready = true
			for _, item in ipairs(recipe) do
				if GetMaterialFishCount(item.name) < 1 then
					ready = false
					break
				end
			end
			if ready then
				BossState.lastMatCraftTick = nowCraft
				pcall(function()
					CraftBaitEvent:FireServer(selectedBait, 1)
				end)
			end
		end
	end

]],
	},
	{
		group = "mat_craft",
		mode = "replace",
		find = [[		if matchedName then
			count = count + 1
]],
		text = [[		if matchedName and not string.find(rawName, "Favorite", 1, true) then
			count = count + 1
]],
	},
	{
		group = "mat_craft",
		mode = "before",
		find = [[	local bossListItems = GetBossList()

	local function ExtractSelectedBosses(raw)]],
		text = [[	Tabs.Main:AddToggle("AutoCraftMaterialBaitToggle", {
		Title = "Auto Craft When Materials Ready",
		Default = Config.AutoCraftMaterialBait,
		Callback = function(Value)
			Config.AutoCraftMaterialBait = Value
			SaveConfig()
		end,
	})

]],
	},
	{
		group = "saved_pos_farm",
		mode = "after",
		find = [[	AutoFarmIsland = false,
]],
		text = [[	AutoFarmUseSavedPos = true,
]],
	},
	{
		group = "saved_pos_farm",
		mode = "replace",
		find = [[	local targetCF = GetIslandFarmCFrame()
]],
		text = [[	local targetCF = (Config.AutoFarmUseSavedPos and GetSavedCFrame()) or GetIslandFarmCFrame()
]],
	},
	{
		group = "saved_pos_farm",
		mode = "before",
		find = [[	Tabs.Main:AddSection("Fishing")

	Tabs.Main:AddToggle("AutoCastToggle", {]],
		text = [[	Tabs.Main:AddToggle("AutoFarmUseSavedPosToggle", {
		Title = "Farm At Saved Position",
		Default = Config.AutoFarmUseSavedPos,
		Callback = function(Value)
			Config.AutoFarmUseSavedPos = Value
			SaveConfig()
			if Value and Config.AutoFarmIsland then
				StepAutoFarmIsland(LocalPlayer.Character)
			end
		end,
	})

]],
	},
	{
		group = "recover",
		mode = "after",
		find = [[	AutoHopSacredBeast = false,
]],
		text = [[	AutoRecover = false,
	StuckMinutes = 5,
]],
	},
	{
		group = "recover",
		mode = "replace",
		find = [[if not (Config.AutoExe or Config.AutoHopSacredBeast or Config.AutoHopWeather) then]],
		text = [[if not (Config.AutoExe or Config.AutoHopSacredBeast or Config.AutoHopWeather or Config.AutoRecover) then]],
	},
	{
		group = "recover",
		mode = "before",
		find = [[		Tabs.Server:AddSection("Weather Hop")
]],
		text = [[		Tabs.Server:AddSection("Auto Recover")

		do
			local lastActivity = os.clock()
			local stage = 0
			local AutoRecoverToggleObj
			local RJ_FILE = SAVE_FOLDER .. "/rejoin_" .. tostring(LocalPlayer.UserId) .. ".json"

			local function NotifyRecover(msg)
				pcall(function()
					Fluent:Notify({ Title = "Auto Recover", Content = msg, Duration = 6 })
				end)
			end

			local function MarkActivity()
				lastActivity = os.clock()
				stage = 0
			end

			-- Gioi han: toi da 5 lan rejoin / 10 phut (tranh lap vo han khi bi ban hoac loi)
			local function CanRejoin()
				local times = {}
				pcall(function()
					if isfile and isfile(RJ_FILE) then
						times = HttpService:JSONDecode(readfile(RJ_FILE))
					end
				end)
				local now = os.time()
				local recent = {}
				if type(times) == "table" then
					for _, ts in ipairs(times) do
						if type(ts) == "number" and now - ts < 600 then
							table.insert(recent, ts)
						end
					end
				end
				if #recent >= 5 then
					return false
				end
				table.insert(recent, now)
				pcall(function()
					if writefile then
						writefile(RJ_FILE, HttpService:JSONEncode(recent))
					end
				end)
				return true
			end

			local function RejoinNow()
				if not CanRejoin() then
					Config.AutoRecover = false
					SaveConfig()
					if AutoRecoverToggleObj then
						pcall(function()
							AutoRecoverToggleObj:SetValue(false)
						end)
					end
					NotifyRecover("Rejoined 5 times in 10 min. Auto Recover turned off.")
					return false
				end
				pcall(function()
					QueueReExecute()
				end)
				pcall(function()
					TeleportService:Teleport(game.PlaceId, LocalPlayer)
				end)
				return true
			end

			local function UnstickOnce()
				pcall(function()
					local char = LocalPlayer.Character
					local hrp = char and char:FindFirstChild("HumanoidRootPart")
					if not char or not hrp then
						return
					end
					if char:GetAttribute("Fishing") then
						FishingEvent:FireServer(hrp.CFrame)
					end
					if char:GetAttribute("Type") ~= "Fishing Rod" then
						ToggleHotbar:InvokeServer("1")
					end
					StepAutoTPPos(char)
					StepAutoFarmIsland(char)
					StepAutoFarmMaterialBait(char)
				end)
			end

			-- Hoat dong = co ca moi (hoac ban ca) trong Inventory
			task.spawn(function()
				local inv = PlayerData and PlayerData:WaitForChild("Inventory", 10)
				if inv then
					inv.ChildAdded:Connect(MarkActivity)
					inv.ChildRemoved:Connect(MarkActivity)
				end
			end)

			-- Phat hien bi disconnect/kick -> tu rejoin
			task.spawn(function()
				local okp, overlay = pcall(function()
					local gui = game:GetService("CoreGui"):WaitForChild("RobloxPromptGui", 15)
					return gui and gui:WaitForChild("promptOverlay", 15)
				end)
				if not okp or not overlay then
					return
				end
				local handling = false
				local function onPrompt(child)
					if child.Name ~= "ErrorPrompt" or not Config.AutoRecover or handling then
						return
					end
					handling = true
					task.wait(2)
					while Config.AutoRecover and overlay:FindFirstChild("ErrorPrompt") do
						NotifyRecover("Disconnected. Rejoining...")
						if not RejoinNow() then
							break
						end
						task.wait(20)
					end
					handling = false
				end
				overlay.ChildAdded:Connect(onPrompt)
				for _, c in ipairs(overlay:GetChildren()) do
					task.spawn(onPrompt, c)
				end
			end)

			-- Phat hien dung yen: lan 1 go ket, lan 2 rejoin
			task.spawn(function()
				while true do
					task.wait(5)
					if Config.AutoRecover and (Config.AutoCast or Config.AutoFarmIsland or Config.AutoFarmMaterialBait) then
						if BossState.inFight then
							lastActivity = os.clock()
						end
						local limit = math.max(1, tonumber(Config.StuckMinutes) or 5) * 60
						if os.clock() - lastActivity >= limit then
							if stage == 0 then
								stage = 1
								NotifyRecover("No fish for a while. Trying to unstick...")
								UnstickOnce()
								lastActivity = os.clock()
							else
								NotifyRecover("Still stuck. Rejoining...")
								lastActivity = os.clock()
								RejoinNow()
							end
						end
					else
						lastActivity = os.clock()
					end
				end
			end)

			AutoRecoverToggleObj = Tabs.Server:AddToggle("AutoRecoverToggle", {
				Title = "Auto Recover (Rejoin + Anti Stuck)",
				Default = Config.AutoRecover,
				Callback = function(Value)
					Config.AutoRecover = Value
					SaveConfig()
					if Value then
						MarkActivity()
					end
				end,
			})

			Tabs.Server:AddSlider("StuckMinutesSlider", {
				Title = "Stuck Minutes (no fish)",
				Default = Config.StuckMinutes or 5,
				Min = 2,
				Max = 30,
				Rounding = 0,
				Callback = function(Value)
					Config.StuckMinutes = Value
					SaveConfig()
				end,
			})
		end

]],
	},
	{
		group = "window_size",
		mode = "after",
		find = [[	HideNameAndID = true,
]],
		text = [[	WindowWidth = 720,
	WindowHeight = 520,
]],
	},
	{
		group = "window_size",
		mode = "replace",
		find = [[		TabWidth = 130,
		Size = UDim2.fromOffset(460, 400),
]],
		text = [[		TabWidth = 160,
		Size = UDim2.fromOffset(
			math.clamp(tonumber(Config.WindowWidth) or 720, 460, math.max(460, (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 1280) - 40)),
			math.clamp(tonumber(Config.WindowHeight) or 520, 340, math.max(340, (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.Y or 720) - 60))
		),
]],
	},
	{
		group = "window_size",
		mode = "after",
		find = [[			Fluent.GUI.DisplayOrder = 5000
		end
	end)
]],
		text = [[

	-- Luu kich thuoc menu khi nguoi dung keo chinh
	task.spawn(function()
		local lastW, lastH, stable = 0, 0, 0
		while true do
			task.wait(1.5)
			pcall(function()
				local root = Window.Root
				if not root and Fluent and Fluent.GUI then
					local bestArea = 0
					for _, c in ipairs(Fluent.GUI:GetChildren()) do
						if c:IsA("Frame") then
							local area = c.AbsoluteSize.X * c.AbsoluteSize.Y
							if area > bestArea then
								bestArea = area
								root = c
							end
						end
					end
				end
				if not root or not root.Parent or not root.Visible then
					return
				end
				if Window.Minimized or Window.Maximized then
					return
				end
				local w = math.floor(root.AbsoluteSize.X + 0.5)
				local h = math.floor(root.AbsoluteSize.Y + 0.5)
				if w < 300 or h < 200 then
					return
				end
				if w == lastW and h == lastH then
					stable = stable + 1
				else
					lastW, lastH, stable = w, h, 0
				end
				if
					stable == 1
					and (
						math.abs(w - (tonumber(Config.WindowWidth) or 0)) > 3
						or math.abs(h - (tonumber(Config.WindowHeight) or 0)) > 3
					)
				then
					Config.WindowWidth = w
					Config.WindowHeight = h
					SaveConfig()
				end
			end)
		end
	end)
]],
	},
	{
		group = "per_account_config",
		mode = "replace",
		find = [[local SAVE_FILE = SAVE_FOLDER .. "/Heavyweigh Fishing.json"
]],
		text = [[local SAVE_FILE = SAVE_FOLDER .. "/Heavyweigh Fishing_" .. tostring(LocalPlayer.UserId) .. ".json"
]],
	},
	{
		group = "per_account_config",
		mode = "replace",
		find = [[		if isfile(SAVE_FILE) then
			local decoded = HttpService:JSONDecode(readfile(SAVE_FILE))]],
		text = [[		local srcFile = nil
		if isfile(SAVE_FILE) then
			srcFile = SAVE_FILE
		elseif isfile(SAVE_FOLDER .. "/Heavyweigh Fishing.json") then
			srcFile = SAVE_FOLDER .. "/Heavyweigh Fishing.json"
		end
		if srcFile then
			local decoded = HttpService:JSONDecode(readfile(srcFile))]],
	},
	{
		group = "perf_hide",
		mode = "replace",
		find = [[		local function scanContainer(container)
			pcall(function()
				for _, v in ipairs(container:GetDescendants()) do
					if isHiding then
						handleTextObject(v)
					end
				end]],
		text = [[		local function scanContainer(container)
			pcall(function()
				local scanned = 0
				for _, v in ipairs(container:GetDescendants()) do
					if isHiding then
						handleTextObject(v)
					end
					scanned = scanned + 1
					if scanned % 250 == 0 then
						task.wait()
					end
				end]],
	},
	{
		group = "perf_hide",
		mode = "replace",
		find = [[				ApplyHideNameAndID(Value)
]],
		text = [[				task.spawn(ApplyHideNameAndID, Value)
]],
	},
	{
		group = "perf_hide",
		mode = "replace",
		find = [[			if enabled and isHiding and #hideConnections > 0 then]],
		text = [[			if enabled and isHiding then]],
	},
	{
		group = "perf_gui",
		mode = "replace",
		find = [[	local function HookGui(pg)
		if not pg then
			return
		end
		for _, desc in ipairs(pg:GetDescendants()) do
			if desc:IsA("TextLabel") and desc.Text ~= "" and not (Fluent and Fluent.GUI and desc:IsDescendantOf(Fluent.GUI)) then
				CheckBossCooldownText(desc.Text)
			end
		end
		pg.DescendantAdded:Connect(function(desc)
			if desc:IsA("TextLabel") and not (Fluent and Fluent.GUI and desc:IsDescendantOf(Fluent.GUI)) then
				CheckBossCooldownText(desc.Text)
				desc:GetPropertyChangedSignal("Text"):Connect(function()
					CheckBossCooldownText(desc.Text)
				end)
			end
		end)
	end
]],
		text = [[	local hookedPg = setmetatable({}, { __mode = "k" })
	local function HookGui(pg)
		if not pg then
			return
		end
		-- Chi noi DescendantAdded 1 lan cho moi PlayerGui (truoc day moi lan respawn lai noi them 1 lan)
		if not hookedPg[pg] then
			hookedPg[pg] = true
			pg.DescendantAdded:Connect(function(desc)
				if desc:IsA("TextLabel") and not (Fluent and Fluent.GUI and desc:IsDescendantOf(Fluent.GUI)) then
					CheckBossCooldownText(desc.Text)
					desc:GetPropertyChangedSignal("Text"):Connect(function()
						CheckBossCooldownText(desc.Text)
					end)
				end
			end)
		end
		-- Quet cac label co san o luong rieng, nhuong frame moi 400 muc de khong dung hinh luc vao game
		task.spawn(function()
			local n = 0
			for _, desc in ipairs(pg:GetDescendants()) do
				if desc:IsA("TextLabel") and desc.Text ~= "" and not (Fluent and Fluent.GUI and desc:IsDescendantOf(Fluent.GUI)) then
					CheckBossCooldownText(desc.Text)
				end
				n = n + 1
				if n % 400 == 0 then
					task.wait()
				end
			end
		end)
	end
]],
	},
	{
		group = "perf_npc",
		mode = "replace",
		find = [[		local part = GetModelPart(desc)
		local pos = nil
		local cf = nil
		if part and part:IsDescendantOf(workspace) then
			pos = part.Position
			cf = part.CFrame
		elseif desc:IsA("PVInstance") then
			local ok, pcf = pcall(function()
				return desc:GetPivot()
			end)
			if ok and pcf and pcf.Position.Magnitude > 1 then
				pos = pcf.Position
				cf = pcf
			end
		end
		if not pos then
			return
		end

		local dLower = string.lower(string.gsub(dName, "%s+", ""))
		local aLower = string.lower(string.gsub(aName, "%s+", ""))

		local isMao = string.find(dLower, "maoshan", 1, true)
			or string.find(dLower, "maosan", 1, true)
			or string.find(aLower, "maoshan", 1, true)
			or string.find(aLower, "maosan", 1, true)

		local isTao = string.find(dLower, "taoist", 1, true)
			or string.find(dLower, "taosi", 1, true)
			or string.find(aLower, "taoist", 1, true)
			or string.find(aLower, "taosi", 1, true)

		if not isMao and not isTao then
			for _, attrVal in pairs(desc:GetAttributes()) do
				local valLower = string.lower(string.gsub(tostring(attrVal), "%s+", ""))
				if string.find(valLower, "maoshan", 1, true) or string.find(valLower, "maosan", 1, true) then
					isMao = true
					break
				elseif string.find(valLower, "taoist", 1, true) or string.find(valLower, "taosi", 1, true) then
					isTao = true
					break
				end
			end
		end

]],
		text = [[		local dLower = string.lower(string.gsub(dName, "%s+", ""))
		local aLower = string.lower(string.gsub(aName, "%s+", ""))

		local isMao = string.find(dLower, "maoshan", 1, true)
			or string.find(dLower, "maosan", 1, true)
			or string.find(aLower, "maoshan", 1, true)
			or string.find(aLower, "maosan", 1, true)

		local isTao = string.find(dLower, "taoist", 1, true)
			or string.find(dLower, "taosi", 1, true)
			or string.find(aLower, "taoist", 1, true)
			or string.find(aLower, "taosi", 1, true)

		if not isMao and not isTao then
			for _, attrVal in pairs(desc:GetAttributes()) do
				local valLower = string.lower(string.gsub(tostring(attrVal), "%s+", ""))
				if string.find(valLower, "maoshan", 1, true) or string.find(valLower, "maosan", 1, true) then
					isMao = true
					break
				elseif string.find(valLower, "taoist", 1, true) or string.find(valLower, "taosi", 1, true) then
					isTao = true
					break
				end
			end
		end

		if not isMao and not isTao then
			return
		end

		local part = GetModelPart(desc)
		local pos = nil
		local cf = nil
		if part and part:IsDescendantOf(workspace) then
			pos = part.Position
			cf = part.CFrame
		elseif desc:IsA("PVInstance") then
			local ok, pcf = pcall(function()
				return desc:GetPivot()
			end)
			if ok and pcf and pcf.Position.Magnitude > 1 then
				pos = pcf.Position
				cf = pcf
			end
		end
		if not pos then
			return
		end

]],
	},
	{
		group = "perf_skill",
		mode = "replace",
		find = [[local function FindSkillButton(key)
	if not SkillBtnFrame then
		return nil
	end
	local direct = SkillBtnFrame:FindFirstChild(key)
	if direct then
		return direct
	end
	for _, child in ipairs(SkillBtnFrame:GetChildren()) do
		if child:IsA("GuiObject") then
			if tostring(child:GetAttribute("Key") or "") == key then
				return child
			end
			for _, desc in ipairs(child:GetDescendants()) do
				if desc:IsA("TextLabel") and desc.Name ~= "CD" and desc.Text == key then
					return child
				end
			end
		end
	end
	return nil
end

]],
		text = [[local FindSkillButton
do
	local slowCache = {}
	FindSkillButton = function(key)
		if not SkillBtnFrame then
			return nil
		end
		local direct = SkillBtnFrame:FindFirstChild(key)
		if direct then
			return direct
		end
		local entry = slowCache[key]
		if entry and os.clock() - entry.t < 3 and entry.inst.Parent and entry.inst:IsDescendantOf(SkillBtnFrame) then
			return entry.inst
		end
		slowCache[key] = nil
		for _, child in ipairs(SkillBtnFrame:GetChildren()) do
			if child:IsA("GuiObject") then
				if tostring(child:GetAttribute("Key") or "") == key then
					slowCache[key] = { inst = child, t = os.clock() }
					return child
				end
				for _, desc in ipairs(child:GetDescendants()) do
					if desc:IsA("TextLabel") and desc.Name ~= "CD" and desc.Text == key then
						slowCache[key] = { inst = child, t = os.clock() }
						return child
					end
				end
			end
		end
		return nil
	end
end

]],
	},
	{
		group = "perf_misc",
		mode = "replace",
		find = [[Info:WaitForChild("FishingAreaRarity", 3))]],
		text = [[Info:WaitForChild("FishingAreaRarity", 0.5))]],
	},
	{
		group = "perf_misc",
		mode = "replace",
		find = [[	pcall(function()
		local inv = PlayerData and PlayerData:WaitForChild("Inventory", 5)]],
		text = [[	task.spawn(pcall, function()
		local inv = PlayerData and PlayerData:WaitForChild("Inventory", 5)]],
	},
	{
		group = "equip_bait",
		mode = "replace",
		find = [[	local function GetBaitLuck(cleanName)
		local infoBait = Info and Info:FindFirstChild("Bait")
		if not infoBait or not cleanName or cleanName == "" then
			return 0
		end
		local mod = infoBait:FindFirstChild(cleanName)
		if not mod or not mod:IsA("ModuleScript") then
			return 0
		end
		local luck = 0
		local success, data = pcall(require, mod)
		if success and type(data) == "table" and data.Luck ~= nil then
			local num = tonumber(data.Luck)
			if not num then
				local str = tostring(data.Luck)
				local cleanStr = string.match(str, "%d+%.?%d*")
				num = tonumber(cleanStr)
			end
			luck = num or 0
		end
		return luck
	end

	local function GetBestOwnedBait()
		local pData = PlayerData
		if not pData then
			return nil
		end
		local infoBait = Info and Info:FindFirstChild("Bait")
		if not infoBait then
			return nil
		end

		local bestName = nil
		local bestRawName = nil
		local bestLuck = -1
		local bestCount = 0
		local bestSource = nil
		local bestInst = nil

		local function consider(rawName, count, inst, src)
			local c = tonumber(count) or 0
			if c > 0 then
				local clean = CleanBaitName(rawName)
				if infoBait:FindFirstChild(clean) then
					local luck = GetBaitLuck(clean)
					if luck > bestLuck then
						bestLuck = luck
						bestName = clean
						bestRawName = rawName
						bestCount = c
						bestSource = src
						bestInst = inst
					elseif not bestName then
						bestName = clean
						bestRawName = rawName
						bestCount = c
						bestSource = src
						bestInst = inst
					end
				end
			end
		end

		local baitFolder = pData:FindFirstChild("Bait")
		if baitFolder then
			for _, child in ipairs(baitFolder:GetChildren()) do
				local cnt = GetSafeItemCount(child)
				if cnt > 0 then
					consider(child.Name, cnt, child, "Bait")
				end
			end
		end

		local invFolder = pData:FindFirstChild("Inventory")
		if invFolder then
			for _, child in ipairs(invFolder:GetChildren()) do
				local clean = CleanBaitName(child.Name)
				if infoBait:FindFirstChild(clean) then
					local cnt = GetSafeItemCount(child)
					if cnt <= 0 then
						cnt = 1
					end
					consider(child.Name, cnt, child, "Inventory")
				end
			end
		end

		return bestName, bestRawName, bestLuck, bestCount, bestSource, bestInst
	end

]],
		text = [[	local luckCache = {}
	local function GetBaitLuck(cleanName)
		if not cleanName or cleanName == "" then
			return 0
		end
		local cached = luckCache[cleanName]
		if cached ~= nil then
			return cached
		end
		local infoBait = Info and Info:FindFirstChild("Bait")
		if not infoBait then
			return 0
		end
		local mod = infoBait:FindFirstChild(cleanName)
		if not mod or not mod:IsA("ModuleScript") then
			return 0
		end
		local luck = 0
		local success, data = pcall(require, mod)
		if success and type(data) == "table" and data.Luck ~= nil then
			local num = tonumber(data.Luck)
			if not num then
				local str = tostring(data.Luck)
				local cleanStr = string.match(str, "%d+%.?%d*")
				num = tonumber(cleanStr)
			end
			luck = num or 0
		end
		luckCache[cleanName] = luck
		return luck
	end

	-- Tap ten moi: tra cuu nhanh thay cho FindFirstChild tung item trong Inventory
	local baitSet, baitSetCount = {}, -1
	local function GetBaitSet()
		local infoBait = Info and Info:FindFirstChild("Bait")
		if infoBait then
			local children = infoBait:GetChildren()
			if #children ~= baitSetCount then
				baitSet = {}
				for _, c in ipairs(children) do
					baitSet[c.Name] = true
				end
				baitSetCount = #children
			end
		end
		return baitSet
	end

	local function GetBestOwnedBait()
		local pData = PlayerData
		if not pData then
			return nil
		end
		local set = GetBaitSet()
		if next(set) == nil then
			return nil
		end

		local bestName = nil
		local bestRawName = nil
		local bestLuck = -1
		local bestCount = 0
		local bestSource = nil
		local bestInst = nil

		local function consider(rawName, count, inst, src)
			local c = tonumber(count) or 0
			if c <= 0 then
				return
			end
			local clean = CleanBaitName(rawName)
			if not set[clean] then
				return
			end
			local luck = GetBaitLuck(clean)
			if luck > bestLuck then
				bestLuck = luck
				bestName = clean
				bestRawName = rawName
				bestCount = c
				bestSource = src
				bestInst = inst
			end
		end

		local baitFolder = pData:FindFirstChild("Bait")
		if baitFolder then
			for _, child in ipairs(baitFolder:GetChildren()) do
				local cnt = GetSafeItemCount(child)
				if cnt > 0 then
					consider(child.Name, cnt, child, "Bait")
				end
			end
		end

		local invFolder = pData:FindFirstChild("Inventory")
		if invFolder then
			for _, child in ipairs(invFolder:GetChildren()) do
				-- Loc nhanh: lay phan truoc dau "|", bo qua ngay neu khong phai ten mon moi
				local base = string.match(child.Name, "^[^|]*") or child.Name
				if not set[base] and (string.find(base, "^%s") or string.find(base, "%s$")) then
					base = (string.gsub(base, "^%s*(.-)%s*$", "%1"))
				end
				if set[base] then
					local cnt = GetSafeItemCount(child)
					if cnt <= 0 then
						cnt = 1
					end
					consider(child.Name, cnt, child, "Inventory")
				end
			end
		end

		return bestName, bestRawName, bestLuck, bestCount, bestSource, bestInst
	end

]],
	},
	{
		group = "equip_bait",
		mode = "replace",
		find = [[	local lastEquipTime = 0

	function StepAutoEquipBestBait(force)
		if not Config.AutoEquipBestBait and not force then
			return
		end
		local now = os.clock()
		if not force and now - lastEquipTime < 2 then
			return
		end

		local bestBait, bestRaw, bestLuck, bestCount = GetBestOwnedBait()
		if not bestBait or bestCount <= 0 then
			if force then
				pcall(function()
					Fluent:Notify({
						Title = "Auto Equip Bait",
						Content = "No bait found in inventory",
						Duration = 3,
					})
				end)
			end
			return
		end

		local curEquipped = GetEquippedBaitName()
		local curQty = GetSlot2Quantity()

		if not force and curEquipped == bestBait and curQty > 0 then
			return
		end

		lastEquipTime = now
		local ev = EquipBaitEvent
			or (Events and Events:FindFirstChild("EquipBait"))
			or (Events and Events:WaitForChild("EquipBait", 9e9))
		if ev then
			pcall(function()
				if ev:IsA("RemoteFunction") then
					ev:InvokeServer(bestBait)
				elseif ev:IsA("RemoteEvent") then
					ev:FireServer(bestBait)
				else
					ev:InvokeServer(bestBait)
				end
			end)

			task.delay(0.3, function()
				local checkEq = GetEquippedBaitName()
				local checkQ = GetSlot2Quantity()
				if checkQ <= 0 and checkEq ~= bestBait then
					pcall(function()
						if ev:IsA("RemoteFunction") then
							ev:InvokeServer(bestBait)
						elseif ev:IsA("RemoteEvent") then
							ev:FireServer(bestBait)
						else
							ev:InvokeServer(bestBait)
						end
					end)
				end
			end)
		end

		pcall(function()
			Fluent:Notify({
				Title = "Auto Equip Bait",
				Content = "Equipped " .. bestBait .. " - Luck " .. bestLuck .. "%",
				Duration = 3,
			})
		end)
	end

	local lastEquipSelectedTime = 0

	function StepAutoEquipBait(force)
		if not Config.AutoEquipBait and not force then
			return
		end
		local now = os.clock()
		if not force and now - lastEquipSelectedTime < 2 then
			return
		end

		local targetBait = Config.SelectedEquipBait
		if not targetBait or targetBait == "" then
			return
		end

		local curEquipped = GetEquippedBaitName()
		local curQty = GetSlot2Quantity()

		if not force and curEquipped and string.lower(curEquipped) == string.lower(targetBait) and curQty > 0 then
			return
		end

		local ownedBait, ownedRaw, ownedLuck, ownedCount = GetOwnedBaitByName(targetBait)
		if not ownedBait or ownedCount <= 0 then
			if force then
				pcall(function()
					Fluent:Notify({
						Title = "Auto Equip Bait",
						Content = "No " .. tostring(targetBait) .. " found in inventory",
						Duration = 3,
					})
				end)
			end
			return
		end

		lastEquipSelectedTime = now
		local ev = EquipBaitEvent
			or (Events and Events:FindFirstChild("EquipBait"))
			or (Events and Events:WaitForChild("EquipBait", 9e9))
		if ev then
			pcall(function()
				if ev:IsA("RemoteFunction") then
					ev:InvokeServer(ownedBait)
				elseif ev:IsA("RemoteEvent") then
					ev:FireServer(ownedBait)
				else
					ev:InvokeServer(ownedBait)
				end
			end)

			task.delay(0.3, function()
				local checkEq = GetEquippedBaitName()
				local checkQ = GetSlot2Quantity()
				if checkQ <= 0 and (not checkEq or string.lower(checkEq) ~= string.lower(ownedBait)) then
					pcall(function()
						if ev:IsA("RemoteFunction") then
							ev:InvokeServer(ownedBait)
						elseif ev:IsA("RemoteEvent") then
							ev:FireServer(ownedBait)
						else
							ev:InvokeServer(ownedBait)
						end
					end)
				end
			end)
		end

		pcall(function()
			Fluent:Notify({
				Title = "Auto Equip Bait",
				Content = "Equipped " .. ownedBait .. " - Luck " .. ownedLuck .. "%",
				Duration = 3,
			})
		end)
	end

]],
		text = [[	local lastEquipTime = 0
	local lastBestCheck = 0
	local bestCache = { name = nil, tick = 0 }

	-- Gui lenh trang bi (RemoteFunction hoac RemoteEvent) + thu lai 1 lan neu o hotbar van rong
	local function FireEquip(baitName)
		local ev = EquipBaitEvent
		if not ev then
			return
		end
		local function send()
			pcall(function()
				if ev:IsA("RemoteEvent") then
					ev:FireServer(baitName)
				else
					ev:InvokeServer(baitName)
				end
			end)
		end
		send()
		task.delay(0.3, function()
			local checkEq = GetEquippedBaitName()
			if GetSlot2Quantity() <= 0 and (not checkEq or string.lower(checkEq) ~= string.lower(baitName)) then
				send()
			end
		end)
	end

	function StepAutoEquipBestBait(force)
		if not Config.AutoEquipBestBait and not force then
			return
		end
		local now = os.clock()
		if not force and now - lastBestCheck < 2 then
			return
		end
		lastBestCheck = now

		-- Duong nhanh: dang cam dung mon tot nhat da biet (con so luong) thi khong can quet lai
		if not force and bestCache.name and now - bestCache.tick < 8 then
			if GetEquippedBaitName() == bestCache.name and GetSlot2Quantity() > 0 then
				return
			end
		end

		local bestBait, bestRaw, bestLuck, bestCount = GetBestOwnedBait()
		if not bestBait or bestCount <= 0 then
			bestCache.name = nil
			if force then
				pcall(function()
					Fluent:Notify({
						Title = "Auto Equip Bait",
						Content = "No bait found in inventory",
						Duration = 3,
					})
				end)
			end
			return
		end
		bestCache.name = bestBait
		bestCache.tick = now

		if not force and GetEquippedBaitName() == bestBait and GetSlot2Quantity() > 0 then
			return
		end

		lastEquipTime = now
		FireEquip(bestBait)

		pcall(function()
			Fluent:Notify({
				Title = "Auto Equip Bait",
				Content = "Equipped " .. bestBait .. " - Luck " .. bestLuck .. "%",
				Duration = 3,
			})
		end)
	end

	local lastEquipSelectedTime = 0

	function StepAutoEquipBait(force)
		if not Config.AutoEquipBait and not force then
			return
		end
		local now = os.clock()
		if not force and now - lastEquipSelectedTime < 2 then
			return
		end
		lastEquipSelectedTime = now

		local targetBait = Config.SelectedEquipBait
		if not targetBait or targetBait == "" then
			return
		end

		local curEquipped = GetEquippedBaitName()
		local curQty = GetSlot2Quantity()

		if not force and curEquipped and string.lower(curEquipped) == string.lower(targetBait) and curQty > 0 then
			return
		end

		local ownedBait, ownedRaw, ownedLuck, ownedCount = GetOwnedBaitByName(targetBait)
		if not ownedBait or ownedCount <= 0 then
			if force then
				pcall(function()
					Fluent:Notify({
						Title = "Auto Equip Bait",
						Content = "No " .. tostring(targetBait) .. " found in inventory",
						Duration = 3,
					})
				end)
			end
			return
		end

		FireEquip(ownedBait)

		pcall(function()
			Fluent:Notify({
				Title = "Auto Equip Bait",
				Content = "Equipped " .. ownedBait .. " - Luck " .. ownedLuck .. "%",
				Duration = 3,
			})
		end)
	end

]],
	},
	{
		group = "equip_bait",
		mode = "replace",
		find = [[	LocalPlayer.CharacterAdded:Connect(function()
		lastEquipTime = 0
		lastEquipSelectedTime = 0
]],
		text = [[	LocalPlayer.CharacterAdded:Connect(function()
		lastEquipTime = 0
		lastBestCheck = 0
		lastEquipSelectedTime = 0
		bestCache.name = nil
]],
	},
	{
		group = "autoexec_url",
		mode = "replace",
		find = [[    loadstring(game:HttpGet("https://raw.githubusercontent.com/NoahTyrant/StarCrow/refs/heads/main/Heavyweigh%20Fishing"))()]],
		text = [[    loadstring(game:HttpGet("https://raw.githubusercontent.com/Noyaoehs/heavyweight-fishing-script/refs/heads/main/main.lua"))()]],
	},
	{
		group = "no_autocraft_rod",
		mode = "replace",
		find = [[	AutoCraftRod = false,
]],
		text = [[]],
	},
	{
		group = "no_autocraft_rod",
		mode = "replace",
		find = [[		if Config.AutoCraftRod and Config.SelectedRod ~= "" then
			pcall(function()
				CraftRodEvent:FireServer(Config.SelectedRod)
			end)
		end
]],
		text = [[]],
	},
	{
		group = "no_autocraft_rod",
		mode = "replace",
		find = [[	Tabs.Shop:AddToggle("AutoCraftRodToggle", {
		Title = "Auto Craft Rod",
		Default = Config.AutoCraftRod,
		Callback = function(Value)
			Config.AutoCraftRod = Value
			SaveConfig()
		end,
	})
]],
		text = [[]],
	},
}
