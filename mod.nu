#!/usr/bin/env nu

## Module anchor, to be `use`d in all top-level scripts.
## Wraps `def`s from deeper levels with batteries included.

## The difference between the wrappers here, like the ones for `mod/move.nu` is, that
## these integrate API token, whereas the other ones need the API token provided on each call.

use mod/common.nu
use mod/move.nu
use mod/cooldown.nu
use mod/char/char_create.nu
use mod/char/char_get.nu
use mod/loop/loop_gather.nu
use mod/loop/loop_fight.nu
use mod/loop/loop_craft_copper.nu
use mod/loop/loop_craft_old.nu
use mod/loop/loop_craft.nu

export use mod/move.nu

export-env {
  use mod/env/map.nu
  use mod/env/product.nu
  use env.nu
}

# Waits off cooldown by letting the script sleep.
export def coolup [
  cooldown: int              # Amount of cooldown in seconds.
  cooldown_add_abs?: int = 0 # Amount of cooldown in seconds to be added, on top.
] {
  sleep (
    ($cooldown + $cooldown_add_abs) | into duration --unit sec
  )
}

# Move your character to the provided XY-coordinates.
export def move [
  name: string # Name of character to be moved.
  x: int       # X coordinate on the map.
  y: int       # Y coordinate on the map.
] {
  move wait $env.ARTMMO_API_TOKEN $name $x $y
}

# Move your character to the chicken coop.
export def "move monster chicken" [
  name: string # Name of character to be moved.
] {
  move $name $env.ARTMMO_MONSTER_CHICKEN.x $env.ARTMMO_MONSTER_CHICKEN.y
}

# Move your character to the copper rocks.
export def "move rock copper" [
  name: string # Name of character to be moved.
] {
  move $name $env.ARTMMO_ROCK_COPPER.x $env.ARTMMO_ROCK_COPPER.y
}

# Move your character to the copper rocks.
export def "move tree ash" [
  name: string # Name of character to be moved.
] {
  move $name $env.ARTMMO_TREE_ASH.x $env.ARTMMO_TREE_ASH.y
}

# Move your character to the bank.
export def "move bank" [
  name: string # Name of character to be moved.
] {
  move $name $env.ARTMMO_BANK.x $env.ARTMMO_BANK.y
}

# Create a character.
export def "char create" [
  name: string  # >= 3 characters ; <= 12 characters ; ^[a-zA-Z0-9_-]+$
  skin: string  # men1 | men2 | men3 | women1 | women2 | women3
] {
  char_create char $env.ARTMMO_API_TOKEN $name $skin
}

# Create a character.
export def "char get" [
  name: string  # Name of the existing character.
] {
  char_get char $env.ARTMMO_API_TOKEN $name
}

# Gather.
export def "gather" [
  name: string  # Name of the existing character.
  x: int       # X coordinate on the map.
  y: int       # Y coordinate on the map.
] {
  loop_gather gather $env.ARTMMO_API_TOKEN $name $x $y
}

# Gather copper ore.
export def "gather rock copper" [
  name: string  # Name of the existing character.
] {
  gather $name $env.ARTMMO_ROCK_COPPER.x $env.ARTMMO_ROCK_COPPER.y
}

# Gather iron ore.
export def "gather rock iron" [
  name: string  # Name of the existing character.
] {
  gather $name $env.ARTMMO_ROCK_IRON.x $env.ARTMMO_ROCK_IRON.y
}

# Gather ash tree.
export def "gather tree ash" [
  name: string  # Name of the existing character.
] {
  gather $name $env.ARTMMO_TREE_ASH.x $env.ARTMMO_TREE_ASH.y
}

# Gather spruce tree.
export def "gather tree spruce" [
  name: string  # Name of the existing character.
] {
  gather $name $env.ARTMMO_TREE_SPRUCE.x $env.ARTMMO_TREE_SPRUCE.y
}

# Gather birch tree.
export def "gather tree birch" [
  name: string  # Name of the existing character.
] {
  gather $name $env.ARTMMO_TREE_BIRCH.x $env.ARTMMO_TREE_BIRCH.y
}

