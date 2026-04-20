#!/bin/bash

# ==========================================
# MySQL Previous Log Export Script
# Exports existing logs only
# ==========================================

MYSQL_USER="root"
MYSQL_PASS="YourPassword"
MYSQL_HOST="127.0.0.1"
MYSQL_PORT="3306"

OUTDIR="./mysql_previous_logs_export"
mkdir -p "$OUTDIR"

echo "[*] Collecting MySQL log configuration..."

mysql -u"$MYSQL_USER" -p"$MYSQL_PASS" -h"$MYSQL_HOST" -P"$MYSQL_PORT" -N -e "
SHOW VARIABLES LIKE 'general_log';
SHOW VARIABLES LIKE 'general_log_file';
SHOW VARIABLES LIKE 'log_output';
SHOW VARIABLES LIKE 'log_bin';
SHOW BINARY LOGS;
" > "$OUTDIR/mysql_log_status.txt" 2>/dev/null

echo "[*] Exporting previous general_log table entries (if available)..."

mysql -u"$MYSQL_USER" -p"$MYSQL_PASS" -h"$MYSQL_HOST" -P"$MYSQL_PORT" -N -e "
SELECT
    event_time,
    user_host,
    thread_id,
    server_id,
    command_type,
    REPLACE(REPLACE(argument, '\n', ' '), '\r', ' ') AS argument
FROM mysql.general_log
ORDER BY event_time DESC;
" > "$OUTDIR/general_log_table.tsv" 2>/dev/null

echo "[*] Exporting previous query-only logs..."
mysql -u"$MYSQL_USER" -p"$MYSQL_PASS" -h"$MYSQL_HOST" -P"$MYSQL_PORT" -N -e "
SELECT
    event_time,
    user_host,
    thread_id,
    REPLACE(REPLACE(argument, '\n', ' '), '\r', ' ') AS executed_sql
FROM mysql.general_log
WHERE command_type='Query'
ORDER BY event_time DESC;
" > "$OUTDIR/query_history.tsv" 2>/dev/null

echo "[*] Exporting previous connection logs..."
mysql -u"$MYSQL_USER" -p"$MYSQL_PASS" -h"$MYSQL_HOST" -P"$MYSQL_PORT" -N -e "
SELECT
    event_time,
    user_host,
    command_type,
    REPLACE(REPLACE(argument, '\n', ' '), '\r', ' ') AS details
FROM mysql.general_log
WHERE command_type IN ('Connect','Quit')
ORDER BY event_time DESC;
" > "$OUTDIR/connection_history.tsv" 2>/dev/null

echo "[*] Getting general log file path..."
GENERAL_LOG_FILE=$(mysql -u"$MYSQL_USER" -p"$MYSQL_PASS" -h"$MYSQL_HOST" -P"$MYSQL_PORT" -N -s -e "
SHOW VARIABLES LIKE 'general_log_file';
" 2>/dev/null | awk '{print $2}')

if [ -n "$GENERAL_LOG_FILE" ] && [ -f "$GENERAL_LOG_FILE" ]; then
    echo "[*] Copying existing general log file..."
    cp "$GENERAL_LOG_FILE" "$OUTDIR/general_log_file_export.log" 2>/dev/null
else
    echo "[!] General log file not found or not accessible." | tee -a "$OUTDIR/export_warnings.txt"
fi

echo "[*] Exporting binary log list..."
mysql -u"$MYSQL_USER" -p"$MYSQL_PASS" -h"$MYSQL_HOST" -P"$MYSQL_PORT" -N -e "
SHOW BINARY LOGS;
" > "$OUTDIR/binary_logs_list.tsv" 2>/dev/null

echo "[*] Attempting to export binary log events from current binary log..."
CURRENT_BINLOG=$(mysql -u"$MYSQL_USER" -p"$MYSQL_PASS" -h"$MYSQL_HOST" -P"$MYSQL_PORT" -N -s -e "
SHOW BINARY LOGS;
" 2>/dev/null | tail -n 1 | awk '{print $1}')

if [ -n "$CURRENT_BINLOG" ]; then
    mysqlbinlog "$CURRENT_BINLOG" > "$OUTDIR/current_binlog_events.sql" 2>/dev/null || \
    echo "[!] Could not export binary log events. Check mysqlbinlog access." | tee -a "$OUTDIR/export_warnings.txt"
else
    echo "[!] No binary log found." | tee -a "$OUTDIR/export_warnings.txt"
fi

echo "[+] Export completed. Output folder: $OUTDIR"
echo "    - mysql_log_status.txt"
echo "    - general_log_table.tsv"
echo "    - query_history.tsv"
echo "    - connection_history.tsv"
echo "    - general_log_file_export.log (if accessible)"
echo "    - binary_logs_list.tsv"
echo "    - current_binlog_events.sql (if accessible)"
