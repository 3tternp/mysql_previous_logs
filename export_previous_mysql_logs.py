#!/usr/bin/env python3
"""
MySQL Previous Log Export Script
Exports existing MySQL logs from mysql.general_log and server config.
"""

import csv
import os
from pathlib import Path

import mysql.connector

MYSQL_CONFIG = {
    "user": "root",
    "password": "YourPassword",
    "host": "127.0.0.1",
    "port": 3306,
}

OUTDIR = Path("./mysql_previous_logs_export")
OUTDIR.mkdir(parents=True, exist_ok=True)


def write_rows(path: Path, headers, rows):
    with path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f, delimiter='\t')
        writer.writerow(headers)
        writer.writerows(rows)


def main():
    conn = mysql.connector.connect(**MYSQL_CONFIG)
    cur = conn.cursor()

    cur.execute("SHOW VARIABLES LIKE 'general_log'")
    general_log = cur.fetchall()
    cur.execute("SHOW VARIABLES LIKE 'general_log_file'")
    general_log_file = cur.fetchall()
    cur.execute("SHOW VARIABLES LIKE 'log_output'")
    log_output = cur.fetchall()
    cur.execute("SHOW VARIABLES LIKE 'log_bin'")
    log_bin = cur.fetchall()

    status_rows = general_log + general_log_file + log_output + log_bin
    write_rows(OUTDIR / "mysql_log_status.tsv", ["variable_name", "value"], status_rows)

    cur.execute(
        """
        SELECT event_time, user_host, thread_id, server_id, command_type, argument
        FROM mysql.general_log
        ORDER BY event_time DESC
        """
    )
    write_rows(
        OUTDIR / "general_log_table.tsv",
        ["event_time", "user_host", "thread_id", "server_id", "command_type", "argument"],
        cur.fetchall(),
    )

    cur.execute(
        """
        SELECT event_time, user_host, thread_id, argument
        FROM mysql.general_log
        WHERE command_type = 'Query'
        ORDER BY event_time DESC
        """
    )
    write_rows(
        OUTDIR / "query_history.tsv",
        ["event_time", "user_host", "thread_id", "executed_sql"],
        cur.fetchall(),
    )

    cur.execute(
        """
        SELECT event_time, user_host, command_type, argument
        FROM mysql.general_log
        WHERE command_type IN ('Connect', 'Quit')
        ORDER BY event_time DESC
        """
    )
    write_rows(
        OUTDIR / "connection_history.tsv",
        ["event_time", "user_host", "command_type", "details"],
        cur.fetchall(),
    )

    cur.close()
    conn.close()
    print(f"Export completed. Output folder: {OUTDIR}")


if __name__ == "__main__":
    main()
