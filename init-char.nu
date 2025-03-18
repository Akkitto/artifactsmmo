#!/usr/bin/env nu

use mod.nu *

# Create a character.
def main [
  name: string  # >= 3 characters ; <= 12 characters ; ^[a-zA-Z0-9_-]+$
  skin: string  # men1 | men2 | men3 | women1 | women2 | women3
] {
  char create $name $skin
}