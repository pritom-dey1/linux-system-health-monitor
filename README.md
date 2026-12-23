# Linux System Health Monitor

A modular, production-ready Bash utility for monitoring Linux system health, resource usage, network connectivity, top processes, and critical systemd services.

## Project Structure

```text
linux-system-health-monitor/
├── config/
│   └── monitor.conf       # Alert thresholds, services, and output settings
├── logs/
│   └── monitor.log        # Structured runtime & alert log (auto-generated)
├── modules/
│   ├── system_info.sh     # Hostname, OS, kernel, architecture, uptime, IP, users
│   ├── cpu.sh             # CPU model, cores, live usage %, load averages
│   ├── memory.sh          # RAM & Swap usage with visual progress bars
│   ├── disk.sh            # Mounted disk & peak inode usage
│   ├── network.sh         # Gateway, DNS, interfaces, listening ports, ping check
│   ├── processes.sh       # Total/zombie processes & top CPU/RAM consumers
│   └── services.sh        # Systemd service health checks
├── reports/               # Saved plain-text reports (via --report)
├── utils/
│   ├── colors.sh          # ANSI color handling & stripping
│   ├── helpers.sh         # Formatting, progress bars, threshold checks
│   └── logger.sh          # Structured logging helpers
└── monitor.sh             # Main CLI entry point
```

## Usage

```bash
# Run full health check
./monitor.sh

# Run and save a plain-text report to reports/
./monitor.sh --report

# Run a single module
./monitor.sh --module cpu
./monitor.sh --module disk
./monitor.sh --module memory

# Quiet mode with report (ideal for cron)
./monitor.sh --report --quiet

# Disable colors
./monitor.sh --no-color

# Show help
./monitor.sh --help
```

## Configuration

Edit `config/monitor.conf` to customize:
- Warning and critical thresholds for CPU, load average, RAM, Swap, Disk, and Inodes
- `MONITOR_SERVICES` (space-separated systemd service names)
- `TOP_PROCESS_COUNT`
- `PING_TARGET` and `PING_TIMEOUT`
- Color output, progress bar width, and log/report directories

## Exit Codes

| Code | Meaning |
|------|---------|
| `0` | Healthy — no warnings or critical alerts |
| `1` | Warning — one or more warning thresholds exceeded |
| `2` | Critical — one or more critical thresholds exceeded |
| `3` | Usage or configuration error |

## Example Cron Job

Run every hour and save a report without terminal output:

```cron
0 * * * * /path/to/linux-system-health-monitor/monitor.sh --report --quiet
```