# Gather sunflower field.
export def "gather field sunflower" [
  name: string  # Name of the existing character.
] {
  gather $name $env.ARTMMO_FIELD_SUNFLOWER.x $env.ARTMMO_FIELD_SUNFLOWER.y
}

# Gather gudgeon fish.
export def "gather fish gudgeon" [
  name: string  # Name of the existing character.
] {
  gather $name $env.ARTMMO_FIGH_GUDGEON.x $env.ARTMMO_FIGH_GUDGEON.y
}

# Fight.
export def "fight" [
  name: string  # Name of the existing character.
  x: int       # X coordinate on the map.
  y: int       # Y coordinate on the map.
] {
  loop_fight fight $env.ARTMMO_API_TOKEN $name $x $y
}

# Fight chicken.
export def "fight monster chicken" [
  name: string  # Name of the existing character.
] {
  fight $name $env.ARTMMO_MONSTER_CHICKEN.x $env.ARTMMO_MONSTER_CHICKEN.y
}

# Craft.
export def "craft_old" [
  name: string # Name of the existing character.
  items: list<record<code: string quantity: int>> # Items to craft and the amount of those items, that should be available in the bank.
  x: int       # X coordinate on the map.
  y: int       # Y coordinate on the map.
] {
  loop_craft_old craft $env.ARTMMO_API_TOKEN $name $items $x $y
}

# Craft.
export def "craft" [
  name: string # Name of the existing character.
  items: list<record<code: string quantity: int>> # Items to craft and the amount of those items, that should be available in the bank.
] {
  loop_craft loop $env.ARTMMO_API_TOKEN $name $items
}

# Craft copper.
export def "craft_old resource copper old" [
  name: string # Name of the existing character.
] {
  loop_craft_copper craft $env.ARTMMO_API_TOKEN $name [ "copper" ] $env.ARTMMO_WORKSHOP_MINING.x $env.ARTMMO_WORKSHOP_MINING.y
}

# Craft copper.
export def "craft_old resource copper" [
  name: string # Name of the existing character.
] {
  craft_old $name [ { code: "copper" quantity: -100 } ] $env.ARTMMO_WORKSHOP_MINING.x $env.ARTMMO_WORKSHOP_MINING.y
}

# Craft copper boots.
export def "craft_old resource copper_boots" [
  name: string # Name of the existing character.
] {
  craft_old $name [ { code: "copper_boots" quantity: 1 } ] $env.ARTMMO_WORKSHOP_MINING.x $env.ARTMMO_WORKSHOP_MINING.y
}

# Craft all copper gear.
export def "craft resource copper all" [
  name: string # Name of the existing character.
] {
  craft $name [
    { code: "copper" quantity: -100 }
    { code: "copper_ring" quantity: 30 }
    { code: "copper_dagger" quantity: 30 }
    { code: "copper_helmet" quantity: 30 }
    { code: "copper_boots" quantity: 10 }
    # { code: "copper_legs_armor" quantity: 10 }
    # { code: "copper_armor" quantity: 10 }
  ]
}

# Craft iron.
export def "craft_old resource iron" [
  name: string # Name of the existing character.
] {
  craft_old $name [ { code: "iron" quantity: -100 } ] $env.ARTMMO_WORKSHOP_MINING.x $env.ARTMMO_WORKSHOP_MINING.y
}

# Craft iron boots.
export def "craft_old resource iron_boots" [
  name: string # Name of the existing character.
] {
  craft_old $name [ { code: "iron_boots" quantity: 1 } ] $env.ARTMMO_WORKSHOP_MINING.x $env.ARTMMO_WORKSHOP_MINING.y
}

# Craft ash planks.
export def "craft_old resource ash_plank" [
  name: string # Name of the existing character.
] {
  craft_old $name [ { code: "ash_plank" quantity: -100 } ] $env.ARTMMO_WORKSHOP_WOODCUTTING.x $env.ARTMMO_WORKSHOP_WOODCUTTING.y
}
