#!/usr/bin/env bash
set -eu

kubectl() { printf '%s\n' "$fixture"; }
export -f kubectl
export fixture
script="$(dirname "$0")/../scripts/.config/scripts/k9s.sh"

fixture='{"items": [
  {"metadata":{"namespace":"a","name":"web-1"},"status":{"phase":"Running"}},
  {"metadata":{"namespace":"a","name":"web-1"},"status":{"phase":"Running"}},
  {"metadata":{"namespace":"a","name":"web-2"},"status":{"phase":"Pending"}},
  {"metadata":{"namespace":"b","name":"web-1"}}
]}'
bash "$script" | jq -e '
  .text == " 3" and
  .tooltip == "a/web-1 - Running\na/web-2 - Pending\nb/web-1 - Unknown"
'

for fixture in '{"items":[]}' ''; do
  bash "$script" | jq -e '.text == " 0" and .tooltip == "No pods"'
done
