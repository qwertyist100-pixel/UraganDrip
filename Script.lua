-- [[ TSUM Beta | Bypass Camera Scanner ]]
-- Author: By Fantom

local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

if CoreGui:FindFirstChild("RyzenBypassGui") then
    CoreGui.RyzenBypassGui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui", CoreGui)
ScreenGui.Name = "RyzenBypassGui"

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 450, 0, 300)
MainFrame.Position = UDim2.new(0.5, -225, 0.5, -150)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.BackgroundTransparency = 0.15
MainFrame.Active = true
MainFrame.Draggable = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Text = "tsum beta | Camera & Raycast Scanner"
Title.Font = Enum.Font.GothamBold
Title.TextColor3 = Color3.fromRGB(0, 255, 150)
Title.TextSize = 14
Title.BackgroundTransparency = 1

-- Фон 💸
local MoneyBackground = Instance.new("TextLabel", MainFrame)
MoneyBackground.Size = UDim2.new(1, 0, 1, -40)
MoneyBackground.Position = UDim2.new(0, 0, 0, 40)
MoneyBackground.Text = "💸   💸   💸\n   💸   💸"
MoneyBackground.Font = Enum.Font.GothamBold
MoneyBackground.TextSize = 32
MoneyBackground.TextColor3 = Color3.fromRGB(255, 255, 255)
MoneyBackground.TextTransparency = 0.92
MoneyBackground.BackgroundTransparency = 1

local ScrollLog = Instance.new("ScrollingFrame", MainFrame)
ScrollLog.Size = UDim2.new(1, -20, 1, -110)
ScrollLog.Position = UDim2.new(0, 10, 0, 50)
ScrollLog.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
ScrollLog.BackgroundTransparency = 0.5
ScrollLog.CanvasSize = UDim2.new(0, 0, 4, 0)
Instance.new("UICorner", ScrollLog)

local LogText = Instance.new("TextBox", ScrollLog)
LogText.Size = UDim2.new(1, -10, 1, 0)
LogText.Position = UDim2.new(0, 5, 0, 5)
LogText.BackgroundTransparency = 1
LogText.Text = "Подойди вплотную к любой лежащей одежде/предмету и нажми СКАН ОБЪЕКТА ПЕРЕДО МНОЙ..."
LogText.TextColor3 = Color3.fromRGB(255, 255, 255)
LogText.Font = Enum.Font.Code
LogText.TextSize = 12
LogText.TextXAlignment = Enum.TextXAlignment.Left
LogText.TextYAlignment = Enum.TextYAlignment.Top
LogText.ClearTextOnFocus = false
LogText.MultiLine = true
LogText.TextEditable = false

local ScanBtn = Instance.new("TextButton", MainFrame)
ScanBtn.Size = UDim2.new(0.6, 0, 0, 40)
ScanBtn.Position = UDim2.new(0.02, 0, 1, -50)
ScanBtn.Text = "СКАН ОБЪЕКТА ПЕРЕДО МНОЙ"
ScanBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 200)
ScanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ScanBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", ScanBtn)

local ToggleButton = Instance.new("TextButton", ScreenGui)
ToggleButton.Size = UDim2.new(0, 110, 0, 35)
ToggleButton.Position = UDim2.new(0.02, 0, 0.1, 0)
ToggleButton.Text = "Показать/Скрыть"
ToggleButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
Instance.new("UICorner", ToggleButton)

ToggleButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

-- [[ ОБХОДНОЙ ЛУЧЕВОЙ СКАНЕР ]]
ScanBtn.MouseButton1Click:Connect(function()
    local player = Players.LocalPlayer
    local character = player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then
        LogText.Text = "Ошибка: Персонаж не найден!"
        return
    end
    
    LogText.Text = "Сканирование пространства перед тобой..."
    task.wait(0.2)
    
    -- Пускаем луч вперед от лица персонажа на 15 студий
    local hrp = character.HumanoidRootPart
    local rayOrigin = hrp.Position
    local rayDirection = hrp.CFrame.LookVector * 15
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterDescendantsInstances = {character}
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    
    local raycastResult = Workspace:Raycast(rayOrigin, rayDirection, raycastParams)
    
    if raycastResult and raycastResult.Instance then
        local hitPart = raycastResult.Instance
        -- Нам нужна сама модель вещи, а не конкретная ее деталь (Part)
        local mainModel = hitPart:FindFirstAncestorOfClass("Model") or hitPart
        
        local report = "=== ОБЪЕКТ НАЙДЕН НАПРЯМУЮ ===\n\n"
        report = report .. "• Имя детали: " .. hitPart.Name .. "\n"
        report = report .. "• Класс детали: " .. hitPart.ClassName .. "\n"
        report = report .. "• Имя родительской модели: " .. mainModel.Name .. "\n"
        report = report .. "• Полный путь: game." .. mainModel:GetFullName() .. "\n\n"
        
        -- Вытаскиваем атрибуты без использования циклов по всему воркспейсу
        report = report .. "[+] Проверка Атрибутов модели:\n"
        local attrs = mainModel:GetAttributes()
        for k, v in pairs(attrs) do
            report = report .. string.format("   - %s = %s\n", k, tostring(v))
        end
        
        -- Проверка внутренних объектов
        report = report .. "\n[+] Содержимое внутри модели:\n"
        for _, child in pairs(mainModel:GetChildren()) do
            report = report .. string.format("   ▪ %s (%s)", child.Name, child.ClassName)
            if child:IsA("StringValue") or child:IsA("IntValue") then
                report = report .. " = " .. tostring(child.Value)
            end
            report = report .. "\n"
        end
        
        LogText.Text = report
    else
        LogText.Text = "Луч ничего не задел. Подойди БЛИЖЕ к одежде/предмету, повернись к нему лицом и нажми кнопку еще раз."
    end
end)
