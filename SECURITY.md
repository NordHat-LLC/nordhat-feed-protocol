# Security Policy

## Supported versions

| Version | Supported |
| --- | --- |
| `0.1.x` | Yes |
| older | No |

Protocol V1 (`1.0.0`) is the only protocol version in scope.

## Reporting a vulnerability

Report privately. Do not open a public issue for a security problem.

Use GitHub's private vulnerability reporting on this repository:

    https://github.com/NordHat-LLC/nordhat-feed-protocol/security/advisories/new

Please include the affected version, a description of the impact, and a minimal
reproduction — ideally a JSON payload and the parsing call that mishandles it.

NordHat aims to acknowledge a report within 5 business days. Once a fix is
released, the reporter is credited in the advisory unless they prefer otherwise.

## Threat model

This package is a pure data-contract library. It has no runtime dependencies, no
network access, no file system access, no credential handling and no code
generation or evaluation. It parses untrusted JSON into validated value objects.

Security-relevant defects are therefore, in practice:

- a malformed or hostile payload that is **accepted** when it should be rejected
  — for example an unknown unit, an out-of-range dry matter, a non-UUID
  `feedId`, or an unsupported `protocolVersion` that parses anyway;
- a payload that causes unbounded resource consumption during parsing;
- any silent coercion, conversion or defaulting that changes a nutritional value
  without the caller's knowledge.

A rejection of valid-looking-but-underspecified input is intended behaviour, not
a defect. This protocol fails closed by design.

## Out of scope

Transport security, storage encryption, authentication, authorization and access
control belong to the applications that consume this package. This repository
distributes no service, no endpoint and no credential.
