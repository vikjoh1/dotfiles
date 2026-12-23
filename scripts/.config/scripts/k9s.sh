#!/usr/bin/env bash

TERMINAL="${TERMINAL:-kitty}"

menu() {
  pods="$(kubectl get pods -A -o json 2>/dev/null | jq -r '.items[].metadata.name' || true)"
  [[ -z "$pods" ]] && exit 0
  exec "$TERMINAL" -e k9s -A -c pod
}

status() {
  raw="$(kubectl get pods -A -o json 2>/dev/null || echo '{"items":[]}')"

  jq -ec '
    .items | unique_by(.metadata.namespace, .metadata.name)
    | {
        text: (" " + (length | tostring)),
        tooltip: (if length == 0 then "No pods" else
          map("\(.metadata.namespace)/\(.metadata.name) - \(.status.phase // "Unknown")")
          | join("\n")
        end)
      }
  ' <<<"$raw" 2>/dev/null || echo '{"text":" 0","tooltip":"No pods"}'
}

case "${1:-}" in
  --menu) menu ;;
  *)      status ;;
esac
