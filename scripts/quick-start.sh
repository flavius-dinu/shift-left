#!/bin/bash

# Quick Start Script for Shift-Left Security Demo
# This script helps you get started with the project

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Banner
echo -e "${BLUE}"
cat << "EOF"
╔═══════════════════════════════════════════════════════════════╗
║                                                               ║
║   ____  _     _  __ _        _          __ _                 ║
║  / ___|| |__ (_)/ _| |_     | |    ___ / _| |_               ║
║  \___ \| '_ \| | |_| __|____| |   / _ \ |_| __|              ║
║   ___) | | | | |  _| ||_____| |__|  __/  _| |_               ║
║  |____/|_| |_|_|_|  \__|    |_____\___|_|  \__|              ║
║                                                               ║
║         Security Scanning for Infrastructure as Code         ║
║                                                               ║
╚═══════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

echo -e "${CYAN}Welcome to the Shift-Left Security Demo!${NC}\n"

# Check if tools are installed
echo -e "${YELLOW}Checking for required tools...${NC}\n"

MISSING_TOOLS=()

check_tool() {
    local tool=$1
    local name=$2
    if command -v "$tool" &> /dev/null; then
        echo -e "  ${GREEN}✓${NC} $name"
    else
        echo -e "  ${RED}✗${NC} $name (missing)"
        MISSING_TOOLS+=("$name")
    fi
}

check_tool "terraform" "Terraform"
check_tool "trivy" "Trivy"
check_tool "tflint" "TFLint"
check_tool "opa" "Open Policy Agent (OPA)"
check_tool "kubeconform" "Kubeconform"
check_tool "pre-commit" "Pre-commit"

echo ""

# If missing tools, offer to install
if [ ${#MISSING_TOOLS[@]} -gt 0 ]; then
    echo -e "${YELLOW}Some tools are missing:${NC} ${MISSING_TOOLS[*]}"
    echo ""
    echo -e "${CYAN}Installation options:${NC}"
    echo -e "  1. Run ${GREEN}make install${NC} (requires Homebrew on macOS)"
    echo -e "  2. Follow manual installation in README.md"
    echo ""
    read -p "Do you want to try automatic installation? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Running make install...${NC}"
        make install || echo -e "${RED}Installation failed. Please install manually.${NC}"
    else
        echo -e "${YELLOW}Please install missing tools and run this script again.${NC}"
        exit 1
    fi
fi

# Setup pre-commit hooks
echo -e "\n${YELLOW}Setting up pre-commit hooks...${NC}"
if [ -f ".git/hooks/pre-commit" ]; then
    echo -e "  ${GREEN}✓${NC} Pre-commit hooks already installed"
else
    pre-commit install
    echo -e "  ${GREEN}✓${NC} Pre-commit hooks installed"
fi

# Initialize TFLint
echo -e "\n${YELLOW}Initializing TFLint...${NC}"
tflint --init || echo -e "  ${YELLOW}⚠${NC}  TFLint init failed (may need to run manually)"

# Display menu
while true; do
    echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}What would you like to do?${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    echo -e "  ${GREEN}1)${NC} Run quick demo (scan vulnerable examples)"
    echo -e "  ${GREEN}2)${NC} Run full comparison (vulnerable vs secure)"
    echo -e "  ${GREEN}3)${NC} Scan Terraform only"
    echo -e "  ${GREEN}4)${NC} Scan Kubernetes only"
    echo -e "  ${GREEN}5)${NC} Validate OPA policies"
    echo -e "  ${GREEN}6)${NC} Run pre-commit checks"
    echo -e "  ${GREEN}7)${NC} View project structure"
    echo -e "  ${GREEN}8)${NC} Read README"
    echo -e "  ${GREEN}9)${NC} Exit"
    echo ""
    read -p "Enter your choice [1-9]: " choice

    case $choice in
        1)
            echo -e "\n${CYAN}Running quick demo...${NC}\n"
            make demo
            ;;
        2)
            echo -e "\n${CYAN}Running full comparison...${NC}\n"
            ./scripts/compare-scan-results.sh
            ;;
        3)
            echo -e "\n${CYAN}Scanning Terraform...${NC}\n"
            make scan-terraform
            ;;
        4)
            echo -e "\n${CYAN}Scanning Kubernetes...${NC}\n"
            make scan-kubernetes
            ;;
        5)
            echo -e "\n${CYAN}Validating OPA policies...${NC}\n"
            make validate-opa
            ;;
        6)
            echo -e "\n${CYAN}Running pre-commit checks...${NC}\n"
            make pre-commit-all
            ;;
        7)
            echo -e "\n${CYAN}Project Structure:${NC}\n"
            tree -L 3 -I '.git|.terraform|node_modules|__pycache__|*.tfstate*' || ls -R
            ;;
        8)
            echo -e "\n${CYAN}Opening README...${NC}\n"
            if command -v bat &> /dev/null; then
                bat README.md
            elif command -v less &> /dev/null; then
                less README.md
            else
                cat README.md
            fi
            ;;
        9)
            echo -e "\n${GREEN}Thank you for using Shift-Left Security Demo!${NC}"
            echo -e "${CYAN}Remember: Security is everyone's responsibility! 🔒${NC}\n"
            exit 0
            ;;
        *)
            echo -e "\n${RED}Invalid choice. Please enter a number between 1-9.${NC}"
            ;;
    esac

    echo -e "\n${YELLOW}Press Enter to continue...${NC}"
    read
done
