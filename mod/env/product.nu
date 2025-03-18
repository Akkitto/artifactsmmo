#!/usr/bin/env nu

export-env {
  use resource.nu
  use gear.nu
  $env.ARTMMO_COPPER = $env.ARTMMO_RESOURCE_METAL_COPPER
  $env.ARTMMO_IRON = $env.ARTMMO_RESOURCE_METAL_IRON
  $env.ARTMMO_IRON_BOOTS = $env.ARTMMO_GEAR_IRON_BOOTS
}