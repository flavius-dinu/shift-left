.PHONY: help install scan scan-terraform scan-kubernetes clean setup-pre-commit

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-20s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

install: ## Install required tools (macOS with Homebrew)
	@echo "Installing required tools..."
	brew install terraform tflint trivy opa kubeconform pre-commit gitleaks
	pip install pre-commit yamllint
	@echo "✅ Installation complete!"

setup-pre-commit: ## Setup pre-commit hooks
	@echo "Setting up pre-commit hooks..."
	pre-commit install
	@echo "✅ Pre-commit hooks installed!"

scan: scan-terraform scan-kubernetes ## Run all security scans

scan-terraform: ## Scan Terraform configurations
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "🔍 Scanning Terraform configurations..."
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "\n📝 Running terraform fmt..."
	-terraform fmt -check -recursive terraform/ || echo "⚠️  Format issues found"
	@echo "\n🔧 Running TFLint..."
	-tflint --config .tflint.hcl terraform/vulnerable/ || echo "⚠️  TFLint issues found"
	@echo "\n🛡️  Running Trivy..."
	-trivy config --config trivy.yaml terraform/vulnerable/ || echo "⚠️  Trivy findings"
	@echo "\n⚖️  Running OPA policies..."
	@cd terraform/vulnerable && \
		terraform init -upgrade && \
		terraform plan -out=tfplan.binary && \
		terraform show -json tfplan.binary > tfplan.json && \
		echo "\n📋 Deny violations:" && \
		opa eval -i tfplan.json -d ../../policies/terraform/opa/ "data.terraform.ec2_security.deny" --format pretty && \
		echo "\n⚠️  Warnings:" && \
		opa eval -i tfplan.json -d ../../policies/terraform/opa/ "data.terraform.ec2_security.warn" --format pretty || echo "✅ Scan complete"
	@echo "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

scan-kubernetes: ## Scan Kubernetes manifests
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "🔍 Scanning Kubernetes manifests..."
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "\n📝 Running Kubeconform..."
	-kubeconform -summary kubernetes/vulnerable/nginx-deployment.yaml || echo "⚠️  Validation issues found"
	@echo "\n🛡️  Running Trivy..."
	-trivy config --config trivy.yaml kubernetes/vulnerable/ || echo "⚠️  Trivy findings"
	@echo "\n⚖️  Running OPA policies..."
	@echo "\n📋 Deny violations:"
	-opa eval -i kubernetes/vulnerable/nginx-deployment.yaml -d policies/kubernetes/opa/ "data.kubernetes.nginx_security.deny" --format pretty || echo "✅ No deny violations"
	@echo "\n⚠️  Warnings:"
	-opa eval -i kubernetes/vulnerable/nginx-deployment.yaml -d policies/kubernetes/opa/ "data.kubernetes.nginx_security.warn" --format pretty || echo "✅ No warnings"
	@echo "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

scan-secrets: ## Scan for hardcoded secrets
	@echo "🔐 Scanning for secrets..."
	@echo "Running Gitleaks..."
	-gitleaks detect --source . --verbose || echo "⚠️  Secrets found!"
	@echo "\nRunning Trivy secret scan..."
	-trivy fs --scanners secret . || echo "⚠️  Secrets found!"

scan-secure: ## Scan secure examples (should pass)
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "✅ Scanning SECURE configurations..."
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "\n🛡️  Trivy - Terraform Secure:"
	-trivy config --config trivy.yaml terraform/secure/
	@echo "\n🛡️  Trivy - Kubernetes Secure:"
	-trivy config --config trivy.yaml kubernetes/secure/

validate-opa: ## Validate OPA policies syntax
	@echo "Validating OPA policies..."
	opa check policies/terraform/opa/ec2_security.rego
	opa check policies/kubernetes/opa/nginx_security.rego
	@echo "✅ OPA policies are valid!"

test-opa: validate-opa ## Test OPA policies
	@echo "Testing OPA policies..."
	@echo "Format check:"
	opa fmt -d policies/
	@echo "✅ OPA tests complete!"

pre-commit-all: ## Run pre-commit on all files
	@echo "Running pre-commit on all files..."
	pre-commit run --all-files

clean: ## Clean up generated files
	@echo "Cleaning up..."
	rm -rf terraform/vulnerable/.terraform/
	rm -rf terraform/vulnerable/*.tfstate*
	rm -rf terraform/vulnerable/tfplan.*
	rm -rf terraform/secure/.terraform/
	rm -rf terraform/secure/*.tfstate*
	rm -rf terraform/secure/tfplan.*
	rm -rf .trivycache/
	rm -f *-results.txt
	rm -f opa-*.txt
	@echo "✅ Cleanup complete!"

demo: ## Run a quick demo of all tools
	@echo "╔════════════════════════════════════════════════════╗"
	@echo "║  Shift-Left Security Demo                         ║"
	@echo "╚════════════════════════════════════════════════════╝"
	@echo ""
	@echo "This demo will run security scans on vulnerable IaC..."
	@echo ""
	@make scan
	@echo ""
	@echo "╔════════════════════════════════════════════════════╗"
	@echo "║  Demo Complete!                                    ║"
	@echo "║  Check the output above for security findings.     ║"
	@echo "╚════════════════════════════════════════════════════╝"

init: install setup-pre-commit ## Initial setup (install tools and configure)
	@echo "✅ Initial setup complete! Run 'make demo' to see it in action."
