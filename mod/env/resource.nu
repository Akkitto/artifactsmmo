#!/usr/bin/env nu

export-env {
  $env.ARTMMO_RESOURCE_DROP_FEATHER = {
    code: "feather"
    workshop: $env.ARTMMO_WORKSHOP_MINING
    dependencies: null
  }
  $env.ARTMMO_RESOURCE_METAL_ORE_COPPER = {
    code: "copper_ore"
    workshop: $env.ARTMMO_WORKSHOP_MINING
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
    workshop: $env.ARTMMO_WORKSHOP_MINING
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
  $env.ARTMMO_RESOURCE_WOOD_LOG_ASH = {
    code: "ash_wood"
    workshop: $env.ARTMMO_WORKSHOP_MINING
    dependencies: null
  }
  $env.ARTMMO_RESOURCE_WOOD_ASH = {
    code: "ash_plank"
    workshop: $env.ARTMMO_WORKSHOP_MINING
    dependencies: [
      {
        code: $env.ARTMMO_RESOURCE_WOOD_LOG_ASH.code
        quantity: 10
        resource: $env.ARTMMO_RESOURCE_WOOD_LOG_ASH
      }
    ]
  }
}