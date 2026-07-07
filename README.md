<div align="center">

<img src="https://readme-typing-svg.demolab.com?font=Fira+Code&size=32&duration=3000&pause=1000&color=00FF88&center=true&vCenter=true&width=600&lines=SentinelXS+%F0%9F%9B%A1%EF%B8%8F;Linux+Security+Audit+Tool;Smart+%E2%80%A2+Fast+%E2%80%A2+Beautiful" alt="SentinelXS" />

<br>

**A modern, intelligent Linux security auditing tool with a stunning cyberpunk-themed report**

<br>

[![License: MIT](https://img.shields.io/badge/License-MIT-00ff88.svg?style=for-the-badge&labelColor=0a0a0a)](https://opensource.org/licenses/MIT)
[![Bash](https://img.shields.io/badge/Bash-5.0%2B-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white&labelColor=0a0a0a)](https://www.gnu.org/software/bash/)
[![Platform](https://img.shields.io/badge/Platform-Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black&labelColor=0a0a0a)](https://www.linux.org/)
[![Version](https://img.shields.io/badge/Version-1.0.0-00d4ff?style=for-the-badge&labelColor=0a0a0a)]()

[![Made in Bash](https://img.shields.io/badge/Made%20with-Bash-1f425f?style=flat-square&logo=gnu-bash)]()
[![Maintained](https://img.shields.io/badge/Maintained-Yes-brightgreen?style=flat-square)]()
[![PRs Welcome](https://img.shields.io/badge/PRs-Welcome-ff69b4?style=flat-square)]()

<br>

<p>
  <a href="#-features">Features</a> •
  <a href="#-quick-start">Quick Start</a> •
  <a href="#%EF%B8%8F-usage">Usage</a> •
  <a href="#-security-checks">Checks</a> •
  <a href="#-screenshots">Screenshots</a> •
  <a href="#-arabic-documentation">العربية</a>
</p>

</div>

---

## 📖 About

**SentinelXS** is a comprehensive, read-only Linux security auditing tool designed for security professionals, system administrators, and DevOps engineers. Unlike traditional scanners that dump raw output, SentinelXS applies **intelligent analysis** to every finding, classifying issues by severity and generating a **beautifully styled interactive report** with an actionable security score.

Whether you're hardening a production server, auditing a Kali workstation, or teaching a security class — SentinelXS gives you a clear, quantified picture of your system's security posture in seconds.

---

## ✨ Features

<table>
<tr>
<td width="50%" valign="top">

### 🎯 Smart Analysis
Every finding is analyzed and classified:
- 🔴 **Critical** — active security issues
- 🟡 **Warning** — best-practice violations
- 🟢 **OK** — confirmed secure config
- 🔵 **Info** — informational data

### 📊 Security Score
Get a clear **0–100 rating** based on weighted severity:
```
Score = 100 − (Critical × 15) − (Warning × 3)
```

### 🎨 Cyberpunk Theme
Beautiful neon-green dark UI with:
- Glow effects & scanlines
- Smooth hover interactions
- Sticky navigation
- Live search filter

</td>
<td width="50%" valign="top">

### 🔍 12 Security Domains
Deep inspection across:
- System, Processes, Network, Firewall
- Users, Services, Files, Cron
- SSH, Packages, Kernel, Logs

### 📁 Multi-Format Output
- **HTML** — interactive dashboard
- **JSON** — automation-friendly
- **TXT** — logs & pipelines

### 🔒 Safe by Design
- ✅ **Read-only** — never modifies the system
- ✅ **Offline** — never transmits data
- ✅ **Transparent** — raw output included
- ✅ **User-aware** — opens report in your session

</td>
</tr>
</table>

---

## 🚀 Quick Start

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/SentinelXS.git
cd SentinelXS

# Make executable
chmod +x sentinelxs.sh

# Run full audit (requires root)
sudo ./sentinelxs.sh
```

The report opens automatically in your browser at `~/Desktop/SentinelXS-<timestamp>/report.html` 🎉

---

## 🎛️ Usage

```bash
sudo ./sentinelxs.sh [OPTIONS]
```

| Option | Description | Default |
|:------:|:------------|:-------:|
| `-m, --mode <quick\|full>` | Scan depth | `full` |
| `-f, --format <html\|json\|txt\|all>` | Output format | `html` |
| `-o, --output <dir>` | Output directory | `~/Desktop/SentinelXS-<timestamp>` |
| `-h, --help` | Show help | — |

### 📝 Examples

```bash
# Full HTML audit (default)
sudo ./sentinelxs.sh

# Quick scan — 5 critical sections only
sudo ./sentinelxs.sh -m quick

# Generate all formats for a full pipeline
sudo ./sentinelxs.sh -f all

# Custom output for centralized log collection
sudo ./sentinelxs.sh -f json -o /var/log/audits
```

---

## 🔍 Security Checks

<table>
<thead>
<tr>
<th>#</th>
<th>Section</th>
<th>What It Detects</th>
</tr>
</thead>
<tbody>
<tr><td align="center">01</td><td><b>🖥️ System</b></td><td>OS, kernel version, hostname, uptime</td></tr>
<tr><td align="center">02</td><td><b>⚙️ Processes</b></td><td>Suspicious executables from <code>/tmp</code>, deleted binaries, high CPU consumers</td></tr>
<tr><td align="center">03</td><td><b>🌐 Network</b></td><td>Listening ports, 11 risky exposures (FTP, Telnet, MySQL, Redis, RDP...), DNS servers</td></tr>
<tr><td align="center">04</td><td><b>🛡️ Firewall</b></td><td>UFW / iptables / nftables status and rules</td></tr>
<tr><td align="center">05</td><td><b>👥 Users</b></td><td>Multiple UID 0, empty passwords, NOPASSWD sudo, failed logins</td></tr>
<tr><td align="center">06</td><td><b>🔧 Services</b></td><td>Failed units, insecure services (Telnet, rsh), systemd timers</td></tr>
<tr><td align="center">07</td><td><b>📁 Files</b></td><td>SUID/SGID binaries, world-writable files, hidden files in temp dirs</td></tr>
<tr><td align="center">08</td><td><b>⏰ Cron</b></td><td>Suspicious jobs, downloads via wget/curl, minute-frequency tasks</td></tr>
<tr><td align="center">09</td><td><b>🔐 SSH</b></td><td>Deep <code>sshd_config</code> analysis: root login, password auth, protocol, port, X11, MaxAuthTries</td></tr>
<tr><td align="center">10</td><td><b>📦 Packages</b></td><td>Pending security updates, held packages, snap/flatpak inventory</td></tr>
<tr><td align="center">11</td><td><b>🐧 Kernel</b></td><td>ASLR, dmesg_restrict, kptr_restrict, out-of-tree modules</td></tr>
<tr><td align="center">12</td><td><b>📝 Logs</b></td><td>Failed SSH attempts, brute-force detection, sudo abuse, journalctl errors</td></tr>
</tbody>
</table>

---

## 📸 Screenshots

> *Add screenshots to `docs/screenshots/` after running the tool*

```markdown
![Dashboard](docs/screenshots/dashboard.png)
![Findings](docs/screenshots/findings.png)
![Cyberpunk Theme](docs/screenshots/theme.png)
```

---

## 🏗️ Architecture

```
SentinelXS/
├── 🚀 sentinelxs.sh          # Main entry point
├── 📚 lib/
│   ├── colors.sh             # ANSI palette
│   ├── i18n.sh               # Translations
│   ├── analyzer.sh           # Findings engine + scoring
│   ├── report.sh             # HTML/JSON/TXT generators
│   └── checks/               # Modular security checks
│       ├── 01-system.sh
│       ├── 02-processes.sh
│       ├── ...
│       └── 12-logs.sh
├── 📖 docs/
│   └── screenshots/
├── ⚙️  .github/
│   ├── ISSUE_TEMPLATE/
│   ├── workflows/            # CI (ShellCheck + test-run)
│   └── pull_request_template.md
├── 📜 CHANGELOG.md
├── 🤝 CONTRIBUTING.md
├── 🔒 SECURITY.md
├── 📄 LICENSE
└── 📘 README.md
```

---

## 🛠️ Requirements

- 🐧 **OS:** Linux (Debian, Ubuntu, Kali, Arch, Fedora, RHEL, etc.)
- 🐚 **Shell:** Bash 5.0+
- 🔑 **Privileges:** Root (via `sudo`)
- 🧰 **Utilities:** `ps`, `ss`, `find`, `awk`, `grep`, `systemctl` (all standard)

---

## 🎯 Sample Output

<details>
<summary><b>📋 Terminal Output (click to expand)</b></summary>

```
  ____             _   _            _ __  ______
 / ___|  ___ _ __ | |_(_)_ __   ___| |\ \/ / ___|
 \___ \ / _ \ '_ \| __| | '_ \ / _ \ | \  /\___ \
  ___) |  __/ | | | |_| | | | |  __/ | /  \ ___) |
 |____/ \___|_| |_|\__|_|_| |_|\___|_|/_/\_\____/

  Linux Security Audit Tool  |  v1.0.0
  Host: server01  |  Kernel: 6.8.0  |  2026-07-07 12:30:00
  Invoked by: admin  |  Output: /home/admin/Desktop/SentinelXS-20260707_123000

[*] Scanning: System Information
[✓] Done: System Information
[*] Scanning: Running Processes
[✓] Done: Running Processes
...

╔══════════════════════════════════════════════════════════════╗
║                ✅  Scan Completed Successfully              ║
╚══════════════════════════════════════════════════════════════╝

  📊 Security Score: 87/100
  🔴 Critical: 0   🟡 Warning: 4   🟢 OK: 11   🔵 Info: 23

  📁 Report directory: /home/admin/Desktop/SentinelXS-20260707_123000
  🌐 HTML report: /home/admin/Desktop/SentinelXS-20260707_123000/report.html
```

</details>

---

## 🤝 Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) first.

Quick contribution flow:
```bash
1. Fork the repo
2. Create a branch: git checkout -b feature/my-improvement
3. Make your changes & test
4. Commit: git commit -m "feat: describe your change"
5. Push: git push origin feature/my-improvement
6. Open a Pull Request
```

---

## 🗺️ Roadmap

- [ ] 🔍 Integration with `lynis`, `chkrootkit`, `rkhunter`
- [ ] 📊 Compare mode (diff two scans)
- [ ] 🐳 Docker container support
- [ ] 🤖 Ansible role for fleet-wide audits
- [ ] 📧 Notification hooks (Email/Slack/Telegram)
- [ ] 🌍 More translations

See [CHANGELOG.md](CHANGELOG.md) for the full history.

---

## 🔒 Security

Found a security issue? Please read [SECURITY.md](SECURITY.md) before opening an issue.

**In short:** report privately, not publicly. We respond within 72 hours.

---

## 📄 License

Distributed under the **MIT License**. See [LICENSE](LICENSE) for details.

---

## ⚠️ Disclaimer

SentinelXS is designed for **legitimate security auditing** of systems you **own** or have **explicit written permission** to audit. The author assumes no liability for misuse. Use responsibly. 🛡️

---

<div align="center">

## 🇸🇦 Arabic Documentation

</div>

<div align="right" dir="rtl">

### 📖 نظرة عامة

**SentinelXS** أداة تشخيص أمني شاملة للينكس، تعمل بوضع القراءة فقط، مصممة للمحترفين في الأمن السيبراني ومهندسي الأنظمة. بدلاً من عرض المخرجات الخام، تُطبّق الأداة **تحليلاً ذكياً** على كل نتيجة وتصنّفها حسب الخطورة، وتُنشئ **تقريراً تفاعلياً جذاباً** مع درجة أمنية قابلة للقياس.

### ✨ المميزات

- 🎯 **تحليل ذكي** — تصنيف حسب الخطورة (حرج / تنبيه / سليم / معلومة)
- 📊 **درجة أمنية 0-100** — مبنية على أوزان الخطورة
- 🎨 **ثيم Cyberpunk** — تصميم داكن بأخضر neon مع توهجات
- 🔍 **12 مجال فحص** — النظام، العمليات، الشبكة، جدار الحماية، المستخدمون، الخدمات، الملفات، Cron، SSH، الحزم، النواة، السجلات
- 📁 **صيغ متعددة** — HTML تفاعلي، JSON للأتمتة، TXT للسجلات
- 🔒 **آمنة بالتصميم** — لا تعدّل النظام، لا ترسل بيانات

### 🚀 التثبيت السريع

```bash
# استنساخ المستودع
git clone https://github.com/YOUR_USERNAME/SentinelXS.git
cd SentinelXS

# منح صلاحية التنفيذ
chmod +x sentinelxs.sh

# تشغيل الفحص الكامل (يتطلب sudo)
sudo ./sentinelxs.sh
```

### 📊 معادلة الدرجة الأمنية

```
الدرجة = 100 - (خطر × 15) - (تنبيه × 3)
```

| المدى | التقييم |
|:---:|:---:|
| 90–100 | 🟢 ممتاز |
| 70–89 | 🟡 جيد |
| 50–69 | 🟠 يحتاج انتباه |
| 0–49 | 🔴 حرج |

### ⚠️ إخلاء مسؤولية

هذه الأداة مصمّمة للفحص الأمني الشرعي لأنظمة تملكها أو لديك إذن صريح بفحصها.

</div>

---

<div align="center">

<br>

**🛡️ Made with love for the Linux security community**

<br>

<sub>If SentinelXS helped you, consider giving it a ⭐ — it means a lot!</sub>

<br>

</div>
