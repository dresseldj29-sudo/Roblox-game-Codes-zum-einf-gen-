-- Family Roleplay – starter HUD (LocalScript)
-- Place in StarterPlayer/StarterPlayerScripts.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local remotes=ReplicatedStorage:WaitForChild("FamilyRoleplayRemotes",20)
if not remotes then warn("FamilyRoleplay remotes not loaded"); return end

local gui=Instance.new("ScreenGui"); gui.Name="FamilyRoleplayHUD"; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame"); panel.Size=UDim2.fromOffset(260,300); panel.Position=UDim2.new(0,18,0.5,-150)
panel.BackgroundColor3=Color3.fromRGB(15,27,43); panel.BorderSizePixel=0; panel.Parent=gui
local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,12); corner.Parent=panel
local title=Instance.new("TextLabel"); title.Size=UDim2.new(1,-20,0,42); title.Position=UDim2.fromOffset(10,6); title.BackgroundTransparency=1
title.Text="FAMILY ROLEPLAY"; title.TextColor3=Color3.fromRGB(150,210,245); title.Font=Enum.Font.GothamBold; title.TextSize=16; title.Parent=panel
local status=Instance.new("TextLabel"); status.Size=UDim2.new(1,-20,0,40); status.Position=UDim2.fromOffset(10,48); status.BackgroundTransparency=1
status.Text="Willkommen!"; status.TextWrapped=true; status.TextColor3=Color3.new(1,1,1); status.Font=Enum.Font.Gotham; status.TextSize=12; status.Parent=panel
local function call(remoteName,...)
    local remote=remotes:FindFirstChild(remoteName)
    if not remote then status.Text="System noch nicht aktiviert."; return nil end
    local args=table.pack(...)
    local ok,result=pcall(function() return remote:InvokeServer(table.unpack(args,1,args.n)) end)
    if not ok then status.Text="Serverfehler – bitte später erneut versuchen."; warn(result); return nil end
    status.Text=(result and result.error) or (result and result.message) or ((result and result.ok) and "Aktion erfolgreich." or "Aktion nicht möglich.")
    return result
end
local function button(text,y,callback)
    local b=Instance.new("TextButton"); b.Size=UDim2.new(1,-24,0,34); b.Position=UDim2.fromOffset(12,y)
    b.BackgroundColor3=Color3.fromRGB(38,67,91); b.BorderSizePixel=0; b.Text=text; b.TextColor3=Color3.new(1,1,1)
    b.Font=Enum.Font.GothamSemibold; b.TextSize=12; b.Parent=panel
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,7); c.Parent=b
    b.Activated:Connect(callback)
end
button("Bank: 100 $ einzahlen",96,function() call("EconomyAction","Deposit",100) end)
button("Bank: 100 $ abheben",136,function() call("EconomyAction","Withdraw",100) end)
button("Jobs anzeigen",176,function()
    local result=call("JobAction","List")
    if result and result.ok then status.Text="Job: "..tostring(result.current).." | Level "..tostring(result.level).." | XP "..tostring(result.xp) end
end)
button("Verletzungsstatus",216,function()
    local result=call("MedicalAction","Status")
    if result and result.ok then status.Text=result.injury.Active and ("Verletzt – Stufe "..result.injury.Severity) or "Du bist unverletzt." end
end)
button("Familieneinladung annehmen",256,function() call("FamilyAction","Accept") end)
