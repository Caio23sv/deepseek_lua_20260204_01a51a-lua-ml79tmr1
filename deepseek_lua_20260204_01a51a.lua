--// CAI HUB UI - VERSÃO FINAL LARANJA (PERSISTÊNCIA TOTAL)
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

pcall(function() CoreGui.CAI_HUB:Destroy() end)

-- =============================================================
-- [ TABELA DE SCRIPTS - 15 FUNÇÕES ]
-- =============================================================
local Scripts = {
    ["AUTO INTERACT"] = { On = function() end, Off = function() end },
    ["GOOD Mod"]      = { On = function() end, Off = function() end },
    ["Auto FLING"]    = { On = function() end, Off = function() end },
    ["ANTE FLING"]    = { On = function() end, Off = function() end },
    ["Raio-X"]        = { On = function() end, Off = function() end },
    ["Speed Boost"]   = { On = function() end, Off = function() end },
    ["Infinite Jump"] = { On = function() end, Off = function() end },
    ["No Clip"]       = { On = function() end, Off = function() end },
    ["Fly"]           = { On = function() end, Off = function() end },
    ["Fly Car"]       = { On = function() end, Off = function() end },
    ["ESP"]           = { On = function() end, Off = function() end },
    ["ESP Distance"]  = { On = function() end, Off = function() end },
    ["ESP Health"]    = { On = function() end, Off = function() end },
    ["Invisível"]     = { On = function() end, Off = function() end },
    ["Full Bright"]   = { On = function() end, Off = function() end },
}

-- =============================================================
-- [ VARIÁVEIS GLOBAIS ]
-- =============================================================
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = Workspace.CurrentCamera
getgenv().CAI_VALUE = 50  -- Valor padrão

-- =============================================================
-- [ FUNÇÃO FLY INTEGRADA - SEM AUTO-ATIVAÇÃO ]
-- =============================================================
local FlyModule = {
    isActive = false,
    config = {
        applyVel = true,
        applyRot = true,
        platstand = true,
        applyCFRot = true,
        useBody = false,
        useAnims = true,
        flyAnimR6 = 130025294780390,
        flyAnimR15 = 121812367375506
    },
    connections = {},
    att = nil,
    LV = nil,
    AV = nil,
    FlyTrack = nil,
    char = nil,
    hum = nil,
    root = nil,
    
    -- ================= CRIAR FÍSICA =================
    CreatePhysics = function(self)
        pcall(function()
            if self.att then self.att:Destroy() end
            if self.LV then self.LV:Destroy() end
            if self.AV then self.AV:Destroy() end
        end)
        
        if not self.root then return end
        
        if self.config.useBody then
            self.LV = Instance.new("BodyVelocity", self.root)
            self.LV.MaxForce = Vector3.zero
            self.LV.Velocity = Vector3.zero
            
            self.AV = Instance.new("BodyAngularVelocity", self.root)
            self.AV.MaxTorque = Vector3.zero
            self.AV.AngularVelocity = Vector3.zero
        else
            self.att = Instance.new("Attachment", self.root)
            self.att.Name = "CAI_FlyAttachment"
            
            self.LV = Instance.new("LinearVelocity", self.root)
            self.LV.Name = "CAI_LinearVelocity"
            self.LV.Attachment0 = self.att
            self.LV.ForceLimitMode = Enum.ForceLimitMode.Magnitude
            self.LV.MaxForce = 0
            self.LV.VectorVelocity = Vector3.zero
            self.LV.RelativeTo = Enum.ActuatorRelativeTo.World
            
            self.AV = Instance.new("AngularVelocity", self.root)
            self.AV.Name = "CAI_AngularVelocity"
            self.AV.Attachment0 = self.att
            self.AV.MaxTorque = 0
            self.AV.AngularVelocity = Vector3.zero
            self.AV.RelativeTo = Enum.ActuatorRelativeTo.World
        end
    end,
    
    -- ================= ANIMAÇÃO =================
    PlayFlyAnimation = function(self)
        pcall(function()
            if self.FlyTrack then 
                self.FlyTrack:Stop() 
                self.FlyTrack:Destroy()
                self.FlyTrack = nil
            end
            
            if not self.config.useAnims or not self.hum then return end
            
            local anim = Instance.new("Animation")
            anim.AnimationId = "rbxassetid://" .. (self.hum.RigType == Enum.HumanoidRigType.R6 and self.config.flyAnimR6 or self.config.flyAnimR15)
            self.FlyTrack = self.hum:LoadAnimation(anim)
            self.FlyTrack.Priority = Enum.AnimationPriority.Action4
            self.FlyTrack.Looped = true
            self.FlyTrack:Play()
        end)
    end,
    
    StopFlyAnimation = function(self)
        pcall(function()
            if self.FlyTrack then
                self.FlyTrack:Stop()
                self.FlyTrack:Destroy()
                self.FlyTrack = nil
            end
        end)
    end,
    
    -- ================= ATIVAR FLY =================
    EnableFly = function(self)
        if self.isActive then return end
        
        -- Atualizar personagem atual
        self.char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        self.hum = self.char:WaitForChild("Humanoid")
        self.root = self.char:WaitForChild("HumanoidRootPart")
        
        self:CreatePhysics()
        
        if not self.LV or not self.AV then 
            warn("[Fly] ✗ Falha ao criar física!")
            return 
        end
        
        -- Ativa a física
        if self.config.useBody then
            self.LV.MaxForce = Vector3.new(1,1,1) * math.huge
            self.AV.MaxTorque = Vector3.new(1,1,1) * math.huge
        else
            self.LV.MaxForce = math.huge
            self.AV.MaxTorque = math.huge
        end
        
        self:PlayFlyAnimation()
        self.isActive = true
        
        -- Conectar Heartbeat
        self.connections.heartbeat = RunService.Heartbeat:Connect(function(dt)
            if not self.isActive or not self.root or not self.hum or not self.LV or not self.AV then 
                return 
            end
            
            -- PlatformStand
            if self.config.platstand then
                self.hum.PlatformStand = true
            end
            
            local camCF = CurrentCamera.CFrame
            local move = self.hum.MoveDirection
            local moveVec = Vector3.zero
            
            -- Lógica de movimento original
            if move.Magnitude > 0 then
                -- Direção baseada na câmera
                local direction = (camCF.LookVector * move.Z * -1) + (camCF.RightVector * move.X)
                moveVec = move
                
                -- Movimento vertical baseado na inclinação da câmera
                if math.abs(camCF.LookVector.Y) > 0.1 then
                    local verticalMove = camCF.LookVector * (move.Z > 0 and 1 or 0)
                    moveVec = (move + Vector3.new(0, camCF.LookVector.Y * 1.5, 0)).Unit
                end
            end
            
            -- Movimento
            local currentVel = getgenv().CAI_VALUE or 50
            
            if move.Magnitude > 0 then
                if self.config.applyVel then
                    if self.config.useBody then
                        self.LV.Velocity = moveVec * currentVel
                    else
                        self.LV.VectorVelocity = moveVec * currentVel
                    end
                else
                    if self.config.useBody then 
                        self.LV.Velocity = Vector3.zero 
                    else 
                        self.LV.VectorVelocity = Vector3.zero 
                    end
                    self.root.CFrame = CFrame.new(self.root.Position + moveVec * currentVel * dt) * (self.root.CFrame - self.root.Position)
                end
            else
                -- Para quando não há input
                if self.config.useBody then
                    self.LV.Velocity = Vector3.zero
                else
                    self.LV.VectorVelocity = Vector3.zero
                end
            end
            
            -- Rotação
            if self.config.applyRot then
                if self.config.useBody then
                    self.AV.MaxTorque = Vector3.new(1,1,1) * math.huge
                    self.AV.AngularVelocity = Vector3.zero
                else
                    self.AV.MaxTorque = math.huge
                    self.AV.AngularVelocity = Vector3.zero
                end
            end
            
            if self.config.applyCFRot then
                -- Faz o personagem olhar para onde a câmera aponta
                self.root.CFrame = CFrame.new(self.root.Position, self.root.Position + camCF.LookVector)
            end
        end)
        
        -- Conectar mudança de personagem
        self.connections.charAdded = LocalPlayer.CharacterAdded:Connect(function(newChar)
            if self.isActive then
                self:DisableFly()
                task.wait(0.5)
                
                -- Atualizar referências
                self.char = newChar
                self.hum = newChar:WaitForChild("Humanoid")
                self.root = newChar:WaitForChild("HumanoidRootPart")
                
                task.wait(0.3)
                self:EnableFly()
            end
        end)
        
        print("[Fly] ✅ Ativado! Velocidade:", getgenv().CAI_VALUE)
    end,
    
    -- ================= DESATIVAR FLY =================
    DisableFly = function(self)
        if not self.isActive then return end
        
        self.isActive = false
        
        self:StopFlyAnimation()
        
        -- Desconectar conexões
        for _, conn in pairs(self.connections) do
            if conn then
                conn:Disconnect()
            end
        end
        self.connections = {}
        
        -- Limpar física
        pcall(function()
            if self.att then self.att:Destroy() end
            if self.LV then self.LV:Destroy() end
            if self.AV then self.AV:Destroy() end
        end)
        
        if self.hum then
            self.hum.PlatformStand = false
        end
        
        print("[Fly] ❌ Desativado")
    end,
    
    -- ================= INICIALIZAR =================
    Initialize = function(self)
        print("[Fly] 🔄 Sistema carregado (sem auto-ativação)")
    end
}

