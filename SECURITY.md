# 🔒 Security Policy

## 🛡️ Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 1.0.x   | ✅ Actively supported |
| < 1.0   | ❌ Not supported |

## 🚨 Reporting a Vulnerability

If you discover a security vulnerability in SentinelXS, **please do not open a public issue**.

Instead, contact the maintainer privately:
- **Email:** (add your email)
- **Response time:** Within 72 hours

Please include:
- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

## 🎯 Scope

SentinelXS is a **read-only** auditing tool. It does not modify the system or transmit data.

Security concerns we care about:
- ✅ Command injection via crafted filenames or environment
- ✅ Path traversal in output directory handling
- ✅ False sense of security (missing critical checks)
- ✅ Privilege escalation possibilities

Out of scope:
- ❌ Attacks that require pre-existing root access
- ❌ Denial of service on the auditing machine itself

## 🙏 Acknowledgments

We thank all security researchers who help make SentinelXS safer.
