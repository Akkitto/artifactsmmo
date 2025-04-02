#!/usr/bin/env nu

# TODO: Create truly infinite farm-loop by selling items, instead of storing them.
# TODO: Modularise HTTP requests.
# TODO: Environmentalise static minimum cooldown second constants.

use ../move.nu
use ../cooldown.nu
use ../action/gather.nu

# Character in a fighting loop.
# API Documentation: https://api.artifactsmmo.com/docs/#/operations/action_fight_my__name__action_fight_post
export def fight [
  token: string # API Authentication Token
  name: string  # Name of the existing character
  x: int        # X coordinate on the map.
  y: int        # Y coordinate on the map.
] {
  while true {
    try { move wait $token $name $x $y } catch { |err| print $"Failed to move. Skip. Reason: ($err.msg)"; continue } # TODO: Properly handle DNS name resolution hiccups.

    let resp_rest = (
      http post
          --content-type application/json
          --headers [
            Accept application/json
            Authorization $"Bearer ($token)"
          ]
        $"https://api.artifactsmmo.com/my/($name)/action/rest"
        {}
      )

    cooldown char (($resp_rest.data.hp_restored) / 5 | math ceil | into int) 3

    print $"Fighting at ($x):($y) by ($name)."
    print (gather action_store_on_full $token $name "fight")
  }
}
