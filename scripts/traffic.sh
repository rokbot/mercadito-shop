#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${BASE_URL:-http://shop.78.47.242.92.sslip.io}"
DURATION_SECONDS="${DURATION_SECONDS:-180}"
CONCURRENCY="${CONCURRENCY:-10}"

echo "Target: $BASE_URL"
echo "Duration: ${DURATION_SECONDS}s  Concurrency: ${CONCURRENCY}"

end=$(( $(date +%s) + DURATION_SECONDS ))
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

worker() {
  local id=$1
  local n=0 ok=0 fail=0
  while [ "$(date +%s)" -lt "$end" ]; do
    n=$((n+1))
    p=$(( (RANDOM % 100) + 1 ))

    c=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/" || true)
    [ "$c" = "200" ] && ok=$((ok+1)) || fail=$((fail+1))

    c=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/search?q=shirt" || true)
    [ "$c" = "200" ] && ok=$((ok+1)) || fail=$((fail+1))

    c=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/product/$p" || true)
    [ "$c" = "200" ] && ok=$((ok+1)) || fail=$((fail+1))

    cookie="$tmp/cj_$id"
    curl -s -c "$cookie" -b "$cookie" -o /dev/null "$BASE_URL/product/$p" || true
    c=$(curl -s -c "$cookie" -b "$cookie" -o /dev/null -w "%{http_code}" \
      -X POST "$BASE_URL/cart/add" -d "product_id=$p&qty=1" || true)
    [[ "$c" =~ ^(200|302|303)$ ]] && ok=$((ok+1)) || fail=$((fail+1))

    c=$(curl -s -c "$cookie" -b "$cookie" -o /dev/null -w "%{http_code}" "$BASE_URL/cart" || true)
    [ "$c" = "200" ] && ok=$((ok+1)) || fail=$((fail+1))

    c=$(curl -s -c "$cookie" -b "$cookie" -o /dev/null -w "%{http_code}" \
      -X POST "$BASE_URL/checkout" -d "name=Test&email=test@example.com&address=123+Main" || true)
    [[ "$c" =~ ^(200|302|303)$ ]] && ok=$((ok+1)) || fail=$((fail+1))
  done
  printf 'worker=%s loops=%s ok=%s fail=%s\n' "$id" "$n" "$ok" "$fail" > "$tmp/out_$id"
}

for i in $(seq 1 "$CONCURRENCY"); do
  worker "$i" &
done
wait

echo "=== results ==="
cat "$tmp"/out_* | sort
awk -F'[= ]+' '{n+=$4;o+=$6;f+=$8} END {print "total_loops="n" ok="o" fail="f" total_http="(o+f)}'
