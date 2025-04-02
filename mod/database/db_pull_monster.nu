#!/usr/bin/env nu

use ../cooldown.nu

# Pull All Monsters (Raw HTTP Response Body)
# https://api.artifactsmmo.com/docs/#/operations/get_all_monsters_monsters_get
def pull_monster_page [
  #token: string # API Authentication Token
  page_count?: int = 1
  page_size?: int = 100
] {
  let resp = try {(
    http get
        --full
        --allow-errors
        --headers [
          Accept application/json
          #Authorization $"Bearer ($token)"
        ]
      $"https://api.artifactsmmo.com/monsters?size=($page_size)&page=($page_count)"
  )} catch { |err|
    print $err
  }
  $resp.body
}

# Pull Monsters
def pull_monster []: nothing -> list<record> {
  let page_size = 100
  let init = (pull_monster_page 1 $page_size)
  let monsters_init = $init.data
  let pages_total = $init.pages
  let monsters: list<record> = if ($pages_total > 1) {
    let r = 2..($pages_total) | each {||} | reduce --fold $monsters_init { |page, monsters|
      $monsters | append (pull_monster_page $page $page_size).data
    }
    cooldown char 60 0 | ignore # TODO: Manage cooldown through global rate limit watch.
    $r
  } else { $monsters_init }
  $monsters
}

# Pull Monsters into SQLite Rows
export def pull_monster_into_sql []: nothing -> list<record> {
  let timestamp = (date now | format date '%s')
  pull_monster
  | each { |monster|
    {
      timestamp: $timestamp
      name: $monster.name
      code: $monster.code
      level: $monster.level
      hp: $monster.hp
      attack_fire: $monster.attack_fire
      attack_earth: $monster.attack_earth
      attack_water: $monster.attack_water
      attack_air: $monster.attack_air
      res_fire: $monster.res_fire
      res_earth: $monster.res_earth
      res_water: $monster.res_water
      res_air: $monster.res_air
      critical_strike: $monster.critical_strike
      min_gold: $monster.min_gold
      max_gold: $monster.max_gold
      effects: ($monster.effects | to json --raw)
      drops: ($monster.drops | to json --raw)
    }
  }
}