# Thornreach: Ashes of the Hollow

An original fantasy RTS prototype (Godot 3.5, GDScript) inspired by the
Warcraft III era of hero-driven real-time strategy — original setting,
characters, and art direction, built from scratch with no Blizzard IP,
assets, or trademarks.

This is Mission 1, "The Wards of Thorncrest": a single skirmish/story
level. All visuals are procedural placeholder shapes (polygons, color
rects) generated in code — no external art or audio assets are used, so
swap in your own sprites/sound later if you want to take this further.

## Story

The village of Thorncrest is warded against **the Hollowed**, a
corrupting force spreading from a rift in the east. **Mira Ashwood**, a
ranger-hero, must help **Elder Renna** rebuild the village's defenses,
survive escalating Hollowed incursions, and ultimately defeat
**Karneth, the Hollow King**, at the Rift.

## Requirements

- [Godot Engine 3.5.x](https://godotengine.org/download/) (the standard
  editor, not just the headless/server build)

## Running it

1. Open Godot 3.5, choose "Import", and select `project.godot` in this
   folder.
2. Press F5 (or the Play button) to run. The main scene is
   `scenes/Main.tscn`.

## Controls

- **Left click**: select a unit or a building (buildings show a training
  panel with unit costs)
- **Left click + drag**: box-select multiple units
- **Right click**: move / attack-move / send a selected Villager to
  gather from a resource node
- **1 / 2 / 3**: Mira's abilities — Precise Shot (click an enemy),
  Rally Cry (instant AoE buff), Storm of Arrows (click a ground point);
  Esc cancels a pending targeted ability
- **W A S D**: pan the camera

## Objective

Gather Gold and Timber, train Militia Guards and Bowmen at the Guard
Post, survive three Hollowed waves, then march east to the Hollow Rift
and defeat Karneth. Losing the Hearth Hall ends the mission in defeat.

## Project layout

```
scripts/
  autoload/    GameManager, ResourceManager, SelectionManager (singletons)
  core/        Base classes: Unit, EnemyUnit, Building, ResourceNode
  units/       Villager, Militia Guard, Bowman, Hero, Husk, Blightling, HollowKing
  buildings/   HearthHall, GuardPost
  resources/   TimberNode, GoldMine
  ui/          HUD (built entirely from code)
  mission/     Mission01 (dialogue, wave timeline, win/lose)
  Main.gd      World setup, camera, input routing
```

Everything except `scenes/Main.tscn` is instantiated from GDScript, so
the whole project is plain-text and easy to read/diff.
