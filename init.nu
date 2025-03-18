#!/usr/bin/env nu

ls **/* | where type == file | where name =~ '^.*\.nu$' | get name | each { |f| chmod +x $f } | ignore