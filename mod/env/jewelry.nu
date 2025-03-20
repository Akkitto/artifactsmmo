#!/usr/bin/env nu

export-env {
  use resource.nu
  use map.nu
  $env.ARTMMO_JEWELRY_COPPER_RING = {
    code: "copper_ring"
    workshop: $env.ARTMMO_WORKSHOP_JEWELRY
    dependencies: [
      {
        code: $env.ARTMMO_RESOURCE_METAL_COPPER.code
        quantity: 6
        resource: $env.ARTMMO_RESOURCE_METAL_COPPER
      }
    ]
  }
}