local prefix = "|cffd6a64cTrue Market Price:|r "
local function message(s) print(prefix .. s) end
local installed = false
local function apply(self)
    local info = self.itemInfo
    if not info or not info.itemID then return end
    local adb = _G.AuctionDB
    local ok, median = pcall(function()
        local house = adb:PlayerHouse()
        local key = info.itemLink and adb:SuffixKey(info.itemLink)
        local p = (key and adb:LastPrice(key, house)) or adb:LastPrice(info.itemID, house)
        return p and p[3]
    end)
    if ok and type(median) == "number" and median > 0 then
        local price = math.floor(median + 0.5)
        self:UpdateSalesPrice(price)
        message("AHDB median applied: " .. price .. " copper.")
    else
        message("No AHDB median; check price manually.")
    end
end
local function install()
    if installed then return end
    local tab = _G.AuctionatorSellingFrame
    local sale = tab and tab.SaleItemFrame
    if not sale or type(sale.UpdateSalesPrice) ~= "function" or type(sale.ProcessCommodityResults) ~= "function" or type(sale.ProcessItemResults) ~= "function" then return end
    hooksecurefunc(sale, "ProcessCommodityResults", apply)
    hooksecurefunc(sale, "ProcessItemResults", apply)
    installed = true
    message("Version 1.0.2 active.")
end
local frame = CreateFrame("Frame")
frame:RegisterEvent("AUCTION_HOUSE_SHOW")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function()
    install()
    if not installed then C_Timer.After(0, install); C_Timer.After(1, install) end
end)
install()
