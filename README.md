# Artifacts MMO Gameplay

## Getting Started
```nu
cp env.nu.tpl env.nu
```

Then, fill the required information inside `env.nu`.

## Project Structure
* `init.nu` -> run, each time, after adding a module to the project.
* `init-char.nu` -> create a new character.
* `charloop-*.nu` -> runnable Nu scripts, representing gameplay loops for each character.
* `mod.nu` -> wrapper for all modules, to be imported by runnable Nu scripts.
* `mod/` -> contains all modules, wrapped by `mod.nu`.
* `mod/*.nu` -> common modules.
* `mod/env/` -> contains exported environment variables.
* `mod/char/` -> contains modules for managing a character.
* `mod/poi/` -> contains modules for points of interest on the game's map.
* `mod/loop/` -> contains modules for base gameplay loops, like fighting, gathering & crafting.
* `info/info-char.nu` -> retrieve info about a specific character.
* `info/info-monster.nu` -> retrieve info about a specific monster.
* `info/info-map.nu` -> retrieve info about a specific map tile.

### How to add a new Gameplay Loop for a character

1. Open `mod/env/map.nu`.
2. Add a location entry, regarding map coordinates of where to find something.
3. For example, adding Spruce Tree map tile location, means adding the following line to the exported environment variables.
    ```nu
    $env.ARTMMO_TREE_SPRUCE = { x: 2 y: 6 }
    ```
4. Open `mod.nu`.
5. Add the following code snippet.
    ```nu
    # Gather spruce tree.
    export def "gather tree spruce" [
      name: string  # Name of the existing character.
    ] {
      gather $name $env.ARTMMO_TREE_SPRUCE.x $env.ARTMMO_TREE_SPRUCE.y
    }
    ```
6. Add a file named `charloop-gather-tree-spruce.nu`.
7. Fill it with the following content.
    ```nu
    #!/usr/bin/env nu

    use mod.nu *

    gather tree spruce $env.ARTMMO_CHAR_NAME_3
    ```
8. Execute `./init.nu`.
9. Done. Now run `charloop-gather-tree-spruce.nu`. That's it.
10. Your character is now constantly gathering spruce tree logs, until the inventory is full. Then, it deposits all inventory content into the bank. Rinse and repeat.

## In-Game Tasks
| Status | Category                 | Char Level | Item Level | Item           | Skill           |
|--------|--------------------------|------------|------------|----------------|-----------------|
| ✔     | Monster Hunting          | Lv. 1      | Lv. 1      | Chicken        | Level           |
| ✔     | Resource Gathering       | Lv. 1      | Lv. 1      | Copper Rocks   | Mining          |
| ✔     | Resource Gathering       | Lv. 1      | Lv. 1      | Ash Tree       | Woodcutting     |
| ✔     | Resource Gathering       | Lv. 12     | Lv. 10     | Spruce Tree    | Woodcutting     |
| ✔     | Resource Gathering       | Lv. 21     | Lv. 20     | Birch Tree     | Woodcutting     |
| ✔     | Resource Gathering       | Lv. 1      | Lv. 1      | Sunflower      | Alchemy         |
| ✔     | Resource Gathering       | Lv. 1      | Lv. 1      | Gudgeon Fish   | Fishing         |
| ✔     | Workshop Weaponcrafting  | Lv. 1      | Lv. 1      | Copper Dagger  | Weaponcrafting  |
| ✔     | Workshop Gearcrafting    | Lv. 1      | Lv. 1      | Copper Boots   | Gearcrafting    |
| ✔     | Workshop Jewelrycrafting | Lv. 1      | Lv. 1      | Copper Ring    | Jewelrycrafting |
|        | Workshop Cooking         | Lv. 1      | Lv. 1      | Cooked Gudgeon | Cooking         |

## Training Paths

Basic targets of what to do, when getting started in the game.
Generic `xp` is referring to character level, which is only gainable through successful combat resolution.

| Skill(s)          | Step 1     | Step 2              | Step 3      | Step 4       | Step 5 |
|-------------------|------------|---------------------|-------------|--------------|--------|
| xp                | chicken    | yellow_slime        |             |              |        |
| mining            | copper_ore | copper              | iron_ore    | iron         | coal   |
| woodcutting       | ash_wood   | ash_plank           | spruce_wood | spruce_plank |        |
| alchemy           | sunflower  | small_health_potion |             |              |        |
| fishing & cooking | gudgeon    | cooked_gudgeon      |             |              |        |



## TODO
- [x] Add Bank Management
- [x] Add Licence
- [x] 4th Character crafting more than just Copper
- [x] 5th Character Alchemist gathering Sunflowers & Fishing
- [x] Move project to dedicated Git repository
- [x] When withdrawing resources for crafting, make sure withdrawn amount does not stack with already existing content in inventory beyond inventory limit.
- [x] Fix `info-*.nu` import paths
- [ ] When gathering on southern map tiles, return to southern bank, to reduce move cost.
- [ ] When attempting to craft, but item dependencies are not contained in bank in sufficient quantities, log this issue and sleep in loop.
- [ ] Optionally, craft items recursively.
- [ ] Do not attempt to craft items, which are beyond the character's level.
- [ ] Dynamically pull game's available resources, weapons, gears, jewelry, etc. on a schedule and write into SQLite3 database, to minimise HTTP API requests.
- [ ] When starting `charloop-*.nu` script, wait for possible cooldown of character, first.
- [ ] Add `charloop.nu` wrapper for `charloop-*.nu` scripts
- [ ] Add HTTP Base Module => all raw `http` calls in their own module, including handling of HTTP status codes
- [ ] Automate Gear & Weapon Management => Craft -> Deposit -> if available & needed -> Withdraw -> Equip
- [ ] Automate Inventory & Bank Capacity Management
- [ ] Automate character rotation through charloops, to efficiently maximise character level leverage.
- [ ] Terraform Character Creation
- [ ] Terraform Equipment Change
- [ ] Terraform Craft Weapon
- [ ] Terraform Craft Gear
- [ ] Terraform Craft Jewelry
- [ ] Make project deployable through Ansible on target gameloop server.
- [ ] Maximise gameflow transparency through logging and processing of game history, including trade histories.
- [ ] Containerise everything; Docker, Docker Compose, etc.
- [ ] Optimise HTTP REST API requests. Minimise cooldowns, find most efficient paths & use mostly local in-memory SQLite3 database, whenever possible.
- [ ] Optimise time consumption in API call loops by minimising character movement.
- [ ] Write a guide on how to set up the project, without prior knowledge of the technologies used in this project.

## Licence

Copyright © 2025  Daniel Braniewski

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU Affero General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU Affero General Public License for more details.

You should have received a copy of the GNU Affero General Public License
along with this program.  If not, see <https://www.gnu.org/licenses/>.
