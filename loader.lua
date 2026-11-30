-- StarCrow loader: tai script nho nay truoc, roi chon ban day du hoac ban nhe tuy map.
-- Dat file nay len GitHub cung thu muc voi main.lua va lite.lua.

local BASE = "https://raw.githubusercontent.com/Noyaoehs/heavyweight-fishing-script/refs/heads/main/"

-- Dien PlaceId cua map PvP (hoac map khac muon dung ban nhe) vao day.
-- Khong biet PlaceId thi de trong: loader tu doan, map nao khong co he thong cua game chinh thi dung ban nhe.
local LITE_PLACE_IDS = {
	-- [1234567890] = true,
}

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local function run(fileName)
	local ok, err = pcall(function()
		loadstring(game:HttpGet(BASE .. fileName))()
	end)
	if not ok then
		warn("[StarCrow loader] " .. fileName .. ": " .. tostring(err))
	end
end

if LITE_PLACE_IDS[game.PlaceId] then
	run("lite.lua")
	return
end

local RS = game:GetService("ReplicatedStorage")
local isMainGame = false
local t0 = os.clock()
repeat
	local events = RS:FindFirstChild("Events")
	if events and events:FindFirstChild("SellFish") and RS:FindFirstChild("Info") and RS:FindFirstChild("Data") then
		isMainGame = true
		break
	end
	task.wait(0.25)
until os.clock() - t0 > 8

run(isMainGame and "main.lua" or "lite.lua")
