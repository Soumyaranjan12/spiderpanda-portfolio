#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "$BASH_SOURCE")" && pwd)"
PORTFOLIO_DIR="$(printenv PORTFOLIO_DIR || (cd -- "$SCRIPT_DIR/../.." && pwd))"
UI_DIR="$(printenv UI_DIR || echo /storage/apps/spider-liquid)"
PDF_DIR="$(printenv PDF_DIR || echo /storage/apps/paperpanda)"
RUNTIME_DIR="/storage/apps/spiderpanda-runtime"
SERVER_SOURCE="$SCRIPT_DIR/serve-static.mjs"
NODE_BIN="$(command -v node || true)"
NPM_BIN="$(command -v npm || true)"
if [[ -z "$NODE_BIN" || -z "$NPM_BIN" ]]; then
  echo "Node.js 20.19+ or 22.12+ and npm are required (Node.js 22 recommended)." >&2; exit 1
fi
[[ -f "$PORTFOLIO_DIR/package.json" ]] || { echo "Portfolio package.json not found at $PORTFOLIO_DIR" >&2; exit 1; }
[[ -f "$SERVER_SOURCE" ]] || { echo "Static server source not found: $SERVER_SOURCE" >&2; exit 1; }

clone_or_update() {
  local repo="$1" branch="$2" dir="$3"
  mkdir -p "$(dirname "$dir")"
  if [[ -d "$dir/.git" ]]; then
    local remote
    remote="$(git -C "$dir" remote get-url origin)"
    if [[ "$remote" != *"$repo"* ]]; then echo "Wrong origin in $dir: $remote" >&2; exit 1; fi
    if [[ -n "$(git -C "$dir" status --porcelain)" ]]; then
      echo "Refusing to overwrite local changes in $dir. Commit/stash them, then rerun." >&2; exit 1
    fi
    git -C "$dir" fetch origin "$branch"
    git -C "$dir" pull --ff-only origin "$branch"
  elif [[ -e "$dir" ]]; then
    echo "$dir exists but is not a Git repository; move it aside or set UI_DIR/PDF_DIR." >&2; exit 1
  else
    git clone --branch "$branch" "https://github.com/$repo.git" "$dir"
  fi
}
echo "==> Syncing product repositories"
clone_or_update "Soumyaranjan12/spider-liquid" "main" "$UI_DIR"
clone_or_update "Soumyaranjan12/paperpanda" "main" "$PDF_DIR"

echo "==> Installing dependencies and building portfolio"
if [[ -f "$PORTFOLIO_DIR/package-lock.json" ]]; then (cd "$PORTFOLIO_DIR" && npm ci)
else (cd "$PORTFOLIO_DIR" && npm install); fi
(cd "$PORTFOLIO_DIR" && npm run check && env -u BASE_PATH npm run build)
echo "==> Building SpiderPanda Creative Lab"
(cd "$UI_DIR" && npm install --package-lock=false && npm run build)
echo "==> Building PaperPanda"
(cd "$PDF_DIR" && npm install --package-lock=false && npm run build)

for entry in "$PORTFOLIO_DIR/build/index.html" "$UI_DIR/dist/index.html" "$PDF_DIR/dist/index.html"; do
  [[ -f "$entry" ]] || { echo "Expected build output missing: $entry" >&2; exit 1; }
done

echo "==> Installing shared static server under $RUNTIME_DIR"
sudo install -d -m 0755 "$RUNTIME_DIR"
sudo install -m 0644 "$SERVER_SOURCE" "$RUNTIME_DIR/serve-static.mjs"
install_unit() {
  local name="$1" description="$2" dir="$3" output="$4" port="$5"
  local tmp
  tmp="$(mktemp)"
  cat > "$tmp" <<UNIT
[Unit]
Description=$description
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=$(id -un)
Group=$(id -gn)
WorkingDirectory=$dir
ExecStart=$NODE_BIN $RUNTIME_DIR/serve-static.mjs $output $port
Restart=on-failure
RestartSec=3
Environment=NODE_ENV=production
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=full
ProtectHome=read-only

[Install]
WantedBy=multi-user.target
UNIT
  sudo install -m 0644 "$tmp" "/etc/systemd/system/$name.service"
  rm -f "$tmp"
}
install_unit "spiderpanda-portfolio" "SpiderPanda portfolio static site" "$PORTFOLIO_DIR" "$PORTFOLIO_DIR/build" 5179
install_unit "spiderpanda-ui" "SpiderPanda Creative Lab static site" "$UI_DIR" "$UI_DIR/dist" 5180
install_unit "paperpanda" "PaperPanda PDF Studio static site" "$PDF_DIR" "$PDF_DIR/dist" 5181

echo "==> Checking for existing listeners before restarting services"
for port in 5179 5180 5181; do
  if command -v ss >/dev/null 2>&1 && ss -ltn "sport = :$port" | grep -q LISTEN; then
    echo "Port $port is already listening. Inspect with: sudo ss -ltnp sport = :$port" >&2
    echo "Stop the old app process/service on that port (do not stop cloudflared.service), then rerun." >&2
    exit 2
  fi
done
sudo systemctl daemon-reload
sudo systemctl enable --now spiderpanda-portfolio.service spiderpanda-ui.service paperpanda.service

echo "==> Local health checks"
for port in 5179 5180 5181; do
  if curl --fail --silent --show-error "http://127.0.0.1:$port/" -o /dev/null; then echo "OK http://127.0.0.1:$port/"
  else echo "Check failed on $port. Inspect journalctl for the three services." >&2; exit 1; fi
done
echo
echo "Add these Cloudflare Tunnel public hostnames (existing root route remains unchanged):"
echo "  spiderpanda.online     -> http://127.0.0.1:5179"
echo "  ui.spiderpanda.online  -> http://127.0.0.1:5180"
echo "  pdf.spiderpanda.online -> http://127.0.0.1:5181"
