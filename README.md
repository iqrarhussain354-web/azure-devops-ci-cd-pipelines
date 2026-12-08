<div align="center">

# Azure DevOps CI/CD & DevSecOps Pipelines

[![Azure Pipelines](https://img.shields.io/badge/Azure_Pipelines-Multi--Stage_YAML-0078D7?style=for-the-badge&logo=azuredevops&logoColor=white)](https://azure.microsoft.com/services/devops/pipelines/)
[![Azure Key Vault](https://img.shields.io/badge/Secrets-Azure_Key_Vault-10B981?style=for-the-badge&logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/services/key-vault/)
[![Azure Artifacts](https://img.shields.io/badge/Packages-Azure_Artifacts-E11D48?style=for-the-badge)](https://azure.microsoft.com/services/devops/artifacts/)
[![License: MIT](https://img.shields.io/badge/License-MIT-F59E0B?style=for-the-badge)](LICENSE)

**Reusable enterprise Azure Pipelines YAML templates covering PR validation, CI artifact publishing with Key Vault & Azure Artifacts, CD deployment to Staging and Production (`Azure App Services`, `Virtual Machines`, `Azure Power Platform`), and automated IaC `validate`, `security-scan`, `cost-estimation`, `apply`, and `drift-detection` stages.**

</div>

---

## End-to-End Pipeline Flow

```mermaid
flowchart LR
    Dev["Developer"] --> Repo["Repositories"]
    Repo -->|"1. Pull Request"| PR["Azure Pipelines (PR)<br/>Lint, Security Scan, Restore, Build, Unit Tests, PR Review"]
    Artifacts["Azure Artifacts"] --> PR
    Artifacts --> CI
    KV["Azure Key Vault"] -->|"Get Secrets"| CI
    PR -->|"2. Merge"| CI["Azure Pipelines (CI)<br/>Secrets, Code Analysis, Restore, Build, Unit & Integration Tests, Publish Artifacts"]
    CI -->|"3. Trigger Release"| CD["Azure Pipelines (CD)<br/>Download Artifacts, Deploy Staging, Acceptance Tests, Manual Intervention, Release"]
    CD -->|"4. Deploy"| Staging["Staging<br/>App Services | VMs | Power Platform"]
    CD -->|"5. Promote"| Prod["Production<br/>App Services | VMs | Power Platform"]
    Staging -->|"6. Telemetry"| Mon["Azure Monitor<br/>App Insights | Log Analytics"]
    Prod -->|"6. Telemetry"| Mon
    Mon -->|"7. Operator Feedback"| Op["Operator"]
    PR -.->|"PR Feedback"| Dev
    CI -.->|"CI Feedback"| Dev
    Op -.->|"Operational Feedback"| Dev
```

---

## Repository Structure

```text
azure-devops-ci-cd-pipelines/
├── LICENSE
├── README.md
├── .gitignore
├── pipelines/
│   ├── pr-validation-pipeline.yml    # Stage 1: PR Lint, Security Scan, Build, Unit Tests, PR Review
│   ├── ci-pipeline.yml               # Stage 2: Key Vault Secrets, Code Analysis, Tests, Publish Artifacts
│   ├── cd-release-pipeline.yml       # Stage 3-5: Staging -> Acceptance Tests -> Manual Gate -> Production
│   └── iac-lifecycle-pipeline.yml    # Multi-stage IaC: validate -> security-scan -> cost -> apply -> drift
├── templates/
│   ├── stage-validate.yml            # Reusable format & syntax validation stage
│   ├── stage-security-scan.yml       # Reusable static security scanning (tfsec / Checkov / SARIF)
│   ├── stage-cost-estimation.yml     # Reusable FinOps cost diff stage (Infracost)
│   ├── stage-apply.yml               # Reusable environment deployment stage
│   └── stage-drift-detection.yml     # Scheduled Terraform drift detection stage
└── scripts/
    ├── run-security-scan.ps1         # Local & pipeline security scanner wrapper
    ├── check-tf-drift.ps1            # Drift detection wrapper emitting pipeline alerts
    └── publish-artifact-metadata.py  # Build metadata & release traceability generator
```

---

## Quick Start

```powershell
# 1. Run local security & lint checks before opening a PR
./scripts/run-security-scan.ps1 -TargetPath "."

# 2. Import pipelines into Azure DevOps
#    - pipelines/pr-validation-pipeline.yml  (Branch policy on main)
#    - pipelines/ci-pipeline.yml             (CI trigger on main)
#    - pipelines/cd-release-pipeline.yml     (CD release to Staging & Production)
#    - pipelines/iac-lifecycle-pipeline.yml  (IaC validate -> security-scan -> cost -> apply -> drift)

# 3. Configure Azure DevOps Variable Groups & Service Connections
#    - Link Azure Key Vault variable group for CI secret retrieval
#    - Configure 'Staging' and 'Production' Environments with optional Manual Intervention approval
```
