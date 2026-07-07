# 📜 Changelog

All notable changes to SentinelXS will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.0.0] - 2026-07-07

### 🎉 Initial Release

The first stable release of SentinelXS — a comprehensive Linux security audit tool.

#### ✨ Added
- **12 security check modules:**
  - System Information (OS, kernel, uptime)
  - Running Processes (suspicious binaries, temp dirs, high CPU)
  - Network & Ports (11 risky-port detections)
  - Firewall (UFW, iptables, nftables)
  - Users & Privileges (UID 0, empty passwords, NOPASSWD)
  - Services (failed units, insecure services, timers)
  - Sensitive Files (SUID/SGID, world-writable, hidden)
  - Scheduled Tasks (cron abuse detection)
  - SSH Configuration (deep 9-parameter audit)
  - Packages (security updates, held packages)
  - Kernel & Modules (ASLR, dmesg_restrict, kptr_restrict)
  - Security Logs (brute-force detection, sudo abuse)

- **Smart analysis engine** — classifies findings by severity (Critical/Warning/OK/Info)
- **Security Score** — 0-100 rating based on weighted severities
- **Cyberpunk-themed HTML report** with:
  - Neon-green dark theme
  - Live search filter
  - Print/PDF export
  - Collapsible raw output per section
- **Multi-format output:** HTML, JSON, TXT
- **CLI options:**
  - `-m/--mode` (quick/full)
  - `-f/--format` (html/json/txt/all)
  - `-o/--output` (custom directory)
- **User-friendly design:**
  - Runs as root for accurate results
  - Opens report in the invoking user's browser session
  - Fixes file ownership so non-root user can access outputs
- **Bilingual documentation** (English + Arabic)
- **GitHub CI** with ShellCheck and full test-run
- **Issue & PR templates**

#### 🎨 Design
- Custom ASCII banner
- Progress indicators per check
- Colored terminal output
- Glow effects and scanlines in HTML report

#### 🔒 Security Principles
- **Read-only** — never modifies the system
- **Offline** — never sends data over the network
- **Transparent** — all findings include raw command output

---

## [Unreleased]

### 🔮 Planned
- [ ] Integration with `lynis`, `chkrootkit`, `rkhunter`
- [ ] Comparison mode (diff with previous scan)
- [ ] Docker container support
- [ ] Ansible role for automated deployment
- [ ] Email/Slack/Telegram notification hooks
- [ ] Screenshot gallery in README
