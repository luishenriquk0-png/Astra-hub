-- Astra Hub | Painel para King Legacy (somente visual)
-- Tema cinza claro translucido. Nenhuma opcao aqui altera o jogo:
-- toggles, sliders, seletores e botoes so mudam o proprio visual do painel.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove tanto a versão atual quanto a versão antiga do painel ao reiniciar.
local old = playerGui:FindFirstChild("AstraHubUI")
if old then old:Destroy() end
local legacy = playerGui:FindFirstChild("KLPanelUI")
if legacy then legacy:Destroy() end

local C = {
    bg      = Color3.fromRGB(226, 227, 230),
    panel   = Color3.fromRGB(242, 243, 245),
    panel2  = Color3.fromRGB(210, 212, 216),
    line    = Color3.fromRGB(190, 192, 197),
    text    = Color3.fromRGB(34, 35, 40),
    muted   = Color3.fromRGB(105, 108, 116),
    off     = Color3.fromRGB(176, 178, 184),
    on      = Color3.fromRGB(88, 92, 102),
    knob    = Color3.fromRGB(255, 255, 255),
}
local T_BG, T_PANEL = 0.22, 0.35 -- transparencias

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local gui = make("ScreenGui", {
    Name = "AstraHubUI",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

-- Estado local da interface. Estes eventos não executam ações no jogo.
local settingsFolder = make("Folder", {Name = "UISettings"}, gui)
local settingChanged = make("BindableEvent", {Name = "SettingChanged"}, gui)
local actionRequested = make("BindableEvent", {Name = "ActionRequested"}, gui)

local function publishSetting(label, value, valueClass)
    local item = settingsFolder:FindFirstChild(label)
    if not item then
        item = Instance.new(valueClass)
        item.Name = label
        item.Parent = settingsFolder
    end
    item.Value = value
    settingChanged:Fire(label, value)
end

-- Botao flutuante (aparece ao fechar)
local openButton = make("TextButton", {
    Size = UDim2.fromOffset(52, 52),
    Position = UDim2.new(0, 18, 0.5, -26),
    BackgroundColor3 = C.bg,
    BackgroundTransparency = 0.15,
    Text = "AH",
    TextColor3 = C.text,
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    Visible = false,
}, gui)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, openButton)
make("UIStroke", {Color = C.line, Thickness = 1.2}, openButton)

local main = make("Frame", {
    Size = UDim2.new(0.82, 0, 0.76, 0),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = C.bg,
    BackgroundTransparency = T_BG,
    BorderSizePixel = 0,
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 14)}, main)
make("UIStroke", {Color = C.line, Thickness = 1.2, Transparency = 0.2}, main)
make("UISizeConstraint", {MinSize = Vector2.new(310, 330), MaxSize = Vector2.new(900, 680)}, main)

-- Cabecalho da marca Astra Hub
local header = make("Frame", {
    Size = UDim2.new(1, 0, 0, 52),
    BackgroundColor3 = C.panel,
    BackgroundTransparency = T_PANEL,
    BorderSizePixel = 0,
}, main)
make("UICorner", {CornerRadius = UDim.new(0, 14)}, header)
make("Frame", {
    Size = UDim2.new(1, 0, 0, 14),
    Position = UDim2.new(0, 0, 1, -14),
    BackgroundColor3 = C.panel,
    BackgroundTransparency = T_PANEL,
    BorderSizePixel = 0,
}, header)

local brandTitle = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(18, 0),
    Size = UDim2.new(1, -150, 1, 0),
    Text = "Astra Hub",
    TextColor3 = C.text,
    TextSize = 18,
    Font = Enum.Font.GothamSemibold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local function headerButton(text, x)
    local b = make("TextButton", {
        Size = UDim2.fromOffset(32, 30),
        Position = UDim2.new(1, x, 0, 11),
        BackgroundColor3 = C.panel2,
        BackgroundTransparency = 0.3,
        Text = text,
        TextColor3 = C.text,
        TextSize = 16,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = true,
    }, header)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, b)
    return b
end
local minimize = headerButton("–", -112)
local expand = headerButton("□", -75)
local close = headerButton("×", -38)

local body = make("Frame", {
    Position = UDim2.fromOffset(0, 52),
    Size = UDim2.new(1, 0, 1, -52),
    BackgroundTransparency = 1,
}, main)