-- Inicializar o módulo
FlyModule:Initialize()

-- Adicionar ao toggle do CAI HUB
Scripts["Fly"] = {
    On = function()
        FlyModule:EnableFly()
    end,
    
    Off = function()
        FlyModule:DisableFly()
    end
}

-- =============================================================
-- [ FUNÇÃO INVISIBILIDADE SEM GUI - SÓ TOGGLE ]
-- =============================================================
local InvisibilityModule = {
    invisOn = false,
    charAddedConnection = nil,
    currentSeat = nil,
    invis_transparency = 0.75,
    voidLevelYThreshold = -50,
    
    -- ================= TRANSPARÊNCIA =================
    setCharacterTransparency = function(self, transparency)
        pcall(function()
            local character = LocalPlayer.Character
            if character then
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                        part.Transparency = transparency
                    end
                end
            end
        end)
    end,
    
    -- ================= CLEANUP =================
    ForceCleanup = function(self)
        pcall(function()
            if self.currentSeat and self.currentSeat.Parent then
                self.currentSeat:Destroy()
            end
            self.currentSeat = nil
            
            for _, obj in pairs(Workspace:GetChildren()) do
                if obj.Name == "CAI_InvisChair" then
                    obj:Destroy()
                end
            end
            
            self:setCharacterTransparency(0)
            
            local character = LocalPlayer.Character
            if character then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    humanoid.Sit = false
                    humanoid:ChangeState(Enum.HumanoidStateType.Running)
                end
            end
        end)
    end,
    
    -- ================= ATIVAR =================
    EnableInvis = function(self)
        if self.invisOn then return end
        self.invisOn = true
        
        self:ForceCleanup()
        
        local character = LocalPlayer.Character
        if not character then return end
        
        local hrp = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not hrp or not humanoid then return end
        
        local savedPos = hrp.CFrame
        self:setCharacterTransparency(self.invis_transparency)
        task.wait(0.05)
        
        local camera = Workspace.CurrentCamera
        local oldCameraType = camera.CameraType
        local oldCameraCFrame = camera.CFrame
        
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = oldCameraCFrame
        
        local underMapPos = Vector3.new(hrp.Position.X, -30, hrp.Position.Z)
        character:MoveTo(underMapPos)
        task.wait(0.12)
        
        if hrp.Position.Y < self.voidLevelYThreshold then
            hrp.CFrame = savedPos
            self.invisOn = false
            self:setCharacterTransparency(0)
            camera.CameraType = oldCameraType
            return
        end
        
        local Seat = Instance.new("Seat")
        Seat.Name = "CAI_InvisChair"
        Seat.Size = Vector3.new(2, 0.2, 2)
        Seat.Transparency = 1
        Seat.CanCollide = false
        Seat.Anchored = false
        Seat.Parent = Workspace
        Seat.CFrame = hrp.CFrame
        self.currentSeat = Seat
        
        local torso = character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
        if not torso then
            self:ForceCleanup()
            self.invisOn = false
            camera.CameraType = oldCameraType
            return
        end
        
        local Weld = Instance.new("Weld")
        Weld.Part0 = Seat
        Weld.Part1 = torso
        Weld.Parent = Seat
        
        task.wait(0.05)
        Seat.CFrame = savedPos
        task.wait(0.03)
        
        humanoid:ChangeState(Enum.HumanoidStateType.Seated)
        camera.CameraType = oldCameraType
        
        print("[Invisível] ✅ Ativado - Você está invisível!")
    end,
    
    -- ================= DESATIVAR =================
    DisableInvis = function(self)
        if not self.invisOn then return end
        self.invisOn = false
        self:ForceCleanup()
        print("[Invisível] ❌ Desativado - Você está visível novamente!")
    end,
    
    -- ================= INICIALIZAR =================
    Initialize = function(self)
        print("[Invisível] 🔄 Script carregado (sem GUI)")
        
        -- Conectar evento de mudança de personagem
        self.charAddedConnection = LocalPlayer.CharacterAdded:Connect(function(newChar)
            self.invisOn = false
            self:ForceCleanup()
        end)
    end
}

