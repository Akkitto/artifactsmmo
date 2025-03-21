#!/usr/bin/env nu

# TODO: Handle HTTP API errors, especially 499.

# let action_name = "crafting"

# let resp = try {(
#   http post
#       --content-type application/json
#       --full
#       --allow-errors
#       --headers [
#         Accept application/json
#         Authorization $"Bearer ($token)"
#       ]
#     $"https://api.artifactsmmo.com/my/($name)/action/($action_name)"
#     {
#       code: $item.code
#       quantity: $item.quantity
#     }
#   )} catch { |err|
#     print 'Error in "common craft_retrieve_flat.$items_to_craft"'
#     print $err
#     print $"Char Name: ($name)"
#     print $"Action Name: ($action_name)"
#     print $"Item to Craft: ($item)"
#   }

# try {
#   cooldown char $resp.body.data.cooldown.total_seconds 0
# } catch { |err|
#   print 'Error in "craft craft_retrieve_flat.crafting -> cooldown char"'
#   print $err
#   try { print $resp.body.data }
#   try { print $resp.body.error }
#   try { print $resp.body.error.data }
# }