# Security Policy

## Supported Versions

| Version | Supported          |
| :---    | :---               |
| 1.0.x   | :white_check_mark: |
| < 1.0   | :x:                |

---

## Reporting a Vulnerability

The Pseudotopia maintainers take security and integrity seriously. If you discover a security vulnerability or sensitive data leak in this repository, please report it responsibly:

1. **Do Not Open Public Issues**: Please avoid filing public GitHub issues regarding unpatched security vulnerabilities.
2. **Contact Maintainers**: Send a private report to the project repository maintainers via GitHub Private Vulnerability Reporting or contact the lead maintainers directly.
3. **Report Details**:
   - Description of the vulnerability.
   - Steps to reproduce or proof of concept.
   - Potential impact on client or server runtime environments.

---

## Security Practices for Contributors

- **Zero Secrets Policy**: Never commit credentials, private API keys, user tokens, internal IP addresses, or personal local filesystem paths.
- **Save File Validation**: Ensure `user://` deserialization using `FileAccess.get_var()` safely guards against untrusted payloads.
- **Dependency Hygiene**: Periodically review addons and imported third-party libraries for known vulnerabilities.
