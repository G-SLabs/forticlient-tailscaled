#!/bin/sh
set -e

echo "[$(date +'%Y-%m-%d %H:%M:%S')] Starting entrypoint script..."

echo "[$(date +'%Y-%m-%d %H:%M:%S')] Checking environment variables..."
echo "[$(date +'%Y-%m-%d %H:%M:%S')] TS_ROUTES=$TS_ROUTES"
echo "[$(date +'%Y-%m-%d %H:%M:%S')] TS_AUTHKEY set: $([ -n "$TS_AUTHKEY" ] && echo "yes" || echo "NO - MISSING!")"
echo "[$(date +'%Y-%m-%d %H:%M:%S')] VPN_HOST=$VPN_HOST"
echo "[$(date +'%Y-%m-%d %H:%M:%S')] VPN_USER=$VPN_USER"
echo "[$(date +'%Y-%m-%d %H:%M:%S')] VPN_PORT=$VPN_PORT"

echo "[$(date +'%Y-%m-%d %H:%M:%S')] Starting tailscaled daemon..."
tailscaled --tun=userspace-networking &
TAILSCALED_PID=$!
echo "[$(date +'%Y-%m-%d %H:%M:%S')] Tailscaled PID: $TAILSCALED_PID"

# Wait for tailscaled to be ready with timeout
echo "[$(date +'%Y-%m-%d %H:%M:%S')] Waiting for tailscaled to be ready (max 30 seconds)..."
WAIT_COUNT=0
MAX_WAIT=30
while ! tailscale status &>/dev/null; do
  WAIT_COUNT=$((WAIT_COUNT + 1))
  if [ $WAIT_COUNT -gt $MAX_WAIT ]; then
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] ERROR: Tailscaled failed to start within ${MAX_WAIT}s"
    kill $TAILSCALED_PID 2>/dev/null || true
    exit 1
  fi
  echo "[$(date +'%Y-%m-%d %H:%M:%S')] Waiting... ($WAIT_COUNT/$MAX_WAIT)"
  sleep 1
done

echo "[$(date +'%Y-%m-%d %H:%M:%S')] Tailscaled is ready!"
echo "[$(date +'%Y-%m-%d %H:%M:%S')] Running 'tailscale up' with routes: $TS_ROUTES"

if ! tailscale up --advertise-routes="$TS_ROUTES" --auth-key="$TS_AUTHKEY" $TS_EXTRA_FLAGS; then
  echo "[$(date +'%Y-%m-%d %H:%M:%S')] ERROR: tailscale up failed"
  exit 1
fi

echo "[$(date +'%Y-%m-%d %H:%M:%S')] Tailscale connection established!"
echo "[$(date +'%Y-%m-%d %H:%M:%S')] Setting /var/lib/tailscale permissions..."
chmod 704 /var/lib/tailscale

echo "[$(date +'%Y-%m-%d %H:%M:%S')] Starting OpenFortiVPN..."
echo "[$(date +'%Y-%m-%d %H:%M:%S')] Connecting to $VPN_HOST:$VPN_PORT as $VPN_USER"
exec openfortivpn "$VPN_HOST:$VPN_PORT" -u "$VPN_USER" --password="$VPN_PWD" \
  --trusted-cert="$VPN_CERT"
