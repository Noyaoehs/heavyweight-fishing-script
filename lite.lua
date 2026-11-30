-- StarCrow Lite: ban nhe cho map PvP. Chi lam 1 viec: tu cam can cau.
-- Khong dung menu, khong tai thu vien, nen vao map la chay ngay.
-- Phim RightControl: bat/tat.

if getgenv then
	if getgenv().StarCrowLiteRunning then
		return
	end
	getgenv().StarCrowLiteRunning = true
end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UIS = game:GetService("UserInputService")
local VIM = nil
pcall(function()
	VIM = game:GetService("VirtualInputManager")
end)

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local LP = Players.LocalPlayer
local enabled = true
local lastTry = 0

local function notify(text)
	pcall(function()
		StarterGui:SetCore("SendNotification", { Title = "StarCrow Lite", Text = text, Duration = 6 })
	end)
end

local function holdingRod(char)
	if char:GetAttribute("Type") == "Fishing Rod" then
		return true
	end
	local tool = char:FindFirstChildWhichIsA("Tool")
	return tool ~= nil and string.find(string.lower(tool.Name), "rod", 1, true) ~= nil
end

local function equipRod(char, hum)
	-- 1) Remote hotbar cua game (o so 1 la can cau)
	local events = RS:FindFirstChild("Events")
	local toggle = events and events:FindFirstChild("ToggleHotbar")
	if toggle and toggle:IsA("RemoteFunction") then
		local ok = pcall(function()
			toggle:InvokeServer("1")
		end)
		if ok then
			return
		end
	end
	-- 2) Tool trong Backpack co ten chua "rod"
	local bp = LP:FindFirstChildOfClass("Backpack")
	if bp then
		for _, tool in ipairs(bp:GetChildren()) do
			if tool:IsA("Tool") and string.find(string.lower(tool.Name), "rod", 1, true) then
				hum:EquipTool(tool)
				return
			end
		end
	end
	-- 3) Bam phim 1
	if VIM then
		pcall(function()
			VIM:SendKeyEvent(true, Enum.KeyCode.One, false, game)
			task.wait(0.05)
			VIM:SendKeyEvent(false, Enum.KeyCode.One, false, game)
		end)
	end
end

UIS.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.RightControl then
		enabled = not enabled
		notify(enabled and "Auto hold rod: ON" or "Auto hold rod: OFF")
	end
end)

notify("Lite loaded (PlaceId " .. tostring(game.PlaceId) .. "). RightCtrl = on/off")

while true do
	task.wait(0.7)
	if enabled then
		pcall(function()
			local char = LP.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not char or not hum or hum.Health <= 0 then
				return
			end
			if holdingRod(char) then
				return
			end
			if os.clock() - lastTry < 1.5 then
				return
			end
			lastTry = os.clock()
			equipRod(char, hum)
		end)
	end
end
