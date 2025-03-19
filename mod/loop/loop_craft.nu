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
    # let bank_items = try { (bank list $token) } catch { |err| print $"Failed to list bank content. Skip. Reason: ($err.msg)"; sleep 60sec; continue } # TODO: Properly handle DNS name resolution hiccups.
    # Only craft item, if it is not already in bank.
    # let item_codes_new = ($item_codes | filter { |item_code| $item_code not-in ($bank_items | each { || get code }) }) # TODO: Fix.
    print "Following items were requested to be crafted:"
    print ($items)
    # print "Following items are not in bank and will be crafted:"
    # print ($items_new)
    try { move wait $token $name $x $y } catch { |err| print $"Failed to move. Skip. Reason: ($err.msg)"; continue } # TODO: Properly handle DNS name resolution hiccups.
    print "Proceeding to craft..."
    print (common action_retrieve_on_empty $token $name $items $x $y)
  }
}
