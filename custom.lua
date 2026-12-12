-- custom.lua
-- Code ở đây chạy CÙNG CHUNK với main.lua, nên mày dùng được mọi thứ của main:
-- Config, Fluent, Events, Players, LocalPlayer, cachedChar, cachedHrp...
-- Nhưng nhớ giới hạn 200 local variables. Khuyên dùng 1 table duy nhất.

print("[Custom] Đã load thành công vào main của Noyaoaehs!")

local Custom = {}

-- ===== VÍ DỤ THÊM TAB UI RIÊNG =====
local ok, tab = pcall(function()
    return Fluent:CreateTab("🔥 Của Tao")
end)

if ok and tab then
    tab:CreateToggle({
        Title = "Bật Auto Rejoin (Ví dụ)",
        CurrentValue = false,
        Callback = function(v)
            Custom.AutoRejoin = v
        end,
    })
    
    -- Ví dụ thêm nút test xem đã hook được Webhook chưa
    tab:CreateButton({
        Title = "Test Webhook",
        Callback = function()
            if Config.WebhookUrl and Config.WebhookUrl ~= "" then
                SendDiscordWebhook(
                    Config.WebhookUrl, 
                    "Test từ Custom", 
                    "Ngon lành, custom đã hoạt động!", 
                    65280, nil
                )
            else
                print("Chưa nhập Webhook URL ở tab chính!")
            end
        end,
    })
end

-- ===== VÍ DỤ LOOP CHỨC NĂNG RIÊNG =====
task.spawn(function()
    while task.wait(1) do
        if not Custom.AutoRejoin then continue end
        -- Logic auto rejoin của mày ở đây
    end
end)
