#!/bin/bash

# Script to compare security scan results between vulnerable and secure configurations
# This helps demonstrate the impact of security fixes

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Create results directory
RESULTS_DIR="scan-results"
mkdir -p "$RESULTS_DIR"

echo -e "${BLUE}╔════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Shift-Left Security: Vulnerable vs Secure Comparison         ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Function to count issues in output
count_issues() {
    local file=$1
    if [ -f "$file" ]; then
        grep -i "CRITICAL\|HIGH\|MEDIUM" "$file" | wc -l | tr -d ' '
    else
        echo "0"
    fi
}

# Function to scan Terraform with Trivy
scan_terraform() {
    local type=$1
    local dir="terraform/$type"
    local output="$RESULTS_DIR/trivy-terraform-$type.txt"

    echo -e "${YELLOW}Scanning Terraform ($type)...${NC}"
    trivy config --config trivy.yaml "$dir" > "$output" 2>&1 || true
    echo "  Results saved to: $output"
}

# Function to scan Kubernetes with Trivy
scan_kubernetes() {
    local type=$1
    local dir="kubernetes/$type"
    local output="$RESULTS_DIR/trivy-kubernetes-$type.txt"

    echo -e "${YELLOW}Scanning Kubernetes ($type)...${NC}"
    trivy config --config trivy.yaml "$dir" > "$output" 2>&1 || true
    echo "  Results saved to: $output"
}

# Function to run OPA on Terraform
scan_opa_terraform() {
    local type=$1
    local dir="terraform/$type"
    local output_deny="$RESULTS_DIR/opa-terraform-$type-deny.txt"
    local output_warn="$RESULTS_DIR/opa-terraform-$type-warn.txt"

    echo -e "${YELLOW}Running OPA policies on Terraform ($type)...${NC}"

    cd "$dir"

    # Initialize and plan
    terraform init -upgrade > /dev/null 2>&1 || true
    terraform plan -out=tfplan.binary > /dev/null 2>&1 || true
    terraform show -json tfplan.binary > tfplan.json 2>&1 || true

    # Run OPA
    opa eval -i tfplan.json -d ../../policies/terraform/opa/ "data.terraform.ec2_security.deny" --format pretty > "../../$output_deny" 2>&1 || true
    opa eval -i tfplan.json -d ../../policies/terraform/opa/ "data.terraform.ec2_security.warn" --format pretty > "../../$output_warn" 2>&1 || true

    cd - > /dev/null

    echo "  Deny results saved to: $output_deny"
    echo "  Warning results saved to: $output_warn"
}

# Function to run OPA on Kubernetes
scan_opa_kubernetes() {
    local type=$1
    local file="kubernetes/$type/nginx-deployment.yaml"
    local output_deny="$RESULTS_DIR/opa-kubernetes-$type-deny.txt"
    local output_warn="$RESULTS_DIR/opa-kubernetes-$type-warn.txt"

    echo -e "${YELLOW}Running OPA policies on Kubernetes ($type)...${NC}"

    opa eval -i "$file" -d policies/kubernetes/opa/ "data.kubernetes.nginx_security.deny" --format pretty > "$output_deny" 2>&1 || true
    opa eval -i "$file" -d policies/kubernetes/opa/ "data.kubernetes.nginx_security.warn" --format pretty > "$output_warn" 2>&1 || true

    echo "  Deny results saved to: $output_deny"
    echo "  Warning results saved to: $output_warn"
}

# Main scanning process
echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}TERRAFORM SCANS${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

scan_terraform "vulnerable"
scan_terraform "secure"
scan_opa_terraform "vulnerable"
scan_opa_terraform "secure"

echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}KUBERNETES SCANS${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

scan_kubernetes "vulnerable"
scan_kubernetes "secure"
scan_opa_kubernetes "vulnerable"
scan_opa_kubernetes "secure"

# Generate comparison report
echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}COMPARISON REPORT${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

# Terraform comparison
tf_vuln_issues=$(count_issues "$RESULTS_DIR/trivy-terraform-vulnerable.txt")
tf_secure_issues=$(count_issues "$RESULTS_DIR/trivy-terraform-secure.txt")

echo -e "${YELLOW}Terraform (Trivy):${NC}"
echo -e "  ${RED}Vulnerable: $tf_vuln_issues issues${NC}"
echo -e "  ${GREEN}Secure: $tf_secure_issues issues${NC}"
if [ "$tf_secure_issues" -lt "$tf_vuln_issues" ]; then
    improvement=$((tf_vuln_issues - tf_secure_issues))
    echo -e "  ${GREEN}✅ Improvement: $improvement issues fixed!${NC}"
fi

echo ""

# Kubernetes comparison
k8s_vuln_issues=$(count_issues "$RESULTS_DIR/trivy-kubernetes-vulnerable.txt")
k8s_secure_issues=$(count_issues "$RESULTS_DIR/trivy-kubernetes-secure.txt")

echo -e "${YELLOW}Kubernetes (Trivy):${NC}"
echo -e "  ${RED}Vulnerable: $k8s_vuln_issues issues${NC}"
echo -e "  ${GREEN}Secure: $k8s_secure_issues issues${NC}"
if [ "$k8s_secure_issues" -lt "$k8s_vuln_issues" ]; then
    improvement=$((k8s_vuln_issues - k8s_secure_issues))
    echo -e "  ${GREEN}✅ Improvement: $improvement issues fixed!${NC}"
fi

echo ""

# Summary
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✅ Scan complete!${NC}"
echo -e "📁 All results saved to: ${YELLOW}$RESULTS_DIR/${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

echo -e "${GREEN}💡 Key Takeaway:${NC} Implementing security best practices significantly reduces vulnerabilities!"
echo -e "${GREEN}🎯 Shift-Left Principle:${NC} Catch and fix these issues BEFORE they reach production!\n"
