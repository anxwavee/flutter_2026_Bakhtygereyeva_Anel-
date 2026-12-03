#!/usr/bin/env bash
# Dependencies point down: screens -> models -> repositories -> the world.
# Prints nothing when the rule holds.
fail=0

http_leaks=$(grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart)
if [ -n "$http_leaks" ]; then
  echo "package:http outside core/api or a repository:"; echo "$http_leaks"; fail=1
fi

ui_leaks=$(grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api)
if [ -n "$ui_leaks" ]; then
  echo "package:flutter/material in a model / repository / core/api:"; echo "$ui_leaks"; fail=1
fi

exit $fail
