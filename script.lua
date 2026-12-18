if _G.DandysWindCleanup then pcall(_G.DandysWindCleanup) end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local pGui = LocalPlayer:WaitForChild("PlayerGui")

local activeConns, activeThreads, isUnloaded = {}, {}, false
local function trackConn(c) table.insert(activeConns, c) return c end
local function trackThread(fn) local t = task.spawn(fn) table.insert(activeThreads, t) return t end

local Settings = {
    WalkSpeed = 16, SpeedEnabled = false, Noclip = false, Fullbright = false,
    TwistedESP = false, MachineESP = false, ItemESP = false, PlayerESP = false,
    ShowNames = true, ShowDistance = true, AutoSkillcheck = false, AutoFarm = false,
    FunSpin = false, FunMoonJump = false, FunBlindness = false,
    FunDrunkCam = false, FunChaosSpeed = false, FunDisco = false
}

-- =========================================================================
-- [ГОРИЗОНТАЛЬНЫЙ ИНТЕРФЕЙС СО ВКЛАДКАМИ]
-- =========================================================================
local parentGui = (gethui and gethui()) or CoreGui or pGui
if parentGui:FindFirstChild("DandysWindCustom") then parentGui.DandysWindCustom:Destroy() end

local ScreenGui = Instance.new("ScreenGui", parentGui)
ScreenGui.Name = "DandysWindCustom"
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 480, 0, 280)
MainFrame.Position = UDim2.new(0.5, -240, 0.5, -140)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 27)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)
local Stroke = Instance.new("UIStroke", MainFrame)
Stroke.Color = Color3.fromRGB(55, 60, 72)
Stroke.Thickness = 1.5

local TopBar = Instance.new("Frame", MainFrame)
TopBar.Size = UDim2.new(1, 0, 0, 36)
TopBar.BackgroundColor3 = Color3.fromRGB(28, 30, 38)
TopBar.BorderSizePixel = 0
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel", TopBar)
Title.Size = UDim2.new(1, -85, 1, 0)
Title.Position = UDim2.new(0, 14, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "🌸 Dandy's World • WindUI"
Title.TextColor3 = Color3.fromRGB(240, 244, 250)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left

local MinBtn = Instance.new("TextButton", TopBar)
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -66, 0, 4)
MinBtn.BackgroundColor3 = Color3.fromRGB(40, 44, 56)
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.new(1, 1, 1)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 8)

local CloseBtn = Instance.new("TextButton", TopBar)
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -34, 0, 4)
CloseBtn.BackgroundColor3 = Color3.fromRGB(165, 55, 65)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

local Body = Instance.new("Frame", MainFrame)
Body.Size = UDim2.new(1, -12, 1, -44)
Body.Position = UDim2.new(0, 6, 0, 40)
Body.BackgroundTransparency = 1

-- Левая колонка вкладок
local TabBar = Instance.new("Frame", Body)
TabBar.Size = UDim2.new(0, 120, 1, 0)
TabBar.BackgroundColor3 = Color3.fromRGB(25, 27, 34)
TabBar.BorderSizePixel = 0
Instance.new("UICorner", TabBar).CornerRadius = UDim.new(0, 10)
local TabLayout = Instance.new("UIListLayout", TabBar)
TabLayout.Padding = UDim.new(0, 5)
TabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
local TabPad = Instance.new("UIPadding", TabBar)
TabPad.PaddingTop = UDim.new(0, 6)

-- Правая область контента
local ContentArea = Instance.new("Frame", Body)
ContentArea.Size = UDim2.new(1, -128, 1, 0)
ContentArea.Position = UDim2.new(0, 128, 0, 0)
ContentArea.BackgroundTransparency = 1

local dragging, dragStart, startPos
TopBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true dragStart = i.Position startPos = MainFrame.Position
    end
end)
trackConn(UserInputService.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end))
trackConn(UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
end))

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    Body.Visible = not minimized
    MainFrame.Size = minimized and UDim2.new(0, 480, 0, 36) or UDim2.new(0, 480, 0, 280)
    MinBtn.Text = minimized and "+" or "—"
end)

local tabs, tabButtons, toggleRefs = {}, {}, {}
local function switchTab(tabName)
    for name, frame in pairs(tabs) do
        frame.Visible = (name == tabName)
    end
    for name, btn in pairs(tabButtons) do
        btn.BackgroundColor3 = (name == tabName) and Color3.fromRGB(55, 110, 200) or Color3.fromRGB(33, 36, 46)
        btn.TextColor3 = (name == tabName) and Color3.new(1, 1, 1) or Color3.fromRGB(190, 198, 212)
    end
end

