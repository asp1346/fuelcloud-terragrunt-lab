# Study plan: FuelCloud technical round (Terragrunt first)

Interview: Friday, December 11, 2026 (30-minute Zoom with Jason Tucker, Technical Director). Confirm the exact time in your Calendly confirmation.

## Wednesday night (60-90 min)
- Read the Terragrunt Quick Start (docs.terragrunt.com/getting-started/quick-start).
- Set up the sandbox account, billing alarm, and tools.
- Lab exercise 1 (first apply) and 2 (dependencies and mocks).
- Say your 60-second answer to: "What does Terragrunt give you over plain Terraform?"

## Thursday morning (3 hours, deep lab)
- Lab exercises 3 (DRY envs), 4 (state security), 5 (drift).
- Write down three things that went wrong and how you fixed them. These are your interview stories.

## Thursday afternoon (2 hours)
- Lab exercise 6 (OIDC + GitHub Actions plan on PR, gated apply).
- 45 minutes: GitOps basics. Pull vs push, Argo CD vs Flux, why CI should not hold cluster credentials.

## Thursday evening (90 min)
- Linux drill: slow or unreachable host (load, memory, disk, I/O, logs, network commands).
- Networking drill: what happens when you hit a URL; security groups vs NACLs; public vs private subnets and NAT.
- Mock round: Q1 (Terraform/Terragrunt in CI/CD), a Kubernetes troubleshooting scenario, one behavioral question.

## Friday morning (45 min, light)
- Re-read your lab notes. Rehearse the intro and three STAR stories.
- Prepare questions for Jason: how deployments run today, how CloudBox firmware/updates roll out, on-call expectations, whether Terragrunt/GitHub Actions are already in place.
- Do not start new topics. Teardown the lab (exercise 8) after the interview.

## After the interview (if it continues)
- Exercise 7 (break it on purpose), stretch goals, then Argo CD/Flux on a local cluster.
- Consider AWS Solutions Architect Associate as the next certification.

## 60-second answers to have ready
1. What does Terragrunt give you over plain Terraform? DRY backend/provider config, per-environment isolated state, explicit dependencies with run --all.
2. How do you run Terraform/Terragrunt in CI/CD securely? OIDC to short-lived roles, read-only plan role on PRs, gated apply role on a protected environment, remote locked state per unit, pinned and verified tooling.
3. Why not workspaces for dev/prod? One config and backend shared across them; easier to apply to the wrong environment; no separate credentials per environment.
4. What is in Terraform state that worries you? Secrets and resource attributes in plaintext; so encrypt, restrict access, version, and never commit it.
