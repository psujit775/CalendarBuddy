#!/bin/bash
#
# Script: run_calendarbuddy.sh
# Description: Runs calendarbuddy.py and posts JSON data to n8n webhook.
# Author: Sujit Patel
#

# Variables
PYTHON_CMD="/usr/bin/python3"
SCRIPT_PATH="/usr/local/bin/calendarbuddy.py"
LOG_FILE="/tmp/calendarbuddy.log"
WEBHOOK_URL="https://n8n.onlineftp.in/webhook/b39f7f44-67de-4dc8-a224-1cfd4b0dfb0f"
AUTH="admin:Arch775"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting CalendarBuddy..." >>"$LOG_FILE"

# 1️⃣ Run the calendarbuddy script and log output
if $PYTHON_CMD "$SCRIPT_PATH" >>"$LOG_FILE" 2>&1; then
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] calendarbuddy.py executed successfully." >>"$LOG_FILE"
else
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERROR: calendarbuddy.py execution failed." >>"$LOG_FILE"
  exit 1
fi

# 2️⃣ Fetch JSON output and send to n8n webhook
JSON_OUTPUT=$("$SCRIPT_PATH" --view --format json 2>>"$LOG_FILE")

if [ -z "$JSON_OUTPUT" ]; then
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERROR: No JSON output generated." >>"$LOG_FILE"
  exit 1
fi

echo "$JSON_OUTPUT" | http -a "$AUTH" post "$WEBHOOK_URL" >>"$LOG_FILE" 2>&1

if [ $? -eq 0 ]; then
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] JSON data successfully posted to webhook." >>"$LOG_FILE"
else
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERROR: Failed to post JSON to webhook." >>"$LOG_FILE"
  exit 1
fi

echo "[$(date '+%Y-%m-%d %H:%M:%S')] CalendarBuddy completed." >>"$LOG_FILE"