local function createTab(name, title)
    local btn = Instance.new("TextButton", TabBar)
    btn.Size = UDim2.new(1, -12, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(33, 36, 46)
    btn.Text = title
    btn.TextColor3 = Color3.fromRGB(190, 198, 212)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local page = Instance.new("ScrollingFrame", ContentArea)
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 3
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    local list = Instance.new("UIListLayout", page)
    list.Padding = UDim.new(0, 6)

    tabs[name] = page
    tabButtons[name] = btn
    btn.MouseButton1Click:Connect(function() switchTab(name) end)
    return page
end

local function createToggle(page, id, text, default, cb)
    local Btn = Instance.new("TextButton", page)
    Btn.Size = UDim2.new(1, -6, 0, 34)
    Btn.BackgroundColor3 = Color3.fromRGB(30, 33, 42)
    Btn.Text = ""
    Btn.AutoButtonColor = false
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)

    local Lbl = Instance.new("TextLabel", Btn)
    Lbl.Size = UDim2.new(1, -56, 1, 0)
    Lbl.Position = UDim2.new(0, 12, 0, 0)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = text
    Lbl.TextColor3 = Color3.fromRGB(225, 230, 240)
    Lbl.Font = Enum.Font.GothamMedium
    Lbl.TextSize = 12
    Lbl.TextXAlignment = Enum.TextXAlignment.Left

    local St = Instance.new("Frame", Btn)
    St.Size = UDim2.new(0, 34, 0, 18)
    St.Position = UDim2.new(1, -44, 0.5, -9)
    St.BackgroundColor3 = default and Color3.fromRGB(80, 190, 120) or Color3.fromRGB(55, 60, 72)
    Instance.new("UICorner", St).CornerRadius = UDim.new(1, 0)

    local state = default
    local function setState(val)
        state = val
        St.BackgroundColor3 = state and Color3.fromRGB(80, 190, 120) or Color3.fromRGB(55, 60, 72)
        cb(state)
    end
    Btn.MouseButton1Click:Connect(function() setState(not state) end)
    if id then toggleRefs[id] = setState end
end

local tabFarm = createTab("Farm", "🤖 Фарм")
local tabESP = createTab("ESP", "👁️ ESP")
local tabMove = createTab("Move", "🏃 Движение")
local tabFun = createTab("Fun", "🎉 Веселье")
switchTab("Farm")

-- =========================================================================
-- [ОЧИСТКА И ВЫГРУЗКА]
-- =========================================================================
local trackedESP, disabledWalls = {}, {}
local function clearESPCat(cat)
    for t, d in pairs(trackedESP) do
        if d.category == cat then
            if t and t.Parent then
                if t:FindFirstChild("WindESP") then t.WindESP:Destroy() end
                if t:FindFirstChild("WindESPTag") then t.WindESPTag:Destroy() end
            end
            trackedESP[t] = nil
        end
    end
end
local function restoreWalls()
    for p, _ in pairs(disabledWalls) do if p and p.Parent then p.CanCollide = true end end
    table.clear(disabledWalls)
end

local function resetVisualsAndPhysics()
    workspace.Gravity = 196.2
    Lighting.Brightness = 1
    Lighting.GlobalShadows = true
    Lighting.FogEnd = 100000
    Lighting.Ambient = Color3.fromRGB(127, 127, 127)
    local cam = workspace.CurrentCamera
    if cam then cam.FieldOfView = 70 end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = 16
        hum.UseJumpPower = true
        hum.JumpPower = 50
    end
end

local function cleanupScript()
    if isUnloaded then return end
    isUnloaded = true
    for k, v in pairs(Settings) do if type(v) == "boolean" then Settings[k] = false end end
    for _, c in ipairs(activeConns) do if c and c.Connected then c:Disconnect() end end
    for _, t in ipairs(activeThreads) do pcall(task.cancel, t) end
    for _, o in ipairs(workspace:GetDescendants()) do
        if o.Name == "WindESP" or o.Name == "WindESPTag" or o.Name == "WindFarmHold" then o:Destroy() end
    end
    restoreWalls()
    resetVisualsAndPhysics()
    pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game) end)
    if ScreenGui then ScreenGui:Destroy() end
end
_G.DandysWindCleanup = cleanupScript
CloseBtn.MouseButton1Click:Connect(cleanupScript)

-- =========================================================================
-- [УТИЛИТЫ ВВОДА, ПЕРЕМЕЩЕНИЯ И ИНВЕНТАРЯ]
-- =========================================================================
local function isVis(g)
    local c = g
    while c and c:IsA("GuiBase2d") do
        if c:IsA("GuiObject") and not c.Visible then return false end
        if c:IsA("ScreenGui") and not c.Enabled then return false end
        c = c.Parent
    end
    return true
end

local function clickGui(btn, hold)
    if not btn or not btn.Parent then return end
    pcall(function()
        if firesignal then
            firesignal(btn.MouseButton1Down)
            if not hold then
                firesignal(btn.MouseButton1Click)
                firesignal(btn.Activated)
                firesignal(btn.MouseButton1Up)
            end
        end
    end)
end

local function getSprintButtons()
    local res = {}
    local hud = pGui:FindFirstChild("HUD")
    if hud then
        local mc = hud:FindFirstChild("MobileControls")
        if mc and mc:FindFirstChild("Sprint") then table.insert(res, mc.Sprint) end
        if hud:FindFirstChild("MobileRun") then table.insert(res, hud.MobileRun) end
    end
    return res
end

