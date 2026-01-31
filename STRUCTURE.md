# Project Structure

```
shift-left/
│
├── 📄 README.md                          # Main documentation
├── 📄 PROJECT_SUMMARY.md                 # Quick overview for blog/video
├── 📄 SECURITY.md                        # Security policy
├── 📄 CONTRIBUTING.md                    # Contribution guidelines
├── 📄 STRUCTURE.md                       # This file
│
├── ⚙️  Configuration Files
│   ├── .gitignore                        # Git ignore patterns
│   ├── .pre-commit-config.yaml          # Pre-commit hooks setup
│   ├── .tflint.hcl                      # TFLint configuration
│   ├── .yamllint.yaml                   # YAML linting rules
│   ├── trivy.yaml                       # Trivy scanner config
│   └── Makefile                         # Build automation commands
│
├── 🏗️  Infrastructure as Code
│   ├── terraform/
│   │   ├── vulnerable/
│   │   │   └── main.tf                  # ❌ Intentionally vulnerable Terraform
│   │   │                                #    - Unencrypted EBS volumes
│   │   │                                #    - IMDSv1 enabled
│   │   │                                #    - SSH/RDP open to 0.0.0.0/0
│   │   │                                #    - Hardcoded secrets
│   │   │                                #    - Public S3 buckets
│   │   │
│   │   └── secure/
│   │       └── main.tf                  # ✅ Secure Terraform with best practices
│   │                                    #    - Encrypted volumes with KMS
│   │                                    #    - IMDSv2 enforced
│   │                                    #    - Restricted security groups
│   │                                    #    - Secrets Manager integration
│   │                                    #    - S3 encryption & versioning
│   │
│   └── kubernetes/
│       ├── vulnerable/
│       │   └── nginx-deployment.yaml    # ❌ Vulnerable Kubernetes manifests
│       │                                #    - 'latest' image tags
│       │                                #    - Running as root
│       │                                #    - No resource limits
│       │                                #    - Secrets in ConfigMaps
│       │                                #    - Wildcard RBAC permissions
│       │                                #    - Allow-all NetworkPolicies
│       │
│       └── secure/
│           └── nginx-deployment.yaml    # ✅ Secure Kubernetes configuration
│                                        #    - Specific version tags
│                                        #    - Security contexts enforced
│                                        #    - Resource limits defined
│                                        #    - Secrets properly configured
│                                        #    - Restrictive RBAC
│                                        #    - Network segmentation
│
├── 📜 Security Policies (OPA)
│   └── policies/
│       ├── terraform/
│       │   └── opa/
│       │       └── ec2_security.rego    # OPA policies for Terraform
│       │                                # Checks for:
│       │                                # - Encrypted volumes
│       │                                # - IMDSv2 usage
│       │                                # - Security group restrictions
│       │                                # - S3 public access
│       │                                # - Hardcoded secrets
│       │                                # - Resource tagging
│       │
│       └── kubernetes/
│           └── opa/
│               └── nginx_security.rego  # OPA policies for Kubernetes
│                                        # Checks for:
│                                        # - Image tag restrictions
│                                        # - Security contexts
│                                        # - Resource limits
│                                        # - RBAC permissions
│                                        # - NetworkPolicy rules
│                                        # - Pod security standards
│
├── 🤖 CI/CD
│   └── .github/
│       └── workflows/
│           └── security-scan.yml        # GitHub Actions workflow
│                                        # Jobs:
│                                        # 1. terraform-security
│                                        # 2. kubernetes-security
│                                        # 3. comment-pr
│                                        # 4. security-summary
│
└── 🔧 Scripts
    └── scripts/
        ├── quick-start.sh              # Interactive demo menu
        │                               # - Tool installation check
        │                               # - Run various scans
        │                               # - View documentation
        │
        └── compare-scan-results.sh     # Compare vulnerable vs secure
                                        # - Side-by-side scanning
                                        # - Results comparison
                                        # - Improvement metrics

```

## File Purposes

### Documentation

| File | Purpose | Audience |
|------|---------|----------|
| README.md | Complete project guide | Developers, learners |
| PROJECT_SUMMARY.md | Quick reference for content creation | Blog/video creators |
| SECURITY.md | Vulnerability disclosure & warnings | Security teams |
| CONTRIBUTING.md | How to contribute | Contributors |
| STRUCTURE.md | Project organization | New users |

### Configuration

| File | Purpose | Tool |
|------|---------|------|
| .tflint.hcl | Terraform linting rules | TFLint |
| .yamllint.yaml | YAML formatting rules | yamllint |
| trivy.yaml | Security scanner config | Trivy |
| .pre-commit-config.yaml | Git hook automation | Pre-commit |
| Makefile | Build & scan commands | Make |

