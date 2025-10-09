#!/bin/sh
set -e
echo "Waiting for tailscaled to start..."
# Start tailscaled, throws its log to /dev/null
tailscaled --tun=userspace-networking > /dev/null 2>&1 &
echo "Tailscaled started. (maybe)"
tailscale up --advertise-routes="$TS_ROUTES" --auth-key="$TS_AUTHKEY" $TS_EXTRA_FLAGS
# Make sure the /var/lib/tailscale directory is readable to volume it on the docker compose so that it persists
chmod 704 /var/lib/tailscale
exec openfortivpn "$VPN_HOST:$VPN_PORT" -u "$VPN_USER" --password="$VPN_PWD" \
  --trusted-cert="$VPN_CERT"