local function setFlightHold(root, enabled)
    if not root then return end
    local bv = root:FindFirstChild("WindFarmHold")
    if enabled then
        if not bv then
            bv = Instance.new("BodyVelocity", root)
            bv.Name = "WindFarmHold"
            bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            bv.Velocity = Vector3.zero
        end
    elseif bv then
        bv:Destroy()
    end
end

local function safeFlyTo(targetPos, stopCheckFn)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    if Settings.Noclip and toggleRefs.Noclip then toggleRefs.Noclip(false) end
    setFlightHold(root, true)
    local startPos = root.Position
    local steps = math.clamp(math.ceil((targetPos - startPos).Magnitude / 12), 2, 24)
    for i = 1, steps do
        if isUnloaded or not Settings.AutoFarm or not root.Parent then break end
        if stopCheckFn and stopCheckFn() then break end
        root.CFrame = CFrame.new(startPos:Lerp(targetPos, i / steps))
        root.AssemblyLinearVelocity = Vector3.zero
        task.wait(0.03)
    end
end

local UntouchableItems = { "medkit", "bandage", "health", "heal" }
local MachineOnlyItems = { "instruction", "extraction", "valve", "jumper", "skillcheck", "manual", "wrench" }
local StaminaOnlyItems = { "pop", "bottlepop", "stamina", "soda", "chocolate", "protein" }

local function classifySlotItem(slotBtn)
    local txt = slotBtn.Name:lower()
    for k, v in pairs(slotBtn:GetAttributes()) do txt ..= " " .. tostring(k):lower() .. " " .. tostring(v):lower() end
    local hasIcon = false
    for _, d in ipairs(slotBtn:GetDescendants()) do
        txt ..= " " .. d.Name:lower()
        if d:IsA("TextLabel") then txt ..= " " .. d.Text:lower() end
        if (d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.Image ~= "" and d.Visible then hasIcon = true end
        for k, v in pairs(d:GetAttributes()) do txt ..= " " .. tostring(k):lower() .. " " .. tostring(v):lower() end
    end
    if not hasIcon and txt == slotBtn.Name:lower() then return "empty" end
    for _, w in ipairs(UntouchableItems) do if txt:find(w) then return "keep" end end
    for _, w in ipairs(MachineOnlyItems) do if txt:find(w) then return "machine" end end
    for _, w in ipairs(StaminaOnlyItems) do if txt:find(w) then return "stamina" end end
    return "instant"
end

local slotKeys = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three }
local function useInventorySlot(idx)
    local hud = pGui:FindFirstChild("HUD")
    local slots = hud and hud:FindFirstChild("RightControls") and hud.RightControls:FindFirstChild("Inventory")
        and hud.RightControls.Inventory:FindFirstChild("Margin") and hud.RightControls.Inventory.Margin:FindFirstChild("Slots")
    local btn = slots and slots:FindFirstChild("Slot" .. idx)
    if btn and btn:IsA("GuiButton") then
        clickGui(btn, false)
        pcall(function()
            VirtualInputManager:SendKeyEvent(true, slotKeys[idx], false, game)
            task.wait(0.03)
            VirtualInputManager:SendKeyEvent(false, slotKeys[idx], false, game)
        end)
    end
end

local function isStaminaFull()
    local hud = pGui:FindFirstChild("HUD")
    local stam = hud and hud:FindFirstChild("LeftStatus") and hud.LeftStatus:FindFirstChild("Stamina")
    if stam then
        for _, d in ipairs(stam:GetDescendants()) do
            if d:IsA("Frame") and d.Size.X.Scale > 0 and d.Size.X.Scale < 0.96 then return false end
        end
    end
    return true
end

local function spendTinyStamina()
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    pcall(function() VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game) end)
    for _, b in ipairs(getSprintButtons()) do clickGui(b, true) end
    hum:Move(Vector3.new(1, 0, 0), false)
    task.wait(0.22)
    hum:Move(Vector3.zero, false)
    pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game) end)
    for _, b in ipairs(getSprintButtons()) do pcall(function() if firesignal then firesignal(b.MouseButton1Up) end end) end
end

local function processInventoryByConditions(atMachine)
    local hud = pGui:FindFirstChild("HUD")
    local slots = hud and hud:FindFirstChild("RightControls") and hud.RightControls:FindFirstChild("Inventory")
        and hud.RightControls.Inventory:FindFirstChild("Margin") and hud.RightControls.Inventory.Margin:FindFirstChild("Slots")
    if not slots then return 0 end
    local machineCount = 0
    for i = 1, 3 do
        local s = slots:FindFirstChild("Slot" .. i)
        if s then
            local kind = classifySlotItem(s)
            if kind == "machine" then
                machineCount += 1
                if atMachine then useInventorySlot(i) task.wait(0.2) end
            elseif kind == "stamina" then
                if isStaminaFull() then spendTinyStamina() end
                useInventorySlot(i) task.wait(0.2)
            elseif kind == "instant" then
                useInventorySlot(i) task.wait(0.2)
            end
        end
    end
    return machineCount
end