-- Inicializar o módulo
InvisibilityModule:Initialize()

-- Adicionar ao toggle do CAI HUB
Scripts["Invisível"] = {
    On = function()
        InvisibilityModule:EnableInvis()
    end,
    
    Off = function()
        InvisibilityModule:DisableInvis()
    end
}

-- =============================================================
-- [ FUNÇÃO RAIOS-X CORRIGIDA ]
-- =============================================================
local XrayModule = {
    xrayEnabled = false,
    originalTransparencies = {},
    connections = {},
    excludedParts = {}
}

-- Função para verificar se uma parte deve ser excluída
local function shouldExclude(part)
    -- Não tornar transparente: céu, terreno, spawns, baseplate
    if part:IsA("Terrain") then return true end
    if part.Name == "Baseplate" then return true end
    if part.Name == "Base" then return true end
    if part.Parent and part.Parent.Name == "Camera" then return true end
    
    -- Não tornar transparente partes de jogadores
    for _, player in pairs(Players:GetPlayers()) do
        if player.Character and part:IsDescendantOf(player.Character) then
            return true
        end
    end
    
    return false
end

-- Função para aplicar X-Ray em uma parte
local function applyXRay(part)
    if not part:IsA("BasePart") then return end
    if shouldExclude(part) then return end
    
    -- Salva transparência original
    if not XrayModule.originalTransparencies[part] then
        XrayModule.originalTransparencies[part] = part.Transparency
    end
    
    -- Aplica transparência
    part.Transparency = 0.7
    
    -- Se tiver TextureID ou Decal, também deixa transparente
    for _, child in pairs(part:GetChildren()) do
        if child:IsA("Decal") or child:IsA("Texture") then
            if not XrayModule.originalTransparencies[child] then
                XrayModule.originalTransparencies[child] = child.Transparency
            end
            child.Transparency = 0.7
        end
    end
end

-- Função para remover X-Ray de uma parte
local function removeXRay(part)
    if not part:IsA("BasePart") then return end
    
    -- Restaura transparência original
    if XrayModule.originalTransparencies[part] then
        part.Transparency = XrayModule.originalTransparencies[part]
        XrayModule.originalTransparencies[part] = nil
    end
    
    -- Restaura Decals/Textures
    for _, child in pairs(part:GetChildren()) do
        if child:IsA("Decal") or child:IsA("Texture") then
            if XrayModule.originalTransparencies[child] then
                child.Transparency = XrayModule.originalTransparencies[child]
                XrayModule.originalTransparencies[child] = nil
            end
        end
    end
end

-- Aplica X-Ray em tudo que existe
local function applyXRayToAll()
    for _, obj in pairs(Workspace:GetDescendants()) do
        if XrayModule.xrayEnabled and obj:IsA("BasePart") then
            applyXRay(obj)
        end
    end
end

Scripts["Raio-X"] = {
    On = function()
        XrayModule.xrayEnabled = true
        print("[Raio-X] 🔍 Iniciando X-Ray...")
        
        -- Aplica X-Ray inicial
        applyXRayToAll()
        
        -- Monitora novos objetos adicionados
        XrayModule.connections.descendantAdded = Workspace.DescendantAdded:Connect(function(descendant)
            if not XrayModule.xrayEnabled then return end
            
            task.wait(0.1)
            
            if descendant:IsA("BasePart") then
                applyXRay(descendant)
            end
        end)
        
        -- Monitora quando jogadores entram
        XrayModule.connections.playerAdded = Players.PlayerAdded:Connect(function(player)
            player.CharacterAdded:Connect(function(character)
                task.wait(0.5)
                -- Garante que partes de personagens não fiquem transparentes
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        removeXRay(part)
                    end
                end
            end)
        end)
        
        -- Monitora personagem local
        XrayModule.connections.characterAdded = LocalPlayer.CharacterAdded:Connect(function(character)
            task.wait(0.5)
            -- Garante que seu próprio personagem não fique transparente
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    removeXRay(part)
                end
            end
        end)
        
        print("[Raio-X] ✅ X-Ray ativado!")
        print("[Raio-X] 👁️ Paredes agora estão transparentes!")
    end,
    
    Off = function()
        print("[Raio-X] 🔄 Desativando X-Ray...")
        
        XrayModule.xrayEnabled = false
        
        -- Desconecta eventos
        for _, connection in pairs(XrayModule.connections) do
            if connection and connection.Connected then
                connection:Disconnect()
            end
        end
        
        -- Restaura todas as transparências
        for obj, originalTransparency in pairs(XrayModule.originalTransparencies) do
            pcall(function()
                if obj and obj.Parent then
                    obj.Transparency = originalTransparency
                end
            end)
        end
        
        -- Limpa a tabela
        XrayModule.originalTransparencies = {}
        XrayModule.connections = {}
        
        print("[Raio-X] ✅ X-Ray desativado e paredes restauradas!")
    end
}

