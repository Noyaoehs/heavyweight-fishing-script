-- custom.lua : your own features, applied on top of the original script every time it loads.
-- Each patch: name, mode ("after" | "before" | "replace"), find (anchor text in the original), text.
-- If the original changes and an anchor is no longer found, that patch is skipped (with a warning) instead of breaking everything.
-- NOTE: "find" strings deliberately avoid trailing "\n" characters, because the original
-- script uses Windows-style "\r\n" line endings; matching on content only (not on the
-- newline itself) makes every patch immune to \n vs \r\n differences.

return {
	{
		name = "robust-fluent-loader",
		mode = "replace",
		find = "local Fluent = loadstring(game:HttpGet(\"https://raw.githubusercontent.com/NoahTyrant/Fluent-Ui/refs/heads/main/main.lua\"))()",
		text = [===[local Fluent = (function()
	local url = "https://raw.githubusercontent.com/NoahTyrant/Fluent-Ui/refs/heads/main/main.lua"
	local okGet, src = pcall(function()
		return game:HttpGet(url)
	end)
	if not okGet or type(src) ~= "string" or #src < 1000 then
		warn("[Custom] Cannot download Fluent: " .. tostring(src))
		return nil
	end
	local fn, err = loadstring(src)
	if not fn then
		warn("[Custom] Fluent compile error: " .. tostring(err))
		return nil
	end
	return fn()
end)()
assert(Fluent, "[Custom] Fluent UI failed to load - see F9 console")]===],
	},
	{
		name = "keep-my-loader-after-server-hop",
		mode = "replace",
		find = "NoahTyrant/StarCrow/refs/heads/main/Heavyweigh%20Fishing",
		text = [===[Noyaoehs/heavyweight-fishing-script/main/main.lua]===],
	},
	{
		name = "auto-sell-full: config",
		mode = "after",
		find = "AutoSell = false,",
		text = [===[

	AutoSellFull = false,
	SellFullPercent = 95,]===],
	},
	{
		name = "auto-sell-full: logic",
		mode = "before",
		find = "local lastTicketQuestTime = 0",
		text = [===[local lastSellFullTick = 0
local lastSellFullWarn = 0

local function GetInventoryUsage()
	local used, maxCap = nil, nil

	pcall(function()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local mg = pg and pg:FindFirstChild("MainGui")
		local menu = mg and mg:FindFirstChild("Menu")
		local invGui = menu and menu:FindFirstChild("Inventory")
		if invGui then
			for _, d in ipairs(invGui:GetDescendants()) do
				if d:IsA("TextLabel") then
					local a, b = string.match(d.Text, "^%s*(%d+)%s*/%s*(%d+)%s*$")
					if a and b and tonumber(b) >= 50 then
						used, maxCap = tonumber(a), tonumber(b)
						break
					end
				end
			end
		end
	end)
	if used and maxCap then
		return used, maxCap
	end

	local pData = PlayerData or (DataFolder and DataFolder:FindFirstChild(tostring(LocalPlayer.UserId)))
	local inv = pData and pData:FindFirstChild("Inventory")
	if not inv then
		return nil, nil
	end
	local count = 0
	for _, child in ipairs(inv:GetChildren()) do
		if not child:IsA("ValueBase") or (tonumber(child.Value) or 1) > 0 then
			count = count + 1
		end
	end
	maxCap = 1000
	for _, n in ipairs({ "MaxInventory", "InventorySize", "InventorySlot", "InventorySlots", "MaxSlot", "Backpack" }) do
		local v = pData:FindFirstChild(n)
		if v and v:IsA("ValueBase") and tonumber(v.Value) and tonumber(v.Value) >= 50 then
			maxCap = tonumber(v.Value)
			break
		end
	end
	return count, maxCap
end

task.spawn(function()
	while task.wait(1) do
		if Config.AutoSellFull then
			local used, cap = GetInventoryUsage()
			if used and cap and cap > 0 then
				local pct = math.clamp(tonumber(Config.SellFullPercent) or 95, 1, 100)
				local threshold = math.max(1, math.floor(cap * pct / 100))
				local now = os.clock()
				if used >= threshold and now - lastSellFullTick >= 5 then
					lastSellFullTick = now
					pcall(function()
						SellFish:FireServer("All")
					end)
					task.wait(1.5)
					local usedAfter = GetInventoryUsage()
					if usedAfter and usedAfter >= used and now - lastSellFullWarn >= 60 then
						lastSellFullWarn = now
						pcall(function()
							Fluent:Notify({
								Title = "Auto Sell Full",
								Content = "Balo vẫn đầy (" .. tostring(usedAfter) .. "/" .. tostring(cap) .. "). Có thể toàn bộ cá đang bị khóa/Favorite!",
								Duration = 5,
							})
						end)
					end
				end
			end
		end
	end
end)

]===],
	},
	{
		name = "auto-sell-full: ui",
		mode = "before",
		find = "Tabs.Shop:AddSection(\"Buy Bait\")",
		text = [===[Tabs.Shop:AddToggle("AutoSellFullToggle", {
		Title = "Auto Sell When Inventory Full",
		Default = Config.AutoSellFull,
		Callback = function(Value)
			Config.AutoSellFull = Value
			SaveConfig()
		end,
	})

	Tabs.Shop:AddSlider("SellFullPercentSlider", {
		Title = "Sell At Inventory %",
		Default = Config.SellFullPercent or 95,
		Min = 50,
		Max = 100,
		Rounding = 0,
		Callback = function(Value)
			Config.SellFullPercent = Value
			SaveConfig()
		end,
	})

	]===],
	},
	{
		-- Save config per Roblox account: "StarCrowHub/Heavyweigh Fishing.json" -> "..._<UserId>.json"
		name = "save-config-per-account",
		mode = "replace",
		find = "local SAVE_FILE = SAVE_FOLDER .. \"/Heavyweigh Fishing.json\"",
		text = [===[local SAVE_FILE = SAVE_FOLDER .. "/Heavyweigh Fishing_" .. tostring(LocalPlayer.UserId) .. ".json"]===],
	},
	{
		-- Adds a real "do I have enough materials?" check for Auto Craft Bait, reusing
		-- the original's own GetMaterialFishCount() inventory-counting logic (it counts
		-- any named item in PlayerData.Inventory, not just fish, so it works for bait
		-- materials too). Reads the bait's Ingredient table from its Info.Bait module and
		-- supports a few common table shapes defensively. If the shape can't be understood,
		-- it fails OPEN (returns true) so it never permanently blocks crafting - the server
		-- still has final say.
		name = "auto-craft-bait: material-check-functions",
		mode = "after",
		find = "local lastBuyBaitTime = 0",
		text = [===[

local BaitIngredientCache = {}

local function GetBaitIngredients(baitName)
	if BaitIngredientCache[baitName] ~= nil then
		local cached = BaitIngredientCache[baitName]
		return cached ~= false and cached or nil
	end
	local mod = nil
	local baitFolder = Info and Info:FindFirstChild("Bait")
	if baitFolder then
		mod = baitFolder:FindFirstChild(baitName)
	end
	if not mod then
		local itemFolder = Info and Info:FindFirstChild("Item")
		if itemFolder then
			mod = itemFolder:FindFirstChild(baitName)
		end
	end
	local data = mod and GetModuleData(mod)
	local ingredient = data and data.Ingredient or nil
	BaitIngredientCache[baitName] = ingredient or false
	return ingredient
end

local function HasEnoughBaitIngredients(baitName)
	local ok, result = pcall(function()
		local ingredient = GetBaitIngredients(baitName)
		if not ingredient or type(ingredient) ~= "table" then
			-- Unknown/hidden recipe shape: don't block, let the server be the judge
			return true
		end

		local function checkOne(name, amount)
			if not name or name == "" then
				return true
			end
			amount = tonumber(amount) or 1
			return GetMaterialFishCount(tostring(name)) >= amount
		end

		local isDict = false
		for k, v in pairs(ingredient) do
			if type(k) == "string" then
				isDict = true
				if not checkOne(k, v) then
					return false
				end
			end
		end
		if isDict then
			return true
		end

		for _, entry in ipairs(ingredient) do
			if type(entry) == "table" then
				local name = entry.Name or entry.Item or entry.ItemName or entry[1]
				local amount = entry.Amount or entry.Count or entry.Qty or entry[2]
				if not checkOne(name, amount) then
					return false
				end
			end
		end
		return true
	end)
	if ok then
		return result
	end
	return true
end
]===],
	},
	{
		-- Gate the existing auto-craft loop behind the material check above.
		name = "auto-craft-bait: only-fire-when-enough-mats",
		mode = "replace",
		find = "if Config.AutoCraftBait and Config.SelectedBait ~= \"\" then",
		text = [===[if Config.AutoCraftBait and Config.SelectedBait ~= "" and HasEnoughBaitIngredients(Config.SelectedBait) then]===],
	},
	{
		-- Keep the Fluent window's size across every script reload, per Roblox account.
		-- Inserted right after Window is created (Window.TitleBar.Frame.Parent is the
		-- original script's own way of reaching the window's main frame, re-used here).
		name = "ui-size-persist",
		mode = "before",
		find = "local DoServerHop",
		text = [===[do
		local UI_STATE_FOLDER = "StarCrowHub"
		local UI_STATE_FILE = UI_STATE_FOLDER .. "/UIState_" .. tostring(LocalPlayer.UserId) .. ".json"

		local function LoadUIState()
			local ok, data = pcall(function()
				if isfile(UI_STATE_FILE) then
					return HttpService:JSONDecode(readfile(UI_STATE_FILE))
				end
			end)
			if ok and type(data) == "table" then
				return data
			end
			return {}
		end

		local function SaveUIState(state)
			pcall(function()
				if not isfolder(UI_STATE_FOLDER) then
					makefolder(UI_STATE_FOLDER)
				end
				writefile(UI_STATE_FILE, HttpService:JSONEncode(state))
			end)
		end

		local uiState = LoadUIState()
		local lastUISave = 0

		local mainFrame = nil
		pcall(function()
			mainFrame = Window and Window.TitleBar and Window.TitleBar.Frame and Window.TitleBar.Frame.Parent
		end)

		if mainFrame and mainFrame:IsA("GuiObject") then
			pcall(function()
				if uiState.Size and tonumber(uiState.Size[1]) and tonumber(uiState.Size[2]) then
					mainFrame.Size = UDim2.fromOffset(uiState.Size[1], uiState.Size[2])
				end
			end)
			mainFrame:GetPropertyChangedSignal("Size"):Connect(function()
				local now = os.clock()
				if now - lastUISave < 1 then
					return
				end
				lastUISave = now
				uiState.Size = { mainFrame.AbsoluteSize.X, mainFrame.AbsoluteSize.Y }
				SaveUIState(uiState)
			end)
		else
			pcall(function()
				Fluent:Notify({
					Title = "UI Size",
					Content = "Không tìm thấy khung cửa sổ để lưu kích thước. Báo lại cho mình để chỉnh.",
					Duration = 5,
				})
			end)
		end
	end

	]===],
	},
}
