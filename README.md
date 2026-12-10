# fuelcloud-terragrunt-lab

A small, realistic AWS + Terragrunt repo that mirrors the day-to-day work in the FuelCloud DevOps Cloud Engineer job description: AWS infrastructure through Terragrunt, an EKS cluster, GitHub Actions CI/CD, GitOps-style plan/review/apply, and security built in from the start.

> NOT TESTED against a live account: it was written without Terraform/Terragrunt available to run `plan`. Expect a typo or a provider-version surprise. Fixing it is part of the exercise, and a good interview story.

## Layout
```
root.hcl                      shared remote state + provider generation (DRY)
modules/
  vpc/                        public+private subnets, default-deny SG, flow logs, optional NAT
  s3-secure/                  KMS-encrypted, versioned, private, TLS-only bucket
  eks-cluster/                EKS control plane: private endpoint, secrets encryption, audit logs (PLAN ONLY)
  github-oidc-role/           GitHub OIDC provider + separate plan and apply roles (no long-lived keys)
live/
  _global/github-oidc/        bootstrap unit (apply once from your laptop)
  dev/{vpc,data-bucket,eks}/  dev environment (eks depends on vpc)
  prod/{vpc,data-bucket}/     same modules, different inputs (do NOT apply; plan only)
.github/workflows/terragrunt.yml   checks -> plan on PR -> apply on merge (protected environment)
```

## Prerequisites
- A sandbox AWS account (not your employer's). Set a billing alarm first.
- Terraform >= 1.11, Terragrunt (current release), AWS CLI, Git, a GitHub account.
- Admin credentials on your laptop for the bootstrap steps only.

## Cost guardrails
- VPC without NAT, S3, IAM and flow logs cost almost nothing. Customer-managed KMS keys bill a small monthly fee, so destroy when done.
- EKS is PLAN ONLY. Do not apply `live/dev/eks`; the control plane bills hourly.
- `enable_nat` is false by default. Turn it on only for a short test and destroy afterward.

## Exercises (do them in order)

### 1. First apply
```
cd live/dev/vpc
terragrunt plan
terragrunt apply
```
Then look at the generated `backend.tf` and `provider.tf` inside `.terragrunt-cache`, and the state bucket Terragrunt created. Say out loud: what did root.hcl save me from copying into every unit?

### 2. Dependencies and mocks
```
cd live/dev
terragrunt run --all plan        # eks plans using mock outputs if the VPC is not applied yet
```
Destroy nothing yet. Confirm eks resolves real VPC outputs once the VPC is applied. Explain why mock_outputs is limited to validate/plan.

### 3. DRY environments
Diff `live/dev` against `live/prod`. Only inputs change, not code. Run `terragrunt run --all plan` in `live/prod` (plan only). Add a `staging` environment by copying dev and editing env.hcl.

### 4. State security
- Inspect the state bucket: versioning, encryption, public access block. Harden anything Terragrunt left open.
- Pull the state (`terragrunt state pull`) and find anything sensitive. Conclusion: state is a secret.
- Open two terminals and run apply in both to see lock contention. Practice `force-unlock` only after confirming no run is active.

### 5. Drift
In the console, add an inbound rule to a security group you manage (or change a tag). Run `plan`, see the drift, then revert via code.

### 6. CI/CD with OIDC (the real GitOps workflow)
1. Apply `live/_global/github-oidc` from your laptop (github_org is already set to asp1346).
2. Create a GitHub Environment named `dev` with a required reviewer.
3. Add repo variables PLAN_ROLE_ARN and APPLY_ROLE_ARN from the unit outputs.
4. Pin TG_VERSION and every third-party action to a commit SHA; verify the Terragrunt checksum.
5. Open a pull request: the plan role plans read-only. Merge: the apply job waits for approval, then applies with the apply role.
6. Tighten the apply role: replace PowerUserAccess with a policy generated from CloudTrail via IAM Access Analyzer.

### 7. Break it on purpose (interview stories)
- Make an apply fail halfway (for example, a bucket name that is already taken). Recover without destroying anything.
- Delete a resource by hand and let `plan` explain what it will recreate.
- Rename a resource in a module and use a `moved` block so Terraform does not destroy and recreate it.

### 8. Teardown
```
cd live/dev && terragrunt run --all destroy    # reverse dependency order
```
Then delete the state bucket and any CloudWatch log groups left over. Check billing the next day.

## Security checklist (what to say in the interview)
| Control | Where it lives |
|---|---|
| Short-lived credentials, no stored keys | GitHub OIDC roles (modules/github-oidc-role) |
| Separate read-only plan role vs gated apply role | plan trust = pull_request, apply trust = environment:dev |
| Reviewed, approved changes only | PR plan + protected environment + branch protection |
| State is encrypted, versioned, locked, private | root.hcl remote_state + exercise 4 |
| Blast radius limited per unit and per environment | one state file per unit; separate envs |
| Encryption at rest with rotation | KMS keys in s3-secure and eks-cluster |
| TLS-only and no public access | s3-secure bucket policy and public access block |
| Network visibility and default deny | VPC flow logs; default SG with no rules |
| EKS hardening | private endpoint, secrets encryption, audit logs, access entries |
| Supply chain | pinned Terragrunt version + checksum, actions pinned to SHAs, Checkov scan |
| Drift detection | scheduled plan (add as a stretch goal) |

## Stretch goals
- Add an EKS managed node group and IRSA or EKS Pod Identity (apply for one hour, then destroy).
- Add Argo CD or Flux to a local kind cluster and practice the pull model.
- Add a scheduled GitHub Actions workflow that runs `plan -detailed-exitcode` for drift and opens an issue.
- Add Infracost or a policy check (OPA/Conftest) to the PR job.
