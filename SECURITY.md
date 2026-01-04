# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 0.x.x   | :white_check_mark: |

## Reporting a Vulnerability

We take the security of Synapse seriously. If you discover a security vulnerability, please follow these steps:

### 1. Do Not Create a Public Issue

Please **do not** report security vulnerabilities through public GitHub issues, discussions, or pull requests.

### 2. Report Privately

Instead, please report security vulnerabilities through one of these channels:

- **GitHub Security Advisories**: Use the ["Report a vulnerability"](https://github.com/hassan123789/synapse/security/advisories/new) button in the Security tab
- **Email**: security@example.com (replace with actual contact)

### 3. What to Include

Please include as much of the following information as possible:

- Type of issue (e.g., buffer overflow, SQL injection, cross-site scripting, etc.)
- Full paths of source file(s) related to the issue
- Location of the affected source code (tag/branch/commit or direct URL)
- Step-by-step instructions to reproduce the issue
- Proof-of-concept or exploit code (if possible)
- Impact of the issue, including how an attacker might exploit it

### 4. Response Timeline

- **Initial Response**: Within 48 hours
- **Status Update**: Within 7 days
- **Fix Timeline**: Depends on severity (Critical: 7 days, High: 30 days, Medium: 90 days)

## Security Measures

This project implements the following security measures:

### Dependency Management

- **Dependabot**: Automated dependency updates for security patches
- **SBOM Generation**: Software Bill of Materials for supply chain transparency

### Code Quality

- **Static Analysis**: very_good_analysis lint rules
- **Test Coverage**: 90%+ test coverage requirement

### Data Protection

- **Local Storage**: All data stored locally on user's device
- **Optional Cloud Sync**: Google Drive integration uses OAuth 2.0
- **No Telemetry**: No usage data collected without consent

## Security Best Practices for Contributors

1. Never commit secrets, API keys, or credentials
2. Use parameterized queries for database operations
3. Validate and sanitize all user inputs
4. Keep dependencies up to date
5. Follow the principle of least privilege

## Acknowledgments

We appreciate responsible disclosure and will acknowledge security researchers who report valid vulnerabilities (with their permission).
