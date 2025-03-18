#!/usr/bin/env nu

# Retrieve map details of the provided XY-coordinates.
def main [
  x: int # X coordinate on the map.
  y: int # Y coordinate on the map.
] {
  let resp_map_tile = (
    http get
        --headers [
          Accept application/json
        ]
      $"https://api.artifactsmmo.com/maps/($x)/($y)"
  )

  $resp_map_tile
}
