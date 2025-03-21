#!/usr/bin/env nu

# TODO: Create truly infinite farm-loop by selling items, instead of storing them.
# TODO: Modularise HTTP requests.
# TODO: Environmentalise static minimum cooldown second constants.

use ../move.nu
use ../common.nu
use ../poi/bank.nu

# Character in a crafting loop.
# API Documentation: https://api.artifactsmmo.com/docs/#/operations/action_crafting_my__name__action_crafting_post
export def craft [
  token: string # API Authentication Token.
  name: string  # Name of the existing character.
  items: list<record<code: string quantity: int>> # Items to craft and the amount of those items, that should be available in the bank.
  x: int        # X coordinate on the map.
  y: int        # Y coordinate on the map.
] {
  while true {
    print "Following items were requested to be crafted:"
    print ($items)
    print "Proceeding to craft..."
    if ((common action_retrieve_on_empty $token $name $items $x $y) | is-empty) {
      print "None to craft! Checking again in 2 minutes..."
      sleep 120sec
    }
  }
}
