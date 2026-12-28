# Security Policy

## Supported Versions

Jidoka UI is not published on Hex. It is installed from Git tags, and the
latest tag is `v0.7.0`.

Fixes land on `main` and ship in the next tag. Earlier tags, including 0.6.0,
which predates the combined package, get no fixes. To get a fix, upgrade to the
newest tag.

Published security advisories identify the affected versions and the tag that
contains the fix.

See the list of
[published security advisories](https://github.com/agentjido/jidoka_ui/security/advisories).

## Report a Vulnerability

Report a suspected vulnerability with
[GitHub private vulnerability reporting](https://github.com/agentjido/jidoka_ui/security/advisories/new).

Do not report a vulnerability in a public issue, discussion, or pull request.

Include this information when possible:

- A clear description of the vulnerability
- The affected tags or commits
- Reproduction steps or a proof of concept
- The affected files, components, or functions
- The possible confidentiality, integrity, or availability impact
- Known workarounds or a proposed fix
- Whether you shared the information with another party
- Whether you want public credit

Do not include real API keys, access tokens, private prompts, or user data.

## What to Expect

We aim to acknowledge a report within two business days. We will assess its
scope and severity, keep the reporter informed of important changes, and
develop and test a fix in private.

We use coordinated vulnerability disclosure. We will agree on a public
disclosure date with the reporter and other coordinators. The date can depend
on severity, active exploitation, fix complexity, and downstream risk.

We can coordinate CVE assignment and publication with the Erlang Ecosystem
Foundation CVE Numbering Authority.

We will give public credit when the reporter requests it.

## Research Guidelines

Make a good-faith effort to:

- Avoid privacy violations
- Avoid service disruption or data destruction
- Access only the data that is necessary to demonstrate the vulnerability
- Keep vulnerability details private during the coordinated disclosure

We will not start legal action for good-faith security research that follows
this policy.

This project does not operate a bug bounty program or promise payment for
reports.
