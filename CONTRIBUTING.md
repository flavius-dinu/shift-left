# Contributing to Shift-Left Security Examples

Thank you for your interest in contributing to this project! This repository is designed to help developers learn about shift-left security practices through practical examples.

## How to Contribute

### Types of Contributions Welcome

1. **New Vulnerability Examples**
   - Add new types of misconfigurations
   - Include real-world scenarios
   - Ensure they're detectable by at least one scanning tool

2. **Enhanced Security Policies**
   - Improve existing OPA policies
   - Add new policy checks
   - Better error messages and documentation

3. **Additional IaC Tools**
   - CloudFormation examples
   - Pulumi code
   - AWS CDK examples
   - Azure Resource Manager templates
   - Google Cloud Deployment Manager

4. **More Security Tools**
   - Checkov integration
   - Snyk examples
   - Terrascan policies
   - kube-score configurations

5. **Documentation Improvements**
   - Fix typos and errors
   - Add more explanations
   - Include diagrams
   - Add video tutorials or links

6. **CI/CD Enhancements**
   - GitLab CI examples
   - Azure DevOps pipelines
   - Jenkins configurations
   - CircleCI examples

## Getting Started

### Prerequisites

1. Fork the repository
2. Clone your fork:

   ```bash
   git clone https://github.com/YOUR-USERNAME/shift-left.git
   cd shift-left
   ```

3. Install dependencies:

   ```bash
   make install  # macOS
   # OR manually install tools listed in README.md
   ```

4. Set up pre-commit hooks:

   ```bash
   make setup-pre-commit
   ```

### Making Changes

1. Create a new branch:

   ```bash
   git checkout -b feature/your-feature-name
   ```

2. Make your changes following our guidelines below

3. Test your changes:

   ```bash
   make scan  # Run security scans
   make validate-opa  # Validate OPA policies
   ```

4. Commit your changes:

   ```bash
   git add .
   git commit -m "Description of your changes"
   ```

5. Push to your fork:

   ```bash
   git push origin feature/your-feature-name
   ```

6. Create a Pull Request

## Contribution Guidelines

### For Vulnerable Examples

When adding vulnerable configurations:

1. **Document the vulnerability**
   - Add comments explaining what's wrong
   - Reference CWE numbers when applicable
   - Include CVSS score if relevant

2. **Make it realistic**
   - Base it on real-world mistakes
   - Avoid contrived or unrealistic scenarios

3. **Ensure detectability**
   - At least one tool should catch it
   - Add corresponding OPA policy if needed

4. **Update documentation**
   - Add to vulnerability list in README.md
   - Update SECURITY.md if needed

Example:

```hcl
# Bad: Security group allows unrestricted SSH access
# CWE-284: Improper Access Control
# This is a common misconfiguration that exposes systems to brute force attacks
resource "aws_security_group" "vulnerable" {
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # VULNERABLE: Allows SSH from anywhere
  }
}
```

### For Secure Examples

When adding secure configurations:

1. **Follow best practices**
   - Use current security standards
   - Reference official documentation
   - Include defense-in-depth

2. **Add explanatory comments**
   - Explain WHY something is secure
   - Link to resources for learning more

3. **Keep it practical**
   - Balance security with usability
   - Explain trade-offs when they exist

Example:

```hcl
# Good: Restrict SSH to specific CIDR blocks
# Following CIS AWS Foundations Benchmark 4.1 and 4.2
resource "aws_security_group" "secure" {
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.trusted_cidr]  # SECURE: Only allow from trusted networks
    description = "SSH access from trusted network only"
  }
}
```

### For OPA Policies

When writing or updating OPA policies:

1. **Clear violation messages**

   ```rego
   deny contains msg if {
       some instance in get_resources("aws_instance")
       instance.change.after.monitoring == false
       msg := sprintf(
           "EC2 instance '%s' does not have detailed monitoring enabled. Enable with monitoring = true for better observability.",
           [instance.address]
       )
   }
   ```

2. **Use appropriate severity**
   - `deny` for security violations
   - `warn` for best practice recommendations

3. **Test your policies**

   ```bash
   opa test policies/terraform/opa/
   ```

4. **Format consistently**

   ```bash
   opa fmt -w policies/
   ```

### For Documentation

1. **Use clear language**
   - Avoid jargon when possible
   - Explain technical terms
   - Include examples

2. **Keep it organized**
   - Use consistent headings
   - Add table of contents for long docs
   - Use code blocks with syntax highlighting

3. **Include visuals**
   - Diagrams for complex concepts
   - Screenshots for tool output
   - ASCII art for simple visualizations

## Code Style

### Terraform

- Use 2 spaces for indentation
- Run `terraform fmt` before committing
- Include descriptions for all resources
- Use meaningful variable names

### Kubernetes

- Use 2 spaces for indentation (YAML)
- Follow Kubernetes naming conventions
- Include labels and annotations
- Use namespace isolation

### OPA/Rego

- Use descriptive rule names
- Include helper functions for reusability
- Add comments for complex logic
- Format with `opa fmt`

### Shell Scripts

- Use `#!/bin/bash` shebang
- Include error handling (`set -e`)
- Add comments for complex commands
- Make scripts executable

## Testing

Before submitting a PR:

1. **Run all scans**

   ```bash
   make scan
   ```

2. **Validate OPA policies**

   ```bash
   make validate-opa
   ```

3. **Run pre-commit checks**

   ```bash
   pre-commit run --all-files
   ```

4. **Test the comparison script**

   ```bash
   ./scripts/compare-scan-results.sh
   ```

## Pull Request Process

1. **Update documentation**
   - README.md if adding features
   - SECURITY.md if adding vulnerabilities
   - Comments in code

2. **Add yourself to contributors**
   - We appreciate all contributions!

3. **Describe your changes**
   - What problem does it solve?
   - What did you add/change?
   - Any breaking changes?

4. **Link related issues**
   - Reference issue numbers
   - Use keywords like "Fixes #123"

5. **Wait for review**
   - Address feedback promptly
   - Be open to suggestions
   - Maintainers will merge when ready

## Questions or Need Help?

- Open an issue for questions
- Tag with `question` label
- Check existing issues first
- Be respectful and patient

## Code of Conduct

### Our Pledge

We are committed to providing a welcoming and inspiring community for all:

- ✅ Be respectful and inclusive
- ✅ Welcome newcomers
- ✅ Accept constructive criticism
- ✅ Focus on what's best for the community
- ❌ No harassment or trolling
- ❌ No personal attacks
- ❌ No publishing others' private information

## Recognition

Contributors will be:

- Listed in project documentation
- Credited in release notes
- Acknowledged in the community

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

Thank you for helping make security more accessible to everyone! 🔒🚀
