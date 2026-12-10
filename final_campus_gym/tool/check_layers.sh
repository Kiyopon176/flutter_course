#!/usr/bin/env sh
# Layer check, committed and run before every PR. Prints the offending files;
# prints NOTHING when the layers are clean.
cd "$(dirname "$0")/.." || exit 1

# R10: only core/api/* and *_repository.dart may import package:http.
grep -rl "package:http/" lib/ \
  | grep -v "^lib/core/api/" \
  | grep -v "_repository\.dart$"

# R19: only main.dart may construct an Http… or Fake… repository.
grep -rlE "(Http|Fake)[A-Za-z]*Repository\(" lib/ \
  | grep -v "^lib/main\.dart$" \
  | grep -vE "/(http|fake)_[a-z_]+_repository\.dart$"

# R6 / R38: no swallowed exceptions, no print().
grep -rnE "catch \(e\) \{\s*\}|[^a-zA-Z]print\(" lib/

exit 0
