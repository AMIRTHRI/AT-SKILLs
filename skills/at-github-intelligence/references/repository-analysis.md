# Repository Analysis Procedure

Inspect in this order:
1. Metadata: owner, visibility, default branch, archived state, language, topics, timestamps, license, stars/forks/issues.
2. Structure: root and relevant subtrees; identify entry points and generated/vendor content.
3. Documentation: README, docs, install guide, changelog, contribution and support policy.
4. Build manifests: package manifests/lockfiles, Cargo/Go/Gradle, Docker/Compose.
5. Source: entry points, configuration, authentication, network/process calls, persistence, error handling.
6. Quality: tests, lint/type checks, CI workflows, release automation.
7. Maintenance and security: commit cadence, releases, SECURITY.md, advisories, secret handling, dependency posture.

Evidence labels: VERIFIED (directly observed), INFERRED (reasoned from evidence), UNKNOWN (not checked/inaccessible). A directory listing does not prove source quality; do not execute untrusted code.
