#!/bin/bash
set -euo pipefail

# このスクリプトの親ディレクトリ (= リポのルート) を求める
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUN_AS="${SUDO_USER:-$(whoami)}"

echo "APP_DIR=${APP_DIR}"
echo "RUN_AS=${RUN_AS}"

# venv作成＆依存インストール
if [ ! -d "${APP_DIR}/venv" ]; then
  python3 -m venv "${APP_DIR}/venv"
fi
source "${APP_DIR}/venv/bin/activate"
pip install --upgrade pip
pip install -r "${APP_DIR}/requirements.txt"

# .env が無ければサンプルから作成（初回用）
if [ ! -f "${APP_DIR}/.env" ] && [ -f "${APP_DIR}/.env.example" ]; then
  cp "${APP_DIR}/.env.example" "${APP_DIR}/.env"
  echo "INFO: ${APP_DIR}/.env を作りました。API_KEYやURLを後で編集して。"
fi

# systemd ユニットをテンプレートから生成
UNIT_TMP="$(mktemp)"
sed -e "s|__APP_DIR__|${APP_DIR}|g" \
    -e "s|__USER__|${RUN_AS}|g" \
    "${APP_DIR}/systemd/cat-edge.service.tpl" > "${UNIT_TMP}"

sudo mv "${UNIT_TMP}" /etc/systemd/system/cat-edge.service
sudo chown root:root /etc/systemd/system/cat-edge.service
sudo systemctl daemon-reload
sudo systemctl enable cat-edge
sudo systemctl restart cat-edge

echo "OK: systemd service 'cat-edge' を起動しました。"
echo "  - 状態: sudo systemctl status cat-edge"
echo "  - ログ: sudo journalctl -u cat-edge -f"
