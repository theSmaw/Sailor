// Cloudflare Worker: Sailor tide proxy.
//
// GET /tide?lat=<latitude>&lng=<longitude>
//   -> JSON { "data": [ { time, height, type }, ... ] } matching the
//      Stormglass /tide/extremes/point response shape so the watchface's
//      existing parser is unchanged.
//
// Coordinates are rounded to a 0.05 degree grid (~5 km) and cached in KV
// for 12 hours so Stormglass upstream calls scale with location diversity,
// not user count. Per-IP rate limit is enforced via a sliding hour bucket.
// No IPs or coordinates are logged.

const GRID_STEP = 0.05;                   // ~5 km
const CACHE_TTL = 12 * 60 * 60;           // 12 h
const RL_WINDOW = 60 * 60;                // 1 h bucket
const RL_MAX_PER_HOUR = 60;               // per IP
const WINDOW_BACK = 3 * 60 * 60;          // 3 h behind "now"
const WINDOW_AHEAD = 3 * 24 * 60 * 60;    // 3 days ahead

export default {
    async fetch(request, env, ctx) {
        try {
            const url = new URL(request.url);

            if (url.pathname === "/" || url.pathname === "/health") {
                return json({ ok: true, service: "sailor-tide-proxy" });
            }
            if (url.pathname !== "/tide") {
                return json({ error: "not found" }, 404);
            }
            if (request.method !== "GET") {
                return json({ error: "method not allowed" }, 405);
            }

            const lat = parseFloat(url.searchParams.get("lat") || "");
            const lng = parseFloat(url.searchParams.get("lng") || "");
            if (!isFinite(lat) || !isFinite(lng) ||
                Math.abs(lat) > 90 || Math.abs(lng) > 180) {
                return json({ error: "bad coordinates" }, 400);
            }

            const ip = request.headers.get("cf-connecting-ip") || "unknown";
            const bucket = Math.floor(Date.now() / 1000 / RL_WINDOW);
            const rlKey = `rl:${ip}:${bucket}`;
            const current = parseInt((await env.TIDE_CACHE.get(rlKey)) || "0", 10);
            if (current >= RL_MAX_PER_HOUR) {
                return json({ error: "rate limited" }, 429);
            }
            ctx.waitUntil(env.TIDE_CACHE.put(rlKey, String(current + 1), {
                expirationTtl: RL_WINDOW + 60
            }));

            const gLat = Math.round(lat / GRID_STEP) * GRID_STEP;
            const gLng = Math.round(lng / GRID_STEP) * GRID_STEP;
            const cacheKey = `tide:${gLat.toFixed(2)}:${gLng.toFixed(2)}`;

            const cached = await env.TIDE_CACHE.get(cacheKey);
            if (cached) {
                return new Response(cached, {
                    headers: {
                        "content-type": "application/json",
                        "x-cache": "hit"
                    }
                });
            }

            const now = Math.floor(Date.now() / 1000);
            const start = now - WINDOW_BACK;
            const end = now + WINDOW_AHEAD;
            const upstreamUrl =
                "https://api.stormglass.io/v2/tide/extremes/point" +
                `?lat=${gLat.toFixed(2)}&lng=${gLng.toFixed(2)}` +
                `&start=${start}&end=${end}`;

            const upstream = await fetch(upstreamUrl, {
                headers: { "Authorization": env.STORMGLASS_KEY }
            });

            if (!upstream.ok) {
                // Pass upstream status through so the watchface's existing
                // mapping works (402/429 -> "quota", 5xx/-104 -> "offline").
                const body = await upstream.text();
                return new Response(body, {
                    status: upstream.status,
                    headers: { "content-type": "application/json" }
                });
            }

            const payload = await upstream.json();
            // Strip `meta` (watchface only reads `data`) to shrink the response.
            const slim = JSON.stringify({ data: payload.data || [] });

            ctx.waitUntil(env.TIDE_CACHE.put(cacheKey, slim, {
                expirationTtl: CACHE_TTL
            }));

            return new Response(slim, {
                headers: {
                    "content-type": "application/json",
                    "x-cache": "miss"
                }
            });
        } catch (err) {
            return json({ error: "internal" }, 500);
        }
    }
};

function json(obj, status = 200) {
    return new Response(JSON.stringify(obj), {
        status,
        headers: { "content-type": "application/json" }
    });
}
