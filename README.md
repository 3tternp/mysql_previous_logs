# MySQL Previous Logs Export

This repository contains scripts to export **existing MySQL logs** that were already recorded by the database server.

## Important limitation

These scripts can only export logs that already exist in one of the following places:

- `mysql.general_log` table
- general log file
- binary logs
- audit logs already configured on the server

If logging was **not enabled before**, MySQL cannot reconstruct full historical command activity.

## Included files

- `export_previous_mysql_logs.sh` — Bash script for Linux
- `export_previous_mysql_logs.ps1` — PowerShell script for Windows
- `export_previous_mysql_logs.py` — Python script using `mysql-connector-python`
- `README.md`
- `.gitignore`

## What the scripts export

Depending on what exists on the MySQL server, the scripts export:

- server log configuration
- contents of `mysql.general_log`
- query history from `mysql.general_log`
- connection history from `mysql.general_log`
- binary log list
- current binary log events where accessible

## Output files

The scripts generate an output folder named:

```text
mysql_previous_logs_export
```

Typical exported files:

- `mysql_log_status.txt` or `mysql_log_status.tsv`
- `general_log_table.tsv`
- `query_history.tsv`
- `connection_history.tsv`
- `general_log_file_export.log` if accessible
- `binary_logs_list.tsv`
- `current_binlog_events.sql` if accessible
- `export_warnings.txt` when applicable

## Requirements

### Bash
- MySQL client installed
- `mysqlbinlog` installed for binary log export
- OS-level read permission to the general log file if file-based logging is used

### PowerShell
- MySQL client available in PATH

### Python
- Python 3.x
- `mysql-connector-python`

Install Python dependency:

```bash
pip install mysql-connector-python
```

## Configuration

Update the connection values in each script:

```text
MYSQL_USER
MYSQL_PASS
MYSQL_HOST
MYSQL_PORT
```

## Usage

### Linux / Bash

```bash
chmod +x export_previous_mysql_logs.sh
./export_previous_mysql_logs.sh
```

### Windows / PowerShell

```powershell
.\export_previous_mysql_logs.ps1
```

### Python

```bash
python export_previous_mysql_logs.py
```

## Notes

- These scripts do **not** recover deleted or never-recorded logs.
- `mysql.general_log` may not contain old data if it was rotated, truncated, or disabled.
- Binary logs primarily support replication and recovery; they are not a full audit trail for every user action.
- For long-term auditing, use an audit plugin and forward logs to a SIEM.

## Suggested next step

For compliance-grade tracking, pair this with:

- MySQL Enterprise Audit or equivalent
- secure log retention
- centralized monitoring / SIEM ingestion
