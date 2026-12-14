# Roofline AutoFarm

A Roblox Studio starter system for a game you own.

## Install

1. Put `RooflineServer.server.lua` in **ServerScriptService**.
2. Put `RooflineClient.client.lua` in **StarterPlayer > StarterPlayerScripts**.
3. In Studio, select each coin pickup part and add the CollectionService tag **RoofCoin**.
4. Play-test using **Start Server** and at least one player.

## Controls

- **G** — toggle server-side auto-collection.
- **F** — toggle flight.
- **WASD** — move while flying.
- **Space** — rise.
- **Left Ctrl** — descend.

## Settings

Edit the `CONFIG` table in the server script:
- `CollectRadius`: collection distance.
- `CollectInterval`: scan interval.
- `CoinsPerPickup`: coins awarded per pickup.

The server creates a `leaderstats.RoofCoins` value. Pickups are destroyed on collection, and the server awards the currency. This is a starter implementation; connect the currency value to your game's existing save system before publishing.
