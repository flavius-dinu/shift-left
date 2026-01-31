# Shift-Left Security for Infrastructure as Code

A comprehensive demonstration of shift-left security practices for Infrastructure as Code (IaC) and Kubernetes manifests.

## Table of Contents

- [What is Shift-Left Security?](#what-is-shift-left-security)
- [Project Structure](#project-structure)
- [Tools Used](#tools-used)
- [Quick Start](#quick-start)
- [Vulnerable Examples](#vulnerable-examples)
- [Security Policies](#security-policies)
- [Running Security Scans](#running-security-scans)
- [CI/CD Integration](#cicd-integration)
- [Pre-commit Hooks](#pre-commit-hooks)
- [Secure Examples](#secure-examples)
- [Additional Shift-Left Recommendations](#additional-shift-left-recommendations)

## What is Shift-Left Security?

**Shift-left security** is the practice of integrating security testing and validation early in the software development lifecycle (SDLC), rather than waiting until after deployment. By "shifting left" (toward the beginning of the development process), teams can:

- **Catch vulnerabilities earlier**: Find and fix security issues during development, not in production
- **Reduce costs**: Fixing bugs in development is significantly cheaper than in production
- **Improve security posture**: Build security into the design rather than bolting it on later
- **Speed up delivery**: Automated security checks reduce manual review time
- **Empower developers**: Give developers immediate feedback on security issues

### The Shift-Left Pyramid

```
    Development          Testing          Production
        ↓                   ↓                  ↓
    ┌────────┐          ┌────────┐       ┌────────┐
    │  IDE   │          │   CI   │       │ Runtime│
    │ Checks │    →     │ Pipeline│   →   │Security│
    └────────┘          └────────┘       └────────┘
         ↑                   ↑                 ↑
    Pre-commit          PR Checks         Monitoring
      Hooks            Gate Checks
```

## Project Structure

```
shift-left/
├── .github/
│   └── workflows/
│       └── security-scan.yml        # GitHub Actions CI workflow
├── terraform/
│   ├── vulnerable/
│   │   └── main.tf                  # Intentionally vulnerable Terraform
│   └── secure/
│       └── main.tf                  # Secure Terraform with best practices
├── kubernetes/
│   ├── vulnerable/
│   │   └── nginx-deployment.yaml   # Vulnerable Kubernetes manifests
│   └── secure/
│       └── nginx-deployment.yaml   # Secure Kubernetes manifests
├── policies/
│   ├── terraform/
│   │   └── opa/
│   │       └── ec2_security.rego   # OPA policies for Terraform
│   └── kubernetes/
│       └── opa/
│           └── nginx_security.rego # OPA policies for Kubernetes
├── .pre-commit-config.yaml          # Pre-commit hooks configuration
├── .tflint.hcl                      # TFLint configuration
├── .yamllint.yaml                   # YAML linting configuration
├── trivy.yaml                       # Trivy scanner configuration
└── README.md                        # This file
```

## Tools Used

This project demonstrates multiple security scanning tools commonly used in shift-left practices:

### 1. Trivy

- **Purpose**: Vulnerability and misconfiguration scanner
- **Scans**: IaC, containers, filesystems, git repositories
- **Website**: <https://trivy.dev/>

### 2. Open Policy Agent (OPA)

- **Purpose**: Policy-as-code framework
- **Scans**: Custom security policies written in Rego
- **Website**: <https://www.openpolicyagent.org/>

### 3. TFLint

- **Purpose**: Terraform linter
- **Scans**: Terraform syntax, best practices, provider-specific rules
- **Website**: <https://github.com/terraform-linters/tflint>

### 4. Kubeconform

- **Purpose**: Kubernetes manifest validator
- **Scans**: YAML syntax and schema validation
- **Website**: <https://github.com/yannh/kubeconform>

### 5. Pre-commit

- **Purpose**: Git hook framework
- **Scans**: Runs multiple checks before commits
- **Website**: <https://pre-commit.com/>

### 6. Gitleaks

- **Purpose**: Secret scanner
- **Scans**: Hardcoded secrets, API keys, passwords
- **Website**: <https://github.com/gitleaks/gitleaks>

## Quick Start

### Prerequisites

Install the required tools:

```bash
# macOS
brew install terraform tflint trivy opa kubeconform pre-commit gitleaks

# Linux (Ubuntu/Debian)
# Terraform
wget https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
unzip terraform_1.6.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/

# TFLint
curl -s https://raw.githubusercontent.com/terraform-linters/tflint/master/install_linux.sh | bash

# Trivy
wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | sudo apt-key add -
echo "deb https://aquasecurity.github.io/trivy-repo/deb $(lsb_release -sc) main" | sudo tee /etc/apt/sources.list.d/trivy.list
sudo apt-get update
sudo apt-get install trivy

# OPA
curl -L -o opa https://openpolicyagent.org/downloads/latest/opa_linux_amd64
chmod +x opa
sudo mv opa /usr/local/bin/

# Kubeconform
wget https://github.com/yannh/kubeconform/releases/latest/download/kubeconform-linux-amd64.tar.gz
tar xf kubeconform-linux-amd64.tar.gz
sudo mv kubeconform /usr/local/bin/

# Pre-commit
pip install pre-commit

# Gitleaks
brew install gitleaks  # or download from GitHub releases
```

### Setup Pre-commit Hooks

```bash
# Install pre-commit hooks
pre-commit install

# Run manually on all files
pre-commit run --all-files
```

## Vulnerable Examples

### Terraform Vulnerabilities

The vulnerable Terraform configuration ([terraform/vulnerable/main.tf](terraform/vulnerable/main.tf)) includes:

1. **Unencrypted EBS volumes**
   - Root volume has `encrypted = false`
   - **Risk**: Data at rest is not protected

2. **IMDSv1 enabled**
   - Metadata service allows `http_tokens = "optional"`
   - **Risk**: SSRF attacks can steal IAM credentials

3. **Overly permissive security groups**
   - SSH (port 22) open to `0.0.0.0/0`
   - RDP (port 3389) open to `0.0.0.0/0`
   - **Risk**: Unauthorized access from internet

4. **Hardcoded secrets**
   - Database passwords and API keys in user_data
   - **Risk**: Secrets exposed in state files and logs

5. **Public S3 buckets**
   - Public access blocks disabled
   - **Risk**: Data leakage

6. **Missing monitoring**
   - Detailed monitoring disabled
   - **Risk**: Limited visibility into instance metrics

### Kubernetes Vulnerabilities

The vulnerable Kubernetes manifest ([kubernetes/vulnerable/nginx-deployment.yaml](kubernetes/vulnerable/nginx-deployment.yaml)) includes:

1. **Latest tag usage**
   - `image: nginx:latest`
   - **Risk**: Unpredictable deployments, potential vulnerabilities

2. **Running as root**
   - No `runAsNonRoot` or `securityContext`
   - **Risk**: Container breakout can compromise node

3. **No resource limits**
   - Missing CPU/memory limits
   - **Risk**: Resource exhaustion attacks

4. **Missing health checks**
   - No readiness or liveness probes
   - **Risk**: Unhealthy pods receive traffic

5. **Secrets in ConfigMaps**
   - Sensitive data in plaintext ConfigMaps
   - **Risk**: Secrets easily accessible

6. **Overly permissive RBAC**
   - Wildcard permissions (`*`) on apiGroups, resources, verbs
   - **Risk**: Privilege escalation

7. **Allow-all NetworkPolicy**
   - Empty ingress/egress rules
   - **Risk**: No network segmentation

8. **LoadBalancer service**
   - Direct internet exposure
   - **Risk**: Increased attack surface

## Security Policies

### OPA Policies for Terraform

The OPA policies ([policies/terraform/opa/ec2_security.rego](policies/terraform/opa/ec2_security.rego)) check for:

- ✅ EC2 instances must have encrypted volumes
- ✅ EC2 instances must use IMDSv2
- ✅ Security groups must not allow SSH/RDP from 0.0.0.0/0
- ✅ S3 buckets must block public access
- ✅ No hardcoded secrets in user_data
- ⚠️  EC2 instances should have detailed monitoring
- ⚠️  S3 buckets should use KMS encryption (not just AES256)

### OPA Policies for Kubernetes

The OPA policies ([policies/kubernetes/opa/nginx_security.rego](policies/kubernetes/opa/nginx_security.rego)) check for:

- ✅ Containers must not use `latest` tags
- ✅ Containers must not run as root
- ✅ Containers must define resource limits
- ✅ ConfigMaps must not contain sensitive data
- ✅ RBAC must not use wildcard permissions
- ✅ NetworkPolicies must not allow all traffic
- ✅ No privileged containers
- ✅ No host network/PID/IPC access
- ⚠️  Containers should have health probes
- ⚠️  Services should use ClusterIP instead of LoadBalancer
- ⚠️  Avoid default service accounts

## Running Security Scans

### Scan Terraform

```bash
# Format check
terraform fmt -check -recursive terraform/

# TFLint
tflint --config .tflint.hcl terraform/vulnerable/

# Trivy
trivy config terraform/vulnerable/

# OPA (requires terraform plan first)
cd terraform/vulnerable
terraform init
terraform plan -out=tfplan.binary
terraform show -json tfplan.binary > tfplan.json
opa eval -i tfplan.json -d ../../policies/terraform/opa/ "data.terraform.ec2_security.deny" --format pretty
opa eval -i tfplan.json -d ../../policies/terraform/opa/ "data.terraform.ec2_security.warn" --format pretty
```

### Scan Kubernetes

```bash
# Kubeconform validation
kubeconform -summary kubernetes/vulnerable/nginx-deployment.yaml

# Trivy
trivy config kubernetes/vulnerable/

# OPA
opa eval -i kubernetes/vulnerable/nginx-deployment.yaml -d policies/kubernetes/opa/ "data.kubernetes.nginx_security.deny" --format pretty
opa eval -i kubernetes/vulnerable/nginx-deployment.yaml -d policies/kubernetes/opa/ "data.kubernetes.nginx_security.warn" --format pretty
```

### Secret Scanning

```bash
# Gitleaks
gitleaks detect --source . --verbose

# Trivy secret scan
trivy fs --scanners secret .
```

## CI/CD Integration

The GitHub Actions workflow ([.github/workflows/security-scan.yml](.github/workflows/security-scan.yml)) runs automatically on:

- Pull requests to `main` or `develop`
- Pushes to `main` or `develop`
- Manual workflow dispatch

### Workflow Jobs

1. **terraform-security**
   - Runs terraform fmt, validate
   - Runs TFLint
   - Runs OPA policy checks
   - Runs Trivy IaC scan

2. **kubernetes-security**
   - Runs Kubeconform validation
   - Runs OPA policy checks
   - Runs Trivy K8s scan

3. **comment-pr**
   - Posts scan results as PR comments
   - Includes all findings organized by tool

4. **security-summary**
   - Provides high-level summary

### Example PR Comment

When a PR is created, the workflow automatically posts results:

```markdown
## 🔒 Shift-Left Security Scan Results

### 📋 Terraform Security Scan
- TFLint: 3 issues found
- OPA: 8 policy violations
- Trivy: 12 misconfigurations

### ☸️ Kubernetes Security Scan
- Kubeconform: Valid
- OPA: 15 policy violations
- Trivy: 18 misconfigurations

🎯 Shift-Left Principle: Catch security issues early!
```

## Pre-commit Hooks

Pre-commit hooks run automatically before each commit to catch issues locally.

### Configured Hooks

- **File checks**: Trailing whitespace, EOF, merge conflicts
- **Secret detection**: Gitleaks, detect-secrets
- **Terraform**: Format, validate, TFLint, Trivy
- **YAML**: yamllint, schema validation
- **OPA**: opa-fmt, opa-check
- **Markdown**: markdownlint

### Usage

```bash
# Install hooks (one time)
pre-commit install

# Run manually on all files
pre-commit run --all-files

# Run on specific files
pre-commit run --files terraform/vulnerable/main.tf

# Skip hooks (not recommended)
git commit --no-verify
```

## Secure Examples

### Secure Terraform

The secure Terraform example ([terraform/secure/main.tf](terraform/secure/main.tf)) demonstrates:

- ✅ Encrypted EBS volumes with KMS
- ✅ IMDSv2 enforcement
- ✅ Restricted security groups
- ✅ Secrets stored in AWS Secrets Manager
- ✅ IAM roles and instance profiles
- ✅ S3 bucket encryption with KMS
- ✅ S3 versioning and logging
- ✅ Public access blocks enabled
- ✅ Detailed monitoring
- ✅ Proper tagging

### Secure Kubernetes

The secure Kubernetes example ([kubernetes/secure/nginx-deployment.yaml](kubernetes/secure/nginx-deployment.yaml)) demonstrates:

- ✅ Specific image tags (e.g., `nginx:1.25.3`)
- ✅ Pod and container security contexts
- ✅ `runAsNonRoot` enforced
- ✅ Resource limits and requests
- ✅ Readiness, liveness, and startup probes
- ✅ Secrets instead of ConfigMaps
- ✅ Dedicated service accounts
- ✅ Restrictive RBAC
- ✅ Network policies with specific rules
- ✅ PodDisruptionBudget
- ✅ HorizontalPodAutoscaler
- ✅ Read-only root filesystem
- ✅ Capability dropping

## Additional Shift-Left Recommendations

### 1. IDE Integration

Integrate security scanning directly into your IDE:

- **VS Code**: Install TFLint, YAML extensions
- **IntelliJ**: Use Terraform plugin with built-in validation
- **Vim/Neovim**: Configure LSP with terraform-ls

### 2. Infrastructure Cost Estimation

Add cost estimation tools to prevent budget surprises:

```bash
# Infracost
infracost breakdown --path terraform/vulnerable/
```

### 3. Dependency Scanning

Scan third-party dependencies:

```bash
# Terraform modules
terraform-docs .

# Container images
trivy image nginx:1.25.3
```

### 4. Secret Management

Use proper secret management:

- **AWS**: Secrets Manager, Parameter Store
- **Kubernetes**: External Secrets Operator, Sealed Secrets
- **HashiCorp Vault**: Universal secret management

### 5. Policy as Code

Expand OPA policies to cover:

- Cost limits (instance types, storage sizes)
- Compliance requirements (HIPAA, PCI-DSS, SOC2)
- Naming conventions
- Required tags
- Geographic restrictions

### 6. Security Training

- Run regular security workshops
- Share vulnerability examples with team
- Celebrate security champions
- Gamify security with CTF-style challenges

### 7. Shift-Right Practices

Continue security in production:

- Runtime security monitoring (Falco, Sysdig)
- Cloud Security Posture Management (CSPM)
- Security Information and Event Management (SIEM)
- Regular penetration testing
- Bug bounty programs

### 8. Documentation

- Document security requirements
- Create runbooks for incident response
- Maintain security architecture diagrams
- Keep vulnerability disclosure policy updated

## Contributing

This is a demonstration project for educational purposes. Feel free to:

- Add more vulnerable examples
- Expand OPA policies
- Add support for other IaC tools (CloudFormation, Pulumi, CDK)
- Improve CI/CD workflows
- Add more shift-left tools

## License

MIT License - Feel free to use this for education, training, or workshops.

## Resources

### Documentation

- [Terraform Security Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices/index.html)
- [Kubernetes Security](https://kubernetes.io/docs/concepts/security/)
- [OPA Policy Reference](https://www.openpolicyagent.org/docs/latest/policy-reference/)
- [AWS Security Best Practices](https://docs.aws.amazon.com/security/)

### Tools

- [Trivy](https://github.com/aquasecurity/trivy)
- [OPA](https://github.com/open-policy-agent/opa)
- [TFLint](https://github.com/terraform-linters/tflint)
- [Pre-commit](https://github.com/pre-commit/pre-commit)
- [Gitleaks](https://github.com/gitleaks/gitleaks)

### Learning

- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [CIS Benchmarks](https://www.cisecurity.org/cis-benchmarks/)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)

---

**Remember**: Security is not a one-time activity but a continuous process. Start early, automate everything, and shift left!
