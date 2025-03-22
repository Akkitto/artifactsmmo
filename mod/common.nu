#!/usr/bin/env nu

# TODO: `bank list` globally and only go there, if desired items are actually available. Otherwise, just let the character remain on its place.

use std/assert

use move.nu
use cooldown.nu
use poi/bank.nu

use char/char_get.nu

export-env {
  use env/product.nu
}

# Check, whether any items are in character's inventory.
def char_inventory_any [
  token: string # API Authentication Token.
  name: string  # Name of the existing character.
]: nothing -> bool {
  let resp_char = (char_get char $token $name)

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
