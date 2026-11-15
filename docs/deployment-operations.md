# Container release and deployment operations

## CI image pipeline

`.github/workflows/ci.yml` runs service builds, backend tests, and frontend
tests, lint, and production build. After that job succeeds, its image jobs
build and scan six images on pull requests and mainline pushes: Banking,
Identity, Customer, Notification, API Gateway, and frontend.

The image jobs fail on fixable `HIGH` or `CRITICAL` OS/library
vulnerabilities. Pull requests build and scan but do not publish. Mainline
pushes publish only after the test/build job and image scan pass, to GitHub
Container Registry as:

```text
ghcr.io/<owner>/<repository>:<service>-<commit-sha>
ghcr.io/<owner>/<repository>:<service>-latest
```

Node service runtime images omit the npm CLI; it is only needed in build stages.
The frontend runtime refreshes its Alpine `libxslt` package during image build.
Deployments must pin the immutable commit tag, not `latest`. GitHub Actions
uses the repository-provided `GITHUB_TOKEN`; no long-lived registry password is
required. AWS ECR provisioning and promotion are Phase 11 work.

## Runtime configuration

- Treat Compose as a local integration environment, not the production
  orchestrator.
- Supply database credentials, JWT signing key, and service-to-service secrets
  from a secret manager at runtime. Never use the development fallbacks in
  `docker-compose.yml` outside local development.
- Do not publish PostgreSQL, Banking, Identity, Customer, or Notification
  ports to public interfaces. Expose only the edge service behind TLS and an
  ingress/load balancer.
- Keep health checks enabled. Apply CPU/memory limits, replica counts,
  request timeouts, and graceful termination settings in the production
  orchestrator after measuring service requirements.
- Use a private database endpoint, least-privilege service identities, and
  encrypted backups. Do not copy production data into CI or local test runs.

## Release and rollback

1. Require CI, image scans, and code review to pass before release.
2. Record the commit SHA and use the matching immutable tag for every service;
   promote the same built artifact between environments.
3. Before any schema migration, take and verify a restorable backup or
   point-in-time recovery marker. Review whether the migration is backward
   compatible with both the current and previous application versions.
4. Apply migrations once using the designated migration process. Do not run
   concurrent migration jobs or roll back schema automatically with an
   application rollback.
5. Deploy the new immutable image set, wait for readiness checks, then verify
   registration/login, account operations, balances, and transaction history.
6. If checks fail, redeploy the previous immutable image set and verify health
   and financial reads. Preserve the database and volume; never use
   `docker compose down -v` as a rollback.
7. Roll back a migration only through a reviewed, tested migration plan. For
   destructive or non-reversible changes, restore to a verified recovery point
   under an explicit incident procedure and reconcile financial records before
   reopening traffic.

Production deployment is not approved by successful image publication alone.
Environment-specific networking, IAM, secrets, backups, scaling, and operational
ownership must be verified in Phase 11 before serving real users.
