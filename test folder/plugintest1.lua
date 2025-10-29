-- CleanInsertPlugin - Dynamic Asset Search Plugin
-- Place this file in your Plugins folder in Roblox Studio

local toolbar = plugin:CreateToolbar("Level Designer")
local openPromptButton = toolbar:CreateButton("QuickInsert", "Open quick insert", "")

-- Create the Quick Insert UI
local function createQuickInsert()
    local widgetInfo = DockWidgetPluginGuiInfo.new(
        Enum.InitialDockState.Float,
        true,   -- initEnabled
        false,  -- overrideEnabled
        350,    -- defaultWidth
        150,    -- defaultHeight
        350,    -- minWidth
        150     -- minHeight
    )
    local insertWidget = plugin:CreateDockWidgetPluginGui("QuickInsertWidget", widgetInfo)
    insertWidget.Title = "Quick Asset Insert"

    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(1, 0, 1, 0)
    mainFrame.BackgroundTransparency = 1
    mainFrame.Parent = insertWidget

    -- Main Input Section
    local inputLabel = Instance.new("TextLabel")
    inputLabel.Size = UDim2.new(0.9, 0, 0, 20)
    inputLabel.Position = UDim2.new(0.05, 0, 0.05, 0)
    inputLabel.Text = "Quick Insert (use + prefix):"
    inputLabel.TextXAlignment = Enum.TextXAlignment.Left
    inputLabel.BackgroundTransparency = 1
    inputLabel.Parent = mainFrame

    local commandBox = Instance.new("TextBox")
    commandBox.Size = UDim2.new(0.6, 0, 0, 30)
    commandBox.Position = UDim2.new(0.05, 0, 0.15, 0)
    commandBox.PlaceholderText = "e.g. +tree, +2 sword, +100x100 grass"
    commandBox.Parent = mainFrame

    local insertButton = Instance.new("TextButton")
    insertButton.Size = UDim2.new(0.25, 0, 0, 30)
    insertButton.Position = UDim2.new(0.7, 0, 0.15, 0)
    insertButton.Text = "Insert"
    insertButton.Parent = mainFrame

    -- Status Display
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(0.9, 0, 0, 40)
    statusLabel.Position = UDim2.new(0.05, 0, 0.4, 0)
    statusLabel.Text = "Ready to search..."
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.TextYAlignment = Enum.TextYAlignment.Top
    statusLabel.TextWrapped = true
    statusLabel.BackgroundTransparency = 1
    statusLabel.TextColor3 = Color3.fromRGB(100, 100, 100)
    statusLabel.Parent = mainFrame

    -- Instructions
    local instructions = Instance.new("TextLabel")
    instructions.Size = UDim2.new(0.9, 0, 0, 50)
    instructions.Position = UDim2.new(0.05, 0, 0.65, 0)
    instructions.Text = "Commands:\n+tree = single tree\n+2 sword = two swords\n+100x100 grass = 100x100 grid\n+20x20 grass +house +5x40 grass = sequence"
    instructions.TextXAlignment = Enum.TextXAlignment.Left
    instructions.TextYAlignment = Enum.TextYAlignment.Top
    instructions.TextWrapped = true
    instructions.BackgroundTransparency = 1
    instructions.TextColor3 = Color3.fromRGB(150, 150, 150)
    instructions.Parent = mainFrame

    return insertWidget, commandBox, insertButton, statusLabel
end

local insertWidget, commandBox, insertButton, statusLabel = createQuickInsert()
insertWidget.Enabled = true -- Window is always enabled (visible)

-- Position tracking system
local currentPosition = {
    x = 0,
    y = 0,
    z = 0
}

-- Update position after placing items
local function updatePosition(itemWidth, itemLength, itemHeight)
    -- Move position forward by the length of the item
    currentPosition.z = currentPosition.z + itemLength
end

-- Reset position to origin
local function resetPosition()
    currentPosition = {x = 0, y = 0, z = 0}
end

