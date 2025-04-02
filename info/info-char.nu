#!/usr/bin/env nu

use ../mod.nu *

# Retrieve details about a specific character.
def main [
  name: string # Name of the existing character.
] {
  char get $name
}
