-- custom.lua : your own features, applied on top of the original script every time it loads.
-- Each patch: name, mode ("after" | "before" | "replace"), find (anchor text in the original), text.
-- If the original changes and an anchor is no longer found, that patch is skipped (with a warning) instead of breaking everything.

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
		find = "\tAutoSell = false,\n",
		text = [===[	AutoSellFull = false,
	SellFullPercent = 95,
]===],
	},
	{
		name = "auto-sell-full: logic",
		mode = "before",
		find = "local lastTicketQuestTime = 0\n",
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
		find = "\tTabs.Shop:AddSection(\"Buy Bait\")\n",
		text = [===[	Tabs.Shop:AddToggle("AutoSellFullToggle", {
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
}
