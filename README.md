# Royal Car Wash Business

A premium car washing script for FiveM with automatic framework detection supporting both **QBCore** and **ESX**.

## Features

- 🔄 **Dual Framework Support** - Automatically detects and works with QBCore or ESX
- 🚗 Multiple wash types (Basic, Premium, Deluxe)
- 💰 Configurable pricing and services
- 🎨 Beautiful UI with ox_lib integration
- 📍 Multiple car wash locations support
- 🎭 NPC attendants at each location
- 🗺️ Blips and markers for easy navigation
- ✨ Particle effects and animations
- 🔧 Optional vehicle repair with Deluxe wash
- 👔 Optional job restrictions
- 🎯 Fully optimized performance

## Requirements

### Essential
- [ox_lib](https://github.com/overextended/ox_lib) - UI and utility library

### Framework (One Required)
- [QBCore](https://github.com/qbcore-framework/qb-core) **OR**
- [ESX](https://github.com/esx-framework/esx-legacy)

## Installation

1. Download the script and place it in your `resources` folder (rename the folder to `royal-car-wash` so the resource name matches)
2. Ensure you have either QBCore or ESX installed
3. Ensure ox_lib is installed and started before this resource
4. Add to your `server.cfg`:
```cfg
ensure ox_lib
ensure royal-car-wash
```

## Configuration

All settings can be configured in `config.lua`:

### Car Wash Locations
Add or modify car wash locations with custom coordinates, blips, markers, and NPC positions.

### Wash Types
- **Basic Wash** - Exterior cleaning (80% dirt removal)
- **Premium Wash** - Full exterior and interior (100% dirt removal)
- **Deluxe Wash** - Complete detailing + vehicle repair

### Pricing
Easily adjust prices for each wash type in the config.

### Job Restrictions
Set `Config.JobRestriction = true` to limit access to specific jobs:
```lua
Config.JobRestriction = true
Config.AllowedJobs = {'mechanic', 'cardealer'}
```

## Framework Compatibility

The script automatically detects which framework you're using at runtime:

### QBCore
```lua
-- Money handling: cash/bank
-- Job system: Player.PlayerData.job.name
-- Notifications: QBCore native
```

### ESX
```lua
-- Money handling: money/bank
-- Job system: xPlayer.getJob().name
-- Notifications: ESX native
```

No manual configuration needed - it just works!

## Usage

1. Drive your vehicle to any car wash location marked on the map
2. Enter the wash zone (blue cylinder marker)
3. Press `E` to open the wash menu
4. Select your desired wash type
5. Payment is automatically processed
6. Vehicle will be cleaned and optionally repaired

## Support

For issues or questions, please contact RoyalT Customz.
https://discord.gg/royalt


