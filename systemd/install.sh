#!/bin/bash
set -e

APP_DIR=/home/pi/cat-edge
cd $APP_DIR

python3 -m venv venv
source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

sudo cp systemd/cat-edge.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable cat-edge
sudo systemctl start cat-edge
