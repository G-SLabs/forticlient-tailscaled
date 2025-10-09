#TODO Use a specific tag for stability
FROM debian:stable-slim 
ENV DEBIAN_FRONTEND=noninteractive
#TODO Use a specific openfortivpn version for stability
RUN apt update && apt install -y --no-install-recommends openfortivpn ppp ca-certificates iproute2 inetutils-ping curl && rm -rf /var/lib/apt/lists/*
#TODO Use a specific version for stability
RUN curl -fsSL https://tailscale.com/install.sh | sh

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
