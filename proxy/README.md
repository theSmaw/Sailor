# Sailor Tide Proxy

A small Cloudflare Worker that proxies tide-extreme requests from the Sailor
watchface to Stormglass.io. It caches responses by rounded geographic grid
cell so one upstream API call serves every user within a ~5 km radius for
12 hours.

See the "Decision log" in `../PUBLISHING.md` for the full rationale
(Path C — hybrid proxy + user key fallback).

## Prerequisites

- A free Cloudflare account (dash.cloudflare.com).
- A Stormglass.io account with an API key (free tier is fine at launch).
- Node 18+ and `npm`.

## First-time setup

1. **Install wrangler** (Cloudflare's Workers CLI):

   ```
   npm install -g wrangler
   ```

2. **Log in**:

   ```
   wrangler login
   ```

3. **Create the KV namespace** (used for caching + rate-limit counters):

   ```
   wrangler kv namespace create TIDE_CACHE
   ```

   Wrangler prints the new namespace's `id`. Paste it into `wrangler.toml`
   in place of `FILL_ME_IN`.

4. **Stash the Stormglass key as a Worker secret** (never commit it):

   ```
   wrangler secret put STORMGLASS_KEY
   ```

   Paste your Stormglass API key when prompted.

5. **Deploy**:

   ```
   wrangler deploy
   ```

   Wrangler prints the live URL, typically
   `https://sailor-tide-proxy.<your-subdomain>.workers.dev`.

6. **Wire the URL into the watchface**: open
   `../source/TideBackground.mc` and set

   ```monkeyc
   const PROXY_URL = "https://sailor-tide-proxy.<your-subdomain>.workers.dev/tide";
   ```

   Then rebuild the watchface:

   ```
   monkeyc -d fenix847mm -f monkey.jungle -o Sailor-fenix8.prg -y developer_key.der
   ```

## Verify

Health check:

```
curl https://sailor-tide-proxy.<your-subdomain>.workers.dev/health
# -> {"ok":true,"service":"sailor-tide-proxy"}
```

Live tide call (Singapore / Changi):

```
curl 'https://sailor-tide-proxy.<your-subdomain>.workers.dev/tide?lat=1.3&lng=103.95'
# -> {"data":[{"time":"...","height":...,"type":"high"},...]}
```

A second call to the same cell within 12 h returns `x-cache: hit`:

```
curl -i 'https://sailor-tide-proxy.<your-subdomain>.workers.dev/tide?lat=1.3&lng=103.95'
```

## Local development

```
wrangler dev
```

Requires a `.dev.vars` file next to `wrangler.toml`:

```
STORMGLASS_KEY=your-key-here
```

`.dev.vars` is already git-ignored.

## Capacity + cost

- **Cloudflare Workers free tier:** 100,000 requests/day — far more than
  needed at any realistic launch volume.
- **Workers KV free tier:** 100,000 reads/day, 1,000 writes/day, 1 GB.
- **Stormglass:** free tier is 10 requests/day. With the 12 h grid cache,
  upstream calls scale with unique active locations/day, not users.
  Rough shape: ~1 k users across ~100 unique locations ≈ ~200 upstream
  calls/day, so budget for Stormglass Starter ($29/mo, 1500/day) once
  real usage settles.

## Privacy

- IPs appear only in short-lived rate-limit keys (`rl:<ip>:<hour>`,
  1 h TTL). Never written to logs. Never returned.
- Coordinates are rounded to a 5 km grid before any outbound call, so
  Stormglass sees a cell identifier rather than a precise user location.
- Nothing is persisted beyond KV's automatic TTL expiry.