-- Parse single command with + prefix (supports grid patterns)
local function parseSingleCommand(command)
    -- Check for grid pattern: "100x100 grass" or "50x50 stone floor"
    local width, height, searchTerm = string.match(command, "^(%d+)x(%d+)%s+(.+)")
    
    if width and height and searchTerm then
        -- Grid pattern: "+100x100 grass"
        return {
            type = "grid",
            width = tonumber(width),
            height = tonumber(height),
            searchTerm = searchTerm,
            totalTiles = tonumber(width) * tonumber(height)
        }
    end
    
    -- Check for simple quantity pattern: "2 sword" or "sword"
    local quantity, searchTerm = string.match(command, "^(%d+)%s+(.+)")
    
    if quantity and searchTerm then
        -- Has quantity: "+2 sword"
        return {
            type = "single",
            quantity = tonumber(quantity),
            searchTerm = searchTerm
        }
    else
        -- No quantity: "+sword" or "+medieval castle"
        return {
            type = "single", 
            quantity = 1,
            searchTerm = command
        }
    end
end

-- Parse multiple commands separated by spaces
local function parseCommand(input)
    if not input or input == "" then
        return nil, nil, "No command entered"
    end
    
    -- Remove leading/trailing whitespace
    input = string.gsub(input, "^%s*(.-)%s*$", "%1")
    
    -- Split by spaces and find all + commands
    local commands = {}
    local currentCommand = ""
    
    for word in string.gmatch(input, "%S+") do
        if string.match(word, "^%+") then
            -- New command starting with +
            if currentCommand ~= "" then
                -- Parse the previous command
                local parsed = parseSingleCommand(string.sub(currentCommand, 2))
                if parsed then
                    table.insert(commands, parsed)
                end
            end
            currentCommand = word
        else
            -- Add word to current command
            currentCommand = currentCommand .. " " .. word
        end
    end
    
    -- Parse the last command
    if currentCommand ~= "" then
        local parsed = parseSingleCommand(string.sub(currentCommand, 2))
        if parsed then
            table.insert(commands, parsed)
        end
    end
    
    if #commands == 0 then
        return nil, nil, "No valid commands found (must start with +)"
    end
    
    return commands, nil, nil
end

-- Search and insert assets dynamically (supports both single and grid)
local function searchAndInsertAsset(commandData, statusCallback)
    local ToolboxService = game:GetService("ToolboxService")
    local InsertService = game:GetService("InsertService")
    
    statusCallback("Searching for: " .. commandData.searchTerm)

    -- Search public assets (Models)
    local success, results = pcall(function()
        return ToolboxService:GetAssets({
            SearchTerm = commandData.searchTerm,
        ItemTypes = {Enum.AssetType.Model},
            ResultsPerPage = 5, -- Get more results to choose from
        CreatorType = Enum.CreatorType.All,
        AllowPackages = false,
    })
    end)
    
    if not success then
        statusCallback("Error: Could not search Toolbox")
        return
    end
    
    if not results or #results == 0 then
        statusCallback("No assets found for: " .. commandData.searchTerm)
        return
    end

    -- Use the first result
        local assetId = results[1].AssetId
    local assetName = results[1].Name
    
    statusCallback("Found: " .. assetName .. " (ID: " .. assetId .. ")")
    
    if commandData.type == "grid" then
        -- Grid insertion
        insertGridAssets(assetId, assetName, commandData.width, commandData.height, commandData.totalTiles, statusCallback)
    else
        -- Single/multiple insertion
        insertSingleAssets(assetId, assetName, commandData.quantity, statusCallback)
    end
end

-- Insert single or multiple assets with position tracking
local function insertSingleAssets(assetId, assetName, quantity, statusCallback)
    for i = 1, quantity do
        local success, model = pcall(function()
            return InsertService:LoadAsset(assetId)
        end)
        
        if success and model then
            model.Parent = workspace
            
            -- Position at current location
            local x = currentPosition.x
            local y = currentPosition.y
            local z = currentPosition.z + (i - 1) * 10 -- Stack vertically for multiple items
            
            if model:IsA("Model") and model.PrimaryPart then
                model:SetPrimaryPartCFrame(CFrame.new(x, y, z))
            elseif model:IsA("BasePart") then
                model.CFrame = CFrame.new(x, y, z)
            end
            
            statusCallback("Inserted " .. assetName .. " at (" .. x .. "," .. y .. "," .. z .. ") (" .. i .. "/" .. quantity .. ")")
        else
            statusCallback("Failed to insert " .. assetName .. " (attempt " .. i .. ")")
        end
    end
    
    -- Update position after placing items
    updatePosition(4, quantity * 10, 4) -- Estimate item size
    statusCallback("Completed: " .. quantity .. "x " .. assetName .. " | Next position: (" .. currentPosition.x .. "," .. currentPosition.y .. "," .. currentPosition.z .. ")")
