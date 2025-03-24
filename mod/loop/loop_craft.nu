#!/usr/bin/env nu

# TODO: Create truly infinite farm-loop by selling items, instead of storing them.
# TODO: Modularise HTTP requests.
# TODO: Environmentalise static minimum cooldown second constants.

use ../move.nu
use ../poi/bank.nu
use ../action/craft.nu

# Character in a crafting loop.
# API Documentation: https://api.artifactsmmo.com/docs/#/operations/action_crafting_my__name__action_crafting_post
export def loop [
  token: string # API Authentication Token.
  name: string  # Name of the existing character.
  items: list<record<code: string quantity: int>> # Items to craft and the amount of those items, that should be available in the bank.
] {
  while true {
    print "Following items were requested to be crafted:"
    print ($items)
    print "Proceeding to craft..."
    let items_result = (craft auto $token $name $items)
    if ($items_result | filter { |item| not $item.crafted } | length) == ($items | length) {
      print "None crafted! Checking again in 2 minutes..."
      sleep 120sec
    } else {
      print ($items_result | to nuon | from nuon)
    }
  }
}
