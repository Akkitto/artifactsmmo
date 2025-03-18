#!/usr/bin/env nu

export-env {
  $env.ARTMMO_API_TOKEN = "eymyaccountbearertoken"
  $env.ARTMMO_CHAR_NAME_1 = "NameOfMyFirstCharacter"
  $env.ARTMMO_CHAR_NAME_2 = "NameOfMySecondCharacter"
  $env.ARTMMO_CHAR_NAME_3 = "NameOfMyThirdCharacter"
  $env.ARTMMO_CHAR_NAME_4 = "NameOfMyFourthCharacter"
  $env.ARTMMO_CHAR_NAME_5 = "NameOfMyFifthCharacter"
  $env.ARTMMO_CHAR_NAMES = [
    "NameOfMyFirstCharacter"
    "NameOfMySecondCharacter"
    "NameOfMyThirdCharacter"
    "NameOfMyFourthCharacter"
    "NameOfMyFifthCharacter"
  ]
}