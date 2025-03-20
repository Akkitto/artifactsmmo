#!/usr/bin/env nu

# Variable Naming
# ARTMMO_ + in-game code for resource
export-env {
  use resource.nu
  use weapon.nu
  use gear.nu
  use jewelry.nu
  $env.ARTMMO_COPPER = $env.ARTMMO_RESOURCE_METAL_COPPER
  $env.ARTMMO_COPPER_DAGGER = $env.ARTMMO_WEAPON_COPPER_DAGGER
  $env.ARTMMO_COPPER_HELMET = $env.ARTMMO_GEAR_COPPER_HELMET
  $env.ARTMMO_COPPER_BOOTS = $env.ARTMMO_GEAR_COPPER_BOOTS
  $env.ARTMMO_COPPER_RING = $env.ARTMMO_JEWELRY_COPPER_RING
  $env.ARTMMO_IRON = $env.ARTMMO_RESOURCE_METAL_IRON
  $env.ARTMMO_IRON_BOOTS = $env.ARTMMO_GEAR_IRON_BOOTS
  $env.ARTMMO_ASH_PLANK = $env.ARTMMO_RESOURCE_WOOD_ASH
}