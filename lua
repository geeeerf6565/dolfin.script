--[[
  Roblox Cheat Menu Script (Lua)
  Features:
    - Movable green menu
    - Fly (adjustable speed 0-100)
    - Speed Hack (adjustable speed 0-100)
    - High Jump (adjustable 0-100)
    - Small platform under player, moves up on toggle
    - Anti-knockback (no getting flung)
    - Hitbox expander (adjustable 0-100)
    - Player highlight (ESP, bright green)
  Paste this into your executor. For learning/educational purposes only.
]]

-- GLOBALS
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local HighlightService = game:GetService("Highlight") or Instance.new("Folder", game.CoreGui)
local Camera = workspace.CurrentCamera

-- MENU UI (movable, green)
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "GreenMenuGui"
local Frame = Instance.new("Frame", ScreenGui)
Frame.Size = UDim2.new(0, 250, 0, 380)
Frame.Position = UDim2.new(0.1, 0, 0.1, 0)
Frame.BackgroundColor3 = Color3.new(0, 0.7, 0)
Frame.BackgroundTransparency = 0.1
Frame.Active = true
Frame.Draggable = true

local UIListLayout = Instance.new("UIListLayout", Frame)
UIListLayout.Padding = UDim.new(0, 10)
local function addLabel(text)
    local lbl = Instance.new("TextLabel", Frame)
    lbl.Text = text
    lbl.TextColor3 = Color3.new(1,1,1)
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -10, 0, 24)
    lbl.Font = Enum.Font.SourceSansBold
    lbl.TextSize = 20
    return lbl
end
local function addSlider(text, min, max, callback)
    local lbl = Instance.new("TextLabel", Frame)
    lbl.Text = text .. ": "..tostring(min)
    lbl.TextColor3 = Color3.new(1,1,1)
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -10, 0, 24)
    lbl.Font = Enum.Font.SourceSans
    lbl.TextSize = 18
    local slider = Instance.new("TextButton", Frame)
    slider.Text = "[---|-----------------]"
    slider.Size = UDim2.new(1, -10, 0, 24)
    slider.BackgroundColor3 = Color3.new(0.2,0.4,0.2)
    slider.TextColor3 = Color3.new(1,1,1)
    slider.Font = Enum.Font.SourceSans
    slider.TextSize = 16

    local val = min
    slider.MouseButton1Click:Connect(function()
        local input
        input = game:GetService("UserInputService").InputBegan:Connect(function(k)
            if k.UserInputType == Enum.UserInputType.Keyboard then
                if k.KeyCode == Enum.KeyCode.Left then
                    val = math.max(min, val - 1)
                elseif k.KeyCode == Enum.KeyCode.Right then
                    val = math.min(max, val + 1)
                elseif k.KeyCode == Enum.KeyCode.Escape then
                    input:Disconnect()
                end
                lbl.Text = text..": "..tostring(val)
                local pct = (val - min)/(max-min)
                slider.Text = ("[%s|%s]"):format(string.rep("-", math.floor(20*pct)), string.rep("-", 20-math.floor(20*pct)))
                callback(val)
            end
        end)
    end)
    return lbl, slider
end

local function addToggle(text, callback)
    local btn = Instance.new("TextButton", Frame)
    btn.Text = text..": OFF"
    btn.Size = UDim2.new(1, -10, 0, 28)
    btn.BackgroundColor3 = Color3.new(0.15,0.3,0.1)
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.SourceSans
    btn.TextSize = 18
    local _state = false
    btn.MouseButton1Click:Connect(function()
        _state = not _state
        btn.Text = text .. ( _state and ": ON" or ": OFF")
        callback(_state)
    end)
    return btn
end

---------------------------------------------------
-- SCRIPTS

-- [1] Fly
local flying = false
local flySpeed = 50

