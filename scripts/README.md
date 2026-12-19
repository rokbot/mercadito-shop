# Scripts

## `traffic.sh` (bash/curl)

Generates realistic shop traffic (home, search, product, cart add, cart, checkout) against the public ingress.

```bash
# via mise
mise run traffic

# or directly
BASE_URL=http://shop.78.47.242.92.sslip.io DURATION_SECONDS=120 CONCURRENCY=10 bash scripts/traffic.sh
```

Env vars:
- `BASE_URL` (default: `http://shop.78.47.242.92.sslip.io`)
- `DURATION_SECONDS` (default: `180`)
- `CONCURRENCY` (default: `10`)

## `k6/shop.js` (k6)

k6 load test covering browse + cart + checkout flow.

```bash
# via mise (installs k6 from mise.toml)
mise install
mise run traffic-k6

# or directly
BASE_URL=http://shop.78.47.242.92.sslip.io VUS=10 DURATION=2m k6 run scripts/k6/shop.js
```

Env vars:
- `BASE_URL` (default: `http://shop.78.47.242.92.sslip.io`)
- `VUS` (default: `10`)
- `DURATION` (default: `2m`)