### Infrastructure Examples

| File | Type | Status | Count |
|------|------|--------|-------|
| terraform/vulnerable/main.tf | Terraform | ❌ Vulnerable | 12+ issues |
| terraform/secure/main.tf | Terraform | ✅ Secure | 0 critical issues |
| kubernetes/vulnerable/nginx-deployment.yaml | K8s | ❌ Vulnerable | 18+ issues |
| kubernetes/secure/nginx-deployment.yaml | K8s | ✅ Secure | 0 critical issues |

### Security Policies

| File | Language | Rules | Severity Levels |
|------|----------|-------|-----------------|
| policies/terraform/opa/ec2_security.rego | Rego | 14 | deny, warn |
| policies/kubernetes/opa/nginx_security.rego | Rego | 21 | deny, warn |

## Workflow Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                    Developer Workflow                            │
└─────────────────────────────────────────────────────────────────┘

1. Developer writes IaC code
   └─> terraform/vulnerable/main.tf or kubernetes/vulnerable/*.yaml

2. Pre-commit hooks run (before git commit)
   ├─> terraform fmt
   ├─> TFLint
   ├─> Gitleaks
   ├─> yamllint
   └─> OPA fmt

3. Developer commits and pushes
   └─> Creates Pull Request

4. GitHub Actions triggered
   ├─> terraform-security job
   │   ├─> terraform validate
   │   ├─> TFLint scan
   │   ├─> Trivy config scan
   │   └─> OPA policy evaluation
   │
   ├─> kubernetes-security job
   │   ├─> Kubeconform validation
   │   ├─> Trivy config scan
   │   └─> OPA policy evaluation
   │
   └─> comment-pr job
       └─> Posts results to PR

5. Developer reviews findings
   ├─> Fixes issues
   └─> Pushes updates (repeats from step 2)

6. Once approved
   └─> Merge to main
```

## Tool Integration Map

```
┌────────────────────┐
│   Source Code      │
│  *.tf  |  *.yaml   │
└──────┬─────────────┘
       │
       ├─────────────────────────────────────────────┐
       │                                             │
       ▼                                             ▼
┌──────────────┐                            ┌──────────────┐
│ Pre-commit   │                            │  CI/CD       │
│              │                            │  (GitHub     │
│ • TFLint     │                            │   Actions)   │
│ • Trivy      │                            │              │
│ • Gitleaks   │                            │ • TFLint     │
│ • yamllint   │                            │ • Trivy      │
│ • OPA fmt    │                            │ • OPA eval   │
└──────────────┘                            │ • Kubeconform│
                                            └──────────────┘
       │                                             │
       ▼                                             ▼
┌──────────────┐                            ┌──────────────┐
│ Local Reject │                            │  PR Comment  │
│ Bad Commits  │                            │  with Results│
└──────────────┘                            └──────────────┘
```

## Scanning Coverage Matrix

| Asset Type | TFLint | Trivy | OPA | Kubeconform | Gitleaks |
|------------|--------|-------|-----|-------------|----------|
| Terraform  | ✅     | ✅    | ✅  | ❌          | ✅       |
| Kubernetes | ❌     | ✅    | ✅  | ✅          | ✅       |
| Secrets    | ❌     | ✅    | ❌  | ❌          | ✅       |

## Quick Command Reference

```bash
# Initial Setup
make install              # Install tools (macOS)
make setup-pre-commit     # Setup git hooks

# Running Scans
make scan                 # Scan everything
make scan-terraform       # Terraform only
make scan-kubernetes      # Kubernetes only
make scan-secrets         # Secret scanning
make scan-secure          # Scan secure examples

# Policy Management
make validate-opa         # Validate OPA syntax
make test-opa            # Test OPA policies

# Utilities
make clean               # Clean generated files
make demo                # Quick demo
make pre-commit-all      # Run all pre-commit checks

# Interactive
./scripts/quick-start.sh           # Interactive menu
./scripts/compare-scan-results.sh  # Compare results
```

## File Count Summary

```
📊 Statistics:
   - Terraform files: 2 (vulnerable + secure)
   - Kubernetes files: 2 (vulnerable + secure)
   - OPA policy files: 2 (Terraform + Kubernetes)
   - Configuration files: 6
   - Documentation files: 5
   - Scripts: 2
   - GitHub Actions workflows: 1

   Total security checks: 35+ policy rules
   Total vulnerabilities demonstrated: 30+
   Total tools integrated: 6+
```

---

**Navigation Tips:**

- Start with [README.md](README.md) for full documentation
- Use [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md) for quick reference
- Run `./scripts/quick-start.sh` for interactive demo
- Check [SECURITY.md](SECURITY.md) before deploying anything
