#!/usr/bin/env nu

use ../cooldown.nu

# Pull Active Events (Raw HTTP Response Body)
# https://api.artifactsmmo.com/docs/#/operations/get_all_active_events_events_active_get
def pull_active_page [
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
      $"https://api.artifactsmmo.com/events/active?size=($page_size)&page=($page_count)"
  )} catch { |err|
    print $err
  }
  $resp.body
}

# Pull Active Events
def pull_active []: nothing -> list<record> {
  let page_size = 100
  let init = (pull_active_page 1 $page_size)
  let events_init = $init.data
  let pages_total = $init.pages
  let events: list<record> = if ($pages_total > 1) {
    let r = 2..($pages_total) | each {||} | reduce --fold $events_init { |page, events|
      $events | append (pull_active_page $page $page_size).data
    }
    cooldown char 60 0 | ignore # TODO: Manage cooldown through global rate limit watch.
    $r
  } else { $events_init }
  $events
}

# Pull Active Events into SQLite Rows
export def pull_active_into_sql []: nothing -> list<record> {
  let timestamp = (date now | format date '%s')
  pull_active
  | each { |event|
    {
      timestamp: $timestamp
      map_x: $event.map.x
      map_y: $event.map.y
      content_type: $event.map.content.type
      content_code: $event.map.content.code
      duration: $event.duration
      expiration: $event.expiration
      created_at: $event.created_at
    }
  }
}