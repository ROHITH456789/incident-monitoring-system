# Incident Monitoring System

A cloud-based incident monitoring system deployed on AWS EC2 with real-time metrics, dashboards, and alerting.

## Tech Stack
- Python (Flask)
- AWS EC2 (Ubuntu)
- Prometheus
- Grafana
- Node Exporter
- Alertmanager
- Systemd

## Features
- REST API for incident service
- System metrics monitoring
- Grafana dashboards
- Email alerts for high CPU/memory
- Auto-start service using systemd

## Deployment
1. Launch EC2 Ubuntu instance
2. Clone this repository
3. Create virtual environment
4. Install dependencies:
5. Run setup script:
## Access
- API: `http://<EC2-IP>:5001`
- Grafana: `http://<EC2-IP>:3000`

