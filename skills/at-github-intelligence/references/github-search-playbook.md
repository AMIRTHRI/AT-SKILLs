# GitHub Search Playbook

1. Translate the request into an outcome, environment, constraints, and domain.
2. Build query families: exact feature, synonyms, implementation/language, ecosystem, alternatives, and dependencies.
3. Search repository metadata and code separately; code search may have index and permission limits.
4. Paginate until exhausted or a documented cap; record query, pages, result count, and timestamp.
5. Deduplicate forks, mirrors, renamed projects, and archived copies.
6. Expand high-value candidates through dependencies, topics, maintainers, releases, and references.
7. Never claim an exhaustive scan of all GitHub.
