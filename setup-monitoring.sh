#!/bin/bash

set -e

echo "Updating system..."
sudo apt update && sudo apt upgrade -y

echo "Installing base packages..."
sudo apt install -y wget curl unzip nginx mysql-server python3-pip

# ---------------------------
# Node Exporter
# ---------------------------
echo "Installing Node Exporter..."
cd /tmp
wget https://github.com/prometheus/node_exporter/releases/latest/download/node_exporter-1.8.1.linux-amd64.tar.gz
tar xvf node_exporter-*.tar.gz
sudo mv node_exporter-*/node_exporter /usr/local/bin/

sudo useradd -rs /bin/false node_exporter || true

sudo tee /etc/systemd/system/node_exporter.service > /dev/null <<EOF
[Unit]
Description=Node Exporter
After=network.target

[Service]
User=node_exporter
ExecStart=/usr/local/bin/node_exporter

[Install]
WantedBy=default.target
EOF

sudo systemctl daemon-reexec
sudo systemctl daemon-reload
sudo systemctl enable node_exporter
sudo systemctl start node_exporter

# ---------------------------
# Prometheus
# ---------------------------
echo "Installing Prometheus..."
cd /tmp
wget https://github.com/prometheus/prometheus/releases/latest/download/prometheus-2.54.1.linux-amd64.tar.gz
tar xvf prometheus-*.tar.gz
sudo mv prometheus-*/prometheus /usr/local/bin/
sudo mv prometheus-*/promtool /usr/local/bin/

sudo mkdir -p /etc/prometheus
sudo tee /etc/prometheus/prometheus.yml > /dev/null <<EOF
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: "node"
    static_configs:
      - targets: ["localhost:9100"]
EOF

sudo tee /etc/systemd/system/prometheus.service > /dev/null <<EOF
[Unit]
Description=Prometheus
After=network.target

[Service]
ExecStart=/usr/local/bin/prometheus \
  --config.file=/etc/prometheus/prometheus.yml

[Install]
WantedBy=default.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable prometheus
sudo systemctl start prometheus

# ---------------------------
# Alertmanager
# ---------------------------
echo "Installing Alertmanager..."
cd /tmp
wget https://github.com/prometheus/alertmanager/releases/latest/download/alertmanager-0.27.0.linux-amd64.tar.gz
tar xvf alertmanager-*.tar.gz
sudo mv alertmanager-*/alertmanager /usr/local/bin/

sudo mkdir -p /etc/alertmanager
sudo tee /etc/alertmanager/alertmanager.yml > /dev/null <<EOF
route:
  receiver: "webhook"

receivers:
  - name: "webhook"
    webhook_configs:
      - url: "http://localhost:5001/alert"
EOF

sudo tee /etc/systemd/system/alertmanager.service > /dev/null <<EOF
[Unit]
Description=Alertmanager
After=network.target

[Service]
ExecStart=/usr/local/bin/alertmanager \
  --config.file=/etc/alertmanager/alertmanager.yml

[Install]
WantedBy=default.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable alertmanager
sudo systemctl start alertmanager

# ---------------------------
# Grafana
# ---------------------------
echo "Installing Grafana..."
sudo apt install -y apt-transport-https software-properties-common
sudo mkdir -p /etc/apt/keyrings/
wget -q -O - https://packages.grafana.com/gpg.key | sudo gpg --dearmor -o /etc/apt/keyrings/grafana.gpg

echo "deb [signed-by=/etc/apt/keyrings/grafana.gpg] https://packages.grafana.com/oss/deb stable main" | sudo tee /etc/apt/sources.list.d/grafana.list

sudo apt update
sudo apt install -y grafana
sudo systemctl enable grafana-server
sudo systemctl start grafana-server

# ---------------------------
# MySQL Setup
# ---------------------------
echo "Configuring MySQL..."
sudo mysql -e "CREATE DATABASE incidents;"
sudo mysql -e "CREATE USER 'incident'@'localhost' IDENTIFIED BY 'incident123';"
sudo mysql -e "GRANT ALL PRIVILEGES ON incidents.* TO 'incident'@'localhost';"
sudo mysql -e "FLUSH PRIVILEGES;"

# ---------------------------
# Flask App
# ---------------------------
echo "Setting up Flask app..."
sudo mkdir -p /opt/flask-app
sudo tee /opt/flask-app/app.py > /dev/null <<EOF
from flask import Flask, request
import mysql.connector

app = Flask(__name__)

db = mysql.connector.connect(
    host="localhost",
    user="incident",
    password="incident123",
    database="incidents"
)

cursor = db.cursor()
cursor.execute("""
CREATE TABLE IF NOT EXISTS alerts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    message TEXT
)
""")

@app.route('/alert', methods=['POST'])
def alert():
    data = request.json
    message = str(data)
    cursor.execute("INSERT INTO alerts (message) VALUES (%s)", (message,))
    db.commit()
    return "Alert stored", 200

app.run(host="0.0.0.0", port=5001)
EOF

sudo pip3 install flask mysql-connector-python

# Run Flask app in background
sudo nohup python3 /opt/flask-app/app.py &

# ---------------------------
# NGINX
# ---------------------------
sudo systemctl enable nginx
sudo systemctl start nginx

echo "Setup complete!"
echo "Access:"
echo "Prometheus: http://EC2-IP:9090"
echo "Grafana: http://EC2-IP:3000 (admin/admin)"
echo "Node Exporter: http://EC2-IP:9100"
