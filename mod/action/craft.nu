#!/usr/bin/env nu

use std/assert

use ../move.nu
use ../cooldown.nu
use ../poi/bank.nu

use ../char/char_get.nu

export-env {
  use ../env/product.nu
}

# Check, whether any items are in character's inventory.
def char_inventory_any [
  token: string # API Authentication Token.
  name: string  # Name of the existing character.
]: nothing -> bool {
  let resp_char = (char_get char $token $name)

  try {
    cooldown char $resp_char.body.data.cooldown 0
  } catch { |err|
    print $err
    try { print $"Char Name: ($name)" }
    print "try { print $resp_char.body.data }"
    try { print $resp_char.body.data }
    print "try { print $resp_char.body.error }"
    try { print $resp_char.body.error }
    print "try { print $resp_char.body.error.data }"
    try { print $resp_char.body.error.data }
    print "try { print $resp_char.body.error.data.code }"
    try { print $resp_char.body.error.data.code }
    print "try { print $resp_char.body.error.data.quantity }"
    try { print $resp_char.body.error.data.quantity }
  }

  $resp_char.body.data.inventory
  | where quantity > 0
  | is-not-empty
}

def store_if_any [
  token: string # API Authentication Token.
  name: string  # Name of the existing character.
] {
  # Prevent inventory full events.
  if (char_inventory_any $token $name) {
    store $token $name
  }
}

# Deposit items into bank.
def store [
  token: string # API Authentication Token.
  name: string  # Name of the existing character.
] {
  move bank $token $name

  let resp_char = (
    http get
        --full
        --headers [
          Accept application/json
          Authorization $"Bearer ($token)"
        ]
      $"https://api.artifactsmmo.com/characters/($name)"
    )

  try {
    cooldown char $resp_char.body.data.cooldown 0
  } catch { |err|
    print $err
    try { print $"Char Name: ($name)" }
    print "try { print $resp_char.body.data }"
    try { print $resp_char.body.data }
    print "try { print $resp_char.body.error }"
    try { print $resp_char.body.error }
    print "try { print $resp_char.body.error.data }"
    try { print $resp_char.body.error.data }
    print "try { print $resp_char.body.error.data.code }"
    try { print $resp_char.body.error.data.code }
    print "try { print $resp_char.body.error.data.quantity }"
    try { print $resp_char.body.error.data.quantity }
  }

  $resp_char.body.data.inventory
  | where quantity > 0
  | each { |slot|
    let resp_deposit = (
      http post
          --content-type application/json
          --full
          --allow-errors
          --headers [
            Accept application/json
            Authorization $"Bearer ($token)"
          ]
        $"https://api.artifactsmmo.com/my/($name)/action/bank/deposit"
        {
          code: $slot.code
          quantity: $slot.quantity
        }
    )

    try {
      cooldown char $resp_deposit.body.data.cooldown.total_seconds 0
    } catch { |err|
      print $err
      try { print $"Char Name: ($name)" }
      print "try { print $resp_deposit.body.data }"
      try { print $resp_deposit.body.data }
      print "try { print $resp_deposit.body.error }"
      try { print $resp_deposit.body.error }
      print "try { print $resp_deposit.body.error.data }"
      try { print $resp_deposit.body.error.data }
      print "try { print $resp_deposit.body.error.data.code }"
      try { print $resp_deposit.body.error.data.code }
      print "try { print $resp_deposit.body.error.data.quantity }"
      try { print $resp_deposit.body.error.data.quantity }
    }
  }
}