-- =========================================================================
-- [ПОИСК ОБЪЕКТОВ НА ЭТАЖЕ И УМНЫЙ АВТОФАРМ]
-- =========================================================================
local ignoredItemWords = { "puddle", "ichordecoration", "ichorfx", "landingpuddle", "splatter", "stain", "decal", "effect", "particle", "trail" }
local function isValidPickupItem(obj)
    local lower = obj.Name:lower()
    for _, bad in ipairs(ignoredItemWords) do if lower:find(bad) then return false end end
    if obj:IsA("BasePart") and obj.Transparency >= 0.95 and not obj:FindFirstChildWhichIsA("TouchTransmitter") and not obj:FindFirstChildWhichIsA("ProximityPrompt") then
        return false
    end
    return true
end

local function isPlayerChar(m)
    for _, p in ipairs(Players:GetPlayers()) do if p.Character == m then return true end end
    return false
end

local function getFloorTwisteds()
    local list, cr = {}, workspace:FindFirstChild("CurrentRoom")
    if not cr then return list end
    for _, obj in ipairs(cr:GetDescendants()) do
        if (obj:IsA("Folder") or obj:IsA("Model")) and (obj.Name == "Monsters" or obj.Name == "Twisteds" or obj.Name == "Enemies") then
            for _, m in ipairs(obj:GetChildren()) do if m:IsA("Model") and not isPlayerChar(m) then table.insert(list, m) end end
        end
    end
    return list
end

local function isTwistedNearPos(pos, radius)
    for _, m in ipairs(getFloorTwisteds()) do
        local p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
        if p and (p.Position - pos).Magnitude <= radius then return true end
    end
    return false
end

local function isMachineDone(gen)
    local prog = gen:GetAttribute("Progress") or gen:GetAttribute("Completion") or gen:GetAttribute("Amount")
    local maxP = gen:GetAttribute("MaxProgress") or gen:GetAttribute("Required") or 100
    if type(prog) == "number" and prog >= maxP then return true end
    if gen:GetAttribute("Completed") == true or gen:GetAttribute("Finished") == true then return true end
    local pp = gen:FindFirstChildWhichIsA("ProximityPrompt", true)
    return pp and not pp.Enabled or false
end

local function isConniePossessing(gen)
    for k, v in pairs(gen:GetAttributes()) do
        local s = (tostring(k) .. tostring(v)):lower()
        if (s:find("connie") or s:find("possess") or s:find("haunt")) and (v == true or tostring(v):lower():find("connie")) then return true end
    end
    for _, d in ipairs(gen:GetDescendants()) do
        local n = d.Name:lower()
        if n:find("connie") or n:find("ghost") or n:find("haunt") then return true end
    end
    return false
end

local function getFloorGenerators()
    local list, cr = {}, workspace:FindFirstChild("CurrentRoom")
    if not cr then return list end
    for _, obj in ipairs(cr:GetDescendants()) do
        if obj:IsA("Model") and (obj.Name == "Generator" or obj:GetAttribute("MinigameType") ~= nil) then table.insert(list, obj) end
    end
    return list
end

local function getFloorItems()
    local list, cr = {}, workspace:FindFirstChild("CurrentRoom")
    if not cr then return list end
    for _, f in ipairs(cr:GetDescendants()) do
        if (f:IsA("Folder") or f:IsA("Model")) and f.Name == "Items" then
            for _, it in ipairs(f:GetChildren()) do if isValidPickupItem(it) then table.insert(list, it) end end
        end
    end
    return list
end

