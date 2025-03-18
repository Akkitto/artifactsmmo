#!/usr/bin/env nu

# TODO: `bank list` globally and only go there, if desired items are actually available. Otherwise, just let the character remain on its place.

use std/assert

use move.nu
use cooldown.nu
use poi/bank.nu

export-env {
  use env/product.nu
}

# Deposit items into bank.
def store [
  token: string # API Authentication Token.
  name: string  # Name of the existing character.
] {
  move bank $token $name

  let resp_char = (
    http get
        --headers [
          Accept application/json
          Authorization $"Bearer ($token)"
        ]
      $"https://api.artifactsmmo.com/characters/($name)"
    )

  $resp_char.data.inventory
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

# Retrieve items from bank.
def retrieve_copper [
  token: string            # API Authentication Token.
  name: string             # Name of the existing character.
  item_codes: list<string> # Items to retrieve from bank.
] {
  move bank $token $name

  bank list $token | filter { |item|
    $item.code in $item_codes
  } | each { |item|
    let item_quantity_retrievable: int = (($item.quantity - ($item.quantity mod 10)) | into int)
    if $item_quantity_retrievable < 10 { { code: $item.code quantity: 0 } } else {
      assert (($item_quantity_retrievable mod 10) == 0)
      let item_quantity_desired: int = (if $item_quantity_retrievable > 100 { 100 } else { $item_quantity_retrievable })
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
          {
            code: $item.code
            quantity: $item_quantity_desired
          }
      )

      try {
        cooldown char $resp_withdraw.body.data.cooldown.total_seconds 0
      } catch { |err|
        print $err
        try { print $resp_withdraw.body.data }
        try { print $resp_withdraw.body.error }
        try { print $resp_withdraw.body.error.data }
      }

      {
        code: $item.code
        quantity: $item_quantity_desired
      }
    }
  }
}

# Retrieve items' dependencies from bank.
# TODO: Only go to bank, if the item is actually available sufficient quantity.
# TODO: Recursively resolve all dependencies of a crafting target.
def retrieve_flat [
  token: string            # API Authentication Token.
  name: string             # Name of the existing character.
  items: list<record<code: string quantity: int>> # Items to craft and the amount of those items, that should be available in the bank.: list<record<code: string quantity: int>> # Items to craft and the amount of those items, that should be available in the bank.
]: nothing -> list<record<code: string, quantity: int>> {

  let bank_items = (bank list $token)
  let bank_items_record = ($bank_items | transpose -i -r -d)

  $items | each { |item| # record<code: string quantity: int>
    print "1. $item"
    print $item
    let name = $"ARTMMO_($item.code | str upcase)"
    if ($name in $env) {
      {
        item: ($env | get $name)
        quantity: $item.quantity
      }
    }
    # TODO: Test, what happens, if env is not found.
    # Example Result
    # $env.ARTMMO_GEAR_IRON_BOOTS = {
    #   code: "iron_boots"
    #   dependencies: [
    #     {
    #       code: $env.ARTMMO_RESOURCE_METAL_IRON.code
    #       quantity: 5
    #       resource: $env.ARTMMO_RESOURCE_METAL_IRON
    #     }
    #     {
    #       code: $env.ARTMMO_RESOURCE_DROP_FEATHER.code
    #       quantity: 3
    #       resource: $env.ARTMMO_RESOURCE_DROP_FEATHER
    #     }
    #   ]
    # }
  } | filter { |item| # record<item: record quantity: int>
    print "2. $item"
    print $item
    # Filter "target to be crafted items", based on, whether
    # all their dependencies are featured in the bank, in the first place.
    $item.item.dependencies | each { || get code } | all { |dependency| $dependency in ($bank_items | each { || get code }) }
  } | filter { |item| # record<item: record quantity: int>
    # Filter "target to be crafted items", that are not sufficiently available in the bank, already.
    print "3. $item"
    print $item
    print "3. $item.quantity"
    print $item.quantity
    match $item.quantity {
      -100 => { true }
      _ => {
        ($bank_items_record | get $item.item.code) < $item.quantity
      }
    }
  } | each { |item| # record<item: record quantity: int>
    # Get maximum quantity of items to be produced
    print "4. $item"
    print $item
    print "4. $item.item"
    print $item.item
    print "4. $item.quantity"
    print $item.quantity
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
      move bank $token $name
      $items
    } else {
      return []
    }
  } | each { |item| # record<item: record quantity: int>
    # Provide original "target to be crafted items" + maximum craftable quantity of each item,
    # based on available dependencies' quantities.
    print "5. $item"
    print $item
    print "5. $item.item"
    print $item.item
    print "5. $item.quantity"
    print $item.quantity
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
    print "6. $item"
    print $item
    print "6. $item.item"
    print $item.item
    print "6. $item.quantity_max"
    print $item.quantity_max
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
  } | each { |item| # Withdraw only as much "crafting resource dependency items", as are needed for the current crafting task.
    print "7. $item"
    print $item
    print "7. $item.item"
    print $item.item
    print "7. $item.quantity_max"
    print $item.quantity_max
    print "7. $item.quantity_producable"
    print $item.quantity_producable
    $item.item.dependencies | each { |dependency|
      # Minimum desired item dependency quantity, contained in bank.
      # Means, if you have several dependencies, like 5 iron and 3 feather for iron_boots and
      # your bank features 500 iron but only 3 feather, then
      # you only need to retrieve 3 feather and 5 iron, as all the extra iron is redundant, since
      # we can only craft a single iron_boots product with 3 feather.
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
        print 'Error in "common retrieve_flat"'
        print $err
        try { print $resp_withdraw.body.data }
        try { print $resp_withdraw.body.error }
        try { print $resp_withdraw.body.error.data }
      }

      # Payload to be passed through to the actual crafting API request.
      {
        code: $item.item.code
        quantity: $item.quantity_producable
      }
    }
  }
}

