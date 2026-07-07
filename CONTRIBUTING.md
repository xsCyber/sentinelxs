# 🤝 Contributing to SentinelXS

First off, thanks for taking the time to contribute! 🎉

## 📋 Table of Contents
- [Code of Conduct](#-code-of-conduct)
- [How Can I Contribute?](#-how-can-i-contribute)
- [Development Setup](#-development-setup)
- [Style Guide](#-style-guide)
- [Adding a New Check](#-adding-a-new-check)

---

## 📜 Code of Conduct

Be respectful, constructive, and helpful. Harassment, discrimination, or hostile behavior will not be tolerated.

## 🛠️ How Can I Contribute?

### 🐛 Reporting Bugs
Open an issue using the **Bug Report** template. Include:
- Your distro & kernel version
- Steps to reproduce
- Expected vs actual behavior

### 💡 Suggesting Features
Open an issue using the **Feature Request** template. Explain:
- What problem it solves
- How you envision it working

### 🔧 Code Contributions

1. **Fork** the repo
2. **Create a branch**: `git checkout -b feature/amazing-feature`
3. **Make your changes**
4. **Test** with `sudo ./sentinelxs.sh -f all`
5. **Run shellcheck**: `shellcheck sentinelxs.sh lib/**/*.sh`
6. **Commit**: `git commit -m 'feat: add amazing feature'`
7. **Push**: `git push origin feature/amazing-feature`
8. **Open a Pull Request**

---

## 💻 Development Setup

```bash
# Clone your fork
git clone https://github.com/YOUR_USERNAME/SentinelXS.git
cd SentinelXS

# Install shellcheck (for linting)
sudo apt install shellcheck

# Test the script
chmod +x sentinelxs.sh
sudo ./sentinelxs.sh -o /tmp/test-run
```

---

## 🎨 Style Guide

### Bash Style
- **Indentation:** 4 spaces (no tabs)
- **Variables:** `UPPER_CASE` for globals, `lower_case` for locals
- **Quoting:** Always quote variables: `"$VAR"` not `$VAR`
- **Functions:** `snake_case` naming
- **Comments:** Clear, in English, above complex logic

### Commit Messages (Conventional Commits)
```
feat: add new SSH check
fix: correct false positive in file scanner
docs: update README with new options
refactor: simplify report generator
style: fix indentation in analyzer.sh
```

---

## ➕ Adding a New Check

1. Create a new file in `lib/checks/`:
```bash
lib/checks/13-mycheck.sh
```

2. Use this template:
```bash
#!/usr/bin/env bash
# ============================================================
# Check 13: My New Check
# Brief description of what this check does
# ============================================================

start_section "mycheck" "sec_mycheck"

# Capture raw output for the report
capture_shell "mycheck" "command description" "your-command-here"

# Smart analysis
RESULT=$(your-command 2>/dev/null)
if [ -n "$RESULT" ]; then
    add_finding "mycheck.found" "mycheck" "warning" \
        "🟡 Short title" "Detailed explanation"
else
    add_finding "mycheck.clean" "mycheck" "ok" \
        "🟢 All clear" "No issues detected"
fi

end_section "mycheck"
```

3. Add the section title to `lib/i18n.sh`:
```bash
I18N[sec_mycheck]="My Check"
```

4. Register in `sentinelxs.sh`:
```bash
CHECK_FILES=(
    ...
    "13-mycheck.sh"
)
```

5. Test:
```bash
sudo ./sentinelxs.sh
```

---

## 🏆 Severity Guidelines

| Level | When to Use | Score Impact |
|-------|-------------|--------------|
| **critical** | Active security issue (open ports, empty passwords, malware indicators) | -15 pts |
| **warning** | Best-practice violation (weak config, outdated version) | -3 pts |
| **ok** | Confirmed secure configuration | 0 (positive signal) |
| **info** | Informational only, no action needed | 0 |

---

Thanks for contributing! 🛡️
