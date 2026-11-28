
# Azure Cloud Security Lab

### Azure Network Security | Terraform | DevSecOps | Infrastructure as Code

[![Terraform CI](https://github.com/mohamed-reda-majid/azure-cloud-security-lab/actions/workflows/terraform-ci.yml/badge.svg)](https://github.com/mohamed-reda-majid/azure-cloud-security-lab/actions/workflows/terraform-ci.yml)
[![IaC Security Scan](https://github.com/mohamed-reda-majid/azure-cloud-security-lab/actions/workflows/iac-security-scan.yml/badge.svg)](https://github.com/mohamed-reda-majid/azure-cloud-security-lab/actions/workflows/iac-security-scan.yml)

## Overview

This project demonstrates the design, configuration, and security assessment of a segmented Microsoft Azure network.

The infrastructure was initially configured in Azure and subsequently adopted into Terraform using its import capabilities.

The project integrates infrastructure-as-code validation, automated security scanning, and cloud governance assessments to demonstrate practical Cloud Security and DevSecOps skills.

**Cloud:** Microsoft Azure  
**Infrastructure as Code:** Terraform  
**CI/CD:** GitHub Actions  
**Security Scanning:** Checkov  
**Environment:** Azure for Students  

> **Project status — November 2026:** The Azure network foundation has been configured, ten existing resources have been imported into Terraform state, and a subsequent Terraform plan reported no changes. GitHub Actions validation and Checkov security scanning are operational. Network connectivity has not been tested using deployed VMs.

---

## 1. Project Objectives

The project focuses on:

- Designing a segmented Azure virtual network.
- Applying subnet-level security controls using Network Security Groups.
- Configuring targeted SSH and HTTPS access rules.
- Restricting other matching inbound traffic between network segments.
- Importing existing Azure resources into Terraform.
- Detecting infrastructure configuration drift.
- Automating Terraform validation through GitHub Actions.
- Integrating Checkov as an infrastructure security gate.
- Reviewing Azure Policy compliance.
- Collecting audit evidence for security documentation.

## 2. Azure Architecture

The environment uses one virtual network divided into three logical security segments.

```mermaid
flowchart TB
    VNET["Azure VNet: 10.10.0.0/16"]

    VNET --> WEB["Web Subnet: 10.10.1.0/24"]
    VNET --> APP["App Subnet: 10.10.2.0/24"]
    VNET --> MGMT["Management Subnet: 10.10.3.0/24"]

    NSGW["nsg-majid-web"] -.-> WEB
    NSGA["nsg-majid-app"] -.-> APP
    NSGM["nsg-majid-management"] -.-> MGMT
```

### Network Resources

| Component | Resource | Address Space |
|---|---|---|
| Resource Group | `rg-majid-cloudsec-lab` | France Central |
| Virtual Network | `vnet-majid-cloudsec` | `10.10.0.0/16` |
| Web Subnet | `snet-web` | `10.10.1.0/24` |
| Application Subnet | `snet-app` | `10.10.2.0/24` |
| Management Subnet | `snet-management` | `10.10.3.0/24` |

Each subnet is associated with a dedicated NSG.

For the detailed resource layout and deployment boundaries, see [Architecture Documentation](docs/ARCHITECTURE.md).

## 3. Network Security Controls

### Configured Inbound Rules

| Source | Destination | Protocol / Port | Rule | Priority |
|---|---|---|---|---|
| Management subnet | Web subnet | TCP/22 | `Allow-Mgmt-to-Web-SSH` | 200 |
| Management subnet | App subnet | TCP/22 | `Allow-Mgmt-to-App-SSH` | 200 |
| Web subnet | App subnet | TCP/443 | `Allow-Web-to-App-HTTPS` | 100 |
| VirtualNetwork service tag | Each subnet | Any | `Deny-VNet-Lateral-Inbound` | 4000 |

### Security Design

The configuration demonstrates several security principles:

**Network Segmentation**

Web, Application, and Management networks are separated into dedicated subnets.

**Targeted Access**

Custom inbound allow rules specify selected source networks and destination services.

**Defense in Depth**

Dedicated NSGs apply additional traffic-filtering controls at subnet boundaries.

**Rule Precedence**

Azure evaluates NSG rules by priority. Lower numerical values take precedence over higher values.

The custom allow rules are therefore evaluated before the custom lateral-traffic deny rule.

> These rules describe the intended configuration. NSG defaults and effective rules must also be considered. Without deployed workloads and traffic tests, the project does not claim experimentally validated isolation or complete Zero Trust enforcement.

## 4. Terraform Infrastructure as Code

The Azure network resources were originally created through Azure.

Terraform was subsequently introduced to represent and manage the existing infrastructure as code.

### Imported Resources

| Resource Type | Count |
|---|---:|
| Virtual Network | 1 |
| Subnets | 3 |
| Network Security Groups | 3 |
| Subnet-NSG Associations | 3 |
| **Total** | **10** |

The existing resource group is referenced as a Terraform data source.

### Import and Drift Validation

The Terraform migration completed successfully:

```text
Apply complete!
Resources: 10 imported, 0 added, 0 changed, 0 destroyed.
```

A subsequent Terraform plan reported:

```text
No changes.
Your infrastructure matches the configuration.
```

This confirms that Terraform detected no differences at the time of that validation.

The `imports.tf` file retains the import mappings as migration documentation.

**Important:** Terraform state is excluded from Git. Cloning this repository does not automatically reproduce the existing imported state.

## 5. DevSecOps Pipeline

Two GitHub Actions workflows provide automated validation.

### Terraform CI

Workflow: `.github/workflows/terraform-ci.yml`

The pipeline performs:

- Terraform formatting checks.
- Terraform initialization for validation.
- Terraform configuration validation.

### Checkov IaC Security Scan

Workflow: `.github/workflows/iac-security-scan.yml`

Checkov performs static security analysis of the Terraform configuration.

The workflow uses:

```yaml
framework: terraform
soft_fail: false
```

This allows failed Checkov security checks to fail the workflow.

### Verified Security Scan

A verified Checkov execution reported:

```text
Passed checks: 17
Failed checks: 0
Skipped checks: 0
```

Both Terraform CI and IaC Security Scan subsequently completed successfully on the project's latest documented changes.

> Passing Checkov checks demonstrates compliance with the rules evaluated by that scan. It does not guarantee that the infrastructure is free from every security weakness.

## 6. Azure Governance and Monitoring

### Azure Policy

Azure Policy was used to assess the environment against assigned compliance requirements.

The assessment identified recommendations involving:

- Azure Network Watcher.
- Azure DDoS Protection.

After verification and policy reassessment, the Network Watcher recommendation was reported compliant.

The Azure DDoS Protection recommendation remained non-compliant.

This outstanding finding is documented rather than presented as remediated.

### Azure Activity Log

Azure Activity Log records were reviewed to document resource operations and configuration changes.

These records provide management-plane audit evidence.

They are not a substitute for network traffic logs.

### Network Watcher

Azure Network Watcher availability in France Central was verified.

The project does not claim that packet captures, traffic-flow analysis, or end-to-end connectivity diagnostics were completed.

## 7. Repository Structure

```text
azure-cloud-security-lab/
|
|-- .github/
|   `-- workflows/
|       |-- terraform-ci.yml
|       `-- iac-security-scan.yml
|
|-- docs/
|   |-- ARCHITECTURE.md
|   |-- SECURITY_REVIEW.md
|   |-- NEXT_STEPS.md
|   |-- EVIDENCE_INDEX.md
|   `-- evidence/ (20 redacted PNG screenshots)
|
|-- associations.tf
|-- imports.tf
|-- locals.tf
|-- network.tf
|-- outputs.tf
|-- providers.tf
|-- security_groups.tf
|-- variables.tf
|-- versions.tf
|
|-- .gitignore
|-- .terraform.lock.hcl
`-- README.md
```

### Main Files

| File | Purpose |
|---|---|
| `network.tf` | Virtual network, subnet configuration, and existing resource group lookup |
| `security_groups.tf` | NSGs and security rules |
| `associations.tf` | NSG-to-subnet associations |
| `imports.tf` | Existing Azure resource import mappings |
| `providers.tf` | AzureRM provider configuration |
| `variables.tf` | Terraform input variables |
| `locals.tf` | Shared configuration values and tags |
| `outputs.tf` | Infrastructure resource identifiers |
| `.github/workflows/` | Automated Terraform and security validation |
| `docs/ARCHITECTURE.md` | Detailed architecture and validation scope |
| `docs/SECURITY_REVIEW.md` | Security assessment documentation |
| `docs/NEXT_STEPS.md` | Project continuation and operational notes |
| `docs/EVIDENCE_INDEX.md` | Curated, redacted screenshots and evidence limits |

## 8. Local Validation

### Prerequisites

- Terraform
- Git
- Visual Studio Code (recommended)

### Validate the Configuration

Clone the repository:

```bash
git clone https://github.com/mohamed-reda-majid/azure-cloud-security-lab.git
cd azure-cloud-security-lab
```

Initialize Terraform without configuring a remote backend:

```bash
terraform init -backend=false
```

Check formatting:

```bash
terraform fmt -check -recursive
```

Validate the configuration:

```bash
terraform validate
```

These commands validate Terraform configuration without deploying Azure infrastructure.

### Important Deployment Warning

This repository represents resources that already existed in Azure and were imported into local Terraform state.

The Terraform state file and local variable files are intentionally excluded from version control.

Do not run `terraform apply` or `terraform destroy` against an Azure environment without:

1. Confirming the target subscription and resource group.
2. Reviewing the import mappings.
3. Establishing the correct Terraform state.
4. Reviewing a complete Terraform execution plan.
5. Understanding the proposed changes.

Never commit Terraform state files, private keys, credentials, or subscription-specific variable files.

## 9. Validation Evidence

The project has produced evidence covering:

- Azure virtual network and subnet configuration.
- NSG security rules and subnet associations.
- Successful Terraform imports.
- Terraform state inspection.
- Terraform plan reporting no changes.
- Azure Activity Log records.
- Azure Policy compliance assessment.
- Network Watcher verification.
- Successful GitHub Actions Terraform validation.
- Successful Checkov security scanning.
- Checkov security gate enforcement.

**[Explore the full evidence register — 20 curated, redacted screenshots](docs/EVIDENCE_INDEX.md)**

### Selected visual evidence

| Segmented subnets | App NSG least-privilege rules | Enforced Checkov security gate |
| --- | --- | --- |
| [![Three Azure subnets with subnet-level NSGs](docs/evidence/03-vnet-subnet-segmentation.png)](docs/evidence/03-vnet-subnet-segmentation.png) | [![Application NSG inbound security rules](docs/evidence/05-nsg-app-inbound-rules.png)](docs/evidence/05-nsg-app-inbound-rules.png) | [![Checkov GitHub Actions security gate](docs/evidence/20-checkov-enforced-security-gate.png)](docs/evidence/20-checkov-enforced-security-gate.png) |

Additional screenshots cover **10 imported Terraform resources**, a **No changes** plan, Azure control-plane audit logs, Azure Policy findings and a Network Watcher compliance reassessment. The [evidence register](docs/EVIDENCE_INDEX.md) documents each screenshot and the limits of what it proves.

> **Privacy and accuracy:** All published screenshots are redacted or cropped to remove private account identifiers. The VNet still has an outstanding Azure DDoS Protection policy finding, and traffic reachability was not tested with VMs.

## 10. Known Limitations

This is an educational Cloud Security lab, not a production application environment.

### Virtual Machines

VM deployment attempts were blocked by VM size availability, quota, or subscription-region restrictions associated with Azure for Students.

No test VMs or application servers were deployed.

### Azure Firewall and Bastion

Azure Firewall and Azure Bastion were not deployed.

They are not presented as implemented security controls.

### DDoS Protection

The paid Azure DDoS Protection configuration was not enabled.

The corresponding Azure Policy finding remains documented.

### Traffic Validation

Because no application workloads were deployed, real host-to-host connectivity, SSH access, HTTPS traffic, and packet-flow behavior were not experimentally validated.

### Scope of Security Testing

The project includes static infrastructure security scanning and configuration review.

It does not claim:

- Production security certification.
- A completed penetration test.
- Verified end-to-end Zero Trust enforcement.
- Full remediation of all Azure Policy findings.

## 11. Skills Demonstrated

**Cloud Networking**
- Azure Virtual Networks
- Subnet Design
- Network Segmentation
- Network Security Groups

**Infrastructure as Code**
- Terraform
- Existing Resource Imports
- State Management
- Configuration Drift Validation

**DevSecOps**
- Git and GitHub
- GitHub Actions
- Terraform CI
- Checkov
- Automated Security Gates

**Cloud Security and Governance**
- Network Access Control
- Azure Policy
- Azure Activity Log
- Network Watcher
- Security Documentation
- Risk and Limitation Reporting

## 12. Future Improvements

Potential extensions include:

- Deploying temporary test workloads when subscription restrictions permit.
- Validating effective NSG rules with real traffic.
- Implementing and testing explicit outbound restrictions.
- Expanding network monitoring and diagnostic evidence.
- Evaluating additional infrastructure security controls.
- Testing recovery and infrastructure lifecycle procedures.

Any deployment extension should be planned and reviewed before execution.

---

## References

- [Microsoft Learn — Azure Virtual Network](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-overview)
- [Microsoft Learn — Network Security Groups](https://learn.microsoft.com/en-us/azure/virtual-network/network-security-groups-overview)
- [Microsoft Learn — Azure Policy](https://learn.microsoft.com/en-us/azure/governance/policy/overview)
- [HashiCorp — Terraform Import](https://developer.hashicorp.com/terraform/language/import)
- [Checkov Documentation](https://www.checkov.io/)

---

**Project Type:** Educational Cloud Security / DevSecOps Portfolio Lab  
**Primary Cloud:** Microsoft Azure  
**Focus:** Cloud Security, Network Segmentation, Terraform, and DevSecOps
