#!/usr/bin/env bash
set -euo pipefail
# Exercise the packaged Caddy routes with the Linux equivalent of the Windows path.
sed 's|C:/DragonStream/www|/srv/www|g' dragon-stream.caddy > fixture.caddy
cat > Caddyfile <<'SITE'
http://127.0.0.1:8181 {
    import /srv/fixture.caddy
    handle {
        reverse_proxy 127.0.0.1:8182
    }
}
SITE
docker run -d --name test-caddy --network host -v "$PWD:/srv:ro" caddy:2-alpine caddy run --config /srv/Caddyfile --adapter caddyfile
for i in {1..20}; do
    if curl -sf http://127.0.0.1:8181/dragon-stream/ >/dev/null; then break; fi
    sleep 1
done
docker logs test-caddy
curl -fsSL http://127.0.0.1:8181/dragon-stream | grep -F 'href="/dragon-stream/"'
curl -fsS http://127.0.0.1:8181/dragon-stream/dragon-worker.js | grep -F 'Dragon Stream'
