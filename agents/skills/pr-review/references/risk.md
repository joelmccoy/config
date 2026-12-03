# Risk rubric

Rate effect, not keywords. An IAM policy in a root nothing applies, or a
publish job that never runs, has no blast radius yet. Ask first what actually
changes in production when this merges and deploys.

## Blast radius: who is hurt if this PR is wrong

| Level | Who is hurt | Typical changes |
| --- | --- | --- |
| **Local** | Developers only | Tests, docs, dev tooling, internal scripts, code behind a flag that is off |
| **Contained** | One feature, one service, or internal users | Leaf UI, a single endpoint, an admin page, a retried background job, a percentage rollout |
| **Broad** | All users of a product, or several services | Shared libraries, middleware, the main request path, caches, sessions, queue consumers, shared config, dependency upgrades, hot queries |
| **Systemic** | Everyone, or people outside the team's control | Auth, payments, billing, public APIs and SDKs, cross-tenant data, infrastructure, DNS, IAM, CI/CD, secrets, anything customers integrate with |

Raise the level by one when the change ships with no flag or canary, no way
to observe failure, or runs on a path tests rarely exercise.

## Door: does `git revert` restore the previous state?

**One-way** when the PR does any of these:

1. Drops or renames a column, table, or enum value, narrows a type, or adds
   `NOT NULL` or constraints to existing data.
2. Backfills, bulk-updates, or deletes production data without a backup.
3. Runs a migration that cannot apply atomically, such as MySQL DDL or
   `CREATE INDEX CONCURRENTLY`.
4. Breaks a public contract: removes, renames, or retypes a field, or changes
   a default, value format, or error code in an API, event, webhook, CLI
   output, or config key.
5. Publishes an artifact: a package version, SDK, mobile build, or firmware.
6. Changes identifiers external parties store: issuer or redirect URLs,
   webhook URLs, ID or permalink formats.
7. Destroys or replaces stateful infrastructure: Terraform replace or destroy,
   removed `prevent_destroy`, DNS changes, bucket or key deletion.
8. Grants permissions, changes auth flows, loosens CORS or CSP, or exposes a
   secret. A leaked secret can only be rotated.
9. Sends email, SMS, or push notifications, charges or refunds money, or
   writes to a third-party system.
10. Encrypts, hashes, re-keys, or reserializes data at rest.
11. Starts expiring, purging, or retaining data differently.

**Two-way with caveats** when the code reverts cleanly but something
outlives the revert:

- New code writes data, cache entries, queue messages, tokens, or cookies in a
  format the old code cannot read.
- An additive migration that is safe to keep but would lose data if rolled
  back. Revert the code, never the migration.
- A feature flag whose "on" path writes state the "off" path cannot handle.
- Deploy order matters, such as consumers needing to update before producers.
- Clients outside the team's control, such as cached web bundles or mobile
  apps, keep the new behavior.
- Queued or scheduled jobs and sends that can still be canceled before they
  fire. Anything already delivered is one-way.

**Two-way** otherwise: reverting the commit restores everything.

## Overall risk

| Risk | When |
| --- | --- |
| 🟢 **Low** | Local or Contained, and two-way |
| 🟠 **Medium** | Broad and two-way, or Contained with caveats |
| 🔴 **High** | Systemic, any one-way trigger, or Broad with caveats |

A High-risk PR should state a rollback or roll-forward plan, split the
irreversible step into its own PR, put the change behind a flag or canary, or
take a backup first. When it does none of these, say which one fits in the
recommendations.
