# Elastic Beanstalk Platform Migration (AL2 to AL2023)

A deadline-driven migration of an Elastic Beanstalk estate from Amazon Linux 2 to Amazon Linux 2023, executed exclusively with Blue/Green deployments to guarantee zero-downtime cutover and instant rollback.

---

## Overview

Amazon Linux 2 reaches end of support, after which Elastic Beanstalk platform branches built on it stop receiving security updates and managed platform updates. This project documents the migration of a production Elastic Beanstalk estate of multiple applications across development, test, staging, and production environments to the AL2023 platform ahead of that deadline.

The work was scoped, sequenced, and executed as a controlled programme: every environment migrated via Blue/Green, validated against health checks, and only cut over once the green environment was confirmed healthy.

---

## Why Blue/Green, Every Time

Two viable upgrade strategies exist for an Elastic Beanstalk platform change: in-place managed update, or Blue/Green via environment clone and swap. This programme used Blue/Green for every environment without exception.

| Strategy | Rollback | Risk | Downtime |
|---|---|---|---|
| In-place platform update | Difficult, no clean revert | Higher: a failed update degrades the live environment | Possible |
| Blue/Green (clone + swap) | Instant: swap URLs back | Lower: green is validated before any traffic moves | None |

The trade-off is cost and time: Blue/Green temporarily doubles the running environment. For a production estate, that trade-off is worth it.

---

## Migration Sequence

Environments were migrated lowest-risk first, building confidence before touching production:

1. **Pilot** — a single test environment, to prove the clone-and-swap process end to end
2. **Dev and Test** — all non-production environments
3. **Production** — one application at a time, each with an extended Blue retention window

Blue environment retention after cutover:

| Environment type | Blue retained for |
|---|---|
| Production | 14 days |
| Dev / Test | 1 hour |

The long production retention window means that if a problem surfaces days later, the original environment is still available for an immediate swap-back.

---

## Execution Pattern (Per Environment)

```bash
# 1. Clone the existing environment onto the new platform
aws elasticbeanstalk create-environment \
  --application-name <app-name> \
  --environment-name <app>-green \
  --solution-stack-name "64bit Amazon Linux 2023 v...  running Docker" \
  --option-settings file://saved-config.json

# 2. Wait for green to reach Ready + Health: Green
aws elasticbeanstalk describe-environments \
  --environment-names <app>-green \
  --query 'Environments[0].{Status:Status,Health:Health}'

# 3. Validate green directly via its own URL before any swap
#    (smoke test endpoints, check logs, confirm app responds)

# 4. Swap CNAMEs — traffic moves to green instantly
aws elasticbeanstalk swap-environment-cnames \
  --source-environment-name <app>-blue \
  --destination-environment-name <app>-green

# 5. Monitor. If healthy through the retention window, terminate blue.
aws elasticbeanstalk terminate-environment \
  --environment-name <app>-blue
```

---

## Problems Encountered (and Fixes)

Real migrations are never clean. These are the issues that surfaced and how they were resolved:

### Missing default subnet caused Auto Scaling failures
One availability zone was missing a default subnet, so new environments failed to launch instances there. Fix: explicitly specify the subnets in the environment configuration rather than relying on defaults.

### A shared security group blocked Blue termination
A security group originally auto-created for one environment had been manually attached to unrelated production instances. Because it was in use elsewhere, the original Blue environments could not be cleanly terminated. Fix: audit SG attachments first, consolidate each instance onto its own dedicated SG, then terminate.

### Health check mismatches on cloned environments
Cloned environments showed as unhealthy because the health check path and expected HTTP matcher codes differed between the old and new platform defaults. Fix: explicitly set `HealthCheckPath` and `MatcherHTTPCode` rather than assuming the clone carried them over.

---

## Critical Lesson: How Cloning Actually Behaves

The single most important lesson from this programme, and the cause of several of the issues above:

> **Elastic Beanstalk stores security groups in the launch configuration by name, not by ID. Cloning an environment to a new platform copies only the settings that were explicitly overridden, not the platform defaults.**

This means a cloned environment can silently differ from its source wherever the source was relying on a platform default. Anything that matters (security groups, health check settings, instance profile) must be set explicitly on the clone, never assumed to carry across.

---

## Repository Structure

```
elastic-beanstalk-platform-migration/
├── README.md
├── docs/
│   ├── diagrams/
│   │   └── eb-bluegreen-migration-architecture.png
│   ├── migration-runbook.md
│   └── lessons-learned.md
├── change-records/
│   ├── CR-pilot-environment.md
│   ├── CR-dev-test-migration.md
│   └── CR-production-migration.md
└── scripts/
    ├── clone-environment.sh
    ├── validate-green-health.sh
    └── swap-and-monitor.sh
```

---

## Tech Stack

- AWS Elastic Beanstalk, EC2, Auto Scaling, Application Load Balancer
- AWS CLI, PowerShell
- Docker (containerised application platform)

> All application names, environment names, security group IDs, and account identifiers have been sanitized. This documents the approach and lessons from a real migration, not any specific environment's topology.

---

## Architecture Diagram

![Elastic Beanstalk Blue/Green Migration Architecture](docs/diagrams/eb-bluegreen-migration-architecture.png)
