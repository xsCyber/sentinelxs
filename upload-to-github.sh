#!/usr/bin/env bash
# ============================================================
# SentinelXS - GitHub Upload Script
# Automates the complete upload process
# ============================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

echo -e "${CYAN}${BOLD}"
cat <<'EOF'
  ____             _   _            _ __  ______
 / ___|  ___ _ __ | |_(_)_ __   ___| |\ \/ / ___|
 \___ \ / _ \ '_ \| __| | '_ \ / _ \ | \  /\___ \
  ___) |  __/ | | | |_| | | | |  __/ | /  \ ___) |
 |____/ \___|_| |_|\__|_|_| |_|\___|_|/_/\_\____/
EOF
echo -e "${RESET}"
echo -e "${CYAN}  GitHub Upload Wizard  |  v1.0.0${RESET}\n"

# Step 1: Check git
if ! command -v git >/dev/null 2>&1; then
    echo -e "${RED}[!] Git is not installed. Install it first:${RESET}"
    echo -e "    sudo apt install git"
    exit 1
fi

# Step 2: Check git config
GIT_NAME=$(git config --global user.name)
GIT_EMAIL=$(git config --global user.email)

if [ -z "$GIT_NAME" ] || [ -z "$GIT_EMAIL" ]; then
    echo -e "${YELLOW}[!] Git identity not configured.${RESET}"
    read -p "Your name (for commits): " NAME
    read -p "Your email: " EMAIL
    git config --global user.name "$NAME"
    git config --global user.email "$EMAIL"
    echo -e "${GREEN}[✓] Git configured${RESET}\n"
fi

# Step 3: Get GitHub username
echo -e "${CYAN}${BOLD}Step 1: GitHub Username${RESET}"
read -p "Enter your GitHub username: " GH_USER

if [ -z "$GH_USER" ]; then
    echo -e "${RED}[!] Username required.${RESET}"
    exit 1
fi

REPO_URL="https://github.com/$GH_USER/SentinelXS.git"

echo ""
echo -e "${CYAN}${BOLD}Step 2: Create Repository on GitHub${RESET}"
echo -e "  ${YELLOW}Before continuing, create the repo on GitHub:${RESET}"
echo -e "  1. Open: ${CYAN}https://github.com/new${RESET}"
echo -e "  2. Repository name: ${GREEN}SentinelXS${RESET}"
echo -e "  3. Description: ${GREEN}🛡️ Linux Security Audit Tool - Smart analysis, beautiful cyberpunk report${RESET}"
echo -e "  4. Choose: ${GREEN}Public${RESET}"
echo -e "  5. ${RED}DO NOT${RESET} check any of the 'Add README/LICENSE/.gitignore' boxes"
echo -e "  6. Click: ${GREEN}Create repository${RESET}"
echo ""
read -p "Press ENTER once the repo is created..."

# Step 4: Update README with real username
echo -e "\n${CYAN}${BOLD}Step 3: Personalizing files...${RESET}"
sed -i "s|YOUR_USERNAME|$GH_USER|g" README.md CONTRIBUTING.md 2>/dev/null || true
echo -e "${GREEN}[✓] Updated README with your username${RESET}"

# Step 5: Initialize git
echo -e "\n${CYAN}${BOLD}Step 4: Initializing Git...${RESET}"

if [ -d .git ]; then
    echo -e "${YELLOW}[!] Git already initialized in this folder${RESET}"
else
    git init -q
    echo -e "${GREEN}[✓] Git repository initialized${RESET}"
fi

# Step 6: Stage and commit
echo -e "\n${CYAN}${BOLD}Step 5: Staging files...${RESET}"
git add .
FILE_COUNT=$(git diff --cached --numstat | wc -l)
echo -e "${GREEN}[✓] Staged $FILE_COUNT files${RESET}"

echo -e "\n${CYAN}${BOLD}Step 6: Creating initial commit...${RESET}"
if git rev-parse HEAD >/dev/null 2>&1; then
    echo -e "${YELLOW}[!] Commits already exist, adding a new one${RESET}"
    git commit -m "chore: update from upload script" -q 2>/dev/null || true
else
    git commit -q -m "feat: initial release of SentinelXS v1.0.0

🛡️ SentinelXS - Linux Security Audit Tool

Features:
- 12 modular security check modules with smart analysis
- Security Score (0-100) based on weighted severity
- Beautiful cyberpunk-themed HTML report
- Multi-format output (HTML/JSON/TXT)
- Bilingual documentation (English + Arabic)
- GitHub Actions CI with ShellCheck
- Read-only, offline, transparent

Checks: System, Processes, Network, Firewall, Users,
Services, Files, Cron, SSH, Packages, Kernel, Logs"
    echo -e "${GREEN}[✓] Initial commit created${RESET}"
fi

# Step 7: Set main branch
git branch -M main
echo -e "${GREEN}[✓] Branch set to 'main'${RESET}"

# Step 8: Add remote
echo -e "\n${CYAN}${BOLD}Step 7: Linking to GitHub...${RESET}"
git remote remove origin 2>/dev/null || true
git remote add origin "$REPO_URL"
echo -e "${GREEN}[✓] Remote set to: $REPO_URL${RESET}"

# Step 9: Push
echo -e "\n${CYAN}${BOLD}Step 8: Pushing to GitHub...${RESET}"
echo -e "${YELLOW}You will be prompted for credentials.${RESET}"
echo -e "${YELLOW}Use a Personal Access Token as password (not your GitHub password)${RESET}"
echo -e "${YELLOW}Get one at: ${CYAN}https://github.com/settings/tokens${RESET}\n"

if git push -u origin main; then
    echo ""
    echo -e "${GREEN}${BOLD}╔══════════════════════════════════════════════════════════════╗${RESET}"
    echo -e "${GREEN}${BOLD}║              🎉  UPLOAD SUCCESSFUL! 🎉                       ║${RESET}"
    echo -e "${GREEN}${BOLD}╚══════════════════════════════════════════════════════════════╝${RESET}"
    echo ""
    echo -e "  🔗 Your repo:  ${CYAN}https://github.com/$GH_USER/SentinelXS${RESET}"
    echo -e "  ⭐ Star it:    ${CYAN}https://github.com/$GH_USER/SentinelXS/stargazers${RESET}"
    echo ""
    echo -e "${CYAN}${BOLD}Recommended next steps:${RESET}"
    echo -e "  1. Add topics: linux, security, audit, bash, cybersecurity, kali-linux"
    echo -e "     Go to your repo → click ⚙️ next to 'About'"
    echo ""
    echo -e "  2. Create v1.0.0 release:"
    echo -e "     ${YELLOW}git tag -a v1.0.0 -m \"First stable release\"${RESET}"
    echo -e "     ${YELLOW}git push origin v1.0.0${RESET}"
    echo -e "     Then create a Release from GitHub UI"
    echo ""
    echo -e "  3. Add screenshots:"
    echo -e "     sudo ./sentinelxs.sh"
    echo -e "     Take a screenshot of the report"
    echo -e "     Save as: docs/screenshots/dashboard.png"
    echo -e "     ${YELLOW}git add docs/ && git commit -m \"docs: add screenshots\" && git push${RESET}"
    echo ""
else
    echo ""
    echo -e "${RED}${BOLD}[!] Push failed.${RESET}"
    echo -e "${YELLOW}Common issues:${RESET}"
    echo -e "  - Wrong Personal Access Token"
    echo -e "  - Repo doesn't exist yet on GitHub"
    echo -e "  - No internet connection"
    echo ""
    echo -e "Re-run this script after fixing the issue."
    exit 1
fi
