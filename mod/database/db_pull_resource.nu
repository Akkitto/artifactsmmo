#!/usr/bin/env nu

use ../cooldown.nu

# Pull All Resources (Raw HTTP Response Body)
# https://api.artifactsmmo.com/docs/#/operations/get_all_resources_resources_get
def pull_resource_page [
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
      $"https://api.artifactsmmo.com/resources?size=($page_size)&page=($page_count)"
  )} catch { |err|
    print $err
  }
  $resp.body
}

# Pull Resources
def pull_resource []: nothing -> list<record> {
  let page_size = 100
  let init = (pull_resource_page 1 $page_size)
  let resources_init = $init.data
  let pages_total = $init.pages
  let resources: list<record> = if ($pages_total > 1) {
    let r = 2..($pages_total) | each {||} | reduce --fold $resources_init { |page, resources|
      $resources | append (pull_resource_page $page $page_size).data
    }
    cooldown char 60 0 | ignore # TODO: Manage cooldown through global rate limit watch.
    $r
  } else { $resources_init }
  $resources
}

# Pull Resources into SQLite Rows
export def pull_resources_into_sql []: nothing -> list<record> {
  let timestamp = (date now | format date '%s')
  pull_resource
  | each { |resource|
    {
      timestamp: $timestamp
      name: $resource.name
      code: $resource.code
      skill: $resource.skill # mining | woodcutting | fishing | alchemy
      level: $resource.level
      drops_code: ($resource.drops | to json --raw)
    }
  }
}