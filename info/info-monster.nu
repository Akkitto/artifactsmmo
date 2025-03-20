#!/usr/bin/env nu

# Retrieve details about a specific monster.
def main [
  code: string # Code of the monster. For example, `chicken` for chicken. Retrievable via `/maps/x/y`.
] {
  let resp_monster_info = (
    http get
        --headers [
          Accept application/json
        ]
      $"https://api.artifactsmmo.com/monsters/($code)"
  )

  $resp_monster_info
}
