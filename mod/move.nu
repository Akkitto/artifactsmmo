#!/usr/bin/env nu

use env/map.nu
use cooldown.nu

# Move your character to the provided XY-coordinates.
export def char [
  token: string # API Authentication Token
  name: string  # Name of character to be moved.
  x: int # X coordinate on the map.
  y: int # Y coordinate on the map.
] {
  (
    http post
        --content-type application/json
        --full
        --allow-errors
        --headers [
          Accept application/json
          Authorization $"Bearer ($token)"
        ]
      $"https://api.artifactsmmo.com/my/($name)/action/move"
      {
        x: $x
        y: $y
      }
  )
}

# Move your character to the provided XY-coordinates.
export def wait [
  token: string # API Authentication Token
  name: string # Name of character to be moved.
  x: int       # X coordinate on the map.
  y: int       # Y coordinate on the map.
] {
  let resp_move = (char $token $name $x $y)
  if ($resp_move.status == 200) { cooldown char $resp_move.body.data.cooldown.total_seconds 0 }
}

# Move your character to the bank.
export def "bank" [
  token: string # API Authentication Token
  name: string  # Name of character to be moved.
] {
  wait $token $name $env.ARTMMO_BANK.x $env.ARTMMO_BANK.y
}

# Move your character to the bank.
export def "workshop mining" [
  token: string # API Authentication Token
  name: string  # Name of character to be moved.
] {
  wait $token $name $env.ARTMMO_WORKSHOP_MINING.x $env.ARTMMO_WORKSHOP_MINING.y
}

# Move your character to the bank.
export def "workshop woodcutting" [
  token: string # API Authentication Token
  name: string  # Name of character to be moved.
] {
  wait $token $name $env.ARTMMO_WORKSHOP_WOODCUTTING.x $env.ARTMMO_WORKSHOP_WOODCUTTING.y
}
