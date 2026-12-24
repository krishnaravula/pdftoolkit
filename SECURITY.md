# Security Policy

PDF Tools processes documents locally on Android. Please do not include document contents, passwords, personal data, or private file paths in a report.

## Supported Versions

| Version | Supported |
| --- | --- |
| 2.x | Yes |
| 1.x | Best effort |
| < 1.0 | No |

## Reporting a Vulnerability

Please report suspected vulnerabilities privately through [GitHub's private vulnerability reporting](https://github.com/krishnaravula/pdftoolkit/security/advisories/new). If that form is unavailable, contact the repository owner through the email listed on the owner's GitHub profile.

Do not open a public issue for an undisclosed vulnerability.

Please include the affected version, Android version/device, reproduction steps, impact, and any safe proof of concept. You can expect an acknowledgement within 7 days and a follow-up when the report is triaged.

## Security controls

PDF Tools is local-first. Imported PDFs are bounded before they are copied into
app-private storage, and PDF/image operations apply consistent byte, page,
pixel, and input-count budgets to reduce denial-of-service and out-of-memory
risk from hostile documents.

The local database is encrypted using a key stored through Android secure
storage. Reusable signature data is encrypted with authenticated AES-GCM. These
controls protect new writes; users should still treat an unlocked device and
its backups as sensitive.

Release workflows pin third-party actions to commit SHAs, generate an SBOM,
request build-provenance attestations, and run OSV dependency scanning. Pull
requests require independent review and CODEOWNERS approval in the protected
default branch ruleset.
