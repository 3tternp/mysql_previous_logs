# ==========================================
# MySQL Previous Log Export Script (PowerShell)
# Exports existing logs only
# ==========================================

$MYSQL_USER = "root"
$MYSQL_PASS = "YourPassword"
$MYSQL_HOST = "127.0.0.1"
$MYSQL_PORT = "3306"

$OUTDIR = ".\mysql_previous_logs_export"
New-Item -ItemType Directory -Path $OUTDIR -Force | Out-Null

Write-Host "[*] Collecting MySQL log configuration..."
cmd /c "mysql -u$MYSQL_USER -p$MYSQL_PASS -h$MYSQL_HOST -P$MYSQL_PORT -N -e \"SHOW VARIABLES LIKE 'general_log'; SHOW VARIABLES LIKE 'general_log_file'; SHOW VARIABLES LIKE 'log_output'; SHOW VARIABLES LIKE 'log_bin'; SHOW BINARY LOGS;\"" | Out-File "$OUTDIR\mysql_log_status.txt"

Write-Host "[*] Exporting previous general_log table entries..."
cmd /c "mysql -u$MYSQL_USER -p$MYSQL_PASS -h$MYSQL_HOST -P$MYSQL_PORT -N -e \"SELECT event_time, user_host, thread_id, server_id, command_type, REPLACE(REPLACE(argument, '\n', ' '), '\r', ' ') AS argument FROM mysql.general_log ORDER BY event_time DESC;\"" | Out-File "$OUTDIR\general_log_table.tsv"

Write-Host "[*] Exporting previous query history..."
cmd /c "mysql -u$MYSQL_USER -p$MYSQL_PASS -h$MYSQL_HOST -P$MYSQL_PORT -N -e \"SELECT event_time, user_host, thread_id, REPLACE(REPLACE(argument, '\n', ' '), '\r', ' ') AS executed_sql FROM mysql.general_log WHERE command_type='Query' ORDER BY event_time DESC;\"" | Out-File "$OUTDIR\query_history.tsv"

Write-Host "[*] Exporting previous connection history..."
cmd /c "mysql -u$MYSQL_USER -p$MYSQL_PASS -h$MYSQL_HOST -P$MYSQL_PORT -N -e \"SELECT event_time, user_host, command_type, REPLACE(REPLACE(argument, '\n', ' '), '\r', ' ') AS details FROM mysql.general_log WHERE command_type IN ('Connect','Quit') ORDER BY event_time DESC;\"" | Out-File "$OUTDIR\connection_history.tsv"

Write-Host "[+] Export completed. Output folder: $OUTDIR"
