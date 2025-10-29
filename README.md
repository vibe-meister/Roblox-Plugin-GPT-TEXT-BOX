# Roblox Plugin GPT Text Box

A powerful Roblox Studio plugin that allows you to quickly insert assets using natural language commands with dynamic search and grid generation capabilities.

## 📁 Files Overview

- **`CleanInsertPlugin.lua`** - The base plugin (feel free to edit this)
- **`test folder/plugintest1.lua`** - The advanced version with all features (use this for testing)

## 🚀 Features

### Basic Commands
- `+tree` - Insert a single tree
- `+2 sword` - Insert 2 swords
- `+medieval castle` - Insert a medieval castle

### Grid Generation
- `+100x100 grass` - Create a 100x100 connected grass field
- `+50x50 stone floor` - Create a 50x50 stone platform
- `+20x20 water` - Create a 20x20 water pool

### Sequential Commands
- `+20x20 grass +house +5x40 grass` - Create grass field, then house, then more grass
- `+road +2 house +road` - Create road, two houses, then more road

## 🎯 Key Features

- **Dynamic Asset Search** - Uses Roblox ToolboxService to search for assets in real-time
- **Position Tracking** - Tracks where items are placed for sequential building
- **Grid Generation** - Creates connected, filled squares of tiles
- **Multi-Command Support** - Process multiple commands in sequence
- **Real-time Status** - Shows progress and coordinates during placement
- **Error Handling** - Graceful handling of failed asset loads

## 📦 Installation

1. Download the plugin file (`CleanInsertPlugin.lua` or `test folder/plugintest1.lua`)
2. Place it in your Roblox Studio Plugins folder
3. Restart Roblox Studio
4. Look for the "Level Designer" toolbar

## 🎮 Usage

1. Open the plugin window from the toolbar
2. Type commands using the `+` prefix
3. Click "Insert" to execute
4. Watch the status for real-time feedback

## 📍 Position Tracking

The plugin tracks your current position and places items sequentially:

```
+20x20 grass +house +5x40 grass
```

**Result:**
- Grass field at (0,0,0) → Next position: (0,0,80)
- House at (0,0,80) → Next position: (0,0,90)  
- Grass field at (0,0,90) → Final position: (0,0,250)

## 🔧 Technical Details

- **Asset Search**: Uses ToolboxService.GetAssets() for dynamic searching
- **Grid Positioning**: 4x4 stud tiles with connected positioning
- **Error Recovery**: Continues processing even if individual assets fail
- **Progress Tracking**: Updates every 100 tiles for large grids

## 🛠️ Development

The `CleanInsertPlugin.lua` is the base version - feel free to modify it for your needs. The `test folder/plugintest1.lua` contains the full-featured version with all advanced capabilities.

## 📝 Command Syntax

| Command | Description | Example |
|---------|-------------|---------|
| `+item` | Single item | `+tree` |
| `+N item` | Multiple items | `+5 sword` |
| `+WxH item` | Grid generation | `+100x100 grass` |
| `+cmd1 +cmd2 +cmd3` | Sequential commands | `+grass +house +road` |

## 🎨 Examples

### Building a Village
```
+50x50 grass +house +house +house +road +20x20 water
```

### Creating a Castle Complex
```
+100x100 stone +castle +50x50 grass +2 tower +wall
```

### Making a Forest
```
+200x200 grass +100 tree +50 bush +10 deer
```

## 🤝 Contributing

Feel free to fork this repository and submit pull requests for improvements!

## 📄 License

This project is open source and available under the MIT License.

---

**Note**: This plugin requires Roblox Studio and works by searching the public Roblox Toolbox for assets. Make sure you have internet connectivity for asset searching to work properly.