-- =============================================================
-- [ FUNÇÃO ESP (HUMANOIDE BRANCO COM BORDAS PRETAS + NOME PEQUENO) ]
-- =============================================================
local ESPEnabled = false
local ESPObjects = {}

local function createESP(player)
    if ESPObjects[player] then return end
    if player == LocalPlayer then return end
    
    local character = player.Character
    if not character then
        player.CharacterAdded:Wait()
        character = player.Character
    end
    
    -- Criar Highlight para o corpo todo
    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_Highlight"
    highlight.FillColor = Color3.fromRGB(255, 255, 255)
    highlight.OutlineColor = Color3.fromRGB(0, 0, 0)
    highlight.FillTransparency = 0.3
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = character
    
    -- Billboard para o nome
    local head = character:WaitForChild("Head", 5)
    if head then
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "ESP_Name"
        billboard.Size = UDim2.new(0, 100, 0, 30)
        billboard.StudsOffset = Vector3.new(0, 2.5, 0)
        billboard.AlwaysOnTop = true
        billboard.Adornee = head
        billboard.Parent = CoreGui
        billboard.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, 0, 1, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = player.Name
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.TextScaled = true
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 11
        nameLabel.TextStrokeTransparency = 0
        nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        nameLabel.Parent = billboard
        
        ESPObjects[player] = {Highlight = highlight, Billboard = billboard}
        
        player.CharacterAdded:Connect(function(newChar)
            if ESPObjects[player] then
                ESPObjects[player].Highlight:Destroy()
                ESPObjects[player].Billboard:Destroy()
                ESPObjects[player] = nil
            end
            task.wait(1)
            if ESPEnabled then
                createESP(player)
            end
        end)
    end
end

local function removeESP(player)
    if ESPObjects[player] then
        if ESPObjects[player].Highlight then
            ESPObjects[player].Highlight:Destroy()
        end
        if ESPObjects[player].Billboard then
            ESPObjects[player].Billboard:Destroy()
        end
        ESPObjects[player] = nil
    end
end

