#!/bin/bash
set -e

LOG_DIR="/data/logs"
OUT="/output/report.json"

total=0
valid=0
invalid=0

declare -A user_count

for file in "$LOG_DIR"/*.log; do
  while IFS="|" read -r ts user action checksum; do
    ts=$(echo "$ts" | xargs)
    user=$(echo "$user" | xargs)
    action=$(echo "$action" | xargs)
    checksum=$(echo "$checksum" | xargs)

    ((total++))

    computed=$(printf "%s%s%s" "$ts" "$user" "$action" \
      | sha256sum | cut -c1-8)

    if [[ "$computed" == "$checksum" ]]; then
      ((valid++))
      user_count["$user"]=$((user_count["$user"] + 1))
    else
      ((invalid++))
    fi
  done < "$file"
done

users_json=$(for u in "${!user_count[@]}"; do
  echo "{\"user_id\":\"$u\",\"action_count\":${user_count[$u]}}"
done | jq -s 'sort_by(-.action_count)')

jq -n \
  --argjson users "$users_json" \
  --arg total "$total" \
  --arg valid "$valid" \
  --arg invalid "$invalid" \
  '{
    total_logs: ($total | tonumber),
    valid_logs: ($valid | tonumber),
    invalid_logs: ($invalid | tonumber),
    users: $users
  }' > "$OUT"
