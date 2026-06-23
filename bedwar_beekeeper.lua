_G.toggle = true
_G.Keybind = 0x52 -- R https://learn.microsoft.com/en-us/windows/win32/inputdev/virtual-key-codes

local RefreshRate = 14

function WTS(part)
    local screen, onScreen = WorldToScreen(part.Position)
    local dist = (workspace.CurrentCamera.Position - part.Position).Magnitude
    return screen, onScreen, dist
end

function ESP(part, text)
    if not part then return end

    local name = Drawing.new("Text")
    name.Text = text
    name.Color = Color3.fromHSV(tick() * 24 % 255 / 255, 1, 1)
    name.Position = WTS(part)
    name.Size = 18
    name.Outline = true
    name.Center = true
    name.Visible = true

    local Bottom = Drawing.new("Text")
    Bottom.Color = Color3.fromHSV(tick() * 24 % 255 / 255, 1, 1)
    Bottom.Position = WTS(part) + Vector2.new(0, 15)
    Bottom.Size = 18
    Bottom.Outline = true
    Bottom.Center = true
    Bottom.Visible = true

    task.spawn(function()
        while true do
            task.wait(RefreshRate / 1000)

            if not part:IsDescendantOf(workspace) then
                name:Remove()
                Bottom:Remove()
                break
            end

            pcall(function()
                local Pos, onScreen, Distance = WTS(part)
                name.Position = Pos
                Bottom.Position = Pos + Vector2.new(0, 15)
                Bottom.Text = tostring(math.floor(Distance + 0.05))
                name.Color = Color3.fromHSV(tick() * 24 % 255 / 255, 1, 1)
                Bottom.Color = Color3.fromHSV(tick() * 24 % 255 / 255, 1, 1)

                if onScreen and _G.toggle then
                    name.Visible = true
                    Bottom.Visible = true
                else
                    name.Visible = false
                    Bottom.Visible = false
                end
            end)
        end
    end)
end

local function isBeeTarget(name)
    local lower = name:lower()
    return string.find(lower, "bee") and not string.find(lower, "tamedbee")
end

for _, v in pairs(workspace:GetChildren()) do
    if v:IsA("Model") and isBeeTarget(v.Name) then
        ESP(v.PrimaryPart, tostring(v.Name))
    end
end

task.spawn(function()
    local tracked = {}
    for _, v in pairs(workspace:GetChildren()) do
        tracked[v.Address] = true
    end

    while true do
        task.wait(0.5)
        for _, child in pairs(workspace:GetChildren()) do
            if not tracked[child.Address] then
                tracked[child.Address] = true

                if child:IsA("Model") and isBeeTarget(child.Name) then
                    local tries = 0
                    while not child.PrimaryPart and tries < 20 do
                        task.wait(0.1)
                        tries = tries + 1
                    end

                    if child.PrimaryPart then
                        ESP(child.PrimaryPart, tostring(child.Name))
                    end
                end
            end
        end
    end
end)

task.spawn(function()
    local wasPressed = false
    while true do
        task.wait(0.05)
        local pressed = iskeypressed(_G.Keybind)
        if pressed and not wasPressed then
            _G.toggle = not _G.toggle
        end
        wasPressed = pressed
    end
end)
