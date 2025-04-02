#!/usr/bin/env nu

export-env {
  $env.ARTMMO_RESOURCE_DROP_FEATHER = {
    code: "feather"
    workshop: null
    dependencies: null
  }
  $env.ARTMMO_RESOURCE_METAL_ORE_COPPER = {
    code: "copper_ore"
    workshop: null
    dependencies: null
  }
  $env.ARTMMO_RESOURCE_METAL_COPPER = {
    code: "copper"
    workshop: $env.ARTMMO_WORKSHOP_MINING
    dependencies: [
      {
        code: $env.ARTMMO_RESOURCE_METAL_ORE_COPPER.code
        quantity: 10
        resource: $env.ARTMMO_RESOURCE_METAL_ORE_COPPER
      }
    ]
  }
  $env.ARTMMO_RESOURCE_METAL_ORE_IRON = {
    code: "iron_ore"
    workshop: null
    dependencies: null
  }
  $env.ARTMMO_RESOURCE_METAL_IRON = {
    code: "iron"
    workshop: $env.ARTMMO_WORKSHOP_MINING
    dependencies: [
      {
        code: $env.ARTMMO_RESOURCE_METAL_ORE_IRON.code
        quantity: 10
        resource: $env.ARTMMO_RESOURCE_METAL_ORE_IRON
      }
    ]
  }
  $env.ARTMMO_RESOURCE_ROCK_COAL = {
    code: "coal"
    workshop: null
    dependencies: null
  }
  $env.ARTMMO_RESOURCE_METAL_STEEL = {
    code: "steel"
    workshop: $env.ARTMMO_WORKSHOP_MINING
    dependencies: [
      {
        code: $env.ARTMMO_RESOURCE_METAL_ORE_IRON.code
        quantity: 3
        resource: $env.ARTMMO_RESOURCE_METAL_ORE_IRON
      }
      {
        code: $env.ARTMMO_RESOURCE_ROCK_COAL.code
        quantity: 7
        resource: $env.ARTMMO_RESOURCE_ROCK_COAL
      }
    ]
  }
  $env.ARTMMO_RESOURCE_METAL_ORE_GOLD = {
    code: "gold_ore"
    workshop: null
    dependencies: null
  }
  $env.ARTMMO_RESOURCE_METAL_GOLD = {
    code: "gold"
    workshop: $env.ARTMMO_WORKSHOP_MINING
    dependencies: [
      {
        code: $env.ARTMMO_RESOURCE_METAL_ORE_GOLD.code
        quantity: 10
        resource: $env.ARTMMO_RESOURCE_METAL_ORE_GOLD
      }
    ]
  }
  $env.ARTMMO_RESOURCE_METAL_ORE_MITHRIL = {
    code: "mithril_ore"
    workshop: null
    dependencies: null
  }
  $env.ARTMMO_RESOURCE_METAL_MITHRIL = {
    code: "mithril"
    workshop: $env.ARTMMO_WORKSHOP_MINING
    dependencies: [
      {
        code: $env.ARTMMO_RESOURCE_METAL_ORE_MITHRIL.code
        quantity: 10
        resource: $env.ARTMMO_RESOURCE_METAL_ORE_MITHRIL
      }
    ]
  }
  $env.ARTMMO_RESOURCE_WOOD_LOG_ASH = {
    code: "ash_wood"
    workshop: null
    dependencies: null
  }
  $env.ARTMMO_RESOURCE_WOOD_ASH = {
    code: "ash_plank"
    workshop: $env.ARTMMO_WORKSHOP_WOODCUTTING
    dependencies: [
      {
        code: $env.ARTMMO_RESOURCE_WOOD_LOG_ASH.code
        quantity: 10
        resource: $env.ARTMMO_RESOURCE_WOOD_LOG_ASH
      }
    ]
  }
}