Scripts["ESP"] = {
    On = function()
        ESPEnabled = true
        for _, player in ipairs(Players:GetPlayers()) do
            spawn(function()
                createESP(player)
            end)
        end
        Players.PlayerAdded:Connect(function(player)
            if ESPEnabled then
                spawn(function()
                    task.wait(2)
                    createESP(player)
                end)
            end
        end)
        Players.PlayerRemoving:Connect(function(player)
            removeESP(player)
        end)
        print("[ESP] ✅ Ativado")
    end,
    
    Off = function()
        ESPEnabled = false
        for player, esp in pairs(ESPObjects) do
            if esp then
                if esp.Highlight then
                    esp.Highlight:Destroy()
                end
                if esp.Billboard then
                    esp.Billboard:Destroy()
                end
            end
        end
        ESPObjects = {}
        print("[ESP] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO ESP DISTÂNCIA ]
-- =============================================================
local ESPDistanceEnabled = false
local ESPDistanceObjects = {}

local function updateDistanceESP()
    if not ESPDistanceEnabled then return end
    for player, espData in pairs(ESPDistanceObjects) do
        if player ~= LocalPlayer and player.Character and LocalPlayer.Character then
            local targetHead = player.Character:FindFirstChild("Head")
            local localHead = LocalPlayer.Character:FindFirstChild("Head")
            if targetHead and localHead then
                local distance = (targetHead.Position - localHead.Position).Magnitude
                espData.Label.Text = string.format("%.1fm", distance)
            end
        end
    end
end

local function createDistanceESP(player)
    if ESPDistanceObjects[player] then return end
    if player == LocalPlayer then return end
    
    local character = player.Character
    if not character then
        player.CharacterAdded:Wait()
        character = player.Character
    end
    
    local head = character:WaitForChild("Head", 5)
    if head then
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "ESP_Distance"
        billboard.Size = UDim2.new(0, 80, 0, 25)
        billboard.StudsOffset = Vector3.new(0, 2, 0)
        billboard.AlwaysOnTop = true
        billboard.Adornee = head
        billboard.Parent = CoreGui
        billboard.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        
        local distanceLabel = Instance.new("TextLabel")
        distanceLabel.Size = UDim2.new(1, 0, 1, 0)
        distanceLabel.BackgroundTransparency = 1
        distanceLabel.Text = "0m"
        distanceLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        distanceLabel.TextScaled = true
        distanceLabel.Font = Enum.Font.GothamBold
        distanceLabel.TextSize = 10
        distanceLabel.TextStrokeTransparency = 0
        distanceLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        distanceLabel.Parent = billboard
        
        ESPDistanceObjects[player] = {Billboard = billboard, Label = distanceLabel}
        
        player.CharacterAdded:Connect(function(newChar)
            if ESPDistanceObjects[player] then
                ESPDistanceObjects[player].Billboard:Destroy()
                ESPDistanceObjects[player] = nil
            end
            task.wait(1)
            if ESPDistanceEnabled then
                createDistanceESP(player)
            end
        end)
    end
end

local function removeDistanceESP(player)
    if ESPDistanceObjects[player] then
        if ESPDistanceObjects[player].Billboard then
            ESPDistanceObjects[player].Billboard:Destroy()
        end
        ESPDistanceObjects[player] = nil
    end
end

Scripts["ESP Distance"] = {
    On = function()
        ESPDistanceEnabled = true
        for _, player in ipairs(Players:GetPlayers()) do
            spawn(function()
                createDistanceESP(player)
            end)
        end
        Players.PlayerAdded:Connect(function(player)
            if ESPDistanceEnabled then
                spawn(function()
                    task.wait(2)
                    createDistanceESP(player)
                end)
            end
        end)
        Players.PlayerRemoving:Connect(function(player)
            removeDistanceESP(player)
        end)
        local distanceConnection = RunService.Heartbeat:Connect(function()
            if ESPDistanceEnabled then
                updateDistanceESP()
            else
                distanceConnection:Disconnect()
            end
        end)
        print("[ESP Distance] ✅ Ativado")
    end,
    
    Off = function()
        ESPDistanceEnabled = false
        for player, espData in pairs(ESPDistanceObjects) do
            if espData and espData.Billboard then
                espData.Billboard:Destroy()
            end
        end
        ESPDistanceObjects = {}
        print("[ESP Distance] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO ESP VIDA ]
-- =============================================================
local ESPHealthEnabled = false
local ESPHealthObjects = {}

local function updateHealthColor(player, healthLabel, humanoid)
    if not humanoid then return end
    local health = humanoid.Health
    local maxHealth = humanoid.MaxHealth
    local healthPercent = health / maxHealth
    
    if healthPercent > 0.5 then
        local green = 255
        local red = math.floor(255 * (1 - healthPercent) * 2)
        healthLabel.TextColor3 = Color3.fromRGB(red, green, 0)
    else
        local red = 255
        local green = math.floor(255 * (healthPercent * 2))
        healthLabel.TextColor3 = Color3.fromRGB(red, green, 0)
    end
    healthLabel.Text = string.format("%d/%d", math.floor(health), math.floor(maxHealth))
end

local function createHealthESP(player)
    if ESPHealthObjects[player] then return end
    if player == LocalPlayer then return end
    
    local character = player.Character
    if not character then
        player.CharacterAdded:Wait()
        character = player.Character
    end
    
    local humanoid = character:WaitForChild("Humanoid", 5)
    local torso = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
    
    if humanoid and torso then
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "ESP_Health"
        billboard.Size = UDim2.new(0, 100, 0, 30)
        billboard.StudsOffset = Vector3.new(0, 0, 0)
        billboard.AlwaysOnTop = true
        billboard.Adornee = torso
        billboard.Parent = CoreGui
        billboard.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        
        local healthLabel = Instance.new("TextLabel")
        healthLabel.Size = UDim2.new(1, 0, 1, 0)
        healthLabel.BackgroundTransparency = 1
        healthLabel.Text = "100/100"
        healthLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
        healthLabel.TextScaled = true
        healthLabel.Font = Enum.Font.GothamBold
        healthLabel.TextSize = 11
        healthLabel.TextStrokeTransparency = 0
        healthLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        healthLabel.Parent = billboard
        
        updateHealthColor(player, healthLabel, humanoid)
        
        local healthConnection = humanoid.HealthChanged:Connect(function()
            if ESPHealthObjects[player] then
                updateHealthColor(player, healthLabel, humanoid)
            else
                healthConnection:Disconnect()
            end
        end)
        
        ESPHealthObjects[player] = {
            Billboard = billboard, 
            Label = healthLabel,
            Connection = healthConnection
        }
        
        player.CharacterAdded:Connect(function(newChar)
            if ESPHealthObjects[player] then
                ESPHealthObjects[player].Billboard:Destroy()
                if ESPHealthObjects[player].Connection then
                    ESPHealthObjects[player].Connection:Disconnect()
                end
                ESPHealthObjects[player] = nil
            end
            task.wait(1)
            if ESPHealthEnabled then
                createHealthESP(player)
            end
        end)
    end
end

local function removeHealthESP(player)
    if ESPHealthObjects[player] then
        if ESPHealthObjects[player].Billboard then
            ESPHealthObjects[player].Billboard:Destroy()
        end
        if ESPHealthObjects[player].Connection then
            ESPHealthObjects[player].Connection:Disconnect()
        end
        ESPHealthObjects[player] = nil
    end
end

Scripts["ESP Health"] = {
    On = function()
        ESPHealthEnabled = true
        for _, player in ipairs(Players:GetPlayers()) do
            spawn(function()
                createHealthESP(player)
            end)
        end
        Players.PlayerAdded:Connect(function(player)
            if ESPHealthEnabled then
                spawn(function()
                    task.wait(2)
                    createHealthESP(player)
                end)
            end
        end)
        Players.PlayerRemoving:Connect(function(player)
            removeHealthESP(player)
        end)
        print("[ESP Health] ✅ Ativado")
    end,
    
    Off = function()
        ESPHealthEnabled = false
        for player, espData in pairs(ESPHealthObjects) do
            if espData then
                if espData.Billboard then
                    espData.Billboard:Destroy()
                end
                if espData.Connection then
                    espData.Connection:Disconnect()
                end
            end
        end
        ESPHealthObjects = {}
        print("[ESP Health] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO NO CLIP (ATRAVESSAR PAREDES) - BYPASS AVANÇADO ]
-- =============================================================
local NoClipEnabled = false
local NoClipConnection
local OriginalCollisions = {}

local function advancedNoClip()
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    
    if not humanoid or not rootPart then return end
    
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            if not OriginalCollisions[part] then
                OriginalCollisions[part] = {
                    CanCollide = part.CanCollide,
                    CanQuery = part.CanQuery,
                    CollisionGroupId = part.CollisionGroupId
                }
            end
            part.CanCollide = false
            part.CanQuery = false
        end
    end
    
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
        rootPart.Velocity = rootPart.CFrame.LookVector * 50
    elseif UserInputService:IsKeyDown(Enum.KeyCode.S) then
        rootPart.Velocity = -rootPart.CFrame.LookVector * 50
    elseif UserInputService:IsKeyDown(Enum.KeyCode.A) then
        rootPart.Velocity = -rootPart.CFrame.RightVector * 50
    elseif UserInputService:IsKeyDown(Enum.KeyCode.D) then
        rootPart.Velocity = rootPart.CFrame.RightVector * 50
    end
    
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.LocalTransparencyModifier = 0.3
        end
    end
end

local function restoreCollisions()
    for part, originalProps in pairs(OriginalCollisions) do
        if part.Parent then
            part.CanCollide = originalProps.CanCollide
            part.CanQuery = originalProps.CanQuery
            part.CollisionGroupId = originalProps.CollisionGroupId
            part.LocalTransparencyModifier = 0
        end
    end
    OriginalCollisions = {}
end

Scripts["No Clip"] = {
    On = function()
        NoClipEnabled = true
        
        NoClipConnection = RunService.Heartbeat:Connect(function()
            if NoClipEnabled then
                advancedNoClip()
            else
                NoClipConnection:Disconnect()
                restoreCollisions()
            end
        end)
        
        LocalPlayer.CharacterAdded:Connect(function()
            if NoClipEnabled then
                task.wait(2)
                OriginalCollisions = {}
            end
        end)
        
        print("[No Clip] ✅ Ativado - Bypass avançado ativo!")
    end,
    
    Off = function()
        NoClipEnabled = false
        if NoClipConnection then
            NoClipConnection:Disconnect()
        end
        restoreCollisions()
        print("[No Clip] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO SPEED BOOST (VELOCIDADE) ]
-- =============================================================
local SpeedBoostEnabled = false
local OriginalWalkSpeed = 16
local SpeedConnection

local function applySpeedBoost()
    if not SpeedBoostEnabled then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    -- Salvar velocidade original
    if humanoid.WalkSpeed ~= getgenv().CAI_VALUE then
        OriginalWalkSpeed = humanoid.WalkSpeed
    end
    
    -- Aplicar nova velocidade (com limite máximo)
    local newSpeed = math.clamp(getgenv().CAI_VALUE or 16, 16, 500)
    humanoid.WalkSpeed = newSpeed
end

Scripts["Speed Boost"] = {
    On = function()
        SpeedBoostEnabled = true
        
        -- Aplicar velocidade inicial
        applySpeedBoost()
        
        -- Monitorar mudanças de personagem
        SpeedConnection = RunService.Heartbeat:Connect(function()
            if SpeedBoostEnabled then
                applySpeedBoost()
            else
                SpeedConnection:Disconnect()
            end
        end)
        
        -- Restaurar ao trocar de personagem
        LocalPlayer.CharacterAdded:Connect(function()
            if SpeedBoostEnabled then
                task.wait(2)
                applySpeedBoost()
            end
        end)
        
        print("[Speed Boost] ✅ Ativado - Velocidade: " .. (getgenv().CAI_VALUE or 16) .. " (Use o slider para ajustar)")
    end,
    
    Off = function()
        SpeedBoostEnabled = false
        
        if SpeedConnection then
            SpeedConnection:Disconnect()
        end
        
        -- Restaurar velocidade original
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.WalkSpeed = OriginalWalkSpeed
            end
        end
        
        print("[Speed Boost] ❌ Desativado")
    end
}

-- =============================================================
-- [ FUNÇÃO INFINITE JUMP COM BYPASS AVANÇADO ]
-- =============================================================
local InfiniteJumpEnabled = false
local InfiniteJumpModule = {
    jumpEnabled = false,
    defaultJumpPower = 50,
    customJumpPower = getgenv().CAI_VALUE or 50,
    jumpCooldown = false,
    connections = {},
    protectionLevel = 0,
    
    -- Método 1: JumpPower direto (sem proteção)
    Method1 = function(self)
        local character = LocalPlayer.Character
        if not character then return end
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.JumpPower = self.customJumpPower
        end
    end,
    
    -- Método 2: Impulso vertical via Velocity (proteção média)
    Method2 = function(self)
        local character = LocalPlayer.Character
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if hrp and not self.jumpCooldown then
            self.jumpCooldown = true
            
            local jumpForce = self.customJumpPower * 1.5
            hrp.Velocity = Vector3.new(
                hrp.Velocity.X,
                jumpForce,
                hrp.Velocity.Z
            )
            
            task.wait(0.1)
            self.jumpCooldown = false
        end
    end,
    
    -- Método 3: Impulso via AssemblyLinearVelocity (proteção forte)
    Method3 = function(self)
        local character = LocalPlayer.Character
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if hrp and not self.jumpCooldown then
            self.jumpCooldown = true
            
            local jumpForce = self.customJumpPower * 1.8
            hrp.AssemblyLinearVelocity = Vector3.new(
                hrp.AssemblyLinearVelocity.X,
                jumpForce,
                hrp.AssemblyLinearVelocity.Z
            )
            
            task.wait(0.1)
            self.jumpCooldown = false
        end
    end,
    
    -- Método 4: CFrame teleport para cima (proteção muito forte)
    Method4 = function(self)
        local character = LocalPlayer.Character
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if hrp and not self.jumpCooldown then
            self.jumpCooldown = true
            
            local jumpHeight = self.customJumpPower / 10
            hrp.CFrame = hrp.CFrame + Vector3.new(0, jumpHeight, 0)
            
            -- Adiciona velocidade para simular pulo natural
            hrp.Velocity = Vector3.new(
                hrp.Velocity.X,
                self.customJumpPower,
                hrp.Velocity.Z
            )
            
            task.wait(0.15)
            self.jumpCooldown = false
        end
    end,
    
    -- Detecção de proteção
    DetectProtection = function(self)
        local character = LocalPlayer.Character
        if not character then return end
        local humanoid = character:FindFirstChild("Humanoid")
        if not humanoid then return end
        
        local originalJump = humanoid.JumpPower
        local testJump = 100
        
        humanoid.JumpPower = testJump
        task.wait(0.1)
        
        if humanoid.JumpPower == testJump then
            self.protectionLevel = 0
            print("[Infinite Jump] 🟢 Sem proteção - Método Direto")
        elseif humanoid.JumpPower ~= testJump and humanoid.JumpPower ~= originalJump then
            self.protectionLevel = 1
            print("[Infinite Jump] 🟡 Proteção média - Método Velocity")
        else
            self.protectionLevel = 2
            print("[Infinite Jump] 🔴 Proteção forte - Método Híbrido")
        end
        
        humanoid.JumpPower = originalJump
    end,
    
    -- Função de pulo
    OnJumpRequest = function(self)
        if not self.jumpEnabled then return end
        
        -- Atualiza valor customizado
        if getgenv().CAI_VALUE then
            self.customJumpPower = getgenv().CAI_VALUE
        end
        
        -- Aplica método baseado na proteção
        pcall(function()
            if self.protectionLevel == 0 then
                self:Method1()
                local character = LocalPlayer.Character
                if character then
                    local humanoid = character:FindFirstChild("Humanoid")
                    if humanoid then
                        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end
            elseif self.protectionLevel == 1 then
                self:Method2()
            elseif self.protectionLevel == 2 then
                self:Method3()
            else
                self:Method4()
            end
        end)
    end,
    
    -- Inicializar
    StartInfiniteJump = function(self)
        self.jumpEnabled = true
        self:DetectProtection()
        
        -- Atualiza JumpPower constantemente
        self.connections.jumpLoop = RunService.Heartbeat:Connect(function()
            if not self.jumpEnabled then return end
            
            -- Atualiza valor se mudou
            if getgenv().CAI_VALUE and getgenv().CAI_VALUE ~= self.customJumpPower then
                self.customJumpPower = getgenv().CAI_VALUE
                print("[Infinite Jump] 🦘 Novo poder de pulo:", self.customJumpPower)
            end
            
            -- Mantém JumpPower
            if self.protectionLevel == 0 then
                self:Method1()
            end
        end)
        
        -- Detecta espaço pressionado para pular infinitamente
        self.connections.jumpInput = UserInputService.JumpRequest:Connect(function()
            self:OnJumpRequest()
        end)
        
        -- Monitora mudanças de personagem
        self.connections.charAdded = LocalPlayer.CharacterAdded:Connect(function(newChar)
            task.wait(0.5)
            self:DetectProtection()
        end)
        
        -- Monitora reset de JumpPower
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChild("Humanoid")
            if humanoid then
                self.connections.jumpChanged = humanoid:GetPropertyChangedSignal("JumpPower"):Connect(function()
                    if self.jumpEnabled and humanoid.JumpPower ~= self.customJumpPower and self.protectionLevel == 0 then
                        self.protectionLevel = 1
                        print("[Infinite Jump] ⚠️ Anti-cheat detectado! Mudando método")
                    end
                end)
            end
        end
        
        print("[Infinite Jump] ✅ Ativado! Poder:", self.customJumpPower)
    end,
    
    -- Desativar
    DisableInfiniteJump = function(self)
        self.jumpEnabled = false
        
        for _, conn in pairs(self.connections) do
            if conn then
                conn:Disconnect()
            end
        end
        
        self.connections = {}
        
        -- Restaurar JumpPower
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.JumpPower = self.defaultJumpPower
            end
        end
        
        print("[Infinite Jump] ❌ Desativado")
    end
}

Scripts["Infinite Jump"] = {
    On = function()
        InfiniteJumpEnabled = true
        InfiniteJumpModule:StartInfiniteJump()
        print("[Infinite Jump] ✅ Ativado com bypass avançado")
    end,
    
    Off = function()
        InfiniteJumpEnabled = false
        InfiniteJumpModule:DisableInfiniteJump()
        print("[Infinite Jump] ❌ Desativado")
    end
}

-- =============================================================
-- [ CONFIGURAÇÕES DE TEMA ]
-- =============================================================
local ThemeColor = Color3.fromRGB(255, 140, 0)
local DarkOrange = Color3.fromRGB(130, 60, 0)

-- ================= GUI BASE =================

local gui = Instance.new("ScreenGui", CoreGui)
gui.Name = "CAI_HUB"
gui.ResetOnSpawn = false

-- ================= JANELA PRINCIPAL =================

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0,225,0,320)
main.Position = UDim2.new(0.5,0,0.5,0)
main.AnchorPoint = Vector2.new(0.5,0.5)
main.BackgroundColor3 = Color3.fromRGB(10,10,10)
main.BorderSizePixel = 0
main.Visible = false
Instance.new("UICorner", main).CornerRadius = UDim.new(0,12)

local border = Instance.new("UIStroke", main)
border.Thickness = 2.5
border.Color = ThemeColor
local borderGradient = Instance.new("UIGradient", border)
borderGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, DarkOrange),
    ColorSequenceKeypoint.new(0.5, ThemeColor),
    ColorSequenceKeypoint.new(1, DarkOrange)
}

local header = Instance.new("Frame", main)
header.Size = UDim2.new(1,0,0,40)
header.BackgroundColor3 = Color3.fromRGB(15,15,15)
Instance.new("UICorner", header).CornerRadius = UDim.new(0,12)

local title = Instance.new("TextLabel", header)
title.Size = UDim2.new(1,0,1,0)
title.BackgroundTransparency = 1
title.Text = "CAI HUB"
title.Font = Enum.Font.GothamBlack
title.TextSize = 15
title.TextColor3 = ThemeColor

-- Lógica de Arrastar Main (Persistente)
local dragging, dragStart, startPos
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function() dragging = false end)

local content = Instance.new("ScrollingFrame", main)
content.Position = UDim2.new(0,10,0,50)
content.Size = UDim2.new(1,-20,1,-60)
content.CanvasSize = UDim2.new(0,0,0,0)
content.ScrollBarThickness = 2
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarImageColor3 = ThemeColor

local contentLayout = Instance.new("UIListLayout", content)
contentLayout.Padding = UDim.new(0,6)
contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    content.CanvasSize = UDim2.new(0,0,0,contentLayout.AbsoluteContentSize.Y+10)
end)

-- ================= BOLINHA MÓVEL (TRANSPARENTE) =================

local floatButton = Instance.new("TextButton", gui)
floatButton.Size = UDim2.new(0,60,0,60)
floatButton.Position = UDim2.new(0,20,0.5,-30)
floatButton.BackgroundTransparency = 1
floatButton.Text = "⚒️"
floatButton.Font = Enum.Font.GothamBlack
floatButton.TextSize = 40
floatButton.TextColor3 = Color3.fromRGB(255,255,255)
floatButton.ZIndex = 1000

local f_dragging, f_dragStart, f_startPos, movedFloat = false, nil, nil, false
floatButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        f_dragging = true
        f_dragStart = input.Position
        f_startPos = floatButton.Position
        movedFloat = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if f_dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - f_dragStart
        if delta.Magnitude > 5 then movedFloat = true end
        floatButton.Position = UDim2.new(f_startPos.X.Scale, f_startPos.X.Offset + delta.X, f_startPos.Y.Scale, f_startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function() f_dragging = false end)

-- ================= WIDGETS =================

local function CreateSlider(parent, placeholder)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1,0,0,36)
    card.BackgroundColor3 = Color3.fromRGB(18,18,18)
    Instance.new("UICorner", card).CornerRadius = UDim.new(0,8)
    local sStroke = Instance.new("UIStroke", card)
    sStroke.Color = DarkOrange
    sStroke.Thickness = 1.5

    local box = Instance.new("TextBox", card)
    box.Size = UDim2.new(1,-20,1,0)
    box.Position = UDim2.new(0,10,0,0)
    box.BackgroundTransparency = 1
    box.PlaceholderText = placeholder
    box.Text = tostring(getgenv().CAI_VALUE or 50)
    box.TextColor3 = Color3.fromRGB(255,255,255)
    box.Font = Enum.Font.GothamBold
    box.TextSize = 12
    box.ClearTextOnFocus = false
    box.FocusLost:Connect(function()
        local num = tonumber(box.Text)
        if num then
            num = math.clamp(num, 16, 500)
            getgenv().CAI_VALUE = num
            box.Text = tostring(num)
            print("[Slider] Valor ajustado para: " .. num)
        else
            box.Text = tostring(getgenv().CAI_VALUE or 50)
        end
    end)
end

local function CreateToggle(parent, text)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1,0,0,34)
    card.BackgroundColor3 = Color3.fromRGB(18,18,18)
    Instance.new("UICorner", card).CornerRadius = UDim.new(0,8)
    local tStroke = Instance.new("UIStroke", card)
    tStroke.Color = Color3.fromRGB(40,40,40)
    
    local label = Instance.new("TextLabel", card)
    label.Position = UDim2.new(0,10,0,0)
    label.Size = UDim2.new(1,-60,1,0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.Font = Enum.Font.GothamBold
    label.TextSize = 11
    label.TextColor3 = Color3.fromRGB(200,200,200)
    label.TextXAlignment = Enum.TextXAlignment.Left

    local switch = Instance.new("Frame", card)
    switch.Size = UDim2.new(0,30,0,14)
    switch.Position = UDim2.new(1,-40,0.5,0)
    switch.AnchorPoint = Vector2.new(0,0.5)
    switch.BackgroundColor3 = Color3.fromRGB(35,35,35)
    Instance.new("UICorner", switch).CornerRadius = UDim.new(1,0)

    local knob = Instance.new("Frame", switch)
    knob.Size = UDim2.new(0,10,0,10)
    knob.Position = UDim2.new(0,2,0.5,0)
    knob.AnchorPoint = Vector2.new(0,0.5)
    knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1,0)

    local state = false
    local sP, sT
    card.InputBegan:Connect(function(i) 
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then 
            sP, sT = i.Position, tick() 
        end 
    end)
    
    card.InputEnded:Connect(function(i)
        if sP and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
            if (i.Position - sP).Magnitude < 10 and (tick() - sT) < 0.3 then
                state = not state
                TweenService:Create(switch, TweenInfo.new(0.2), {BackgroundColor3 = state and ThemeColor or Color3.fromRGB(35,35,35)}):Play()
                TweenService:Create(tStroke, TweenInfo.new(0.2), {Color = state and ThemeColor or Color3.fromRGB(40,40,40)}):Play()
                knob:TweenPosition(state and UDim2.new(1,-12,0.5,0) or UDim2.new(0,2,0.5,0), "Out", "Quad", 0.15, true)
                if Scripts[text] then 
                    if state then 
                        Scripts[text].On() 
                    else 
                        Scripts[text].Off() 
                    end 
                end
            end
            sP = nil
        end
    end)
end

-- ================= MONTAGEM =================

CreateSlider(content, "Valor Speed/Jump (16-500)")

local sorted = {}
for n in pairs(Scripts) do table.insert(sorted, n) end
table.sort(sorted)
for _, name in ipairs(sorted) do CreateToggle(content, name) end

-- ================= ABRIR/FECHAR PERSISTENTE =================

local isOpen = false
local originalSize = main.Size

floatButton.MouseButton1Click:Connect(function()
    if movedFloat then return end
    
    isOpen = not isOpen
    if isOpen then
        main.Visible = true
        main.Size = UDim2.new(0,0,0,0)
        TweenService:Create(main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = originalSize}):Play()
    else
        local tw = TweenService:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0,0,0,0)})
        tw:Play()
        tw.Completed:Connect(function() if not isOpen then main.Visible = false end end)
    end
