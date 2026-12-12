-- Loader.lua
if game.PlaceId ~= 98502499119821 then
    return warn("[Custom] Sai game, không chạy!")
end

-- Reset biến shared nếu có để tránh lỗi khi load lại
shared.StarCrowT0 = nil 

-- ĐÂY LÀ URL CHÍNH XÁC TỪ ẢNH CỦA MÀY
local MAIN_URL = "https://raw.githubusercontent.com/Noyaoaehs/heavyweight-fishing-script/refs/heads/main/main.lua"

-- THAY ĐỔI URL NÀY THÀNH REPO CỦA MÀY
local CUSTOM_URL = "https://raw.githubusercontent.com/TEN_GITHUB_CUA_MAY/my-heavyweight-custom/refs/heads/main/custom.lua"

local function fetch(url)
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if ok and type(res) == "string" and #res > 0 then return res end
    return nil
end

-- Tải code gốc
local mainSrc = fetch(MAIN_URL)
if not mainSrc then return warn("[Custom] Không tải được main.lua từ Noyaoaehs") end

-- Tải code custom của mày
local customSrc = fetch(CUSTOM_URL) or ""
if customSrc == "" then warn("[Custom] Không tải được custom.lua, chỉ chạy main!") end

-- GHÉP CHUNG 1 CHUNK
local merged = mainSrc .. "\n\n-- ================== CUSTOM CỦA TAO ==================\n" .. customSrc

local fn, err = loadstring(merged, "@MergedScript")
if not fn then
    return warn("[Custom] Lỗi loadstring: " .. tostring(err))
end

fn()
