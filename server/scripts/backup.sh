#!/bin/sh
# D1 yedeği - yerel, GitHub yok. Üretim veritabanının tam SQL dökümü
# server/backups/ altına (git dışı). Elle: `npm run backup` (server/ içinde)
# ya da haftalık otomatik: launchd ajanı (aşağıdaki plist) - Mac açıkken
# Pazartesi 09:00'da çalışır.
#
# Kimlik: ~/.config/chessrun/backup.token varsa o API anahtarı kullanılır
# (Account API token, izin: D1 Edit). Dosya yoksa wrangler'ın kayıtlı oturumu
# kullanılır; o oturum başka bir Cloudflare hesabına geçerse yedek alınamaz.
# Hata olursa macOS bildirimi çıkar.
#
#   sh server/scripts/install-backup.sh   (şablonu bu kopyanın yoluyla kurar)
#   (kaldırmak: launchctl unload ~/Library/LaunchAgents/app.chessrun.backup.plist;
#   günlük: server/backups/backup.log)
#
# 12 dökümden eskisi silinir (~3 ay). lb_player / lb_profile / lb_recovery
# geri gelmeyen tablolar; D1 Time Travel Free planda yalnızca 7 gün.
set -eu
cd "$(dirname "$0")/.."

bildir() {
  kod=$?
  [ "$kod" -eq 0 ] && return
  osascript -e 'display notification "Yedek alınamadı. Günlük: server/backups/launchd.err.log" with title "ChessRun yedeği"' >/dev/null 2>&1 || true
}
trap bildir EXIT

token_file="$HOME/.config/chessrun/backup.token"
if [ -s "$token_file" ]; then
  CLOUDFLARE_API_TOKEN=$(tr -d '[:space:]' < "$token_file")
  CLOUDFLARE_ACCOUNT_ID=5d63035f1fd323c4700aa493c33698c9
  export CLOUDFLARE_API_TOKEN CLOUDFLARE_ACCOUNT_ID
fi

mkdir -p backups
stamp=$(date +%Y%m%d-%H%M)
npx wrangler d1 export chessrun --remote --output "backups/chessrun-$stamp.sql"
ls -t backups/chessrun-*.sql | tail -n +13 | xargs -I{} rm -f {}
echo "$(date '+%Y-%m-%d %H:%M') yedek: backups/chessrun-$stamp.sql ($(wc -c < "backups/chessrun-$stamp.sql") bayt)" >> backups/backup.log
