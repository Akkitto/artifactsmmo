#!/usr/bin/env nu

use ../cooldown.nu

# List page of items in bank.
def list_page [
  token: string # API Authentication Token
  page_count?: int = 1
  page_size?: int = 100
] {
  let resp = try {(
    http get
        --full
        --allow-errors
        --headers [
          Accept application/json
          Authorization $"Bearer ($token)"
        ]
      $"https://api.artifactsmmo.com/my/bank/items?size=($page_size)&page=($page_count)"
  )} catch { |err|
    print $err
  }
  $resp.body
}

# Perform desired action, then store inventory content into bank, if inventory is full.
export def list [
  token: string # API Authentication Token
]: nothing -> list<record<code: string, quantity: int>> {
  let page_size = 100
  let init = (list_page $token 1 $page_size)
  let items_init = $init.data
  let pages_total = $init.pages
  let items: list<record<code: string, quantity: int>> = if ($pages_total > 1) {
    let r = 2..($pages_total) | each {||} | reduce --fold $items_init { |page, items|
      $items | append (list_page $token $page $page_size).data
    }
    cooldown char 60 0 | ignore # TODO: Manage cooldown through global rate limit watch.
    $r
  } else { $items_init }
  $items
}