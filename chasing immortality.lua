local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "Chasing Immortality Hub | Daley Hub v20.1",
   LoadingTitle = "Daley Hub v20.1",
   LoadingSubtitle = "Infinite Yield Flight Style",
   ConfigurationSaving = { Enabled = true, FolderName = "DaleyHub_CI", FileName = "MainConfig" }
})

local Remote = game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("Clicked")
local Player = game.Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- Global States
local _G = {
    WalkSpeed = 16,
    Noclip = false,
    Flying = false,
    FlySpeed = 50,
    CollectESP = false,
    AutoRepeat = false,
    AutoStory = false,
    AutoUpgrade = false,
    AutoCultivate = false,
    AutoQuests = false
}

-- Tabs
local MainTab = Window:CreateTab("Automation", 4483362458)
local QuestTab = Window:CreateTab("Quests", 4483362458)
local MoveTab = Window:CreateTab("Movement", 4483362458)
local VisualTab = Window:CreateTab("Visuals", 4483362458)

--- MOVEMENT SECTION ---
MoveTab:CreateSection("Character")

MoveTab:CreateSlider({
   Name = "WalkSpeed",
   Range = {16, 500},
   Increment = 1,
   CurrentValue = 16,
   Flag = "WS_Slider",
   Callback = function(Value) _G.WalkSpeed = Value end,
})

MoveTab:CreateToggle({
   Name = "Noclip",
   CurrentValue = false,
   Flag = "NoclipToggle",
   Callback = function(Value) _G.Noclip = Value end,
})

MoveTab:CreateSection("Inf Yield Style Fly")

MoveTab:CreateToggle({
   Name = "Fly Mode",
   CurrentValue = false,
   Flag = "FlyToggle",
   Callback = function(Value)
       _G.Flying = Value
       local char = Player.Character
       if not char or not char:FindFirstChild("HumanoidRootPart") then return end
       
       if Value then
           -- Setup Flight Physics (The IY Way)
           local BV = Instance.new("BodyVelocity")
           local BG = Instance.new("BodyGyro")
           
           BV.Name = "IY_Fly_BV"
           BV.Parent = char.HumanoidRootPart
           BV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
           BV.Velocity = Vector3.new(0, 0, 0)
           
           BG.Name = "IY_Fly_BG"
           BG.Parent = char.HumanoidRootPart
           BG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
           BG.P = 90000
           BG.CFrame = char.HumanoidRootPart.CFrame
       else
           -- Clean up
           if char.HumanoidRootPart:FindFirstChild("IY_Fly_BV") then char.HumanoidRootPart.IY_Fly_BV:Destroy() end
           if char.HumanoidRootPart:FindFirstChild("IY_Fly_BG") then char.HumanoidRootPart.IY_Fly_BG:Destroy() end
           if char:FindFirstChild("Humanoid") then char.Humanoid.PlatformStand = false end
       end
   end,
})

MoveTab:CreateSlider({
   Name = "Fly Speed",
   Range = {10, 500},
   Increment = 5,
   CurrentValue = 50,
   Flag = "FlySpeed",
   Callback = function(Value) _G.FlySpeed = Value end,
})

-- Master Physics Loop
RunService.RenderStepped:Connect(function()
    local char = Player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart
    local hum = char:FindFirstChildOfClass("Humanoid")

    -- Speed
    if hum then hum.WalkSpeed = _G.WalkSpeed end

    -- Noclip (Stepped for collision physics)
    if _G.Noclip or _G.Flying then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end

    -- IY Flight Movement Logic
    if _G.Flying then
        local BV = hrp:FindFirstChild("IY_Fly_BV")
        local BG = hrp:FindFirstChild("IY_Fly_BG")
        
        if BV and BG then
            hum.PlatformStand = true
            local camera = workspace.CurrentCamera
            local moveDir = Vector3.new(0,0,0)

            if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir = moveDir - Vector3.new(0,1,0) end

            BG.CFrame = camera.CFrame
            BV.Velocity = moveDir * _G.FlySpeed
        end
    end
end)

--- VISUALS SECTION ---
VisualTab:CreateToggle({
   Name = "Universal ESP",
   CurrentValue = false,
   Flag = "ESPToggle",
   Callback = function(Value)
      _G.CollectESP = Value
      if not Value then
          for _, v in pairs(game.Workspace:GetDescendants()) do
              if v:IsA("Highlight") and v.Name == "DaleyESP" then v:Destroy() end
          end
      end
   end,
})

task.spawn(function()
    while task.wait(2) do
        if _G.CollectESP then
            for _, v in pairs(game.Workspace:GetDescendants()) do
                if v:IsA("ProximityPrompt") or v.Name == "Collect" or v.Name == "ClickDetector" then
                    local target = v.Parent
                    if (target:IsA("Model") or target:IsA("BasePart")) and not target:FindFirstChild("DaleyESP") then
                        local h = Instance.new("Highlight")
                        h.Name = "DaleyESP"
                        h.FillColor = Color3.fromRGB(0, 255, 150)
                        h.Parent = target
                    end
                end
            end
        end
    end
end)

--- AUTOMATION TAB ---
local function BruteForce(toggleName, remotePrefix)
    task.spawn(function()
        while _G[toggleName] do
            for i = 1, 100 do
                if not _G[toggleName] then break end
                Remote:FireServer(remotePrefix .. "_" .. tostring(i), true)
            end
            task.wait(0.1)
        end
    end)
end

MainTab:CreateToggle({Name = "Auto Repeatables", CurrentValue = false, Callback = function(v) _G.AutoRepeat = v if v then BruteForce("AutoRepeat", "Repeatable") end end})
MainTab:CreateToggle({Name = "Auto Story", CurrentValue = false, Callback = function(v) _G.AutoStory = v if v then BruteForce("AutoStory", "Special") end end})
MainTab:CreateToggle({Name = "Auto Upgrades", CurrentValue = false, Callback = function(v) _G.AutoUpgrade = v if v then BruteForce("AutoUpgrade", "Upgrade") end end})
MainTab:CreateToggle({Name = "Auto Cultivate", CurrentValue = false, Callback = function(v) _G.AutoCultivate = v task.spawn(function() while _G.AutoCultivate do Remote:FireServer("Cultivate", false) task.wait(0.1) end end) end})

--- QUESTS TAB ---
QuestTab:CreateToggle({
   Name = "Auto Move Quests (1-100)",
   CurrentValue = false,
   Callback = function(Value)
      _G.AutoQuests = Value
      if Value then
          task.spawn(function()
              while _G.AutoQuests do
                  for i = 1, 100 do
                      if not _G.AutoQuests then break end
                      Remote:FireServer("ServerQuest", false, "Move", tostring(i))
                  end
                  task.wait(0.2) 
              end
          end)
      end
   end,
})

Rayfield:LoadConfiguration()