# Store inventory content into bank, if inventory is full.
export def store_on_full [
  token: string # API Authentication Token.
  name: string  # Name of the existing character.
  status: int   # Status code of the previous fight or gather action.
  cooldown?: int # How long to simply wait, without storing, when inventory is not full.
] {
  if ($status == 200) {
    cooldown char $cooldown 1
  } else if ($status == 497) {
    store $token $name
  } else {
    error make {
      msg: $"Status is neither OK, nor is inventory full. Another error occurred: ($status)"
    }
  }
}

# Reset inventory, by depositing all items and withdrawing from back, as desired.
export def reset_retrieval_copper [
  token: string # API Authentication Token.
  name: string  # Name of the existing character.
  item_codes: list<string> # Items to retrieve from bank.
] {
  store $token $name
  retrieve_copper $token $name $item_codes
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
export def retrieve_on_empty_copper [
  token: string # API Authentication Token.
  name: string  # Name of the existing character.
  item_codes: list<string> # Items to retrieve from bank.
  status: int   # Status code of the craft action.
  cooldown?: int # How long to simply wait, without storing, when inventory is not full.
] {
  if ($status == 200) {
    cooldown char $cooldown 1
  } else if ($status == 478) { # Missing item or insufficient quantity, when e.g. crafting.
    reset_retrieval_copper $token $name $item_codes
  } else {
    error make {
      msg: $"Status is neither OK, nor are items missing or available in insufficient quantity. Another error occurred: ($status)"
    }
  }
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
      msg: $"Status is neither OK, nor are items missing or available in insufficient quantity. Another error occurred: ($status)"
    }
  }
}

# Perform desired action, then store inventory content into bank, if inventory is full.
export def action_store_on_full [
  token: string       # API Authentication Token
  char_name: string   # Name of the existing character
  action_name: string # Name of the action: fight | gathering
] {
  let resp = try {(
    http post
        --content-type application/json
        --full
        --allow-errors
        --headers [
          Accept application/json
          Authorization $"Bearer ($token)"
        ]
      $"https://api.artifactsmmo.com/my/($char_name)/action/($action_name)"
      {}
  )} catch { |err|
    print $err
    print $"Char Name: ($char_name)"
    print $"Action Name: ($action_name)"
  }

  try {
    store_on_full $token $char_name $resp.status (try { $resp.body.data.cooldown.total_seconds })
  } catch { |err|
    if (($err.json | from json | get code) == "nu::shell::network_failure") {
      print "Temporary failure in name resolution."
    } else {
      print $err
      print $"Char Name: ($char_name)"
      print $"Action Name: ($action_name)"
      try {
        print $"Status Code: ($resp.status)"
        print $"Resp Error: ($resp.body.error)"
      }
    }
  }

  try { $resp.status }
}

