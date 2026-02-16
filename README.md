# Incident Monitoring System (AWS + Prometheus + Grafana)

A cloud-based incident monitoring system deployed on AWS EC2 with real-time metrics, dashboards, and automated alerting.

## Architecture
User → EC2 (Ubuntu)
- Flask Incident API (port 5001)
- Prometheus (metrics collection)
- Node Exporter (system metrics)
- Alertmanager (email alerts)
- Grafana (dashboard on port 3000)

## Tech Stack
- Python (Flask)
- AWS EC2 (Ubuntu)
- Prometheus
- Grafana
- Node Exporter
- Alertmanager
- Systemd (service management)

## Features
- REST API for incident service
- Real-time system metrics monitoring
- Grafana dashboards for visualization
- Email alerts for high CPU and memory usage
- Automatic service startup using systemd
- Stable public access using Elastic IP

## Deployment Steps
1. Launch an Ubuntu EC2 instance.
2. Clone the repository:

3. Create virtual environment:4. Install dependencies:
4. Install dependencies:
5. Run monitoring setup:

## Access
- API: `http://<EC2-IP>:5001`
- Grafana: `http://<EC2-IP>:3000`

## Author
Rohith
