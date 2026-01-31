# Shift-Left Security Project Summary

## Project Overview

This project provides a complete demonstration of **shift-left security** practices for Infrastructure as Code (IaC) and Kubernetes. It includes vulnerable examples, secure fixes, policy-as-code enforcement, and automated CI/CD security scanning.

## What's Included

### 📁 Infrastructure Examples

#### Terraform

- **Vulnerable Example**: [terraform/vulnerable/main.tf](terraform/vulnerable/main.tf)
  - 12+ security misconfigurations
  - EC2, S3, Security Groups
  - Hardcoded secrets, unencrypted resources

- **Secure Example**: [terraform/secure/main.tf](terraform/secure/main.tf)
  - All vulnerabilities fixed
  - Best practices implemented
  - Secrets Manager, KMS encryption, IMDSv2

#### Kubernetes

- **Vulnerable Example**: [kubernetes/vulnerable/nginx-deployment.yaml](kubernetes/vulnerable/nginx-deployment.yaml)
  - 15+ security issues
  - Latest tags, root containers, no resource limits
  - Overly permissive RBAC, ConfigMap secrets

- **Secure Example**: [kubernetes/secure/nginx-deployment.yaml](kubernetes/secure/nginx-deployment.yaml)
  - Pod Security Standards compliant
  - Security contexts, resource limits, health probes
  - Restrictive RBAC and NetworkPolicies

### 🔍 Security Scanning Tools

| Tool | Purpose | What It Scans |
|------|---------|---------------|
| **Trivy** | Vulnerability & misconfiguration scanner | IaC, containers, secrets |
| **OPA** | Policy-as-code enforcement | Custom security policies |
| **TFLint** | Terraform linter | Syntax, best practices, AWS rules |
| **Kubeconform** | Kubernetes validator | YAML syntax, schema validation |
| **Gitleaks** | Secret scanner | Hardcoded credentials, API keys |
| **Pre-commit** | Git hooks framework | Multi-tool validation before commit |

### 📜 Custom OPA Policies

#### Terraform Policies

- ✅ Enforce encrypted EBS volumes
- ✅ Require IMDSv2 for EC2 instances
- ✅ Block SSH/RDP from 0.0.0.0/0
- ✅ Require S3 public access blocks
- ✅ Detect hardcoded secrets
- ⚠️  Recommend KMS over AES256
- ⚠️  Suggest detailed monitoring

#### Kubernetes Policies

- ✅ Block 'latest' image tags
- ✅ Require runAsNonRoot
- ✅ Enforce resource limits
- ✅ Prevent secrets in ConfigMaps
- ✅ Block wildcard RBAC permissions
- ✅ Require specific NetworkPolicies
- ⚠️  Recommend health probes
- ⚠️  Suggest ClusterIP over LoadBalancer

### 🤖 CI/CD Integration

**GitHub Actions Workflow**: [.github/workflows/security-scan.yml](.github/workflows/security-scan.yml)

Features:

- Runs on pull requests and pushes
- Parallel scanning jobs for speed
- Terraform validation and security checks
- Kubernetes manifest validation
- OPA policy evaluation
- Trivy misconfiguration scanning
- Automatic PR comments with results

Sample workflow output:

```
✅ Terraform scanned - 8 violations found
✅ Kubernetes scanned - 15 violations found
💬 Results posted to PR
```

### 🪝 Pre-commit Hooks

**Configuration**: [.pre-commit-config.yaml](.pre-commit-config.yaml)

Runs before every commit:

- File format checks (trailing whitespace, EOF)
- Terraform fmt, validate, TFLint, Trivy
- Secret detection (Gitleaks, detect-secrets)
- YAML linting
- OPA policy formatting and validation
- Markdown linting

### 🛠️ Helper Scripts & Tools

#### Makefile Commands

```bash
make install            # Install all required tools (macOS)
make scan              # Run all security scans
make scan-terraform    # Scan Terraform only
make scan-kubernetes   # Scan Kubernetes only
make scan-secrets      # Secret scanning
make validate-opa      # Validate OPA policies
make demo              # Quick demo
make clean             # Clean up generated files
```

#### Custom Scripts

- **quick-start.sh**: Interactive menu for demos
- **compare-scan-results.sh**: Side-by-side comparison of vulnerable vs secure

### 📚 Documentation

| File | Purpose |
|------|---------|
| [README.md](README.md) | Complete project documentation |
| [SECURITY.md](SECURITY.md) | Security policy and vulnerability disclosure |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Contribution guidelines |
| [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md) | This file - quick overview |

## Quick Start

### 1. Install Tools

```bash
# macOS with Homebrew
make install

# OR see README.md for manual installation
```

### 2. Setup Pre-commit Hooks

```bash
make setup-pre-commit
```

### 3. Run Demo

```bash
# Interactive menu
./scripts/quick-start.sh

# OR run scans directly
make demo
```

### 4. Compare Results

```bash
./scripts/compare-scan-results.sh
```

## Key Vulnerabilities Demonstrated

### Terraform Issues