# Perform desired action, then retrieve inventory content from bank, if inventory is empty.
# Currently, only works for crafting `copper` with `copper_ore`.
export def action_retrieve_on_empty_copper [
  token: string                    # API Authentication Token
  char_name: string                # Name of the existing character
  item_codes: list<string>         # Items to retrieve from bank.
  action_name: string = "crafting" # Name of the action: crafting
] {
  let item_resources = ["copper_ore"] # TODO: Genericise.
  let items_retrieved: list<record<string, int>> = (reset_retrieval_copper $token $char_name $item_resources)

  move workshop mining $token $char_name

  $item_codes
  | each { |item_code|
    let item = ($items_retrieved | where code == ($item_code + "_ore") | first)
    if $item.quantity == 0 {
      {
        code: $item.code
        crafted: false
      }
    } else {
      assert (($item.quantity mod 10) == 0)
      let resp = try {(
        http post
            --content-type application/json
            --full
            --allow-errors
            --headers [
              Accept application/json
              Authorization $"Bearer ($token)"
            ]
          $"https://api.artifactsmmo.com/my/($char_name)/action/($action_name)"
          {
            code: $item_code
            quantity: ($item.quantity / 10) # TODO: 10 copper ore for 1 copper. Genericise.
          }
      )} catch { |err|
        print $err
        print $"Char Name: ($char_name)"
        print $"Action Name: ($action_name)"
      }

      try {
        retrieve_on_empty_copper $token $char_name $item_resources $resp.status (try { $resp.body.data.cooldown.total_seconds })
      } catch { |err|
        if (($err.json | from json | get code) == "nu::shell::network_failure") {
          print "Temporary failure in name resolution."
        } else {
          print $err
          print $"Char Name: ($char_name)"
          print $"Action Name: ($action_name)"
          try {
            print $"Status Code: ($resp.status)"
            print $"Resp Error: ($resp.body.error)"
          }
        }
      }
      {
        code: $item.code
        crafted: true
      }
    }
  }
}

# Perform desired action, then retrieve inventory content from bank, if inventory is empty.
# Currently, only works for crafting `copper` with `copper_ore`.
export def action_retrieve_on_empty [
  token: string                    # API Authentication Token
  char_name: string                # Name of the existing character
  items: list<record<code: string quantity: int>> # Items to craft and the amount of those items, that should be available in the bank.
  action_name: string = "crafting" # Name of the action: crafting
]: any -> list<record<code: string, crafted: bool>> {

  let items_to_craft: list<record<code: string, quantity: int>> = (reset_retrieval_flat $token $char_name $items)

  if ($items_to_craft | is-empty) {
    return $items | each { |item|
      {
        code: $item.code
        crafted: false
      }
    }
  }

  move workshop mining $token $char_name

  $items_to_craft | each { |item_tbl|
    let item = ($item_tbl | into record)
    let resp = try {(
      http post
          --content-type application/json
          --full
          --allow-errors
          --headers [
            Accept application/json
            Authorization $"Bearer ($token)"
          ]
        $"https://api.artifactsmmo.com/my/($char_name)/action/($action_name)"
        {
          code: $item.code
          quantity: $item.quantity
        }
    )} catch { |err|
      print 'Error in "common action_retrieve_on_empty.$items_to_craft.resp"'
      print $err
      print $"Char Name: ($char_name)"
      print $"Action Name: ($action_name)"
    }

    try {
      retrieve_on_empty $token $char_name $items $resp.status (try { $resp.body.data.cooldown.total_seconds })
      {
        code: $item.code
        crafted: true
      }
    } catch { |err|
      if (($err.json | from json | get code) == "nu::shell::network_failure") {
        print "Temporary failure in name resolution."
      } else {
        print 'Error in "common action_retrieve_on_empty.try.retrieve_on_empty"'
        print $err
        print $"Char Name: ($char_name)"
        print $"Action Name: ($action_name)"
        try {
          print $"Status Code: ($resp.status)"
          print $"Resp Error: ($resp.body.error)"
        }
      }
      {
        code: $item.code
        crafted: false
      }
    }
  } | do {
    let items_craftable = $in
    let item_codes_retrieved = ($items_to_craft  | each { || get code })
    print "$items_craftable"
    print $items_craftable
    print "$item_codes_retrieved"
    print $item_codes_retrieved
    $items_craftable | append (
      $items
      | each { |item| $item.code }
      | filter { |item_code|
        $item_code not-in $item_codes_retrieved
      } | each { |item_code|
        {
          code: $item_code
          crafted: false
        }
      }
    )
  }
}