# Retrieve items' dependencies from bank, then craft each item.
# TODO: Recursively resolve all dependencies of a crafting target.
def craft_retrieve_flat [
  token: string            # API Authentication Token.
  name: string             # Name of the existing character.
  items: list<record<code: string quantity: int>> # Items to craft and the amount of those items, that should be available in the bank.: list<record<code: string quantity: int>> # Items to craft and the amount of those items, that should be available in the bank.
]: nothing -> list<record<item: record, resp: record, crafted: bool>> {

  let bank_items = (bank list $token)
  let bank_items_record = ($bank_items | transpose -i -r -d)

  $items
  | filter { |item| # record<code: string quantity: int>
    # Filter manually indexed items.
    $"ARTMMO_($item.code | str upcase)" in $env
  } | each { |item| # record<code: string quantity: int>
    # Expand manually indexed item details.
    {
      item: ($env | get $"ARTMMO_($item.code | str upcase)")
      quantity: $item.quantity
    }
  } | filter { |item| # record<item: record quantity: int>
    # Filter "target to be crafted items", based on, whether
    # all their dependencies are featured in the bank, in the first place.
    $item.item.dependencies | each { || get code } | all { |dependency| $dependency in ($bank_items | each { || get code }) }
  } | filter { |item| # record<item: record quantity: int>
    # Filter "target to be crafted items", that are not sufficiently available in the bank, already.
    match $item.quantity {
      -100 => { true }
      _ => {
        if ($item.item.code in ($bank_items_record | columns)) {
          ($bank_items_record | get $item.item.code) < $item.quantity
        } else { true }
      }
    }
  } | each { |item| # record<item: record quantity: int>
    # Get maximum quantity of items to be produced
    # By now, we only have "target to be crafted items" in this stream, which definitely will be crafted.
    {
      item: $item.item
      quantity: (if ($item.quantity > 0 and ($item.item.code in ($bank_items_record | columns))) {
        ($item.quantity - ($bank_items_record | get $item.item.code))
      } else { $item.quantity })
    }
  } | filter { |item| # record<item: record quantity: int>
    # Filter "target to be crafted items", based on, whether all their dependencies are featured in the bank through sufficient quantities.
    $item.item.dependencies | each { |dependency|
      let bank_item_quantity_available = ($bank_items_record | get $dependency.code)
      # Maximum desired item dependency quantity, contained in bank.
      # Means, when crafting copper, which requires 10 copper_ore each and the bank has 33 copper_ore, then
      # the following variable's value will be 30, as you can create 3 copper bars with it and do not need the remainder of 3.
      (($bank_item_quantity_available - ($bank_item_quantity_available mod $dependency.quantity)) | into int)
    } | all { || $in > 0 }
  } | do {
    # If any "target to be crafted item may actually be crafted, then
    # move to bank and proceed withdrawal.
    # Otherwise, return empty list of to be crafted items.
    let items = $in # list<record<item: record quantity: int>>
    if ($items | is-not-empty) {
      store $token $name
      $items
      | sort-by quantity --reverse
    } else {
      return []
    }
  } | each { |item| # record<item: record quantity: int>
    # Provide original "target to be crafted items" + maximum craftable quantity of each item,
    # based on available dependencies' quantities.
    {
      item: $item.item
      quantity_max: $item.quantity
      quantity_producable: ($item.item.dependencies | each { |dependency|
        let bank_item_quantity_available = ($bank_items_record | get $dependency.code)
        # Maximum desired item dependency quantity, contained in bank.
        # Means, when crafting copper, which requires 10 copper_ore each and the bank has 33 copper_ore, then
        # the following variable's value will be 30, as you can create 3 copper bars with it and do not need the remainder of 3.
        let bank_item_quantity_desired = (($bank_item_quantity_available - ($bank_item_quantity_available mod $dependency.quantity)) | into int)
        $bank_item_quantity_desired / $dependency.quantity
      } | math min | into int)
    }
  } | each { |item| # record<item: record quantity_max: int quantity_producable: int>
    # Reduce quantity of "target to be crafted items" to an amount, which
    # at maximum depends on "crafting resource dependency items", where
    # each single dependency quantity may not exceed 100, i.e.
    # the maximum amount, a character's inventory may hold of a specific item.
    let quantity_max = $item.quantity_max # TODO: Implement maximum to be produced amount, independent of bank amount.
    let quantity_producable = $item.quantity_producable
    {
      item: $item.item
      quantity_max: $quantity_max
      quantity_producable: ($item.item.dependencies | each { |dependency_tbl|
        let dependency = ($dependency_tbl | into record)
        let dependency_item_quantity_max = ($dependency.quantity * $item.quantity_producable)
        # Works only, if $dependency.quantity is lower, than 100.
        # Should not be a problem, since inventory slots max out at 100 anyway, so
        # no recipe should be allowed to have a higher requirement.
        assert ($dependency.quantity <= 100)
        if ($dependency_item_quantity_max > 100) {
          # Example
          # You could craft 15 copper with 150 copper_ore.
          # Your inventory only allows 100 copper_ore.
          # Finding the maximum copper amount to craft, which
          # does not require more than 100 copper_ore
          (100 / $dependency.quantity | math floor)
        } else {
          # Example
          # You could craft 9 copper with 90 copper_ore.
          # 90 copper_ore is below the inventory slot limit.
          # Therefore, just proceed with the maximum amount, as
          # calculated before hand, since
          # it is below the amount at which this dependency would
          # take more than 100 of a single dependency in an inventory slot.
          $item.quantity_producable
        }
      } | do {
        if ($quantity_max > 0) {
          $in | append $quantity_max
        } else {
          $in
        }
      } | math min)
    }
  } | each { |item|
    # Reduce quantity of "target to be crafted items" to an amount, which
    # at maximum does not exceed a total amount of "crafting resource dependency items", in the inventory.
    # So, if we need 60 `copper` and 50 `feather`, each would fit into inventory on its own, but
    # not together, as they take more than the default maximum inventory space, when combined.
    let quantity_max = $item.quantity_max # TODO: Implement maximum to be produced amount, independent of bank amount.
    {
      item: $item.item
      quantity_max: $quantity_max
      quantity_producable: (do {
        let dependency_item_quantity_sum = ($item.item.dependencies | get quantity | math sum)
        if ($dependency_item_quantity_sum < 100) {
          (100 / $dependency_item_quantity_sum | math floor)
        } else {
          (100 / $dependency_item_quantity_sum | math ceil)
        }
      } | do {
        if ($quantity_max > 0) {
          $in | append $quantity_max
        } else {
          $in
        }
      } | math min)
    }
  } | each { |item| # Withdraw only as much "crafting resource dependency items", as are needed for the current crafting task.
    $item.item.dependencies | each { |dependency|
      # TODO: Correct Loop:
      #   Define Dependencies of one unit of "target to be crafted items" ->
      #   Withdraw these ->
      #   Craft the one unit of "target to be crafted items" ->
      #   Deposit character inventory content ->
      #   The cycle of life continues
      # Minimum desired item dependency quantity, contained in bank.
      # Means, if you have several dependencies, like 5 iron and 3 feather for iron_boots and
      # your bank features 500 iron but only 3 feather, then
      # you only need to retrieve 3 feather and 5 iron, as all the extra iron is redundant, since
      # we can only craft a single iron_boots product with 3 feather.
      move bank $token $name

      let bank_item_quantity_desired: int = ($dependency.quantity * $item.quantity_producable)
      let payload = {
        code: $dependency.code
        quantity: $bank_item_quantity_desired
      }

      let resp_withdraw = (
        http post
            --content-type application/json
            --full
            --allow-errors
            --headers [
              Accept application/json
              Authorization $"Bearer ($token)"
            ]
          $"https://api.artifactsmmo.com/my/($name)/action/bank/withdraw"
          $payload
      )

      try {
        cooldown char $resp_withdraw.body.data.cooldown.total_seconds 0
      } catch { |err|
        print 'Error in "craft craft_retrieve_flat"'
        print $err
        try { print $"Char Name: ($name)" }
        try { print $resp_withdraw.body.data }
        try { print $resp_withdraw.body.error }
        try { print $resp_withdraw.body.error.data }
      }
    }

    # Payload to be passed through to the actual crafting API request.
    let item = {
      code: $item.item.code
      quantity: $item.quantity_producable
      workshop: $item.item.workshop
    }

    move wait $token $name $item.workshop.x $item.workshop.y

    let action_name = "crafting"

    let resp = try {(
      http post
          --content-type application/json
          --full
          --allow-errors
          --headers [
            Accept application/json
            Authorization $"Bearer ($token)"
          ]
        $"https://api.artifactsmmo.com/my/($name)/action/($action_name)"
        {
          code: $item.code
          quantity: $item.quantity
        }
      )} catch { |err|
        print 'Error in "common craft_retrieve_flat.$items_to_craft"'
        print $err
        print $"Char Name: ($name)"
        print $"Action Name: ($action_name)"
        print $"Item to Craft: ($item)"
      }

    try {
      cooldown char $resp.body.data.cooldown.total_seconds 0
    } catch { |err|
      print 'Error in "craft craft_retrieve_flat.crafting -> cooldown char"'
      print $err
      try { print $resp.body.data }
      try { print $resp.body.error }
      try { print $resp.body.error.data }
    }

    store $token $name

    if ($resp.status != 200) {
      print 'Error in "craft craft_retrieve_flat.$resp.status != 200"'
      print $"Char Name: ($name)"
      print $"Action Name: ($action_name)"
      try {
        print $"Status Code: ($resp.status)"
        print $"Resp Error: ($resp.body.error)"
      }
      {
        item: $item
        resp: $resp.details
        crafted: false
      }
    } else {
      {
        item: $item
        resp: $resp.details
        crafted: true
      }
    }
  }
}

