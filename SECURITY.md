# Security Policy

## Purpose

This repository contains **intentionally vulnerable** Infrastructure as Code (IaC) examples for educational purposes. The vulnerabilities are designed to demonstrate common security misconfigurations and how to detect them using shift-left security practices.

## ⚠️ Important Disclaimer

**DO NOT DEPLOY THE VULNERABLE EXAMPLES TO ANY ENVIRONMENT**

The configurations in the `vulnerable/` directories are intentionally insecure and should **NEVER** be used in:

- Production environments
- Development environments
- Testing environments
- Any cloud account with real data or production access

These examples are meant for:

- ✅ Educational purposes
- ✅ Security training
- ✅ Demonstrating security scanning tools
- ✅ Learning shift-left practices
- ✅ Policy-as-code demonstrations

## Vulnerability Disclosure

If you discover a security vulnerability in the **tooling, CI/CD pipeline, or documentation** (not the intentional vulnerabilities in examples), please report it by:

1. **Email**: Create a GitHub issue with the label `security` (this is a public educational repo)
2. **Include**:
   - Description of the vulnerability
   - Steps to reproduce
   - Potential impact
   - Suggested fix (if available)

## Known Vulnerabilities (By Design)

### Terraform Vulnerabilities

The following vulnerabilities exist in `terraform/vulnerable/`:

1. **CWE-311**: Missing Encryption of Sensitive Data
   - Unencrypted EBS volumes
   - S3 buckets with weak encryption

2. **CWE-259**: Use of Hard-coded Password
   - Secrets in user_data scripts
   - Hardcoded credentials

3. **CWE-284**: Improper Access Control
   - Overly permissive security groups (0.0.0.0/0)
   - Public S3 buckets
   - Missing IMDSv2 enforcement

4. **CWE-778**: Insufficient Logging
   - Missing S3 bucket logging
   - Disabled CloudWatch monitoring

### Kubernetes Vulnerabilities

The following vulnerabilities exist in `kubernetes/vulnerable/`:

1. **CWE-250**: Execution with Unnecessary Privileges
   - Containers running as root
   - Privileged containers
   - Overly permissive RBAC

2. **CWE-798**: Use of Hard-coded Credentials
   - Secrets stored in ConfigMaps
   - Plaintext sensitive data

3. **CWE-400**: Uncontrolled Resource Consumption
   - Missing resource limits
   - No pod disruption budgets

4. **CWE-1188**: Insecure Default Initialization
   - Using `latest` image tags
   - Default service accounts

5. **CWE-923**: Improper Restriction of Communication
   - Allow-all network policies
   - LoadBalancer exposing services to internet

## Secure Examples

All vulnerabilities listed above are addressed in the `secure/` directories:

- `terraform/secure/main.tf` - Demonstrates security best practices
- `kubernetes/secure/nginx-deployment.yaml` - Shows hardened Kubernetes configurations

## Security Scanning

This repository includes multiple security scanning tools:

### Static Analysis

- **Trivy**: Vulnerability and misconfiguration scanning
- **TFLint**: Terraform linting
- **Kubeconform**: Kubernetes manifest validation
- **OPA**: Custom policy enforcement

### Secret Detection

- **Gitleaks**: Secret scanning
- **detect-secrets**: Additional secret detection

### CI/CD Security

- GitHub Actions workflow with security gates
- Pre-commit hooks for local validation

## Compliance

The secure examples demonstrate compliance with:

- **CIS Benchmarks**: AWS Foundations and Kubernetes
- **NIST**: Basic security controls
- **OWASP**: Infrastructure security practices

## Security Best Practices

When using this repository for learning:

1. **Never deploy vulnerable examples**
2. **Use a dedicated learning AWS account** with strict cost controls
3. **Destroy all resources immediately** after testing
4. **Review secure examples** for best practices
5. **Understand why each vulnerability is dangerous**
6. **Test scanning tools** in your own projects

## Reporting False Positives

If security scanning tools report false positives in the **secure examples**, please:

1. Open a GitHub issue
2. Include:
   - Tool name and version
   - Full output
   - Explanation of why it's a false positive
   - Suggested fix

## Updates

This repository is maintained for educational purposes. Security best practices evolve, and we welcome contributions to:

- Add new vulnerability examples
- Update OPA policies
- Improve secure configurations
- Add support for new tools
- Update documentation

## License

This project is released under the MIT License for educational use.

## Resources

For more information on security best practices:

- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [CIS Benchmarks](https://www.cisecurity.org/cis-benchmarks/)
- [Kubernetes Security](https://kubernetes.io/docs/concepts/security/)
- [AWS Security Best Practices](https://aws.amazon.com/security/best-practices/)
- [Terraform Security](https://www.terraform.io/docs/cloud/guides/recommended-practices/index.html)

---

**Remember**: The best time to fix a security vulnerability is before it reaches production. Shift left!
