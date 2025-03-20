#!/usr/bin/env nu

export-env {
  use resource.nu
  use map.nu
  $env.ARTMMO_WEAPON_COPPER_DAGGER = {
    code: "copper_dagger"
    workshop: $env.ARTMMO_WORKSHOP_WEAPON
    dependencies: [
      {
        code: $env.ARTMMO_RESOURCE_METAL_COPPER.code
        quantity: 6
        resource: $env.ARTMMO_RESOURCE_METAL_COPPER
      }
    ]
  }
}