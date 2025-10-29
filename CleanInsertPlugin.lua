-- CleanInsertPlugin - Minimal Roblox Studio Plugin Framework
-- Place this file in your Plugins folder in Roblox Studio

local toolbar = plugin:CreateToolbar("Level Designer")
local openPromptButton = toolbar:CreateButton("PromptInput", "Open prompt input box", "")

-- Create the Prompt Box UI
local function createPromptBox()
    local widgetInfo = DockWidgetPluginGuiInfo.new(
        Enum.InitialDockState.Float,
        true,   -- initEnabled
        false,  -- overrideEnabled
        300,    -- defaultWidth
        100,    -- defaultHeight
        300,    -- minWidth
        100     -- minHeight
    )
    local promptWidget = plugin:CreateDockWidgetPluginGui("PromptBoxWidget", widgetInfo)
    promptWidget.Title = "Quick Insert Prompt"

    local promptFrame = Instance.new("Frame")
    promptFrame.Size = UDim2.new(1, 0, 1, 0)
    promptFrame.BackgroundTransparency = 1
    promptFrame.Parent = promptWidget

    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(0.7, 0, 0, 30)
    textBox.Position = UDim2.new(0.05, 0, 0.15, 0)
    textBox.PlaceholderText = "e.g. insert 2 coins"
    textBox.Parent = promptFrame

    local goButton = Instance.new("TextButton")
    goButton.Size = UDim2.new(0.2, 0, 0, 30)
    goButton.Position = UDim2.new(0.76, 0, 0.15, 0)
    goButton.Text = "Insert"
    goButton.Parent = promptFrame

    return promptWidget, textBox, goButton
end

local promptWidget, textBox, goButton = createPromptBox()
promptWidget.Enabled = true -- Window is always enabled (visible)

-- Remove or disable any code that hides or toggles the window
--[[
local toggleAction = "OpenPromptInsertBox"
plugin:BindToKey(Enum.KeyCode.P, Enum.Modifier.Control, toggleAction)
plugin.Action:Bind(toggleAction, function()
    promptWidget.Enabled = not promptWidget.Enabled
end)
openPromptButton.Click:Connect(function()
    promptWidget.Enabled = not promptWidget.Enabled
end)
]]

--------------------------------------------------------------------------
-- Core Logic: Parse prompt, fetch asset, insert into workspace
--------------------------------------------------------------------------

local function parsePrompt(raw)
    -- Very simple pattern: "insert n NAME"
    local num, name = string.match(raw:lower(), "insert%s+(%d+)%s+([%w%s]+)")
    num = tonumber(num) or 1
    name = name or raw:match("insert%s+([%w%s]+)") or raw
    return num, name
end

local function searchAndInsertAsset(assetName, quantity)
    local ToolboxService = game:GetService("ToolboxService")
    local InsertService = game:GetService("InsertService")

    -- Search public assets (Models)
    local results = ToolboxService:GetAssets({
        SearchTerm = assetName,
        ItemTypes = {Enum.AssetType.Model},
        ResultsPerPage = 1,
        CreatorType = Enum.CreatorType.All,
        AllowPackages = false,
    })
    if #results == 0 then
        warn("No assets found for " .. assetName)
        return
    end

    for i=1, quantity do
        local assetId = results[1].AssetId
        local model = InsertService:LoadAsset(assetId)
        if model then
            model.Parent = workspace
            if model:IsA("Model") and model.PrimaryPart then
                model:SetPrimaryPartCFrame(CFrame.new(0, 5 + 10 * i, 0))
            else
                model:SetPrimaryPartCFrame(CFrame.new(0, 5 + 10 * i, 0))
            end
        else
            warn("Could not insert asset with id " .. tostring(assetId))
        end
    end
end

goButton.MouseButton1Click:Connect(function()
    local promptText = textBox.Text
    local n, assetName = parsePrompt(promptText)
    if assetName and #assetName > 0 then
        searchAndInsertAsset(assetName, n)
    end
end)

---------------------------------------------------------------------------
-- Clear modular structure for easy extension!
---------------------------------------------------------------------------
-- Future: Add custom asset catalog, advanced NLP, batch action, scripting