local researchedTwisteds, currentFloorTag = {}, nil
trackThread(function()
    while not isUnloaded and task.wait(0.2) do
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not Settings.AutoFarm or not root then
            if root then setFlightHold(root, false) end
            continue
        end

        local cr = workspace:FindFirstChild("CurrentRoom")
        local floorObj = cr and cr:GetChildren()[1]
        if floorObj ~= currentFloorTag then currentFloorTag = floorObj table.clear(researchedTwisteds) end
        if not Settings.AutoSkillcheck and toggleRefs.AutoSkillcheck then toggleRefs.AutoSkillcheck(true) end

        if processInventoryByConditions(false) >= 3 then
            Title.Text = "🤖 Сумка полна: трачу бусты..."
            for _, gen in ipairs(getFloorGenerators()) do
                if not Settings.AutoFarm then break end
                if not isMachineDone(gen) and not isConniePossessing(gen) and not isTwistedNearPos(gen:GetPivot().Position, 26) then
                    safeFlyTo(gen:GetPivot().Position + Vector3.new(0, 2, 0))
                    processInventoryByConditions(true)
                    break
                end
            end
            continue
        end

        local items = getFloorItems()
        if #items > 0 then
            local targetItem = items[1]
            local part = targetItem:IsA("BasePart") and targetItem or (targetItem.PrimaryPart or targetItem:FindFirstChildWhichIsA("BasePart", true))
            if part then
                if isTwistedNearPos(part.Position, 20) then
                    Title.Text = "🤖 Жду отхода Твистеда от лута..."
                    safeFlyTo(root.Position + Vector3.new(0, 24, 0))
                    task.wait(0.5)
                    continue
                end
                Title.Text = "🤖 Собираю лут (" .. #items .. " ост.)"
                safeFlyTo(part.Position + Vector3.new(0, 1.5, 0), function() return isTwistedNearPos(part.Position, 16) end)
                local hud = pGui:FindFirstChild("HUD")
                local interactBtn = hud and hud:FindFirstChild("MobileControls") and hud.MobileControls:FindFirstChild("Interact")
                for _ = 1, 3 do
                    if not targetItem.Parent or not Settings.AutoFarm then break end
                    for _, d in ipairs(targetItem:GetDescendants()) do
                        if d:IsA("ProximityPrompt") then
                            pcall(function() if fireproximityprompt then fireproximityprompt(d) else d:InputHoldBegin() task.wait(0.08) d:InputHoldEnd() end end)
                        elseif d:IsA("TouchTransmitter") and d.Parent then
                            pcall(function() if firetouchinterest then firetouchinterest(root, d.Parent, 0) firetouchinterest(root, d.Parent, 1) end end)
                        end
                    end
                    if targetItem:IsA("BasePart") and targetItem:FindFirstChildOfClass("TouchTransmitter") then
                        pcall(function() if firetouchinterest then firetouchinterest(root, targetItem, 0) firetouchinterest(root, targetItem, 1) end end)
                    end
                    clickGui(interactBtn, false)
                    task.wait(0.14)
                end
                processInventoryByConditions(false)
                continue
            end
        end

        local unresearched = nil
        for _, m in ipairs(getFloorTwisteds()) do
            if not researchedTwisteds[m] and m.Parent then unresearched = m break end
        end
        if unresearched then
            local mPart = unresearched.PrimaryPart or unresearched:FindFirstChildWhichIsA("BasePart", true)
            if mPart then
                Title.Text = "🤖 Ресёрч: " .. unresearched.Name
                safeFlyTo(mPart.Position + Vector3.new(0, 22, 0))
                task.wait(0.8)
                researchedTwisteds[unresearched] = true
                continue
            end
        end

        local activeGens = {}
        for _, g in ipairs(getFloorGenerators()) do if not isMachineDone(g) then table.insert(activeGens, g) end end
        if #activeGens > 0 then
            local chosenGen = nil
            for _, g in ipairs(activeGens) do
                if not isConniePossessing(g) and not isTwistedNearPos(g:GetPivot().Position, 26) then chosenGen = g break end
            end
            if not chosenGen then
                Title.Text = "🤖 Крыша: жду свободной машины..."
                safeFlyTo(Vector3.new(root.Position.X, math.max(root.Position.Y, 26), root.Position.Z))
                task.wait(0.5)
                continue
            end
            local gPos = chosenGen:GetPivot().Position
            Title.Text = "🤖 Чиню машину (" .. #activeGens .. " ост.)"
            safeFlyTo(gPos + Vector3.new(0, 1.8, 0), function() return isConniePossessing(chosenGen) or isTwistedNearPos(gPos, 22) end)
            processInventoryByConditions(true)
            local pp = chosenGen:FindFirstChildWhichIsA("ProximityPrompt", true)
            if pp then pcall(function() if fireproximityprompt then fireproximityprompt(pp) else pp:InputHoldBegin() task.wait(0.1) pp:InputHoldEnd() end end) end
            local hud = pGui:FindFirstChild("HUD")
            clickGui(hud and hud:FindFirstChild("MobileControls") and hud.MobileControls:FindFirstChild("Interact"), false)
            while Settings.AutoFarm and not isUnloaded and not isMachineDone(chosenGen) do
                if isConniePossessing(chosenGen) or isTwistedNearPos(gPos, 22) then
                    Title.Text = "⚠️ Опасность! На крышу!"
                    safeFlyTo(gPos + Vector3.new(0, 26, 0))
                    break
                end
                task.wait(0.15)
            end
            continue
        end

        local elevator = workspace:FindFirstChild("Elevator") or (cr and cr:FindFirstChild("Elevator", true))
        if elevator then
            Title.Text = "🛗 Этаж готов! В лифт!"
            safeFlyTo(elevator:GetPivot().Position + Vector3.new(0, 2, 0))
            setFlightHold(root, false)
            task.wait(1.5)
        else
            Title.Text = "✅ Этаж зачищен!"
            setFlightHold(root, false)
            task.wait(1)
        end
    end
end)

-- =========================================================================
-- [НАПОЛНЕНИЕ ВКЛАДОК: ФАРМ, ESP, ДВИЖЕНИЕ, ВЕСЕЛЬЕ]
-- =========================================================================
-- 1. Вкладка Фарм
createToggle(tabFarm, "AutoFarm", "🤖 Автофарм этажа (Умный цикл)", false, function(s)
    Settings.AutoFarm = s
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not s and root then setFlightHold(root, false) Title.Text = "⏸️ Автофарм остановлен" end
end)
createToggle(tabFarm, "AutoSkillcheck", "🎯 Auto Skillcheck (Все + Дорожка)", false, function(s)
    Settings.AutoSkillcheck = s
    if not s then pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game) end) end
end)