end)

-- ================= ANIMAÇÃO DO GRADIENTE =================

task.spawn(function()
    local r = 0
    while task.wait(0.04) do
        r = (r + 1) % 360
        borderGradient.Rotation = r
    end
end)

-- ================= LIMPEZA AUTOMÁTICA =================

Players.LocalPlayer.CharacterAdded:Connect(function()
    if ESPEnabled then
        task.wait(2)
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Players.LocalPlayer then
                if ESPObjects[player] then removeESP(player) end
                createESP(player)
            end
        end
    end
    
    if ESPDistanceEnabled then
        task.wait(2)
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Players.LocalPlayer then
                if ESPDistanceObjects[player] then removeDistanceESP(player) end
                createDistanceESP(player)
            end
        end
    end
    
    if ESPHealthEnabled then
        task.wait(2)
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Players.LocalPlayer then
                if ESPHealthObjects[player] then removeHealthESP(player) end
                createHealthESP(player)
            end
        end
    end
end)

print("=========================================")
print("[CAI HUB] ✅ Script completo carregado!")
print("[Fly] ✅ Integrado - Use WASD + câmera para voar")
print("[Invisível] ✅ Sem GUI - Use o toggle do CAI HUB")
print("[Raio-X] ✅ Funcional")
print("[Speed Boost] ✅ Use slider para velocidade")
print("[Infinite Jump] ✅ Bypass avançado")
print("=========================================")