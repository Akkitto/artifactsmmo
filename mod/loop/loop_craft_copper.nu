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
  item_codes: list<string> # Items to craft. Example: `copper`.
  x: int        # X coordinate on the map.
  y: int        # Y coordinate on the map.
] {
  while true {
    let bank_items = try { (bank list $token) } catch { |err| print $"Failed to list bank content. Skip. Reason: ($err.msg)"; sleep 60sec; continue } # TODO: Properly handle DNS name resolution hiccups.
    if ((not ($bank_items | any { |it| $it.code == "copper_ore" })) or ($bank_items | where code == "copper_ore" | first | get quantity) < 10) { print "Not enough resources to craft... Skip."; sleep 600sec; continue }
    try { move wait $token $name $x $y } catch { |err| print $"Failed to move. Skip. Reason: ($err.msg)"; continue } # TODO: Properly handle DNS name resolution hiccups.
    print "Enough resources to craft... Proceed."
    print (common action_retrieve_on_empty_copper $token $name $item_codes)
  }
}
