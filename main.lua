-- StarCrow loader (ban chia nhom): tai script GOC moi nhat cua tac gia, roi va cac chuc nang cua may.
-- Moi chuc nang la 1 NHOM doc lap. Tac gia sua dung cho nhom nao bam vao thi chi nhom do bi bo qua
-- (co thong bao), cac nhom khac van chay. Tac gia cap nhat cho khac -> nhan ngay, khong can lam gi.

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

local function run(fn, label)
	task.spawn(function()
		local ok, runErr = pcall(fn)
		if not ok then
			warn("[StarCrow loader] loi khi chay " .. label .. ": " .. tostring(runErr))
		end
	end)
end

local function runOriginal(original, reason)
	notify(reason)
	local fn, err = loadstring(original)
	if fn then
		run(fn, "original")
	else
		warn("[StarCrow loader] script goc loi bien dich: " .. tostring(err))
	end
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
	local pfn = loadstring(patchSrc)
	if pfn then
		local ok, res = pcall(pfn)
		if ok and type(res) == "table" then
			patches = res
		end
	end
end
if not patches then
	runOriginal(original, "Khong tai duoc patches.lua. Dang chay script goc.")
	return
end

-- 1) Dinh vi tung doan va trong script goc nguyen ban (diem bam phai xuat hien dung 1 lan)
local groupOrder, groupOps, groupFailed = {}, {}, {}
for i, p in ipairs(patches) do
	local g = p.group or "?"
	if not groupOps[g] then
		groupOps[g] = {}
		table.insert(groupOrder, g)
	end
	local s, e = string.find(original, p.find, 1, true)
	local unique = s ~= nil and string.find(original, p.find, e + 1, true) == nil
	if unique then
		local a, b
		if p.mode == "replace" then
			a, b = s, e + 1
		elseif p.mode == "before" then
			a, b = s, s
		else
			a, b = e + 1, e + 1
		end
		table.insert(groupOps[g], { a = a, b = b, text = p.text, seq = i })
	else
		groupFailed[g] = true
	end
end

-- 2) Chon cac nhom hop le, bo nhom khong khop hoac chong lan voi nhom da chon
local accepted = {}
local function conflicts(list)
	for _, o in ipairs(list) do
		for _, r in ipairs(accepted) do
			if o.a < o.b and r.a < r.b then
				if o.a < r.b and r.a < o.b then
					return true
				end
			elseif o.a == o.b and r.a < r.b then
				if o.a > r.a and o.a < r.b then
					return true
				end
			elseif r.a == r.b and o.a < o.b then
				if r.a > o.a and r.a < o.b then
					return true
				end
			end
		end
	end
	return false
end

local active, skipped = {}, {}
for _, g in ipairs(groupOrder) do
	if groupFailed[g] then
		table.insert(skipped, g)
	elseif conflicts(groupOps[g]) then
		table.insert(skipped, g)
	else
		for _, o in ipairs(groupOps[g]) do
			table.insert(accepted, { a = o.a, b = o.b })
		end
		table.insert(active, g)
	end
end

-- 3) Ghep cac nhom hop le vao ban goc
local function build(groups)
	local edits = {}
	for _, g in ipairs(groups) do
		for _, o in ipairs(groupOps[g]) do
			table.insert(edits, o)
		end
	end
	table.sort(edits, function(x, y)
		if x.a ~= y.a then
			return x.a < y.a
		end
		if x.b ~= y.b then
			return x.b < y.b
		end
		return x.seq < y.seq
	end)
	local out, cur = {}, 1
	for _, ed in ipairs(edits) do
		table.insert(out, string.sub(original, cur, ed.a - 1))
		table.insert(out, ed.text)
		cur = ed.b
	end
	table.insert(out, string.sub(original, cur))
	return table.concat(out)
end

local fn, err = loadstring(build(active))
-- Neu van loi cu phap: bo dan nhom cuoi cho toi khi bien dich duoc
while not fn and #active > 0 do
	local removed = table.remove(active)
	table.insert(skipped, removed)
	warn("[StarCrow loader] loi bien dich, bo nhom " .. removed .. ": " .. tostring(err))
	fn, err = loadstring(build(active))
end

if not fn then
	runOriginal(original, "Ban da va loi bien dich. Dang chay script goc.")
	return
end

if #skipped > 0 then
	notify("Script goc da doi, tam tat nhom: " .. table.concat(skipped, ", "))
	warn("[StarCrow loader] nhom bi bo qua: " .. table.concat(skipped, ", "))
end
run(fn, "patched")
