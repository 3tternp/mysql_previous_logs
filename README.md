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
- Linux or macOS shell
- MySQL client installed
- `mysqlbinlog` installed for binary log export
- OS-level read permission to the general log file if file-based logging is used

### PowerShell
- Windows PowerShell or PowerShell 7
- MySQL client available in `PATH`

### Python
- Python 3.x
- `mysql-connector-python`

Install Python dependency:

```bash
pip install mysql-connector-python
```

## MySQL permissions required

The account used in these scripts should have enough rights to read log metadata and the `mysql.general_log` table. In many environments this means using an administrative account.

At minimum, the account typically needs permission to:

- connect to MySQL
- query `mysql.general_log`
- run `SHOW VARIABLES`
- run `SHOW BINARY LOGS`

You may also need OS-level permission to copy the file-based general log.

## Configuration

Before running any script, update the connection values inside the file:

```text
MYSQL_USER
MYSQL_PASS
MYSQL_HOST
MYSQL_PORT
```

### Example values

#### Bash / PowerShell

```text
MYSQL_USER="root"
MYSQL_PASS="StrongPasswordHere"
MYSQL_HOST="127.0.0.1"
MYSQL_PORT="3306"
```

#### Python

```python
MYSQL_CONFIG = {
    "user": "root",
    "password": "StrongPasswordHere",
    "host": "127.0.0.1",
    "port": 3306,
}
```

## Usage

These scripts do **not** take command-line arguments in the current version. You must edit the connection settings in the script first, then run it.

---

## Usage: Bash

### 1. Make the script executable

```bash
chmod +x export_previous_mysql_logs.sh
```

### 2. Edit credentials in the script

Open `export_previous_mysql_logs.sh` and update:

```bash
MYSQL_USER="root"
MYSQL_PASS="YourPassword"
MYSQL_HOST="127.0.0.1"
MYSQL_PORT="3306"
```

### 3. Run the script

```bash
./export_previous_mysql_logs.sh
```

### 4. Check exported files

```bash
ls -lah ./mysql_previous_logs_export
```

### Example run

```bash
chmod +x export_previous_mysql_logs.sh
nano export_previous_mysql_logs.sh
./export_previous_mysql_logs.sh
```

---

## Usage: PowerShell

### 1. Edit credentials in the script

Open `export_previous_mysql_logs.ps1` and update:

```powershell
$MYSQL_USER = "root"
$MYSQL_PASS = "YourPassword"
$MYSQL_HOST = "127.0.0.1"
$MYSQL_PORT = "3306"
```

### 2. Run the script

```powershell
.\export_previous_mysql_logs.ps1
```

### 3. Check exported files

```powershell
Get-ChildItem .\mysql_previous_logs_export
```

### If script execution is blocked

Run PowerShell as Administrator and use:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\export_previous_mysql_logs.ps1
```

---

## Usage: Python

### 1. Install dependency

```bash
pip install mysql-connector-python
```

### 2. Edit credentials in the script

Open `export_previous_mysql_logs.py` and update:

```python
MYSQL_CONFIG = {
    "user": "root",
    "password": "YourPassword",
    "host": "127.0.0.1",
    "port": 3306,
}
```

### 3. Run the script

```bash
python export_previous_mysql_logs.py
```

### 4. Check exported files

```bash
ls -lah ./mysql_previous_logs_export
```

---

## What each export file means

### `mysql_log_status.txt` or `mysql_log_status.tsv`
Shows whether MySQL logging features such as `general_log`, `general_log_file`, `log_output`, and `log_bin` are enabled.

### `general_log_table.tsv`
Contains all available records from `mysql.general_log`, including connect, quit, and query events that still exist in the table.

### `query_history.tsv`
Contains only rows where `command_type='Query'`, which is typically the most useful file when reviewing previously executed SQL.

### `connection_history.tsv`
Contains connection and disconnect events, usually `Connect` and `Quit`.

### `general_log_file_export.log`
A copied server log file if MySQL is writing the general log to a file and the operating system account running the script is allowed to read it.

### `binary_logs_list.tsv`
Lists available binary log files known to the MySQL server.

### `current_binlog_events.sql`
Contains binary log events exported with `mysqlbinlog`, if binary logging is enabled and the tool has access.

### `export_warnings.txt`
Contains warnings such as inaccessible log files or missing binary logs.

## Quick verification queries

After export, you can verify directly in MySQL.

### Count available rows in general log

```sql
SELECT COUNT(*) FROM mysql.general_log;
```

### Show latest query records

```sql
SELECT event_time, user_host, command_type, argument
FROM mysql.general_log
WHERE command_type = 'Query'
ORDER BY event_time DESC
LIMIT 20;
```

### Show latest connection records

```sql
SELECT event_time, user_host, command_type, argument
FROM mysql.general_log
WHERE command_type IN ('Connect', 'Quit')
ORDER BY event_time DESC
LIMIT 20;
```

## Troubleshooting

### `mysql.general_log` is empty
Possible reasons:
- general logging was not enabled previously
- log data was rotated or truncated
- log output was configured to file instead of table

### `Access denied` errors
Possible reasons:
- wrong username or password
- account lacks permission to read `mysql.general_log`
- account lacks permission to run `SHOW BINARY LOGS`

### `mysql` command not found
Install the MySQL client tools and ensure they are available in your system `PATH`.

### `mysqlbinlog` command not found
Install MySQL client utilities or server tools that include `mysqlbinlog`.

### General log file not copied
Possible reasons:
- MySQL is not logging to file
- file path returned by MySQL does not exist anymore
- OS user running the script cannot access the log file

## Security notes

- These scripts may export sensitive SQL statements.
- Queries may contain usernames, personal data, secrets, or application values.
- Store exported files securely.
- Do not commit real credentials into GitHub.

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