-- 2. Вкладка ESP
createToggle(tabESP, "TwistedESP", "👹 Twisted ESP (Монстры)", false, function(s) Settings.TwistedESP = s if not s then clearESPCat("Twisted") end end)
createToggle(tabESP, "MachineESP", "⚙️ Machine ESP (Все машины)", false, function(s) Settings.MachineESP = s if not s then clearESPCat("Machine") end end)
createToggle(tabESP, "ItemESP", "💊 Item ESP (Вещи и капсулы)", false, function(s) Settings.ItemESP = s if not s then clearESPCat("Item") end end)
createToggle(tabESP, "PlayerESP", "🧑 Player ESP (Игроки)", false, function(s) Settings.PlayerESP = s if not s then clearESPCat("Player") end end)
createToggle(tabESP, nil, "🏷️ Названия над объектами", true, function(s) Settings.ShowNames = s end)
createToggle(tabESP, nil, "📏 Дистанция в метрах", true, function(s) Settings.ShowDistance = s end)

-- 3. Вкладка Движение
createToggle(tabMove, nil, "⚡ Ускорение бега (Speed 28)", false, function(s)
    Settings.SpeedEnabled = s Settings.WalkSpeed = 28
    if not s then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 end
    end
end)
createToggle(tabMove, "Noclip", "👻 Noclip (Плавный сквозь стены)", false, function(s) Settings.Noclip = s if not s then restoreWalls() end end)
createToggle(tabMove, nil, "☀️ Fullbright (Яркий свет)", false, function(s)
    Settings.Fullbright = s
    Lighting.Brightness = s and 2 or 1
    Lighting.GlobalShadows = not s
    if s then Lighting.ClockTime = 14 Lighting.FogEnd = 100000 end
end)

-- 4. Вкладка Веселье (Фан + Хардкор-испытания!)
createToggle(tabFun, nil, "🌀 Волчок (Spinbot персонажа)", false, function(s) Settings.FunSpin = s end)
createToggle(tabFun, nil, "🦘 Прыжки на Луне (Низкая гравитация)", false, function(s)
    Settings.FunMoonJump = s
    workspace.Gravity = s and 45 or 196.2
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.UseJumpPower = true hum.JumpPower = s and 65 or 50 end
end)
createToggle(tabFun, nil, "🙈 Челлендж: Тьма (Слепота)", false, function(s)
    Settings.FunBlindness = s
    if s then
        Lighting.FogColor = Color3.fromRGB(5, 5, 8)
        Lighting.FogStart = 4
        Lighting.FogEnd = 22
        Lighting.Brightness = 0.1
    else
        Lighting.FogEnd = 100000
        Lighting.Brightness = Settings.Fullbright and 2 or 1
    end
end)
createToggle(tabFun, nil, "🥴 Челлендж: Пьяная камера", false, function(s)
    Settings.FunDrunkCam = s
    local cam = workspace.CurrentCamera
    if not s and cam then cam.FieldOfView = 70 end
end)
createToggle(tabFun, nil, "🎲 Челлендж: Турбо-хаос скорости", false, function(s)
    Settings.FunChaosSpeed = s
    if not s then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = Settings.SpeedEnabled and Settings.WalkSpeed or 16 end
    end
end)
createToggle(tabFun, nil, "🌈 Диско-свет на этаже", false, function(s)
    Settings.FunDisco = s
    if not s then Lighting.Ambient = Color3.fromRGB(127, 127, 127) end
end)

-- =========================================================================
-- [ЛОГИКА ВЕСЕЛЬЯ И ЧЕЛЛЕНДЖЕЙ]
-- =========================================================================
local chaosTimer = 0
trackConn(RunService.RenderStepped:Connect(function(dt)
    if isUnloaded then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if Settings.FunSpin and root then
        root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(25), 0)
    end

    if Settings.FunDrunkCam then
        local cam = workspace.CurrentCamera
        if cam then
            local t = tick() * 2.5
            cam.FieldOfView = 70 + math.sin(t) * 18
            cam.CFrame = cam.CFrame * CFrame.Angles(0, 0, math.sin(t * 0.8) * 0.18)
        end
    end

    if Settings.FunDisco then
        local hue = (tick() * 0.4) % 1
        Lighting.Ambient = Color3.fromHSV(hue, 0.8, 0.9)
    end

    if Settings.FunChaosSpeed and hum then
        chaosTimer += dt
        if chaosTimer >= 1.2 then
            chaosTimer = 0
            hum.WalkSpeed = math.random(8, 46)
        end
    end
end))

-- =========================================================================
-- [АВТО-БЕГ НА ДОРОЖКЕ + СКИЛЛЧЕКИ (КРУГ, ГОРИЗОНТАЛЬ, БАРНАБИ)]
-- =========================================================================
local isAutoRunning = false
local function isPlayerOnTreadmill()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return false end
    if not (root.Anchored or hum.WalkSpeed <= 1) then return false end
    for _, g in ipairs(getFloorGenerators()) do
        if g:GetAttribute("MinigameType") == "Treadmill" and (g:GetPivot().Position - root.Position).Magnitude <= 9.5 then
            return true
        end
    end
    return false
end

