#!/usr/bin/env nu

## https://www.nushell.sh/commands/categories/database.html
# stor open
# stor reset
# stor import --file-name nudb.sqlite
# stor create --table-name nudb --columns {bool1: bool, int1: int, float1: float, str1: str, datetime1: datetime}
# stor insert --table-name nudb --data-record {bool1: true, int1: 5, float1: 1.1, str1: fdncred, datetime1: 2023-04-17}
# stor update --table-name nudb --update-record {str1: nushell datetime1: 2020-04-17}
# open nudb.sqlite | query db "SELECT * FROM nudb"
# open nudb.sqlite | schema
# stor export --file-name nudb.sqlite

use db_pull_event.nu
use db_pull_resource.nu
use db_pull_monster.nu

const dir = "persistence/"

## https://api.artifactsmmo.com/docs/#/operations/get_all_active_events_events_active_get
# {
#   "data": [
#     {
#       "name": "string",
#       "code": "string",
#       "map": {
#         "name": "string",
#         "skin": "string",
#         "x": 0,
#         "y": 0,
#         "content": {
#           "type": "monster",
#           "code": "string"
#         }
#       },
#       "previous_skin": "string",
#       "duration": 0,
#       "expiration": "2019-08-24T14:15:22Z",
#       "created_at": "2019-08-24T14:15:22Z"
#     }
#   ],
#   "total": 0,
#   "page": 1,
#   "size": 1,
#   "pages": 0
# }
const tbl_event = { # https://www.nushell.sh/commands/docs/stor_create.html#examples
  name: "art_event"
  columns: {
    timestamp: datetime
    map_x: int
    map_y: int
    content_type: str
    content_code: str
    duration: int
    expiration: str
    created_at: str
  }
}

## https://api.artifactsmmo.com/docs/#/operations/get_all_resources_resources_get
# {
#   "data": [
#     {
#       "name": "string",
#       "code": "string",
#       "skill": "mining",
#       "level": 0,
#       "drops": [
#         {
#           "code": "string",
#           "rate": 1,
#           "min_quantity": 1,
#           "max_quantity": 1
#         }
#       ]
#     }
#   ],
#   "total": 0,
#   "page": 1,
#   "size": 1,
#   "pages": 0
# }
const tbl_resource = { # https://www.nushell.sh/commands/docs/stor_create.html#examples
  name: "art_resource"
  columns: {
    timestamp: datetime
    name: str
    code: str
    skill: str # mining | woodcutting | fishing | alchemy
    level: int
    drops: str # SQLite JSON1
  }
}

## https://api.artifactsmmo.com/docs/#/operations/get_all_monsters_monsters_get
# {
#   "data": [
#     {
#       "name": "string",
#       "code": "string",
#       "level": 0,
#       "hp": 0,
#       "attack_fire": 0,
#       "attack_earth": 0,
#       "attack_water": 0,
#       "attack_air": 0,
#       "res_fire": 0,
#       "res_earth": 0,
#       "res_water": 0,
#       "res_air": 0,
#       "critical_strike": 0,
#       "effects": [
#         {
#           "code": "string",
#           "value": 0
#         }
#       ],
#       "min_gold": 0,
#       "max_gold": 0,
#       "drops": [
#         {
#           "code": "string",
#           "rate": 1,
#           "min_quantity": 1,
#           "max_quantity": 1
#         }
#       ]
#     }
#   ],
#   "total": 0,
#   "page": 1,
#   "size": 1,
#   "pages": 0
# }
const tbl_monster = {
  name: "art_monster"
  columns: {
    timestamp: datetime
    name: str
    code: str
    level: int
    hp: int
    attack_fire: int
    attack_earth: int
    attack_water: int
    attack_air: int
    res_fire: int
    res_earth: int
    res_water: int
    res_air: int
    critical_strike: int
    min_gold: int
    max_gold: int
    effects: str # SQLite JSON1
    drops: str # SQLite JSON1
  }
}

def tbls [] { stor open | schema | get tables }
def tbl_exists []: string -> bool { $in in (tbls) }

export def init [
  path: string = $"($dir)artifactsmmo.sqlite"
] {
  # https://www.nushell.sh/commands/docs/path_exists.html
  if not ($dir | path exists) { mkdir $dir }

  # https://www.nushell.sh/commands/docs/stor_reset.html
  stor reset
  # https://www.nushell.sh/commands/docs/stor_import.html
  #stor import --file-name $path

  [
    "nudb"
  ] | filter { |tbl|
    $tbl | tbl_exists
  } | each { |tbl|
    # https://www.nushell.sh/commands/docs/stor_delete.html
    stor delete --table-name $tbl
  }

  [
    $tbl_event
    $tbl_resource
    $tbl_monster
  ] | filter { |tbl|
    not ($tbl.name | tbl_exists)
  } | each { |tbl|
    # https://www.nushell.sh/commands/docs/stor_create.html
    stor create --table-name $tbl.name --columns $tbl.columns
  }

  db_pull_event pull_active_into_sql
  | each { ||
    stor insert --table-name $tbl_event.name
  }

  db_pull_resource pull_resources_into_sql
  | each { ||
    stor insert --table-name $tbl_resource.name
  }

  db_pull_monster pull_monster_into_sql
  | each { ||
    stor insert --table-name $tbl_monster.name
  }

  # https://www.nushell.sh/commands/docs/rm.html
  rm --permanent $path

  # https://www.nushell.sh/commands/docs/stor_export.html
  stor export --file-name $path
}
