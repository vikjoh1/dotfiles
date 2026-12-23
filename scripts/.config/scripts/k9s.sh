#!/usr/bin/env bash

TERMINAL="${TERMINAL:-kitty}"

menu() {
  pods="$(kubectl get pods -A -o json 2>/dev/null | jq -r '.items[].metadata.name | split("-")[0] | split("-")[0]' || true)"
  [[ -z "$pods" ]] && exit 0
  exec "$TERMINAL" -e k9s -A -c pod
}

status() {
  set -o pipefail
  raw="$(kubectl get pods -A -o json 2>/dev/null || echo '{"items":[]}')"

  count="$(jq -r '.items | length' <<<"$raw" 2>/dev/null || echo 0)"
  if ! tooltip="$(kubectl get services -A -o json 2>/dev/null | jq -r '
    [.items[].metadata | "\(.namespace)/\(.name)"] | sort | join("\n")
  ')"; then
    tooltip="Unable to list services"
  elif [[ -z "$tooltip" ]]; then
    tooltip="No services"
  fi

  jq -nc --arg c "$count" --arg t "$tooltip" \
    '{text: (" " + $c), tooltip: $t}'
}

case "${1:-}" in
  --menu) menu ;;
  *)      status ;;
esac
