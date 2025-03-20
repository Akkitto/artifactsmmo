#!/usr/bin/env nu

use mod.nu *

def main [...cmd: string ] {
  # gather ...$cmd
  # alias h = gather tree spruce
  # alias h = ...$cmd
  # h
  for c in $cmd {
    print $c
  }
}