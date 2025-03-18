#!/usr/bin/env nu

# Create a character.
# API Documentation: https://api.artifactsmmo.com/docs/#/operations/create_character_characters_create_post
export def char [
  token: string # API Authentication Token
  name: string  # >= 3 characters ; <= 12 characters ; ^[a-zA-Z0-9_-]+$
  skin: string  # men1 | men2 | men3 | women1 | women2 | women3
] {
  let resp_char = (
    http post
        --content-type application/json
        --full
        --allow-errors
        --headers [
          Accept application/json
          Authorization $"Bearer ($token)"
        ]
      $"https://api.artifactsmmo.com/characters/create"
      {
        name: $name
        skin: $skin
      }
    )
  $resp_char
}