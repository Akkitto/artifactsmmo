#!/usr/bin/env nu

# Retrieve an existing character.
# API Documentation: https://api.artifactsmmo.com/docs/#/operations/get_character_characters__name__get
export def char [
  token: string # API Authentication Token
  name: string  # Name of the existing character
] {
  let resp_char = (
    http get
        --full
        --allow-errors
        --headers [
          Accept application/json
          Authorization $"Bearer ($token)"
        ]
      $"https://api.artifactsmmo.com/characters/($name)"
    )
  $resp_char
}