local function flyFunc(on)
    flying = on
    if on then
        local bodyVel = Instance.new("BodyVelocity")
        bodyVel.Velocity = Vector3.new()
        bodyVel.MaxForce = Vector3.new(1,1,1) * math.huge
        bodyVel.Parent = LocalPlayer.Character.HumanoidRootPart
        local con; con = RunService.RenderStepped:Connect(function()
            if not flying or not (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")) then
                bodyVel:Destroy()
                con:Disconnect()
                return
            end
            local moveVec = Vector3.new()
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                moveVec = moveVec + Camera.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                moveVec = moveVec - Camera.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                moveVec = moveVec - Camera.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                moveVec = moveVec + Camera.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                moveVec = moveVec + Camera.CFrame.UpVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                moveVec = moveVec - Camera.CFrame.UpVector
            end
            bodyVel.Velocity = moveVec.Unit * flySpeed
            if moveVec.Magnitude == 0 then bodyVel.Velocity = Vector3.new(0,0,0) end
        end)
    end
end

local function setFlySpeed(val)
    flySpeed = val
end

local _, flySlider = addSlider("Fly Speed", 0, 100, setFlySpeed)
local flyBtn = addToggle("Enable Fly", flyFunc)

-- [2] Speed Hack
local speedActive = false
local speedVal = 16
local normalWalkSpeed = 16
local function setSpeed(val)
    speedVal = val
    if speedActive and LocalPlayer.Character then
        LocalPlayer.Character.Humanoid.WalkSpeed = speedVal
    end
end
local function speedToggle(on)
    speedActive = on
    if on then
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            normalWalkSpeed = LocalPlayer.Character.Humanoid.WalkSpeed
            LocalPlayer.Character.Humanoid.WalkSpeed = speedVal
        end
    else
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            LocalPlayer.Character.Humanoid.WalkSpeed = normalWalkSpeed
        end
    end
end

local _, speedSlider = addSlider("Run Speed", 0, 100, setSpeed)
local speedBtn = addToggle("Fast Run", speedToggle)

-- [3] High Jump
local jumpVal = 50
local normalJump = 50
local highJumpActive = false
local function setJump(val)
    jumpVal = val
    if highJumpActive and LocalPlayer.Character then
        LocalPlayer.Character.Humanoid.JumpPower = jumpVal
    end
end
local function jumpToggle(on)
    highJumpActive = on
    if on then
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            normalJump = LocalPlayer.Character.Humanoid.JumpPower
            LocalPlayer.Character.Humanoid.JumpPower = jumpVal
        end
    else
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            LocalPlayer.Character.Humanoid.JumpPower = normalJump
        end
    end
end

local _, jumpSlider = addSlider("Jump Power", 0, 100, setJump)
local jumpBtn = addToggle("High Jump", jumpToggle)

-- [4] Platform Under Feet (movable up with menu toggle)
local platform
local platformUp = false
local function platformToggle(on)
    platformUp = on
    if on then
        if not platform then
            platform = Instance.new("Part")
            platform.Anchored = true
            platform.Size = Vector3.new(4,0.5,4)
            platform.Position = LocalPlayer.Character.HumanoidRootPart.Position - Vector3.new(0,2.5,0)
            platform.Transparency = 0.3
            platform.BrickColor = BrickColor.new("Bright green")
            platform.Parent = workspace
        end
        local con; con = RunService.RenderStepped:Connect(function()
            if platformUp and LocalPlayer.Character then
                platform.Position = LocalPlayer.Character.HumanoidRootPart.Position - Vector3.new(0,2.5,0)
            end
            if not platformUp then
                if platform then platform:Destroy() platform = nil end
                con:Disconnect()
            end
        end)
    else
        if platform then
            platform:Destroy()
            platform = nil
        end
    end
end
local platformBtn = addToggle("Lift Platform", platformToggle)

-- [5] Anti-knockback
local antiKB = false
local function antiKBToggle(on)
    antiKB = on
    if on then
        for _,obj in pairs(LocalPlayer.Character.HumanoidRootPart:GetChildren()) do
            if obj:IsA("BodyVelocity") or obj:IsA("BodyThrust") or obj:IsA("BodyForce") then
                obj:Destroy()
            end
        end
        LocalPlayer.Character.HumanoidRootPart.ChildAdded:Connect(function(child)
            if antiKB and (child:IsA("BodyVelocity") or child:IsA("BodyThrust") or child:IsA("BodyForce")) then
                wait(0.1)
                child:Destroy()
            end
        end)
    end
end
local antiKBBtn = addToggle("Anti-Knockback", antiKBToggle)

-- [6] Hitbox Expander
local hitboxVal = 5
local hitboxActive = false
local function setHitbox(val)
    hitboxVal = val
    if hitboxActive and LocalPlayer.Character then
        for _,v in pairs(LocalPlayer.Character:GetChildren()) do
            if v:IsA("Part") or v:IsA("MeshPart") then
                v.Size = Vector3.new(hitboxVal, v.Size.Y, hitboxVal)
            end
        end
    end
end
local function hitboxToggle(on)
    hitboxActive = on
    if on then
        for _,v in pairs(LocalPlayer.Character:GetChildren()) do
            if v:IsA("Part") or v:IsA("MeshPart") then
                v.Size = Vector3.new(hitboxVal, v.Size.Y, hitboxVal)
            end
        end
    else
        -- Optional: reset size (may not be safe!)
    end
end
local _, hitboxSlider = addSlider("Hitbox Size", 0, 100, setHitbox)
local hitboxBtn = addToggle("Expand HitBox", hitboxToggle)

-- [7] ESP (Highlight all players in green)
local espActive = false
local highlights = {}
local function setESP(on)
    espActive = on
    if on then
        for _,plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and not highlights[plr] then
                local h = Instance.new("Highlight")
                h.FillColor = Color3.fromRGB(0,255,0)
                h.OutlineColor = Color3.new(0,0,0)
                h.Parent = plr.Character
                highlights[plr] = h
            end
        end
        Players.PlayerAdded:Connect(function(plr)
            plr.CharacterAdded:Connect(function(char)
                if espActive then
                    local h = Instance.new("Highlight")
                    h.FillColor = Color3.fromRGB(0,255,0)
                    h.OutlineColor = Color3.new(0,0,0)
                    h.Parent = char
                    highlights[plr] = h
                end
            end)
        end)
    else
        for _,h in pairs(highlights) do
            h:Destroy()
        end
        highlights = {}
    end
end
local espBtn = addToggle("Player ESP (Green)", setESP)

addLabel("Use arrow keys on sliders, click to activate!")

-- End of script