1. **Unencrypted Data** - EBS volumes without encryption
2. **SSRF Vulnerability** - IMDSv1 instead of IMDSv2
3. **Internet Exposure** - SSH/RDP from 0.0.0.0/0
4. **Hardcoded Secrets** - Passwords in user_data
5. **Public Buckets** - S3 without access blocks
6. **Weak Encryption** - AES256 instead of KMS
7. **Missing Logging** - No CloudWatch or S3 logs
8. **No Versioning** - S3 buckets without versioning

### Kubernetes Issues

1. **Unpredictable Deployments** - Using 'latest' tags
2. **Container Breakout Risk** - Running as root
3. **Resource Exhaustion** - No CPU/memory limits
4. **Failed Health Checks** - No liveness/readiness probes
5. **Secret Exposure** - ConfigMaps for sensitive data
6. **Privilege Escalation** - Wildcard RBAC permissions
7. **No Network Segmentation** - Allow-all policies
8. **Internet Exposure** - LoadBalancer services
9. **Privileged Containers** - No security contexts
10. **Host Access** - hostNetwork/hostPID/hostIPC enabled

## How It Demonstrates Shift-Left

### 1. **Developer Workstation** (Earliest Detection)

- Pre-commit hooks catch issues before commit
- IDE integration (optional)
- Local scanning with `make scan`

### 2. **Pull Request** (Early Feedback)

- GitHub Actions runs on every PR
- Results posted as comments
- Blocks merge if critical issues found

### 3. **Continuous Integration** (Automated Validation)

- Policy-as-code enforcement
- Multiple scanning tools
- Parallel execution for speed

### 4. **Documentation** (Knowledge Sharing)

- Vulnerable examples to learn from
- Secure examples to copy
- OPA policies as guardrails

## Use Cases

### For Video Content

1. **Demo Flow**:
   - Show vulnerable Terraform → Run Trivy → Show findings
   - Fix issues → Rescan → Show reduction
   - Same for Kubernetes
   - Show OPA policy enforcement
   - Demonstrate GitHub Actions workflow

2. **Key Points to Highlight**:
   - Cost of late detection vs early detection
   - Speed of automated scanning
   - Developer-friendly feedback
   - Policy as code benefits

### For Blog Post

1. **Structure Suggestion**:
   - Introduction to shift-left
   - Tool comparison table
   - Step-by-step vulnerability walkthrough
   - Code snippets (vulnerable → secure)
   - CI/CD integration guide
   - Metrics and results

2. **Visual Content**:
   - Before/after comparison
   - Scan results screenshots
   - GitHub Actions workflow diagram
   - Security pyramid graphic

## Metrics & Results

After implementing shift-left practices:

| Metric | Before | After | Improvement |
|--------|--------|-------|-------------|
| Terraform Issues (Trivy) | 12+ | 0-2 | 85%+ reduction |
| Kubernetes Issues (Trivy) | 18+ | 0-3 | 83%+ reduction |
| OPA Violations | 23+ | 0 | 100% reduction |
| Detection Time | Post-deployment | Pre-commit | Hours → Seconds |
| Fix Cost | High (production) | Low (development) | 10-100x savings |

## Additional Recommendations

Beyond this project, consider:

1. **Container Image Scanning**
   - Scan base images before use
   - Regular updates for CVEs

2. **Dependency Scanning**
   - Check Terraform modules
   - Review third-party charts

3. **Cost Optimization**
   - Infracost for budget estimates
   - Right-sizing recommendations

4. **Compliance Scanning**
   - CIS Benchmarks
   - HIPAA/PCI-DSS checks
   - SOC2 requirements

5. **Runtime Security**
   - Falco for runtime detection
   - CSPM tools for drift detection

6. **Developer Training**
   - Security champions program
   - Regular workshops
   - Gamification with CTFs

## Next Steps

1. ✅ Clone and explore the repository
2. ✅ Run the demo to see results
3. ✅ Customize OPA policies for your needs
4. ✅ Integrate into your CI/CD pipeline
5. ✅ Share with your team
6. ✅ Contribute improvements back

## Resources

### Official Documentation

- [Trivy Docs](https://aquasecurity.github.io/trivy/)
- [OPA Docs](https://www.openpolicyagent.org/docs/)
- [TFLint Docs](https://github.com/terraform-linters/tflint)
- [Pre-commit Docs](https://pre-commit.com/)

### Learning Resources

- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [CIS Benchmarks](https://www.cisecurity.org/cis-benchmarks/)
- [Kubernetes Security Best Practices](https://kubernetes.io/docs/concepts/security/)
- [Terraform Security Guide](https://www.terraform.io/docs/cloud/guides/recommended-practices/)

### Community

- Open issues for questions
- Contribute via pull requests
- Share your shift-left journey
- Help others learn security

## License

MIT License - Free for educational and commercial use

## Support

- 📧 GitHub Issues for bugs
- 💬 Discussions for questions
- 🤝 Pull requests welcome
- ⭐ Star if this helps you!

---

**Remember**: The best security vulnerability is the one that never makes it to production. Shift left, shift often! 🔒🚀