trackThread(function()
    while not isUnloaded and task.wait(0.08) do
        if not Settings.AutoSkillcheck then
            if isAutoRunning then
                isAutoRunning = false
                pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game) end)
                for _, b in ipairs(getSprintButtons()) do pcall(function() if firesignal then firesignal(b.MouseButton1Up) end end) end
            end
            continue
        end
        if isPlayerOnTreadmill() then
            if not isAutoRunning then
                isAutoRunning = true
                pcall(function() VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game) end)
            end
            for _, b in ipairs(getSprintButtons()) do if isVis(b) then clickGui(b, true) end end
        elseif isAutoRunning then
            isAutoRunning = false
            pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game) end)
            for _, b in ipairs(getSprintButtons()) do pcall(function() if firesignal then firesignal(b.MouseButton1Up) end end) end
        end
    end
end)

local function fireSkillcheckPress(btn)
    if btn and btn.Parent and isVis(btn) then clickGui(btn, false) end
    task.spawn(function()
        pcall(function()
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
            task.wait(0.015)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
        end)
    end)
end

local lastTrigger, lastBarnabyHop, prevCircleSize = 0, 0, nil
trackConn(RunService.RenderStepped:Connect(function(dt)
    if isUnloaded or not Settings.AutoSkillcheck then return end

    local scGui = pGui:FindFirstChild("Skillchecks")
    local barnaby = scGui and scGui:FindFirstChild("Barnaby")
    local gw = pGui:FindFirstChild("ClientUI") and pGui.ClientUI:FindFirstChild("GameWindow")
    local wm = gw and gw:FindFirstChild("ViewportFrame") and gw.ViewportFrame:FindFirstChild("WorldModel")

    if (scGui and scGui.Enabled and barnaby and barnaby.Visible) or (wm and gw and gw.Visible) then
        local mobileBtn = barnaby and barnaby:FindFirstChild("Bottom") and barnaby.Bottom:FindFirstChild("Mobile")
        if wm then
            local fishPart = nil
            for _, o in ipairs(wm:GetDescendants()) do
                if o:IsA("BasePart") and not o:FindFirstAncestor("ObstacleSet") and not o:FindFirstAncestor("Shells") and o.Size.X < 20 and o.Position.X < -5 then
                    fishPart = o break
                end
            end
            for _, o in ipairs(wm:GetDescendants()) do
                if o.Name:lower():find("obstacle") and (o:IsA("Model") or o:IsA("Folder")) then
                    for _, c in ipairs(o:GetChildren()) do
                        if c.Name == "BarnabyCoin" and c:IsA("BasePart") then
                            for _, inner in ipairs(c:GetChildren()) do if inner:IsA("BasePart") or inner:IsA("Model") then inner:Destroy() end end
                            if fishPart then c.CFrame = fishPart.CFrame end
                        else
                            c:Destroy()
                        end
                    end
                end
            end
            if fishPart and fishPart.Position.Y < -0.5 and (tick() - lastBarnabyHop > 0.22) then
                lastBarnabyHop = tick()
                fireSkillcheckPress(mobileBtn)
            end
        end
        return
    end

    local cGui = pGui:FindFirstChild("CircleSkillCheckGui")
    local cFrame = cGui and cGui:FindFirstChild("SkillCheckFrame")
    if cGui and cGui.Enabled and cFrame and cFrame.Visible then
        local cont = cFrame:FindFirstChild("Container")
        local shr, yel, hole = cont and cont:FindFirstChild("ShrinkingCircle"), cont and cont:FindFirstChild("YellowCircle"), cont and cont:FindFirstChild("CenterHole")
        if shr and yel and shr.Visible and yel.Visible then
            local sSize, yOut = shr.AbsoluteSize.X, yel.AbsoluteSize.X
            local yIn = (hole and hole.AbsoluteSize.X > 0) and hole.AbsoluteSize.X or (yOut * 0.72)
            if sSize > 5 and yOut > 5 then
                local spd = (prevCircleSize and prevCircleSize > sSize and dt > 0) and ((prevCircleSize - sSize) / dt) or 0
                prevCircleSize = sSize
                if (sSize - spd * 0.025) <= ((yOut + yIn) * 0.5 + (yOut - yIn) * 0.25) and sSize >= (yIn - 4) and (tick() - lastTrigger > 0.35) then
                    lastTrigger = tick() prevCircleSize = nil
                    fireSkillcheckPress(cont:FindFirstChild("CircleClickHandler"))
                end
                return
            end
        end
    end
    prevCircleSize = nil

    local horiz = scGui and scGui:FindFirstChild("Horizontal")
    if scGui and scGui.Enabled and horiz and horiz.Visible then
        local m, g = horiz:FindFirstChild("Marker"), horiz:FindFirstChild("GoldArea")
        if m and g then
            local mc = m.AbsolutePosition.X + m.AbsoluteSize.X * 0.5
            local hit = (mc >= g.AbsolutePosition.X and mc <= g.AbsolutePosition.X + g.AbsoluteSize.X)
                or (m.Position.X.Scale >= g.Position.X.Scale and m.Position.X.Scale <= g.Position.X.Scale + g.Size.X.Scale)
            if hit and (tick() - lastTrigger > 0.65) then
                lastTrigger = tick()
                local sh = scGui:FindFirstChild("Shared")
                fireSkillcheckPress((sh and sh:FindFirstChild("TapButton")) or horiz:FindFirstChild("TapButton"))
            end
        end
    end
end))

