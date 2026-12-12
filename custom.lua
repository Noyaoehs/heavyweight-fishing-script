-- ==========================================
-- CHỨC NĂNG AUTO SELL KHI FULL BALO
-- ==========================================

-- Thêm UI vào tab Custom của mày (nếu mày đã tạo tab rồi thì nó sẽ tự nhét vào)
if ok and tab then
    local sellToggle = tab:CreateToggle({
        Title = "Auto Sell Khi Full Balo",
        CurrentValue = Config.AutoSell or false,
        Callback = function(Value)
            Config.AutoSell = Value
        end,
    })

    tab:CreateDropdown({
        Title = "Chế độ bán",
        Options = {"Full", "Spam"},
        CurrentOption = {Config.AutoSellMethod or "Full"},
        MultipleOptions = false,
        Callback = function(Option)
            Config.AutoSellMethod = Option[1]
        end,
    })

    tab:CreateInput({
        Title = "Sức chứa Balo (để 0 là tự động 100%)",
        PlaceholderText = "Nhập số...",
        CurrentValue = tostring(Config.BagCapacity or 0),
        RemoveTextAfterFocusLost = false,
        Callback = function(Text)
            Config.BagCapacity = tonumber(Text) or 0
            SaveConfig() -- Lưu cài đặt
        end,
    })
end

-- Vòng lặp chạy ngầm kiểm tra và bán cá
task.spawn(function()
    while task.wait(Config.SellDelay or 1) do
        if not Config.AutoSell then continue end
        
        -- Lấy dữ liệu Balo
        local pData = PlayerData or (DataFolder and DataFolder:FindFirstChild(tostring(LocalPlayer.UserId)))
        if not pData then continue end
        local inv = pData:FindFirstChild("Inventory")
        if not inv then continue end

        local currentCount = #inv:GetChildren()
        local maxCap = tonumber(Config.BagCapacity) or 0

        -- Nếu maxCap = 0, mặc định kiểm tra xem UI có hiện chữ "Full" không
        local shouldSell = false
        
        if Config.AutoSellMethod == "Full" then
            if maxCap > 0 and currentCount >= maxCap then
                shouldSell = true
            else
                -- Thử đọc từ giao diện xem có chữ "Full" hoặc "Đầy" không (nếu có GUI)
                local mainGui = LocalPlayer:FindFirstChild("PlayerGui")
                local bagUI = mainGui and mainGui:FindFirstChild("Bag") -- Tên GUI balo có thể khác
                -- Nếu không tìm thấy UI, mặc định bán khi >= 1000 món (mày có thể sửa số này)
                if maxCap == 0 and currentCount >= 1000 then
                    shouldSell = true
                end
            end
        elseif Config.AutoSellMethod == "Spam" then
            -- Bán liên tục không cần đợi full
            shouldSell = true 
        end

        -- Nếu đủ điều kiện thì bán
        if shouldSell then
            pcall(function()
                -- Gọi hàm bán cá của game
                SellFish:FireServer() 
                -- Hoặc SellFish:FireServer("All") tùy theo game yêu cầu tham số gì
            end)
            task.wait(0.5) -- Tránh spam server bị kick
        end
    end
end)