end

-- Insert assets in a connected grid pattern with position tracking
local function insertGridAssets(assetId, assetName, width, height, totalTiles, statusCallback)
    local tileSize = 4 -- Standard Roblox tile size (4x4 studs)
    local insertedCount = 0
    
    statusCallback("Creating connected " .. width .. "x" .. height .. " filled square at (" .. currentPosition.x .. "," .. currentPosition.y .. "," .. currentPosition.z .. ")")
    
    for row = 0, height - 1 do
        for col = 0, width - 1 do
            local success, model = pcall(function()
                return InsertService:LoadAsset(assetId)
            end)
            
            if success and model then
                model.Parent = workspace
                
                -- Calculate position relative to current position
                local x = currentPosition.x + (col * tileSize)
                local z = currentPosition.z + (row * tileSize)
                local y = currentPosition.y
                
                if model:IsA("Model") and model.PrimaryPart then
                    model:SetPrimaryPartCFrame(CFrame.new(x, y, z))
                elseif model:IsA("BasePart") then
                    model.CFrame = CFrame.new(x, y, z)
                elseif model:IsA("Model") then
                    -- If no PrimaryPart, try to position the model
                    model:SetPrimaryPartCFrame(CFrame.new(x, y, z))
                end
                
                insertedCount = insertedCount + 1
                
                -- Update progress every 100 tiles to avoid spam
                if insertedCount % 100 == 0 or insertedCount == totalTiles then
                    local progress = math.floor((insertedCount / totalTiles) * 100)
                    statusCallback("Filled Square Progress: " .. insertedCount .. "/" .. totalTiles .. " (" .. progress .. "%)")
                end
            else
                statusCallback("Failed to insert tile at (" .. col .. "," .. row .. ")")
            end
        end
    end
    
    -- Update position after placing grid
    local gridLength = height * tileSize
    updatePosition(width * tileSize, gridLength, tileSize)
    
    local totalSize = width * tileSize
    statusCallback("Filled Square Complete: " .. insertedCount .. "/" .. totalTiles .. " tiles")
    statusCallback("Square size: " .. totalSize .. "x" .. totalSize .. " studs")
    statusCallback("Next position: (" .. currentPosition.x .. "," .. currentPosition.y .. "," .. currentPosition.z .. ")")
end

-- Connect button events
insertButton.MouseButton1Click:Connect(function()
    local command = commandBox.Text
    local commands, _, error = parseCommand(command)
    
    if error then
        statusLabel.Text = error
        statusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        return
    end
    
    statusLabel.TextColor3 = Color3.fromRGB(100, 100, 100)
    
    -- Process commands sequentially
    local function processNextCommand(index)
        if index > #commands then
            statusLabel.Text = "All commands completed! Final position: (" .. currentPosition.x .. "," .. currentPosition.y .. "," .. currentPosition.z .. ")"
            return
        end
        
        local commandData = commands[index]
        statusLabel.Text = "Processing command " .. index .. "/" .. #commands .. ": " .. commandData.searchTerm
        
        searchAndInsertAsset(commandData, function(status)
            statusLabel.Text = status
        end)
        
        -- Process next command after a short delay
        wait(0.1)
        processNextCommand(index + 1)
    end
    
    -- Start processing from command 1
    processNextCommand(1)
end)

-- Toolbar button functionality
openPromptButton.Click:Connect(function()
    insertWidget.Enabled = not insertWidget.Enabled
end)

---------------------------------------------------------------------------
-- Clear modular structure for easy extension!
---------------------------------------------------------------------------
-- Future: Add custom asset catalog, advanced NLP, batch action, scripting
