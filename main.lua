-- StarCrow loader: tai script GOC moi nhat cua tac gia, roi va cac chuc nang cua may vao luc chay.
-- Tac gia cap nhat -> may nhan ngay ban moi kem chuc nang cua may.
-- Neu cac doan va khong con khop (tac gia da sua dung cho minh bam vao) thi chay ban du phong
-- va bao cho may biet, luc do gui ban goc moi de tao tao lai patches.lua.

local ORIGINAL_URL = "https://raw.githubusercontent.com/NoahTyrant/StarCrow/refs/heads/main/Heavyweigh%20Fishing"
local PATCH_URL = "https://raw.githubusercontent.com/Noyaoehs/heavyweight-fishing-script/refs/heads/main/patches.lua"
local FULL_URL = "https://raw.githubusercontent.com/Noyaoehs/heavyweight-fishing-script/refs/heads/main/full.lua"

-- Khi cac doan va khong khop: "original" = chay ban goc thuan (co cap nhat cua tac gia, mat chuc nang cua may)
--                            "full"     = chay ban day du cu cua may (con chuc nang, khong co cap nhat moi)
local FALLBACK = "original"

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

local function runFallback(original, reason)
	notify(reason)
	if FALLBACK == "full" then
		local full = fetch(FULL_URL)
		if full and run(full, "full.lua") then
			return
		end
	end
	if original then
		run(original, "original")
	end
end

local original = fetch(ORIGINAL_URL)
if not original then
	runFallback(nil, "Khong tai duoc script goc. Chay ban du phong.")
	return
end
original = string.gsub(original, "\r\n", "\n")

local patchSrc = fetch(PATCH_URL)
local patches = nil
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
	runFallback(original, "Khong tai duoc patches.lua. Chay ban du phong.")
	return
end

local src = original
local failed = {}
for i, p in ipairs(patches) do
	local s, e = string.find(src, p.old, 1, true)
	if not s then
		table.insert(failed, i)
	else
		local s2 = string.find(src, p.old, e + 1, true)
		if s2 then
			table.insert(failed, i)
		else
			src = string.sub(src, 1, s - 1) .. p.new .. string.sub(src, e + 1)
		end
	end
end

if #failed > 0 then
	runFallback(
		original,
		"Script goc da cap nhat: " .. #failed .. "/" .. #patches .. " doan va khong khop. Dang chay ban du phong."
	)
	warn("[StarCrow loader] doan va khong khop: " .. table.concat(failed, ", "))
	return
end

if not run(src, "patched") then
	runFallback(original, "Ban da va bi loi cu phap. Dang chay ban du phong.")
end
