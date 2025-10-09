# CrowdSec Firewall Bouncer for ARM

[![Build Status](https://github.com/frigori/cs-firewall-bouncer-armv7/actions/workflows/build-and-publish.yml/badge.svg)](https://github.com/frigori/cs-firewall-bouncer-armv7/actions)
[![Platforms](https://img.shields.io/badge/platform-linux%2Farm%2Fv7%20%7C%20linux%2Farm64%20%7C%20linux%2Famd64-blue)](https://github.com/frigori/cs-firewall-bouncer-armv7)
[![GitHub release](https://img.shields.io/github/v/release/frigori/cs-firewall-bouncer-armv7)](https://github.com/frigori/cs-firewall-bouncer-armv7/releases)
[![GHCR](https://img.shields.io/badge/ghcr.io-available-brightgreen)](https://github.com/frigori/cs-firewall-bouncer-armv7/pkgs/container/cs-firewall-bouncer-armv7)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

Docker image of [CrowdSec firewall bouncer](https://github.com/crowdsecurity/cs-firewall-bouncer) with multi-architecture support, specifically built for ARM devices like Raspberry Pi.

## 🎯 Features

- ✅ **Native ARM support**: ARMv7, ARM64, and AMD64
- ✅ **Automatic iptables/ip6tables integration**
- ✅ **UFW compatible**: Works alongside existing UFW rules
- ✅ **Docker-ready**: Protects Docker containers via DOCKER-USER chain
- ✅ **Lightweight**: Based on Alpine Linux (~30MB)
- ✅ **Multi-stage build**: Optimized for size and security

## 🚀 Quick Start

### Prerequisites

- Docker and Docker Compose installed
- CrowdSec running (containerized or host-installed)
- CrowdSec API accessible on `http://127.0.0.1:8080`

### Step 1: Generate API Key
```
docker exec crowdsec cscli bouncers add firewall-bouncer
```

Save the generated API key.

### Step 2: Create Configuration
```
mkdir -p config
nano config/crowdsec-firewall-bouncer.yaml
```
```
mode: iptables
api_url: ${API_URL} # cs default: http://127.0.0.1:8080
api_key: ${API_KEY} # YOUR_API_KEY_HERE
disable_ipv6: false
deny_action: DROP
deny_log: true
iptables_chains:
  - INPUT
  - DOCKER-USER
```

### Step 3: Deploy with Docker Compose
```
docker compose up -d
```

### Step 4: Verify
```
# Check bouncer is registered
docker exec crowdsec cscli bouncers list

# View iptables rules
sudo iptables -L CROWDSEC_CHAIN -n -v

# Check logs
docker logs -f crowdsec-firewall-bouncer
```

## 📦 Architecture Support

- `linux/arm/v7` - Raspberry Pi 2/3/4 (32-bit)
- `linux/arm64` - Raspberry Pi 3/4 (64-bit)
- `linux/amd64` - x86_64 systems

## 🔧 Configuration Options

| Option | Description | Default |
|--------|-------------|---------|
| `mode` | Firewall backend (iptables/nftables) | `iptables` |
| `api_url` | CrowdSec Local API URL | `http://127.0.0.1:8080` |
| `api_key` | Bouncer API key | *Required* |
| `deny_action` | Action for banned IPs (DROP/REJECT) | `DROP` |
| `deny_log` | Log dropped packets | `true` |
| `iptables_chains` | Chains to insert rules | `[INPUT, DOCKER-USER]` |
| `update_frequency` | API polling interval | `10s` |

Full configuration reference: [CrowdSec Firewall Bouncer Docs](https://docs.crowdsec.net/u/bouncers/firewall/)

## 🐳 Docker Compose Example

See [docker-compose.example.yml](docker-compose.example.yml) for a complete setup.

## 🛡️ Security Considerations

- The container requires `NET_ADMIN` and `NET_RAW` capabilities to manage iptables
- Uses `network_mode: host` to access host's network stack
- Runs with `no-new-privileges` security option
- Based on Alpine Linux for minimal attack surface

## 🔍 Troubleshooting

### Bouncer shows "Last API pull" empty

Check that:
1. CrowdSec API port is exposed: `127.0.0.1:8080:8080`
2. API key is correct
3. Container logs for errors: `docker logs crowdsec-firewall-bouncer`

### IPs not being blocked

Verify:
1. CROWDSEC_CHAIN exists: `sudo iptables -L CROWDSEC_CHAIN`
2. Decisions exist: `docker exec crowdsec cscli decisions list`
3. DOCKER-USER chain is included in config (for Docker containers)

### UFW conflicts

No conflicts expected. CrowdSec rules run before UFW rules. Both work together.

## 🙏 Credits

- Based on [crowdsecurity/cs-firewall-bouncer](https://github.com/crowdsecurity/cs-firewall-bouncer)
- Built for the Raspberry Pi and ARM community

## 📝 License

MIT License - see [LICENSE](LICENSE) file for details

## 🤝 Contributing

Contributions welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## ⭐ Support

If this project helped you, please give it a ⭐️!

---

**Note**: This is an unofficial build. For official CrowdSec components, visit [crowdsec.net](https://www.crowdsec.net/)
