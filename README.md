# forticlient-tailscaled

A Docker container that combines OpenFortiVPN and Tailscale to create a secure VPN gateway. This allows you to connect to a FortiClient VPN and share that connection with your Tailscale network.

## Features

- 🔒 Connect to FortiClient VPN servers using OpenFortiVPN
- 🌐 Share VPN connection across your Tailscale network
- 🐳 Easy deployment with Docker Compose
- 🔄 Persistent Tailscale state across container restarts
- 📡 Optional exit node advertising
- 🛣️ Custom route advertisement

## Prerequisites

- Docker and Docker Compose installed
- A Tailscale account and auth key ([Get one here](https://login.tailscale.com/admin/settings/keys))
- FortiClient VPN credentials (host, username, password)
- Optional: VPN server certificate SHA256 fingerprint (if required by your VPN server)

## Quick Start

### Option 1: Using Pre-built Docker Image (Recommended)

The easiest way to get started is using our pre-built image from Docker Hub.

#### Using Docker Compose

1. **Create a `docker-compose.yml` file:**

   ```yaml
   name: forticlient-tailscaled
   services:
     forti-vpn:
       image: coriscodev/forticlient-tailscaled:latest
       container_name: forti-vpn
       hostname: forti-vpn
       environment:
         - VPN_HOST=vpn.company.com
         - VPN_PORT=443
         - VPN_USER=user.name
         - VPN_PWD=SuperStrongPassword
         - VPN_CERT= # optional, add your server certificate's sha256 fingerprint if needed
         - TS_ROUTES=10.10.10.10/32 # change to your needs
         - TS_AUTHKEY=tskey-auth-supersecretkeyfromtailscale
         - TS_EXTRA_FLAGS=--advertise-exit-node --reset
       volumes:
         - ./tailscale/state:/var/lib/tailscale
       cap_add:
         - NET_ADMIN
       devices:
         - /dev/ppp
   ```

2. **Edit the environment variables with your credentials**

3. **Run the container:**

   ```bash
   docker-compose up -d
   ```

4. **Check logs:**

   ```bash
   docker-compose logs -f
   ```

#### Using Docker Run

Alternatively, you can run the container directly with `docker run`:

```bash
docker run -d \
  --name forti-vpn \
  --hostname forti-vpn \
  --cap-add=NET_ADMIN \
  --device=/dev/ppp \
  -e VPN_HOST=vpn.company.com \
  -e VPN_PORT=443 \
  -e VPN_USER=user.name \
  -e VPN_PWD=SuperStrongPassword \
  -e VPN_CERT= \
  -e TS_ROUTES=10.10.10.10/32 \
  -e TS_AUTHKEY=tskey-auth-supersecretkeyfromtailscale \
  -e TS_EXTRA_FLAGS="--advertise-exit-node --reset" \
  -v ./tailscale/state:/var/lib/tailscale \
  coriscodev/forticlient-tailscaled:latest
```

### Option 2: Building from Source

If you want to customize the image or build it yourself:

1. **Clone the repository:**

   ```bash
   git clone https://github.com/G-SLabs/forticlient-tailscaled.git
   cd forticlient-tailscaled
   ```

2. **Copy the example configuration:**

   ```bash
   cp docker-compose.example.yml docker-compose.yml
   ```

3. **Edit `docker-compose.yml` with your credentials:**
   - `VPN_HOST`: Your FortiClient VPN server address
   - `VPN_PORT`: VPN server port (usually 443)
   - `VPN_USER`: Your VPN username
   - `VPN_PWD`: Your VPN password
   - `VPN_CERT`: (Optional) Server certificate SHA256 fingerprint
   - `TS_ROUTES`: Routes to advertise to your Tailscale network (e.g., `10.10.10.0/24`)
   - `TS_AUTHKEY`: Your Tailscale auth key
   - `TS_EXTRA_FLAGS`: Additional Tailscale flags (optional)

4. **Build and run:**

   ```bash
   docker-compose up -d
   ```

5. **Check logs:**

   ```bash
   docker-compose logs -f
   ```

## Configuration

### Environment Variables

| Variable | Required | Description | Example |
|----------|----------|-------------|---------|
| `VPN_HOST` | Yes | FortiClient VPN server address | `vpn.company.com` |
| `VPN_PORT` | Yes | VPN server port | `443` |
| `VPN_USER` | Yes | VPN username | `user.name` |
| `VPN_PWD` | Yes | VPN password | `SuperStrongPassword` |
| `VPN_CERT` | No | Server certificate SHA256 fingerprint | `abc123...` |
| `TS_ROUTES` | No | Routes to advertise via Tailscale | `10.10.10.0/24,192.168.1.0/24` |
| `TS_AUTHKEY` | Yes | Tailscale authentication key | `tskey-auth-...` |
| `TS_EXTRA_FLAGS` | No | Additional Tailscale flags | `--advertise-exit-node --reset` |

### Finding Your VPN Certificate Fingerprint

If your VPN server requires certificate validation, you may need to provide the certificate fingerprint. You can find this by:

1. Attempting to connect without the `VPN_CERT` variable
2. Check the logs for an error message containing the certificate fingerprint
3. Add the fingerprint to the `VPN_CERT` variable

## Usage Examples

### Advertise Specific Routes

To share specific network ranges through Tailscale:

```yaml
environment:
  - TS_ROUTES=10.0.0.0/8,172.16.0.0/16
```

### Use as Exit Node

To allow Tailscale clients to route all traffic through this VPN:

```yaml
environment:
  - TS_EXTRA_FLAGS=--advertise-exit-node --reset
```

### Combine Both

```yaml
environment:
  - TS_ROUTES=10.10.10.0/24
  - TS_EXTRA_FLAGS=--advertise-exit-node --reset
```

## Troubleshooting

### Container exits immediately

- Check logs: `docker-compose logs`
- Verify all required environment variables are set
- Ensure VPN credentials are correct

### Certificate errors

- Add the `VPN_CERT` variable with your server's certificate fingerprint
- The fingerprint should be displayed in the error message

### Tailscale connection issues

- Verify your `TS_AUTHKEY` is valid and not expired
- Check that the auth key has appropriate permissions
- Ensure the `/var/lib/tailscale` volume is properly mounted

### Routes not appearing in Tailscale

- Make sure you've approved the advertised routes in the [Tailscale admin console](https://login.tailscale.com/admin/machines)
- Check that `TS_ROUTES` is properly formatted (comma-separated CIDR notation)

## How It Works

1. The container starts `tailscaled` in userspace networking mode
2. Tailscale connects to your tailnet using the provided auth key
3. Routes are advertised to your Tailscale network
4. OpenFortiVPN establishes a connection to your FortiClient VPN server
5. Traffic from your Tailscale network can now access resources through the VPN

## Security Considerations

- Store credentials securely (consider using Docker secrets or environment files)
- Limit Tailscale auth key permissions to only what's needed
- Regularly rotate VPN passwords and Tailscale auth keys
- Review and approve advertised routes in the Tailscale admin console

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is provided as-is without warranty. Use at your own risk.

## Acknowledgments

- [OpenFortiVPN](https://github.com/adrienverge/openfortivpn) - OpenFortiVPN client
- [Tailscale](https://tailscale.com/) - Zero config VPN

## Support

For issues and questions:

- Open an issue on [GitHub](https://github.com/G-SLabs/forticlient-tailscaled/issues)
- Check existing issues for similar problems
