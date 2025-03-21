#!/usr/bin/env nu

export-env {
  use resource.nu
  use map.nu
  $env.ARTMMO_GEAR_COPPER_HELMET = {
    code: "copper_helmet"
    workshop: $env.ARTMMO_WORKSHOP_GEAR
    dependencies: [
      {
        code: $env.ARTMMO_RESOURCE_METAL_COPPER.code
        quantity: 6
        resource: $env.ARTMMO_RESOURCE_METAL_COPPER
      }
    ]
  }
  $env.ARTMMO_GEAR_COPPER_ARMOUR = {
    code: "copper_armor"
    workshop: $env.ARTMMO_WORKSHOP_GEAR
    dependencies: [
      {
        code: $env.ARTMMO_RESOURCE_METAL_COPPER.code
        quantity: 5
        resource: $env.ARTMMO_RESOURCE_METAL_COPPER
      }
      {
        code: $env.ARTMMO_RESOURCE_DROP_FEATHER.code
        quantity: 2
        resource: $env.ARTMMO_RESOURCE_DROP_FEATHER
      }
    ]
  }
  $env.ARTMMO_GEAR_COPPER_LEGS = {
    code: "copper_legs_armor"
    workshop: $env.ARTMMO_WORKSHOP_GEAR
    dependencies: [
      {
        code: $env.ARTMMO_RESOURCE_METAL_COPPER.code
        quantity: 5
        resource: $env.ARTMMO_RESOURCE_METAL_COPPER
      }
      {
        code: $env.ARTMMO_RESOURCE_DROP_FEATHER.code
        quantity: 2
        resource: $env.ARTMMO_RESOURCE_DROP_FEATHER
      }
    ]
  }
  $env.ARTMMO_GEAR_COPPER_BOOTS = {
    code: "copper_boots"
    workshop: $env.ARTMMO_WORKSHOP_GEAR
    dependencies: [
      {
        code: $env.ARTMMO_RESOURCE_METAL_COPPER.code
        quantity: 8
        resource: $env.ARTMMO_RESOURCE_METAL_COPPER
      }
    ]
  }
  $env.ARTMMO_GEAR_IRON_BOOTS = {
    code: "iron_boots"
    workshop: $env.ARTMMO_WORKSHOP_GEAR
    dependencies: [
      {
        code: $env.ARTMMO_RESOURCE_METAL_IRON.code
        quantity: 5
        resource: $env.ARTMMO_RESOURCE_METAL_IRON
      }
      {
        code: $env.ARTMMO_RESOURCE_DROP_FEATHER.code
        quantity: 3
        resource: $env.ARTMMO_RESOURCE_DROP_FEATHER
      }
    ]
  }
}