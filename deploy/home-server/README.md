# SpiderPanda home-server deployment (Omarchy / Arch Linux)

This runs the three existing projects as static production builds. No Docker and no publicly exposed Vite development servers are used.

## Ports and public URLs

| App | Local listener | Public URL |
|---|---:|---|
| SpiderPanda portfolio | 127.0.0.1:5179 | https://spiderpanda.online |
| SpiderPanda Creative Lab | 127.0.0.1:5180 | https://ui.spiderpanda.online |
| PaperPanda PDF Studio | 127.0.0.1:5181 | https://pdf.spiderpanda.online |

The root domain already routes through the existing Cloudflare Tunnel omarchy-laptop (ID 4b102dc1-308f-48a6-8969-7e208f2fc741) to port 5179. The two product subdomains must be added as public hostnames in Cloudflare Zero Trust.

## 1. Prerequisites

Run as your normal server user. Node.js 20.19+ or 22.12+ is required; Node.js 22 is recommended.

    node --version
    npm --version
    git --version

## 2. Get the portfolio repository

If this repository is already at /storage/portfolio, update the clean checkout first. Otherwise, clone it:

    cd /storage/portfolio
    git status --short
    git pull --ff-only origin master

If your checkout has local changes, review and commit/stash them before pulling. Do not discard work. For a fresh install instead:

    sudo mkdir -p /storage/apps
    sudo chown "$(id -un):$(id -gn)" /storage/apps
    git clone --branch master https://github.com/Soumyaranjan12/spiderpanda-portfolio.git /storage/apps/spiderpanda-portfolio
    cd /storage/apps/spiderpanda-portfolio

Run the setup script as your normal user (it invokes sudo only for systemd files):

    chmod +x deploy/home-server/setup.sh
    ./deploy/home-server/setup.sh

If your portfolio checkout is at /storage/apps/spiderpanda-portfolio, the script detects that directory automatically. If running from /storage/portfolio, that existing checkout is used. Product repositories are placed at /storage/apps/spider-liquid and /storage/apps/paperpanda.

The script refuses to overwrite dirty Git checkouts or non-Git directories. Commit/stash local changes or move a conflicting directory aside before retrying.

## 3. Free port 5179 if the old dev server is still running

The current portfolio was previously served with Vite on port 5179. The production service cannot bind while that old process is listening. Inspect the process:

    sudo ss -ltnp 'sport = :5179'
    systemctl list-units --type=service | grep -Ei 'spiderpanda|vite|portfolio'

Stop the old portfolio dev process/service you identify, then rerun the setup script. Do not stop cloudflared.service; it is your public tunnel.

## 4. Add two Cloudflare Tunnel public hostnames

In Cloudflare Zero Trust, open Networks → Tunnels → omarchy-laptop → Public Hostnames (wording may vary). Keep the existing spiderpanda.online route targeting http://127.0.0.1:5179, then add:

- ui.spiderpanda.online → http://127.0.0.1:5180
- pdf.spiderpanda.online → http://127.0.0.1:5181

Use HTTP as the service protocol on localhost. Cloudflare handles HTTPS for visitors and creates/uses the relevant DNS records. Do not expose ports 5179–5181 directly on the router or firewall.

## 5. Verify

    systemctl --no-pager --full status spiderpanda-portfolio spiderpanda-ui paperpanda
    curl -I http://127.0.0.1:5179/
    curl -I http://127.0.0.1:5180/
    curl -I http://127.0.0.1:5181/

Open:
- https://spiderpanda.online
- https://ui.spiderpanda.online
- https://pdf.spiderpanda.online

Logs:

    sudo journalctl -u spiderpanda-portfolio -u spiderpanda-ui -u paperpanda -n 100 --no-pager

## 6. Updating later

Run the same deploy/home-server/setup.sh script again after pulling/committing changes. It fast-forwards clean checkouts, rebuilds all three apps, and restarts their services. It deliberately stops if local source files have uncommitted changes.

The original GitHub Pages URLs remain available as fallback/preview deployments:
- https://soumyaranjan12.github.io/spider-liquid/
- https://soumyaranjan12.github.io/paperpanda/

## Privacy note

PaperPanda processes supported PDF operations in the visitor's browser. The static host serves the app code; it does not receive the PDF bytes as part of the normal workflow.