local sidebar = make("Frame", {
    Size = UDim2.new(0, 150, 1, 0),
    BackgroundTransparency = 1,
}, body)
make("Frame", {
    Position = UDim2.new(1, -1, 0, 8),
    Size = UDim2.new(0, 1, 1, -16),
    BackgroundColor3 = C.line,
    BorderSizePixel = 0,
}, sidebar)

local nav = make("ScrollingFrame", {
    Position = UDim2.fromOffset(10, 8),
    Size = UDim2.new(1, -20, 1, -16),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 0,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, sidebar)
make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, nav)

local content = make("Frame", {
    Position = UDim2.new(0, 151, 0, 0),
    Size = UDim2.new(1, -151, 1, 0),
    BackgroundTransparency = 1,
}, body)

local pageArea = make("ScrollingFrame", {
    Position = UDim2.fromOffset(16, 8),
    Size = UDim2.new(1, -32, 1, -16),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.muted,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, content)
make("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, pageArea)

local function clearPage()
    for _, child in ipairs(pageArea:GetChildren()) do
        if not child:IsA("UIListLayout") then child:Destroy() end
    end
end

-- ===== Componentes =====
local function section(title)
    local box = make("Frame", {
        Size = UDim2.new(1, -4, 0, 44),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = C.panel,
        BackgroundTransparency = T_PANEL,
        BorderSizePixel = 0,
    }, pageArea)
    make("UICorner", {CornerRadius = UDim.new(0, 10)}, box)
    make("UIStroke", {Color = C.line, Thickness = 1, Transparency = 0.4}, box)
    make("TextLabel", {
        Position = UDim2.fromOffset(13, 8),
        Size = UDim2.new(1, -26, 0, 22),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = C.muted,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, box)
    local inner = make("Frame", {
        Position = UDim2.fromOffset(13, 34),
        Size = UDim2.new(1, -26, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, box)
    make("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, inner)
    make("UIPadding", {PaddingBottom = UDim.new(0, 12)}, box)
    return inner
end

local function toggleRow(parent, label, initial)
    local row = make("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1}, parent)
    make("TextLabel", {
        Size = UDim2.new(1, -62, 1, 0), BackgroundTransparency = 1,
        Text = label, TextColor3 = C.text, TextSize = 13,
        Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local state = initial == true
    publishSetting(label, state, "BoolValue")
    local btn = make("TextButton", {
        Position = UDim2.new(1, -46, 0, 4), Size = UDim2.fromOffset(44, 22),
        BackgroundColor3 = state and C.on or C.off, Text = "", AutoButtonColor = false,
    }, row)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, btn)
    local knob = make("Frame", {
        Position = state and UDim2.new(1, -19, 0, 3) or UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(16, 16), BackgroundColor3 = C.knob, BorderSizePixel = 0,
    }, btn)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)
    btn.MouseButton1Click:Connect(function()
        state = not state
        publishSetting(label, state, "BoolValue")
        btn.BackgroundColor3 = state and C.on or C.off
        knob:TweenPosition(state and UDim2.new(1, -19, 0, 3) or UDim2.fromOffset(3, 3), "Out", "Quad", 0.12, true)
    end)
end

local function sliderRow(parent, label, minVal, maxVal, defaultVal, suffix)
    suffix = suffix or ""
    local row = make("Frame", {Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1}, parent)
    make("TextLabel", {
        Size = UDim2.new(1, -70, 0, 18), BackgroundTransparency = 1,
        Text = label, TextColor3 = C.text, TextSize = 13,
        Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local value = make("TextLabel", {
        Position = UDim2.new(1, -64, 0, 0), Size = UDim2.fromOffset(62, 18),
        BackgroundTransparency = 1, Text = defaultVal .. suffix, TextColor3 = C.muted,
        TextSize = 12, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Right,
    }, row)
    local bar = make("Frame", {
        Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, -2, 0, 5),
        BackgroundColor3 = C.off, BorderSizePixel = 0,
    }, row)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)
    local ratio = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)
    publishSetting(label, defaultVal, "NumberValue")
    local fill = make("Frame", {Size = UDim2.new(ratio, 0, 1, 0), BackgroundColor3 = C.on, BorderSizePixel = 0}, bar)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
    local knob = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(ratio, 0, 0.5, 0),
        Size = UDim2.fromOffset(14, 14), BackgroundColor3 = C.knob, BorderSizePixel = 0,
    }, bar)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)
    make("UIStroke", {Color = C.on, Thickness = 1}, knob)

    local dragging = false
    local function setFromX(x)
        local r = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        fill.Size = UDim2.new(r, 0, 1, 0)
        knob.Position = UDim2.new(r, 0, 0.5, 0)
        local currentValue = math.floor(minVal + (maxVal - minVal) * r + 0.5)
        value.Text = currentValue .. suffix
        publishSetting(label, currentValue, "NumberValue")
    end
    local function isPointer(i)
        return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
    end
    bar.InputBegan:Connect(function(i)
        if isPointer(i) then dragging = true setFromX(i.Position.X) end
    end)
    local c1 = UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            setFromX(i.Position.X)
        end
    end)
    local c2 = UserInputService.InputEnded:Connect(function(i)
        if isPointer(i) then dragging = false end
    end)
    row.Destroying:Connect(function() c1:Disconnect() c2:Disconnect() end)
end

-- Seletor: toca para alternar entre opcoes
local function selectRow(parent, label, options, startIndex)
    local idx = startIndex or 1
    publishSetting(label, options[idx], "StringValue")
    local row = make("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1}, parent)
    make("TextLabel", {
        Size = UDim2.new(0.5, 0, 1, 0), BackgroundTransparency = 1,
        Text = label, TextColor3 = C.text, TextSize = 13,
        Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local btn = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 2),
        Size = UDim2.new(0.46, 0, 0, 28),
        BackgroundColor3 = C.panel2, BackgroundTransparency = 0.25,
        Text = options[idx] .. "  ▾", TextColor3 = C.text, TextSize = 12,
        Font = Enum.Font.GothamMedium, AutoButtonColor = true,
    }, row)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, btn)
    btn.MouseButton1Click:Connect(function()
        idx = idx % #options + 1
        publishSetting(label, options[idx], "StringValue")
        btn.Text = options[idx] .. "  ▾"
    end)
end

-- Botao de acao (fake): so troca o texto por um instante
local function actionRow(parent, text, doneText)
    local btn = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = C.on, BackgroundTransparency = 0.1,
        Text = text, TextColor3 = Color3.fromRGB(250, 250, 252), TextSize = 13,
        Font = Enum.Font.GothamMedium, AutoButtonColor = true,
    }, parent)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, btn)
    local busy = false
    btn.MouseButton1Click:Connect(function()
        if busy then return end
        busy = true
        actionRequested:Fire(text)
        btn.Text = doneText or "Solicitação registrada"
        task.delay(1.1, function()
            btn.Text = text
            busy = false
        end)
    end)