-- =========================================================================
-- [ESP + SPEED + NOCLIP]
-- =========================================================================
local function applyESP(target, cat, color, customName)
    if isUnloaded or not target or not target.Parent or trackedESP[target] then return end
    local adornee = target:IsA("BasePart") and target or (target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart", true))
    if not adornee then return end
    local name = customName or target.Name:gsub("_", " "):gsub("%d+$", "")
    if cat == "Machine" then
        local mt = tostring(target:GetAttribute("MinigameType") or "")
        name = mt ~= "" and ("Машина (" .. mt .. ")") or "Машина"
    end
    trackedESP[target] = { category = cat, adornee = adornee, baseName = name }
    local hl = Instance.new("Highlight", target)
    hl.Name = "WindESP" hl.FillColor = color hl.OutlineColor = Color3.new(1, 1, 1)
    hl.FillTransparency = 0.55 hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    local tag = Instance.new("BillboardGui", target)
    tag.Name = "WindESPTag" tag.Adornee = adornee tag.Size = UDim2.new(0, 170, 0, 30)
    tag.StudsOffset = Vector3.new(0, 3, 0) tag.AlwaysOnTop = true
    local lbl = Instance.new("TextLabel", tag)
    lbl.Name = "InfoLabel" lbl.Size = UDim2.new(1, 0, 1, 0) lbl.BackgroundTransparency = 1
    lbl.TextColor3 = color lbl.TextStrokeTransparency = 0.25 lbl.Font = Enum.Font.GothamBold lbl.TextSize = 12
end

trackThread(function()
    while not isUnloaded and task.wait(0.8) do
        if Settings.TwistedESP then for _, m in ipairs(getFloorTwisteds()) do applyESP(m, "Twisted", Color3.fromRGB(255, 65, 75)) end end
        if Settings.MachineESP then for _, g in ipairs(getFloorGenerators()) do applyESP(g, "Machine", Color3.fromRGB(75, 195, 255)) end end
        if Settings.ItemESP then for _, it in ipairs(getFloorItems()) do applyESP(it, "Item", Color3.fromRGB(255, 215, 65)) end end
        if Settings.PlayerESP then
            for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer and p.Character then applyESP(p.Character, "Player", Color3.fromRGB(95, 235, 135), p.DisplayName) end end
        end
    end
end)

trackConn(RunService.RenderStepped:Connect(function()
    if isUnloaded then return end
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    for t, d in pairs(trackedESP) do
        if not t or not t.Parent or not d.adornee or not d.adornee.Parent then trackedESP[t] = nil continue end
        local tag = t:FindFirstChild("WindESPTag")
        local lbl = tag and tag:FindFirstChild("InfoLabel")
        if tag and lbl then
            tag.Enabled = Settings.ShowNames or Settings.ShowDistance
            if tag.Enabled then
                local p = {}
                if Settings.ShowNames then table.insert(p, d.baseName) end
                if Settings.ShowDistance and root then table.insert(p, "[" .. math.floor((d.adornee.Position - root.Position).Magnitude * 0.28) .. "м]") end
                lbl.Text = table.concat(p, " ")
            end
        end
    end
end))

local overlapParams, rayParams = OverlapParams.new(), RaycastParams.new()
overlapParams.FilterType, rayParams.FilterType = Enum.RaycastFilterType.Exclude, Enum.RaycastFilterType.Exclude

trackConn(RunService.Heartbeat:Connect(function()
    if isUnloaded or not Settings.SpeedEnabled or Settings.FunChaosSpeed then return end
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum and hum.WalkSpeed ~= Settings.WalkSpeed then hum.WalkSpeed = Settings.WalkSpeed end
end))

trackConn(RunService.Stepped:Connect(function(_, dt)
    if isUnloaded or not Settings.Noclip then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    overlapParams.FilterDescendantsInstances, rayParams.FilterDescendantsInstances = {char}, {char}
    local floorY = root.Position.Y - (hum.HipHeight + root.Size.Y * 0.5) + 0.35
    local inside = false
    for _, part in ipairs(workspace:GetPartBoundsInBox(root.CFrame, Vector3.new(3.5, 4.5, 3.5), overlapParams)) do
        if part:IsA("BasePart") and part.CanCollide and (part.Position.Y + part.Size.Y * 0.5) > floorY then
            part.CanCollide = false disabledWalls[part] = true inside = true
        end
    end
    local dir = hum.MoveDirection
    if dir.Magnitude > 0.05 then
        local hit = workspace:Raycast(root.Position, dir.Unit * 2.5, rayParams)
        if hit and hit.Instance and hit.Instance.CanCollide and (hit.Instance.Position.Y + hit.Instance.Size.Y * 0.5) > floorY then
            hit.Instance.CanCollide = false disabledWalls[hit.Instance] = true inside = true
        end
        if inside then root.CFrame += dir.Unit * (Settings.SpeedEnabled and Settings.WalkSpeed or hum.WalkSpeed) * dt * 0.45 end
    end
end))
