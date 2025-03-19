#!/usr/bin/env nu

export-env {
  $env.ARTMMO_RESOURCE_DROP_FEATHER = {
    code: "feather"
    dependencies: null
  }
  $env.ARTMMO_RESOURCE_METAL_ORE_COPPER = {
    code: "copper_ore"
    dependencies: null
  }
  $env.ARTMMO_RESOURCE_METAL_COPPER = {
    code: "copper"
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
    dependencies: null
  }
  $env.ARTMMO_RESOURCE_METAL_IRON = {
    code: "iron"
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
    dependencies: null
  }
  $env.ARTMMO_RESOURCE_WOOD_ASH = {
    code: "ash_plank"
    dependencies: [
      {
        code: $env.ARTMMO_RESOURCE_WOOD_LOG_ASH.code
        quantity: 10
        resource: $env.ARTMMO_RESOURCE_WOOD_LOG_ASH
      }
    ]
  }
}