end

local function infoRow(parent, label, value)
    local row = make("Frame", {Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1}, parent)
    make("TextLabel", {
        Size = UDim2.new(0.6, 0, 1, 0), BackgroundTransparency = 1,
        Text = label, TextColor3 = C.muted, TextSize = 12,
        Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    make("TextLabel", {
        Position = UDim2.new(0.6, 0, 0, 0), Size = UDim2.new(0.4, 0, 1, 0),
        BackgroundTransparency = 1, Text = value, TextColor3 = C.text,
        TextSize = 12, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Right,
    }, row)
end

-- A interface disponibiliza apenas estado local e eventos para integrações autorizadas.
-- Consumidores podem observar SettingChanged e ActionRequested sem acoplar a UI ao jogo.
gui:SetAttribute("AstraHubInterfaceVersion", "2.0.0")
gui:SetAttribute("AstraHubMode", "UI-only")

-- ===== Paginas =====
local pages = {
    ["Principal"] = function()
        local f = section("Farm")
        toggleRow(f, "Auto Farm (nível)", false)
        toggleRow(f, "Auto Quest", false)
        toggleRow(f, "Auto Boss", false)
        selectRow(f, "Alvo", {"Mais próximo", "Quest atual", "Boss da ilha"}, 1)
        sliderRow(f, "Distância do alvo", 1, 30, 8, " st")
        local t = section("Ilha")
        selectRow(t, "Mar", {"Primeiro Mar", "Segundo Mar", "Terceiro Mar"}, 1)
        toggleRow(t, "Auto Haki", true)
        toggleRow(t, "Anti AFK", true)
    end,

    ["Combate"] = function()
        local a = section("Ataque")
        toggleRow(a, "Auto Click", false)
        toggleRow(a, "Auto Skill (Z X C V)", false)
        toggleRow(a, "Auto Fruta", false)
        selectRow(a, "Forma", {"Frente", "Acima", "Abaixo", "Atrás"}, 2)
        sliderRow(a, "Distância", 1, 30, 10, " st")
        sliderRow(a, "Altura", 0, 30, 6, " st")
        local d = section("Despertar (V2)")
        toggleRow(d, "Auto Despertar", false)
        toggleRow(d, "Usar V2 ao encher a barra", false)
    end,

    ["Dungeon"] = function()
        -- Dungeon: separa entrada, combate e equipamento.
        -- Ações de combate automatizado do script de terceiros não são executadas aqui.
        local raid = section("Dungeon / Entrada")
        infoRow(raid, "Auto Raids", "Não integrado")
        infoRow(raid, "Motivo", "Sem API autorizada da experiência")
        infoRow(raid, "Ação disponível", "Use a entrada oficial do jogo")

        local attacks = section("Ataques / Habilidades")
        infoRow(attacks, "Auto Skill Z", "Não integrado")
        infoRow(attacks, "Auto Skill X", "Não integrado")
        infoRow(attacks, "Auto Skill C", "Não integrado")
        infoRow(attacks, "Auto Skill V", "Não integrado")
        infoRow(attacks, "Nota", "Sem disparo automático de ataques")

        local gear = section("Armamento / Seleção de armas")
        local weapons = {}
        local selectors = {}
        local selectedIndex = 1
        local weaponStatus
        local backpackConnections = {}
        local function setting(name, value)
            gui:SetAttribute("Dungeon_" .. name, value)
        end
        local function equipSelected(index)
            local selector = selectors[index or selectedIndex]
            local weaponName = selector and selector.options[selector.index]
            if not weaponName then
                if weaponStatus then weaponStatus.Text = "Nenhuma arma selecionada. Atualize o inventário." end
                return false
            end
            local character = player.Character
            local backpack = player:FindFirstChildOfClass("Backpack")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local tool = (character and character:FindFirstChild(weaponName)) or (backpack and backpack:FindFirstChild(weaponName))
            if not humanoid or not tool or not tool:IsA("Tool") then
                if weaponStatus then weaponStatus.Text = "Não foi possível equipar " .. weaponName .. ". Atualize o inventário." end
                return false
            end
            local ok, err = pcall(function() humanoid:EquipTool(tool) end)
            if not ok then
                if weaponStatus then weaponStatus.Text = "Falha ao equipar: " .. tostring(err) end
                return false
            end
            if weaponStatus then weaponStatus.Text = "Arma equipada: " .. weaponName end
            return true
        end
        local function refreshWeapons()
            table.clear(weapons)
            local backpack = player:FindFirstChildOfClass("Backpack")
            if backpack then
                for _, tool in ipairs(backpack:GetChildren()) do
                    if tool:IsA("Tool") and not table.find(weapons, tool.Name) then
                        table.insert(weapons, tool.Name)
                    end
                end
            end
            local character = player.Character
            if character then
                for _, tool in ipairs(character:GetChildren()) do
                    if tool:IsA("Tool") and not table.find(weapons, tool.Name) then
                        table.insert(weapons, tool.Name)
                    end
                end
            end
            table.sort(weapons)
            for _, selector in ipairs(selectors) do
                selector.index = math.clamp(selector.index, 1, math.max(#weapons, 1))
                selector.options = weapons
                local chosen = weapons[selector.index] or "Nenhuma arma"
                selector.button.Text = chosen .. "  ▾"
                setting(selector.key, weapons[selector.index] or "")
            end
            if weaponStatus then
                weaponStatus.Text = #weapons .. " ferramenta(s) encontrada(s) no inventário."
            end
        end
        local function weaponRow(parent, label, key)
            local row = make("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1}, parent)
            make("TextLabel", {
                Size = UDim2.new(0.5, 0, 1, 0), BackgroundTransparency = 1,
                Text = label, TextColor3 = C.text, TextSize = 13,
                Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
            }, row)
            local btn = make("TextButton", {
                AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 2),
                Size = UDim2.new(0.46, 0, 0, 28),
                BackgroundColor3 = C.panel2, BackgroundTransparency = 0.25,
                Text = "Atualize a lista", TextColor3 = C.text, TextSize = 12,
                Font = Enum.Font.GothamMedium, AutoButtonColor = true,
            }, row)
            make("UICorner", {CornerRadius = UDim.new(0, 8)}, btn)
            local selector = {button = btn, key = key, options = weapons, index = 1}
            table.insert(selectors, selector)
            btn.MouseButton1Click:Connect(function()
                if #selector.options == 0 then return end
                selector.index = selector.index % #selector.options + 1
                selectedIndex = #selectors
                local selected = selector.options[selector.index]
                btn.Text = selected .. "  ▾"
                setting(key, selected)
                if gui:GetAttribute("Dungeon_WeaponUse") == true then
                    equipSelected(selectedIndex)
                end
            end)
            return selector
        end

        weaponRow(gear, "Select Weapon 1", "Weapon1")
        weaponRow(gear, "Select Weapon 2", "Weapon2")
        weaponRow(gear, "Select Weapon 3", "Weapon3")

        weaponStatus = make("TextLabel", {
            Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1,
            Text = "Lendo inventário...", TextColor3 = C.muted,
            TextSize = 11, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
        }, gear)

        local refresh = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.panel2,
            BackgroundTransparency = 0.1, Text = "Atualizar armas do inventário",
            TextColor3 = C.text, TextSize = 13,
            Font = Enum.Font.GothamMedium, AutoButtonColor = true,
        }, gear)
        make("UICorner", {CornerRadius = UDim.new(0, 8)}, refresh)
        refresh.MouseButton1Click:Connect(refreshWeapons)

        local equip = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.on,
            BackgroundTransparency = 0.1, Text = "Equipar arma selecionada",
            TextColor3 = Color3.fromRGB(250, 250, 252), TextSize = 13,
            Font = Enum.Font.GothamMedium, AutoButtonColor = true,
        }, gear)
        make("UICorner", {CornerRadius = UDim.new(0, 8)}, equip)
        equip.MouseButton1Click:Connect(function() equipSelected(selectedIndex) end)

        local use = section("Preferências de equipamento")
        local autoEquip = false
        local autoRow = make("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1}, use)
        make("TextLabel", {
            Size = UDim2.new(1, -62, 1, 0), BackgroundTransparency = 1,
            Text = "Weapon Use (equipar ao selecionar)", TextColor3 = C.text,
            TextSize = 13, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
        }, autoRow)
        local autoBtn = make("TextButton", {
            Position = UDim2.new(1, -46, 0, 4), Size = UDim2.fromOffset(44, 22),
            BackgroundColor3 = C.off, Text = "", AutoButtonColor = false,
        }, autoRow)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, autoBtn)
        local autoKnob = make("Frame", {
            Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(16, 16),
            BackgroundColor3 = C.knob, BorderSizePixel = 0,
        }, autoBtn)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, autoKnob)
        autoBtn.MouseButton1Click:Connect(function()
            autoEquip = not autoEquip
            setting("WeaponUse", autoEquip)
            autoBtn.BackgroundColor3 = autoEquip and C.on or C.off
            autoKnob:TweenPosition(autoEquip and UDim2.new(1, -19, 0, 3) or UDim2.fromOffset(3, 3), "Out", "Quad", 0.12, true)
            if autoEquip then equipSelected(selectedIndex) end
        end)

        local function watchBackpack(backpack)
            for _, connection in ipairs(backpackConnections) do connection:Disconnect() end
            table.clear(backpackConnections)
            if backpack then
                table.insert(backpackConnections, backpack.ChildAdded:Connect(function(child)
                    if child:IsA("Tool") then refreshWeapons() end
                end))
                table.insert(backpackConnections, backpack.ChildRemoved:Connect(function(child)
                    if child:IsA("Tool") then refreshWeapons() end
                end))
            end
        end
        watchBackpack(player:FindFirstChildOfClass("Backpack"))
        player.ChildAdded:Connect(function(child)
            if child:IsA("Backpack") then
                watchBackpack(child)
                refreshWeapons()
            end
        end)
        player.CharacterAdded:Connect(function(character)
            character.ChildAdded:Connect(function(child)
                if child:IsA("Tool") then refreshWeapons() end
            end)
            character.ChildRemoved:Connect(function(child)
                if child:IsA("Tool") then refreshWeapons() end
            end)
            task.wait(0.5)
            refreshWeapons()
        end)
        refreshWeapons()
    end,

    ["Raid"] = function()
        local r = section("Raid / Boss de evento")
        selectRow(r, "Raid", {"Serpent (Redemoinho)", "Pteranodon", "Golden Arena"}, 1)
        toggleRow(r, "Auto Raid", false)
        toggleRow(r, "Entrar no portal sozinho", false)
        toggleRow(r, "Auto Fruta na Raid", false)
        sliderRow(r, "Distância do boss", 1, 40, 15, " st")
        actionRow(r, "Entrar na Raid", "Procurando…")
        local s = section("Mar")
        toggleRow(s, "Auto Sea King", false)
        toggleRow(s, "Auto Evento do 3º Mar", false)
        toggleRow(s, "Auto Pesca", false)
    end,

    ["Frutas"] = function()
        local f = section("Frutas")
        toggleRow(f, "Auto Coletar fruta", false)
        toggleRow(f, "ESP de fruta", false)
        toggleRow(f, "Auto Guardar na mochila", false)
        selectRow(f, "Raridade mínima", {"Comum", "Raro", "Lendária", "Mítica"}, 3)
        actionRow(f, "Ir até a fruta mais próxima", "Teleportando…")
        local g = section("Gacha")
        toggleRow(g, "Auto Girar (Gems)", false)
        selectRow(g, "Parar em", {"Lendária", "Mítica"}, 1)
    end,

    ["Teleporte"] = function()
        local t = section("Ilhas")
        selectRow(t, "Destino", {"Soldier Island", "Shark Island", "Chef Ship", "Snow Island", "Sand Kingdom", "Sky Island", "Bubble Island"}, 1)
        actionRow(t, "Teleportar", "Indo…")
        local n = section("NPCs")
        selectRow(n, "NPC", {"Sailor", "Sea Traveller", "Quest", "Observation Seller"}, 1)
        actionRow(n, "Ir até o NPC", "Indo…")
    end,

    ["Visual"] = function()
        local e = section("ESP")
        toggleRow(e, "ESP de jogadores", false)
        toggleRow(e, "ESP de bosses", false)
        toggleRow(e, "ESP de baús", false)
        sliderRow(e, "Alcance do ESP", 50, 2000, 500, " st")
    end,

    ["Configurações"] = function()
        local s = section("Painel")
        toggleRow(s, "Mostrar botão flutuante ao fechar", true)
        toggleRow(s, "Salvar configurações", true)
        sliderRow(s, "Transparência do painel", 0, 80, 22, "%")
        local i = section("Informações")
        infoRow(i, "Modo", "Somente visual")
        infoRow(i, "Tema", "Cinza claro")
    end,
}

