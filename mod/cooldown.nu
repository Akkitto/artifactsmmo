#!/usr/bin/env nu

# Waits off cooldown by letting the script sleep.
export def char [
  cooldown: int         # Amount of cooldown in seconds.
  cooldown_add_abs: int # Amount of cooldown in seconds to be added, on top.
] {
  sleep (
    ($cooldown + $cooldown_add_abs) | into duration --unit sec
  )
}