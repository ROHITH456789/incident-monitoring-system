from flask import Flask, request, jsonify
import mysql.connector
from datetime import datetime
app = Flask(__name__)

# MySQL connection
db = mysql.connector.connect(
    host="localhost",
    user="monitor",
    password="monitor123",
    database="monitoring"
)

@app.route("/", methods=["GET"])
def home():
    return "Incident API is running"

@app.route("/alert", methods=["POST"])
def alert():
    data = request.json
    alerts = data.get("alerts", [])

    conn = db
    cursor = conn.cursor()

    for alert in alerts:
        name = alert["labels"].get("alertname", "unknown")
        severity = alert["labels"].get("severity", "unknown")
        description = alert["annotations"].get("description", "")

        cursor.execute(
            "INSERT INTO incidents (name, severity, description, created_at) VALUES (%s, %s, %s, %s)",
            (name, severity, description, datetime.now())
        )

    conn.commit()
    return jsonify({"status": "incident created"})

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5001)
