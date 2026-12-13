-- patches.lua: cac doan va them vao script goc (tao tu dong). Moi muc: old -> new.
return {
	{
		old = [[local Fluent = loadstring(game:HttpGet("https://raw.githubusercontent.com/NoahTyrant/Fluent-Ui/refs/heads/main/main.lua"))()
pcall(function()
	if Fluent and Fluent.GUI then]],
		new = [[shared.StarCrowT0 = os.clock()
local Fluent = loadstring(game:HttpGet("https://raw.githubusercontent.com/NoahTyrant/Fluent-Ui/refs/heads/main/main.lua"))()
pcall(function()
	if Fluent and Fluent.GUI then]],
	},
	{
		old = [[	AutoSkill = false,
	SkillOrder = { "Z", "X", "C", "V" },
	AutoSell = false,
	AutoSellMethod = "Delay",
	SellDelay = 1,
	SelectedBuyBait = "",
	BuyBaitAmount = 1,
	BuyBaitDelay = 1,]],
		new = [[	AutoSkill = false,
	SkillOrder = { "Z", "X", "C", "V" },
	AutoSell = false,
	AutoSellMethod = "Full",
	SellDelay = 1,
	BagCapacity = 0,
	SelectedBuyBait = "",
	BuyBaitAmount = 1,
	BuyBaitDelay = 1,]],
	},
	{
		old = [[	BaitAmount = 1,
	AutoCraftBait = false,
	SelectedRod = "",
	AutoCraftRod = false,
	SelectedIsland = "",
	SelectedNPC = "",
	SelectedPlayer = "",]],
		new = [[	BaitAmount = 1,
	AutoCraftBait = false,
	SelectedRod = "",
	SelectedIsland = "",
	SelectedNPC = "",
	SelectedPlayer = "",]],
	},
	{
		old = [[	WalkOnWater = false,
	InstantInteract = false,
	HideNameAndID = true,
	HideNameDefaultV2 = true,
	AntiAFK = true,
	FullBright = false,]],
		new = [[	WalkOnWater = false,
	InstantInteract = false,
	HideNameAndID = true,
	WindowWidth = 720,
	WindowHeight = 520,
	HideNameDefaultV2 = true,
	AntiAFK = true,
	FullBright = false,]],
	},
	{
		old = [[	SavedPos = false,
	AutoTPPos = false,
	AutoFarmIsland = false,
	SelectedFarmIsland = "Beginning Isle",
	AutoFarmMaterialBait = false,
	SelectedMaterialBait = "Rainbow Bait",
	SelectedBuyRod = "",
	SelectedSecretRod = "",]],
		new = [[	SavedPos = false,
	AutoTPPos = false,
	AutoFarmIsland = false,
	AutoFarmUseSavedPos = true,
	SelectedFarmIsland = "Beginning Isle",
	AutoFarmMaterialBait = false,
	AutoCraftMaterialBait = true,
	SelectedMaterialBait = "Rainbow Bait",
	SelectedBuyRod = "",
	SelectedSecretRod = "",]],
	},
	{
		old = [[	AutoHopWeather = false,
	SelectedWeather = "Thunderstorm",
	AutoHopSacredBeast = false,
	FilterFishEnabled = false,
	FilterFishTarget = {},
	BossHitDelay = 15,]],
		new = [[	AutoHopWeather = false,
	SelectedWeather = "Thunderstorm",
	AutoHopSacredBeast = false,
	AutoHopTaoist = false,
	AutoRecover = false,
	StuckMinutes = 5,
	TaoistScanSeconds = 8,
	FilterFishEnabled = false,
	FilterFishTarget = {},
	BossHitDelay = 15,]],
	},
	{
		old = [[	UpgradeCharacterDelay = 5,
	WebhookUrl = "",
	WebhookSacredBeast = false,
	WebhookWeather = false,
	WebhookMaoshan = false,
	WebhookTaoist = false,]],
		new = [[	UpgradeCharacterDelay = 5,
	WebhookUrl = "",
	WebhookSacredBeast = false,
	AutoCheckSacredBeast = false,
	SacredCheckInterval = 3,
	WebhookWeather = false,
	WebhookMaoshan = false,
	WebhookTaoist = false,]],
	},
	{
		old = [[}

local SAVE_FOLDER = "StarCrowHub"
local SAVE_FILE = SAVE_FOLDER .. "/Heavyweigh Fishing.json"

local function SaveConfig()
	pcall(function()]],
		new = [[}

local SAVE_FOLDER = "StarCrowHub"
local LEGACY_SAVE_FILE = SAVE_FOLDER .. "/Heavyweigh Fishing.json"
local SAVE_FILE = SAVE_FOLDER .. "/Heavyweigh Fishing_" .. tostring(LocalPlayer.UserId) .. ".json"

local function SaveConfig()
	pcall(function()]],
	},
	{
		old = [[

local function LoadConfig()
	pcall(function()
		if isfile(SAVE_FILE) then
			local decoded = HttpService:JSONDecode(readfile(SAVE_FILE))
			for k, v in pairs(decoded) do
				if Config[k] ~= nil then
					Config[k] = v]],
		new = [[

local function LoadConfig()
	pcall(function()
		local srcFile = nil
		if isfile(SAVE_FILE) then
			srcFile = SAVE_FILE
		elseif isfile(LEGACY_SAVE_FILE) then
			srcFile = LEGACY_SAVE_FILE
		end
		if srcFile then
			local decoded = HttpService:JSONDecode(readfile(srcFile))
			for k, v in pairs(decoded) do
				if Config[k] ~= nil then
					Config[k] = v]],
	},
	{
		old = [[	end
	Config.SkillOrder = filtered
end
if Config.AutoSellMethod ~= "Spam" and Config.AutoSellMethod ~= "Delay" then
	Config.AutoSellMethod = "Delay"
end
if type(Config.FilterFishTarget) == "string" then
	if Config.FilterFishTarget ~= "" then
		Config.FilterFishTarget = { Config.FilterFishTarget }]],
		new = [[	end
	Config.SkillOrder = filtered
end
if Config.AutoSellMethod ~= "Full" and Config.AutoSellMethod ~= "Spam" and Config.AutoSellMethod ~= "Delay" then
	Config.AutoSellMethod = "Full"
end
Config.BagCapacity = math.max(0, math.floor(tonumber(Config.BagCapacity) or 0))
if type(Config.FilterFishTarget) == "string" then
	if Config.FilterFishTarget ~= "" then
		Config.FilterFishTarget = { Config.FilterFishTarget }]],
	},
	{
		old = [[end

local function NotifySacredBeastWebhook(dialogueText, islandName)
	if not Config.WebhookSacredBeast then
		return false
	end
	local lower = string.lower(dialogueText or "")]],
		new = [[end

local function NotifySacredBeastWebhook(dialogueText, islandName)
	if not Config.WebhookSacredBeast and not Config.AutoCheckSacredBeast then
		return false
	end
	local lower = string.lower(dialogueText or "")]],
	},
	{
		old = [[	if BossState.IsPriorityActive(char) then
		return
	end
	local targetCF = GetIslandFarmCFrame()
	if not targetCF then
		return
	end]],
		new = [[	if BossState.IsPriorityActive(char) then
		return
	end
	local targetCF = (Config.AutoFarmUseSavedPos and GetSavedCFrame()) or GetIslandFarmCFrame()
	if not targetCF then
		return
	end]],
	},
	{
		old = [[				matchedName = true
			end
		end
		if matchedName then
			count = count + 1
		end
	end]],
		new = [[				matchedName = true
			end
		end
		if matchedName and not string.find(rawName, "Favorite", 1, true) then
			count = count + 1
		end
	end]],
	},
	{
		old = [[end

local lastMatNotifyTick = 0
local function StepAutoFarmMaterialBait(char)
	if not Config.AutoFarmMaterialBait or IsCheckingSacredBeast or IsBuyingSecretRod then
		isMaterialFarmCastingAllowed = false]],
		new = [[end

local lastMatNotifyTick = 0
local lastMatCraftTick = 0
local function StepAutoFarmMaterialBait(char)
	if not Config.AutoFarmMaterialBait or IsCheckingSacredBeast or IsBuyingSecretRod then
		isMaterialFarmCastingAllowed = false]],
	},
	{
		old = [[		isMaterialFarmCastingAllowed = false
		currentMaterialTargets = {}
		return
	end

	local curWeather = string.lower(tostring(workspace:GetAttribute("Weather") or ""))]],
		new = [[		isMaterialFarmCastingAllowed = false
		currentMaterialTargets = {}
		return
	end

	if Config.AutoCraftMaterialBait then
		local nowCraft = os.clock()
		if nowCraft - lastMatCraftTick >= 3 then
			local ready = true
			for _, item in ipairs(recipe) do
				if GetMaterialFishCount(item.name) < 1 then
					ready = false
					break
				end
			end
			if ready then
				lastMatCraftTick = nowCraft
				pcall(function()
					CraftBaitEvent:FireServer(selectedBait, 1)
				end)
			end
		end
	end

	local curWeather = string.lower(tostring(workspace:GetAttribute("Weather") or ""))]],
	},
	{
		old = [[	return nil, skillsFolder
end

local function FindSkillButton(key)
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

local function IsGameAllowingSkill(char)]],
		new = [[	return nil, skillsFolder
end

local FindSkillButton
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

local function IsGameAllowingSkill(char)]],
	},
	{
		old = [[end

pcall(function()
	local function HookGui(pg)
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
	end]],
		new = [[end

pcall(function()
	local hookedPg = setmetatable({}, { __mode = "k" })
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
	end]],
	},
	{
		old = [[		if dName == "God" or dName == "Lamp" or (dName == "" and aName == "") then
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

		local dLower = string.lower(string.gsub(dName, "%s+", ""))
		local aLower = string.lower(string.gsub(aName, "%s+", ""))
]],
		new = [[		if dName == "God" or dName == "Lamp" or (dName == "" and aName == "") then
			return
		end
		local dLower = string.lower(string.gsub(dName, "%s+", ""))
		local aLower = string.lower(string.gsub(aName, "%s+", ""))
]],
	},
	{
		old = [[					break
				end
			end
		end

		if isMao then]],
		new = [[					break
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

		if isMao then]],
	},
	{
		old = [[	end
end)

local lastSellTime = 0
local lastBuyBaitTime = 0
local RemotesFolder = ReplicatedStorage:FindFirstChild("Remotes")]],
		new = [[	end
end)

local BagSell = {}
do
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

local lastSellTime = 0
local lastBuyBaitTime = 0
local RemotesFolder = ReplicatedStorage:FindFirstChild("Remotes")]],
	},
	{
		old = [[		if Config.AutoSell then
			local shouldSell = false
			local now = os.clock()
			if Config.AutoSellMethod == "Spam" then
				if now - lastSellTime >= 1 then
					shouldSell = true
				end]],
		new = [[		if Config.AutoSell then
			local shouldSell = false
			local now = os.clock()
			if Config.AutoSellMethod == "Full" then
				shouldSell = BagSell.ShouldSell(now)
			elseif Config.AutoSellMethod == "Spam" then
				if now - lastSellTime >= 1 then
					shouldSell = true
				end]],
	},
	{
		old = [[			end
			if shouldSell then
				lastSellTime = now
				pcall(function()
					SellFish:FireServer("All")
				end)]],
		new = [[			end
			if shouldSell then
				lastSellTime = now
				BagSell.MarkSold(now)
				pcall(function()
					SellFish:FireServer("All")
				end)]],
	},
	{
		old = [[					Config.SelectedBait,
					math.max(1, math.floor(tonumber(Config.BaitAmount) or 1))
				)
			end)
		end
		if Config.AutoCraftRod and Config.SelectedRod ~= "" then
			pcall(function()
				CraftRodEvent:FireServer(Config.SelectedRod)
			end)
		end
	end]],
		new = [[					Config.SelectedBait,
					math.max(1, math.floor(tonumber(Config.BaitAmount) or 1))
				)
			end)
		end
	end]],
	},
	{
		old = [[		return count or 0
	end

	local function GetBaitLuck(cleanName)
		local infoBait = Info and Info:FindFirstChild("Bait")
		if not infoBait or not cleanName or cleanName == "" then
			return 0
		end
		local mod = infoBait:FindFirstChild(cleanName)]],
		new = [[		return count or 0
	end

	local luckCache = {}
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
		local mod = infoBait:FindFirstChild(cleanName)]],
	},
	{
		old = [[			end
			luck = num or 0
		end
		return luck
	end

	local function GetBestOwnedBait()]],
		new = [[			end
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

	local function GetBestOwnedBait()]],
	},
	{
		old = [[		if not pData then
			return nil
		end
		local infoBait = Info and Info:FindFirstChild("Bait")
		if not infoBait then
			return nil
		end
]],
		new = [[		if not pData then
			return nil
		end
		local set = GetBaitSet()
		if next(set) == nil then
			return nil
		end
]],
	},
	{
		old = [[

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
]],
		new = [[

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
]],
	},
	{
		old = [[		local invFolder = pData:FindFirstChild("Inventory")
		if invFolder then
			for _, child in ipairs(invFolder:GetChildren()) do
				local clean = CleanBaitName(child.Name)
				if infoBait:FindFirstChild(clean) then
					local cnt = GetSafeItemCount(child)
					if cnt <= 0 then
						cnt = 1]],
		new = [[		local invFolder = pData:FindFirstChild("Inventory")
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
						cnt = 1]],
	},
	{
		old = [[	end

	local lastEquipTime = 0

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
					Fluent:Notify({]],
		new = [[	end

	local lastEquipTime = 0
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
					Fluent:Notify({]],
	},
	{
		old = [[			end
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
			Fluent:Notify({]],
		new = [[			end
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
			Fluent:Notify({]],
	},
	{
		old = [[		if not force and now - lastEquipSelectedTime < 2 then
			return
		end

		local targetBait = Config.SelectedEquipBait
		if not targetBait or targetBait == "" then]],
		new = [[		if not force and now - lastEquipSelectedTime < 2 then
			return
		end
		lastEquipSelectedTime = now

		local targetBait = Config.SelectedEquipBait
		if not targetBait or targetBait == "" then]],
	},
	{
		old = [[			return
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
			Fluent:Notify({]],
		new = [[			return
		end

		FireEquip(ownedBait)

		pcall(function()
			Fluent:Notify({]],
	},
	{
		old = [[

	LocalPlayer.CharacterAdded:Connect(function()
		lastEquipTime = 0
		lastEquipSelectedTime = 0
	end)
end)()
]],
		new = [[

	LocalPlayer.CharacterAdded:Connect(function()
		lastEquipTime = 0
		lastBestCheck = 0
		lastEquipSelectedTime = 0
		bestCache.name = nil
	end)
end)()
]],
	},
	{
		old = [[		local list = {}
		local seen = {}
		local invFolder = Info and Info:FindFirstChild("Inventory")
		local rarityMod = Info and (Info:FindFirstChild("FishingAreaRarity") or Info:WaitForChild("FishingAreaRarity", 3))
		if rarityMod and rarityMod:IsA("ModuleScript") then
			local rarityData = GetModuleData(rarityMod)
			if type(rarityData) == "table" then]],
		new = [[		local list = {}
		local seen = {}
		local invFolder = Info and Info:FindFirstChild("Inventory")
		local rarityMod = Info and (Info:FindFirstChild("FishingAreaRarity") or Info:WaitForChild("FishingAreaRarity", 0.5))
		if rarityMod and rarityMod:IsA("ModuleScript") then
			local rarityData = GetModuleData(rarityMod)
			if type(rarityData) == "table" then]],
	},
	{
		old = [[		end
	end)

	local Window = Fluent:CreateWindow({
		Title = "StarCrow Hub",
		SubTitle = " | Heavyweigh Fishing",
		TabWidth = 130,
		Size = UDim2.fromOffset(460, 400),
		Acrylic = false,
		Theme = "Amethyst",
		MinimizeKey = Enum.KeyCode.LeftControl,]],
		new = [[		end
	end)

	print(string.format("[StarCrow] before window: %.2fs", os.clock() - (shared.StarCrowT0 or os.clock())))
	local Window = Fluent:CreateWindow({
		Title = "StarCrow Hub",
		SubTitle = " | Heavyweigh Fishing",
		TabWidth = 160,
		Size = UDim2.fromOffset(
			math.clamp(tonumber(Config.WindowWidth) or 720, 460, math.max(460, (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 1280) - 40)),
			math.clamp(tonumber(Config.WindowHeight) or 520, 340, math.max(340, (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.Y or 720) - 60))
		),
		Acrylic = false,
		Theme = "Amethyst",
		MinimizeKey = Enum.KeyCode.LeftControl,]],
	},
	{
		old = [[	pcall(function()
		if Fluent and Fluent.GUI then
			Fluent.GUI.DisplayOrder = 5000
		end
	end)
]],
		new = [[	pcall(function()
		if Fluent and Fluent.GUI then
			Fluent.GUI.DisplayOrder = 5000
		end
	end)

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
		old = [[			end
			SaveConfig()
			if Value then
				StepAutoFarmIsland(LocalPlayer.Character)
			end
		end,]],
		new = [[			end
			SaveConfig()
			if Value then
				StepAutoFarmIsland(LocalPlayer.Character)
			end
		end,
	})

	Tabs.Main:AddToggle("AutoFarmUseSavedPosToggle", {
		Title = "Farm At Saved Position",
		Default = Config.AutoFarmUseSavedPos,
		Callback = function(Value)
			Config.AutoFarmUseSavedPos = Value
			SaveConfig()
			if Value and Config.AutoFarmIsland then
				StepAutoFarmIsland(LocalPlayer.Character)
			end
		end,]],
	},
	{
		old = [[		end
	end

	pcall(function()
		local inv = PlayerData and PlayerData:WaitForChild("Inventory", 5)
		if inv then
			inv.ChildAdded:Connect(function(child)]],
		new = [[		end
	end

	task.spawn(pcall, function()
		local inv = PlayerData and PlayerData:WaitForChild("Inventory", 5)
		if inv then
			inv.ChildAdded:Connect(function(child)]],
	},
	{
		old = [[			if Value then
				StepAutoFarmMaterialBait(LocalPlayer.Character)
			end
		end,
	})
]],
		new = [[			if Value then
				StepAutoFarmMaterialBait(LocalPlayer.Character)
			end
		end,
	})

	Tabs.Main:AddToggle("AutoCraftMaterialBaitToggle", {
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
		old = [[

		local function scanContainer(container)
			pcall(function()
				for _, v in ipairs(container:GetDescendants()) do
					if isHiding then
						handleTextObject(v)
					end
				end
				local conn = container.DescendantAdded:Connect(function(v)]],
		new = [[

		local function scanContainer(container)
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
				end
				local conn = container.DescendantAdded:Connect(function(v)]],
	},
	{
		old = [[		end

		local function ApplyHideNameAndID(enabled)
			if enabled and isHiding and #hideConnections > 0 then
				return
			end
			isHiding = enabled]],
		new = [[		end

		local function ApplyHideNameAndID(enabled)
			if enabled and isHiding then
				return
			end
			isHiding = enabled]],
	},
	{
		old = [[			Callback = function(Value)
				Config.HideNameAndID = Value
				SaveConfig()
				ApplyHideNameAndID(Value)
			end,
		})
	end
	(function()
		local savedUltraProps = setmetatable({}, { __mode = "k" })
		local ultraConns = {}]],
		new = [[			Callback = function(Value)
				Config.HideNameAndID = Value
				SaveConfig()
				task.spawn(ApplyHideNameAndID, Value)
			end,
		})
	end

	(function()
		local savedUltraProps = setmetatable({}, { __mode = "k" })
		local ultraConns = {}]],
	},
	{
		old = [[

	Tabs.Shop:AddDropdown("AutoSellMethodDropdown", {
		Title = "Sell Method",
		Values = { "Spam", "Delay" },
		Default = (Config.AutoSellMethod == "Spam" or Config.AutoSellMethod == "Delay") and Config.AutoSellMethod or "Delay",
		Multi = false,
		Callback = function(Value)
			Config.AutoSellMethod = Value or "Delay"
			SaveConfig()
		end,
	})]],
		new = [[

	Tabs.Shop:AddDropdown("AutoSellMethodDropdown", {
		Title = "Sell Method",
		Values = { "Full", "Spam", "Delay" },
		Default = (Config.AutoSellMethod == "Full" or Config.AutoSellMethod == "Spam" or Config.AutoSellMethod == "Delay") and Config.AutoSellMethod or "Full",
		Multi = false,
		Callback = function(Value)
			Config.AutoSellMethod = Value or "Full"
			SaveConfig()
		end,
	})]],
	},
	{
		old = [[		Callback = function(Value)
			Config.SellDelay = Value
			SaveConfig()
		end,
	})
]],
		new = [[		Callback = function(Value)
			Config.SellDelay = Value
			SaveConfig()
		end,
	})

	Tabs.Shop:AddSlider("BagCapacitySlider", {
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
				Fluent:Notify({ Title = "Bag", Content = BagSell.Report(), Duration = 5 })
			end)
		end,
	})
]],
	},
	{
		old = [[			end,
		})
	end

	Tabs.Shop:AddToggle("AutoCraftRodToggle", {
		Title = "Auto Craft Rod",
		Default = Config.AutoCraftRod,
		Callback = function(Value)
			Config.AutoCraftRod = Value
			SaveConfig()
		end,
	})

	Tabs.Shop:AddButton({
		Title = "Craft Rod",]],
		new = [[			end,
		})
	end

	Tabs.Shop:AddButton({
		Title = "Craft Rod",]],
	},
	{
		old = [[			if hasQueuedTeleport then
				return
			end
			if not (Config.AutoExe or Config.AutoHopSacredBeast or Config.AutoHopWeather) then
				return
			end
			local queueFn = (syn and syn.queue_on_teleport)]],
		new = [[			if hasQueuedTeleport then
				return
			end
			if not (Config.AutoExe or Config.AutoHopSacredBeast or Config.AutoHopWeather or Config.AutoHopTaoist or Config.AutoRecover) then
				return
			end
			local queueFn = (syn and syn.queue_on_teleport)]],
	},
	{
		old = [=[    repeat task.wait(0.5) until workspace:FindFirstChild("Terrain") and (#workspace:GetChildren() > 10)
    repeat task.wait(0.5) until game:GetService("Players").LocalPlayer and (game:GetService("Players").LocalPlayer.Character or game:GetService("Players").LocalPlayer.CharacterAdded:Wait())
    task.wait(2)
    loadstring(game:HttpGet("https://raw.githubusercontent.com/NoahTyrant/StarCrow/refs/heads/main/Heavyweigh%20Fishing"))()
end
]])
				end)]=],
		new = [=[    repeat task.wait(0.5) until workspace:FindFirstChild("Terrain") and (#workspace:GetChildren() > 10)
    repeat task.wait(0.5) until game:GetService("Players").LocalPlayer and (game:GetService("Players").LocalPlayer.Character or game:GetService("Players").LocalPlayer.CharacterAdded:Wait())
    task.wait(2)
    loadstring(game:HttpGet("https://raw.githubusercontent.com/Noyaoehs/heavyweight-fishing-script/refs/heads/main/main.lua"))()
end
]])
				end)]=],
	},
	{
		old = [[					end)
					task.wait(5)
					isHoppingServer = false
					if Config.AutoHopSacredBeast or Config.AutoHopWeather then
						DoServerHop(mode)
					end
				else]],
		new = [[					end)
					task.wait(5)
					isHoppingServer = false
					if Config.AutoHopSacredBeast or Config.AutoHopWeather or Config.AutoHopTaoist then
						DoServerHop(mode)
					end
				else]],
	},
	{
		old = [[				end,
			})

			task.spawn(function()
				task.wait(2.5)
				if not Config.AutoHopSacredBeast then]],
		new = [[				end,
			})

			do
				local lastKey = ""
				local loopRunning = false

				local function IsBusy()
					return (FishingGui and FishingGui.Visible)
						or BossState.inFight
						or BossState.IsBossFightVisual(cachedChar, false)
				end

				local function RunOneCheck()
					local waited = 0
					while Config.AutoCheckSacredBeast and IsBusy() and waited < 90 do
						task.wait(1)
						waited = waited + 1
					end
					if not Config.AutoCheckSacredBeast or IsCheckingSacredBeast then
						return
					end
					IsCheckingSacredBeast = true
					local c = cachedChar or LocalPlayer.Character
					local h = (c and c:FindFirstChild("HumanoidRootPart")) or cachedHrp
					local backCF = h and h.CFrame
					local okc, _, chuText = pcall(CheckChuTianjiaoDialogue, 3.5)
					pcall(function()
						local pg = LocalPlayer:FindFirstChild("PlayerGui")
						local d = pg and pg.MainGui.Menu.Dialogue
						if d then
							d.Visible = false
						end
					end)
					local c2 = cachedChar or LocalPlayer.Character
					local h2 = (c2 and c2:FindFirstChild("HumanoidRootPart")) or cachedHrp
					if backCF and h2 then
						h2.CFrame = backCF
					end
					IsCheckingSacredBeast = false
					if not okc then
						return
					end
					if IsSacredBeastAppeared(chuText) then
						local _, islandName = GetSacredBeastIslandCFrame(chuText)
						local key = tostring(islandName) .. "|" .. tostring(chuText)
						if key ~= lastKey then
							lastKey = key
							NotifySacredBeastWebhook(chuText, islandName)
							pcall(function()
								Fluent:Notify({
									Title = "Sacred Beast",
									Content = "Found at " .. tostring(islandName) .. " - sent to Discord",
									Duration = 6,
								})
							end)
						end
					else
						lastKey = ""
					end
				end

				local function StartAutoCheckLoop()
					if loopRunning then
						return
					end
					loopRunning = true
					task.spawn(function()
						while Config.AutoCheckSacredBeast do
							if not Config.AutoHopSacredBeast then
								pcall(RunOneCheck)
							end
							local waitSec = math.max(1, tonumber(Config.SacredCheckInterval) or 3) * 60
							local t0 = os.clock()
							while Config.AutoCheckSacredBeast and (os.clock() - t0) < waitSec do
								task.wait(1)
							end
						end
						loopRunning = false
					end)
				end

				Tabs.Server:AddToggle("AutoCheckSacredBeastToggle", {
					Title = "Auto Check Sacred Beast (Discord)",
					Default = Config.AutoCheckSacredBeast,
					Callback = function(Value)
						Config.AutoCheckSacredBeast = Value
						SaveConfig()
						if Value then
							if (Config.WebhookUrl or "") == "" then
								pcall(function()
									Fluent:Notify({
										Title = "Sacred Beast",
										Content = "Set Webhook URL in Webhook tab first!",
										Duration = 5,
									})
								end)
							end
							lastKey = ""
							StartAutoCheckLoop()
						end
					end,
				})

				Tabs.Server:AddSlider("SacredCheckIntervalSlider", {
					Title = "Auto Check Interval Min",
					Default = Config.SacredCheckInterval or 3,
					Min = 1,
					Max = 30,
					Rounding = 0,
					Callback = function(Value)
						Config.SacredCheckInterval = Value
						SaveConfig()
					end,
				})

				if Config.AutoCheckSacredBeast then
					task.delay(30, StartAutoCheckLoop)
				end
			end

			task.spawn(function()
				task.wait(2.5)
				if not Config.AutoHopSacredBeast then]],
	},
	{
		old = [[					if Config.AutoHopSacredBeast and DoServerHop then
						DoServerHop("random")
					end
				end
			end)
		end]],
		new = [[					if Config.AutoHopSacredBeast and DoServerHop then
						DoServerHop("random")
					end
				end
			end)
		end

		Tabs.Server:AddSection("Auto Recover")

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

		Tabs.Server:AddSection("Taoist Hop")

		do
			local AutoHopTaoistToggleObj
			local hopTaoistRunning = false

			local function WaitTaoist(maxSec)
				local t0 = os.clock()
				while Config.AutoHopTaoist and (os.clock() - t0) < maxSec do
					local ok, _, taoist = pcall(FindSpecialEntities)
					if ok and taoist and taoist.pos then
						return taoist
					end
					task.wait(0.5)
				end
				return nil
			end

			local function RunTaoistHop()
				if hopTaoistRunning then
					return
				end
				hopTaoistRunning = true
				repeat
					task.wait(0.5)
				until game:IsLoaded() or not Config.AutoHopTaoist
				local w0 = os.clock()
				while Config.AutoHopTaoist and not LocalPlayer.Character and (os.clock() - w0) < 20 do
					task.wait(0.5)
				end
				task.wait(2)
				local taoist = WaitTaoist(Config.TaoistScanSeconds or 8)
				if not Config.AutoHopTaoist then
					hopTaoistRunning = false
					return
				end
				if taoist then
					Config.AutoHopTaoist = false
					SaveConfig()
					if AutoHopTaoistToggleObj then
						pcall(function()
							AutoHopTaoistToggleObj:SetValue(false)
						end)
					end
					local isl = "Unknown"
					pcall(function()
						isl = tostring(GetNearestIslandName(taoist.pos))
					end)
					pcall(function()
						Fluent:Notify({
							Title = "Taoist Hop",
							Content = "Taoist found at " .. isl .. "! Auto Hop stopped.",
							Duration = 8,
						})
					end)
					local url = Config.WebhookUrl or ""
					if url ~= "" then
						task.spawn(function()
							pcall(function()
								SendDiscordWebhook(url, "Taoist Found", "Server has Taoist!", 16776960, {
									{ name = "Island", value = isl, inline = true },
									{ name = "JobId", value = tostring(game.JobId), inline = false },
								})
							end)
						end)
					end
					hopTaoistRunning = false
					return
				end
				local delaySec = Config.HopBossDelay or 5
				pcall(function()
					Fluent:Notify({
						Title = "Taoist Hop",
						Content = "No Taoist here. Hopping in " .. tostring(delaySec) .. "s...",
						Duration = 4,
					})
				end)
				task.wait(delaySec)
				hopTaoistRunning = false
				if Config.AutoHopTaoist and DoServerHop then
					DoServerHop("random")
				end
			end

			AutoHopTaoistToggleObj = Tabs.Server:AddToggle("AutoHopTaoistToggle", {
				Title = "Auto Hop Find Taoist",
				Default = Config.AutoHopTaoist,
				Callback = function(Value)
					Config.AutoHopTaoist = Value
					SaveConfig()
					if Value then
						task.spawn(RunTaoistHop)
					end
				end,
			})

			Tabs.Server:AddSlider("TaoistScanSecondsSlider", {
				Title = "Taoist Scan Seconds",
				Default = Config.TaoistScanSeconds or 8,
				Min = 3,
				Max = 20,
				Rounding = 0,
				Callback = function(Value)
					Config.TaoistScanSeconds = Value
					SaveConfig()
				end,
			})

			task.spawn(function()
				task.wait(3)
				if Config.AutoHopTaoist then
					RunTaoistHop()
				end
			end)
		end]],
	},
	{
		old = [[	end

	Window:SelectTab(1)
end)()
]],
		new = [[	end

	Window:SelectTab(1)
	print(string.format("[StarCrow] UI ready: %.2fs", os.clock() - (shared.StarCrowT0 or os.clock())))
end)()
]],
	},
}
