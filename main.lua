-- main.lua : loader. Always downloads the latest ORIGINAL script, then applies the patches from custom.lua.
local ORIGINAL_URL = "https://raw.githubusercontent.com/NoahTyrant/StarCrow/refs/heads/main/Heavyweigh%20Fishing"
local CUSTOM_URL = "https://raw.githubusercontent.com/Noyaoehs/heavyweight-fishing-script/main/custom.lua"

local function fetch(url)
	local ok, res = pcall(function()
		return game:HttpGet(url .. "?t=" .. tostring(os.time()))
	end)
	if ok and type(res) == "string" and #res > 200 then
		return res
	end
	warn("[Loader] Download failed: " .. url .. " | " .. tostring(res))
	return nil
end

local function insertAt(src, pos, text)
	return string.sub(src, 1, pos - 1) .. text .. string.sub(src, pos)
end

local function applyPatch(src, p)
	local s, e = string.find(src, p.find, 1, true)
	if not s then
		return nil, "anchor not found"
	end
	if p.mode == "after" then
		return insertAt(src, e + 1, p.text)
	elseif p.mode == "before" then
		return insertAt(src, s, p.text)
	elseif p.mode == "replace" then
		return string.sub(src, 1, s - 1) .. p.text .. string.sub(src, e + 1)
	end
	return nil, "unknown mode: " .. tostring(p.mode)
end

local original = fetch(ORIGINAL_URL)
if not original then
	error("[Loader] Could not download the original script")
end

local src = original
local customSrc = fetch(CUSTOM_URL)
local patches = nil
if customSrc then
	local fn, err = loadstring(customSrc)
	if fn then
		local ok, res = pcall(fn)
		if ok and type(res) == "table" then
			patches = res
		else
			warn("[Loader] custom.lua run error: " .. tostring(res))
		end
	else
		warn("[Loader] custom.lua compile error: " .. tostring(err))
	end
end

if patches then
	local applied, skipped = 0, 0
	for _, p in ipairs(patches) do
		local candidate, why = applyPatch(src, p)
		if candidate then
			-- compile check: a bad patch is dropped instead of breaking the whole script
			local fn, err = loadstring(candidate)
			if fn then
				src = candidate
				applied = applied + 1
			else
				skipped = skipped + 1
				warn("[Loader] Patch '" .. tostring(p.name) .. "' breaks the script, skipped: " .. tostring(err))
			end
		else
			skipped = skipped + 1
			warn("[Loader] Patch '" .. tostring(p.name) .. "' skipped: " .. tostring(why) .. " (original probably changed)")
		end
	end
	print("[Loader] Patches applied: " .. applied .. ", skipped: " .. skipped)
else
	warn("[Loader] Running ORIGINAL script without custom features")
end

local fn, err = loadstring(src)
if not fn then
	warn("[Loader] Patched script failed to compile, falling back to original: " .. tostring(err))
	fn, err = loadstring(original)
end
if not fn then
	error("[Loader] Original script failed to compile: " .. tostring(err))
end
fn()
