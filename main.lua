-- StarCrow loader: tai script GOC moi nhat cua tac gia, roi va cac chuc nang cua may vao luc chay.
-- Tac gia cap nhat -> may nhan ngay ban moi kem chuc nang cua may.
-- Neu cac doan va khong con khop (tac gia da sua dung cho minh bam vao) thi chay ban goc thuan
-- va bao cho may biet. Luc do gui ban goc moi de tao lai patches.lua.

local ORIGINAL_URL = "https://raw.githubusercontent.com/NoahTyrant/StarCrow/refs/heads/main/Heavyweigh%20Fishing"
local PATCH_URL = "https://raw.githubusercontent.com/Noyaoehs/heavyweight-fishing-script/refs/heads/main/patches.lua"

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local StarterGui = game:GetService("StarterGui")
local function notify(text)
	pcall(function()
		StarterGui:SetCore("SendNotification", { Title = "StarCrow loader", Text = text, Duration = 10 })
	end)
end

local function fetch(url)
	local ok, res = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(res) == "string" and #res > 0 then
		return res
	end
	return nil
end

local function run(src, label)
	local fn, err = loadstring(src)
	if not fn then
		warn("[StarCrow loader] loi bien dich " .. label .. ": " .. tostring(err))
		return false
	end
	task.spawn(function()
		local ok, runErr = pcall(fn)
		if not ok then
			warn("[StarCrow loader] loi khi chay " .. label .. ": " .. tostring(runErr))
		end
	end)
	return true
end

local original = fetch(ORIGINAL_URL)
if not original then
	notify("Khong tai duoc script goc.")
	return
end
original = string.gsub(original, "\r\n", "\n")

local patches = nil
local patchSrc = fetch(PATCH_URL)
if patchSrc then
	local fn = loadstring(patchSrc)
	if fn then
		local ok, res = pcall(fn)
		if ok and type(res) == "table" then
			patches = res
		end
	end
end
if not patches then
	notify("Khong tai duoc patches.lua. Dang chay script goc.")
	run(original, "original")
	return
end

local src = original
local failed = {}
for i, p in ipairs(patches) do
	local s, e = string.find(src, p.old, 1, true)
	if not s or string.find(src, p.old, e + 1, true) then
		table.insert(failed, i)
	else
		src = string.sub(src, 1, s - 1) .. p.new .. string.sub(src, e + 1)
	end
end

if #failed > 0 then
	notify("Script goc da cap nhat: " .. #failed .. "/" .. #patches .. " doan va khong khop. Dang chay script goc.")
	warn("[StarCrow loader] doan va khong khop: " .. table.concat(failed, ", "))
	run(original, "original")
	return
end

if not run(src, "patched") then
	notify("Ban da va bi loi cu phap. Dang chay script goc.")
	run(original, "original")
end