# Reset inventory, by depositing all items and withdrawing from back, as desired.
export def reset_retrieval_flat [
  token: string # API Authentication Token.
  name: string  # Name of the existing character.
  items: list<record<code: string quantity: int>> # Items to craft and the amount of those items, that should be available in the bank.: list<record<code: string quantity: int>> # Items to craft and the amount of those items, that should be available in the bank.
]: any -> list<record<code: string, quantity: int>> {
  store $token $name
  retrieve_flat $token $name $items
}

# Retrieve inventory content from bank, if inventory is empty.
export def retrieve_on_empty [
  token: string # API Authentication Token.
  name: string  # Name of the existing character.
  items: list<record<code: string quantity: int>> # Items to craft and the amount of those items, that should be available in the bank.
  status: int   # Status code of the craft action.
  cooldown?: int # How long to simply wait, without storing, when inventory is not full.
] {
  if ($status == 200) {
    cooldown char $cooldown 1
  } else if ($status == 478) { # Missing item or insufficient quantity, when e.g. crafting.
    reset_retrieval_flat $token $name $items
  } else {
    error make {
      msg: $"Status is neither OK, nor are items missing or available in insufficient quantity. Char Name: ($name). Another error occurred: ($status)"
    }
  }
}

# Craft & withdraw from bank, as necessary.
export def auto [
  token: string                    # API Authentication Token
  name: string                # Name of the existing character
  items: list<record<code: string quantity: int>> # Items to craft and the amount of those items, that should be available in the bank.
]: nothing -> list<record<item: record, resp: record, crafted: bool>> {
  craft_retrieve_flat $token $name $items
}