local order = {"Principal", "Combate", "Dungeon", "Raid", "Frutas", "Teleporte", "Visual", "Configurações"}

local function showPage(name)
    clearPage()
    pages[name]()
    pageArea.CanvasPosition = Vector2.new(0, 0)
    for _, item in ipairs(nav:GetChildren()) do
        if item:IsA("TextButton") then
            local sel = item.Name == name
            item.BackgroundTransparency = sel and 0.2 or 1
            item.TextColor3 = sel and C.text or C.muted
        end
    end
end

for i, name in ipairs(order) do
    local b = make("TextButton", {
        Name = name,
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = C.panel2,
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = C.muted,
        TextSize = 13,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = false,
        LayoutOrder = i,
    }, nav)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, b)
    b.MouseButton1Click:Connect(function() showPage(name) end)
end
showPage("Principal")

-- ===== Janela: minimizar / expandir / fechar =====
local minimized, expanded = false, false
local normalSize = UDim2.new(0.82, 0, 0.76, 0)
local bigSize = UDim2.new(0.94, 0, 0.9, 0)

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    main.Size = minimized and UDim2.new(0, 260, 0, 52) or (expanded and bigSize or normalSize)
end)
expand.MouseButton1Click:Connect(function()
    expanded = not expanded
    minimized = false
    body.Visible = true
    main.Size = expanded and bigSize or normalSize
end)
close.MouseButton1Click:Connect(function()
    main.Visible = false
    openButton.Visible = true
end)
openButton.MouseButton1Click:Connect(function()
    main.Visible = true
    openButton.Visible = false
end)

-- Arrastar pela barra superior (mouse e toque)
local dragging, dragStart, startPos
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and dragStart and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Celular: painel maior e menu lateral mais estreito
if UserInputService.TouchEnabled then
    normalSize = UDim2.new(0.94, 0, 0.78, 0)
    main.Size = normalSize
    sidebar.Size = UDim2.new(0, 112, 1, 0)
    content.Position = UDim2.new(0, 113, 0, 0)
    content.Size = UDim2.new(1, -113, 1, 0)
end
