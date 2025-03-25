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