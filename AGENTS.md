# Project Context

- This repository is a practical Secrets Management training application.
- Keep the Spring Boot Employee Service intentionally small and easy to explain.
- Use Java 21 and Maven Wrapper commands only; do not use a globally installed Maven.
- Use PostgreSQL 16 through Docker Compose with services exposed on localhost only.
- The initial baseline deliberately stores dummy database credentials in `application.properties`.
- Do not add environment-variable configuration, Docker Secrets, Vault, credential rotation, or other advanced secret-management approaches until a later training step explicitly requests them.
- Preserve the insecure baseline's educational intent while clearly labeling it as unsuitable for production.
