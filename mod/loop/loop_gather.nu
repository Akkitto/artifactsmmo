#!/usr/bin/env nu

# TODO: Create truly infinite farm-loop by selling items, instead of storing them.
# TODO: Modularise HTTP requests.
# TODO: Environmentalise static minimum cooldown second constants.

use ../move.nu
use ../action/gather.nu

# Character in a gathering loop.
# API Documentation: https://api.artifactsmmo.com/docs/#/operations/action_gathering_my__name__action_gathering_post
export def gather [
  token: string # API Authentication Token
  name: string  # Name of the existing character
  x: int        # X coordinate on the map.
  y: int        # Y coordinate on the map.
] {
  while true {
    try { move wait $token $name $x $y } catch { |err| print $"Failed to move. Skip. Reason: ($err.msg)"; continue } # TODO: Properly handle DNS name resolution hiccups.
    print $"Gathering at ($x):($y) by ($name)."
    print (gather action_store_on_full $token $name "gathering")
  }
}
