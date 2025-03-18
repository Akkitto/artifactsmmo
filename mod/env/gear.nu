#!/usr/bin/env nu

export-env {
  use resource.nu
  $env.ARTMMO_GEAR_IRON_BOOTS = {
    code: "iron_boots"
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