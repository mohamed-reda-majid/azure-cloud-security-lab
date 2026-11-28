
# Azure Cloud Security Lab — Architecture

## 1. Project Overview

This project demonstrates a segmented Azure network security foundation managed through Terraform and validated using GitHub Actions.

The lab focuses on network isolation, Network Security Groups (NSGs), infrastructure-as-code, policy assessment, and automated security checks.

## 2. Azure Network Architecture

```mermaid
flowchart TB
    subgraph RG["Resource Group: rg-majid-cloudsec-lab"]
        subgraph VNET["vnet-majid-cloudsec (10.10.0.0/16)"]
            WEB["snet-web (10.10.1.0/24)"]
            APP["snet-app (10.10.2.0/24)"]
            MGMT["snet-management (10.10.3.0/24)"]
        end

        NSGW["nsg-majid-web"]
        NSGA["nsg-majid-app"]
        NSGM["nsg-majid-management"]

        NSGW -. "NSG association" .-> WEB
        NSGA -. "NSG association" .-> APP
        NSGM -. "NSG association" .-> MGMT
    end
```

### Network Components

| Resource | Name | Address Space |
|---|---|---|
| Virtual Network | vnet-majid-cloudsec | 10.10.0.0/16 |
| Web Subnet | snet-web | 10.10.1.0/24 |
| Application Subnet | snet-app | 10.10.2.0/24 |
| Management Subnet | snet-management | 10.10.3.0/24 |

Each subnet has a dedicated Network Security Group association.

NSGs provide subnet-level traffic filtering. Specific access decisions depend on the configured security rules and Azure's default rules.

## 3. Infrastructure as Code and DevSecOps

```mermaid
flowchart TD
    CODE["Terraform Configuration"]
    REPO["GitHub Repository"]
    CI["Terraform CI: Format and Validate"]
    SECURITY["Checkov: Security Gate"]
    RESULT["Automated Validation Results"]

    CODE --> REPO
    REPO --> CI
    REPO --> SECURITY
    CI --> RESULT
    SECURITY --> RESULT
```

### Terraform

Terraform manages the configuration of the existing Azure network resources.

Ten resources were successfully imported into Terraform state.

A subsequent Terraform plan reported no infrastructure changes.

### GitHub Actions

Two automated workflows run on repository changes:

1. **Terraform CI** — checks Terraform formatting and configuration validity.
2. **IaC Security Scan** — runs Checkov against Terraform configuration.

Checkov is configured with `soft_fail: false`, allowing security check failures to fail the workflow.

A verified Checkov run reported:

- Passed checks: 17
- Failed checks: 0
- Skipped checks: 0

These results represent the checks executed by Checkov, not a guarantee that the environment is free from all security risks.

## 4. Azure Security Assessment

The project includes:

- Dedicated NSGs for the Web, Application, and Management subnets.
- NSG-to-subnet associations.
- Azure Activity Log audit evidence.
- Azure Policy compliance assessment.
- Azure Network Watcher verification.
- Automated Terraform validation.
- Checkov infrastructure security scanning.

Following policy reassessment, the Network Watcher recommendation was reported compliant.

Azure DDoS Protection remained a documented non-compliance finding.

## 5. Deployment Limitations

This project demonstrates a deployed network security foundation, not a fully deployed application environment.

The following services were not deployed:

- Azure Virtual Machines
- Azure Bastion
- Azure Firewall
- Azure DDoS Protection paid plan

VM deployment was blocked by subscription, region, or VM-size availability restrictions encountered with Azure for Students.

Consequently, end-to-end traffic testing using deployed VMs was not performed.

These limitations are documented to distinguish implemented controls from planned or unavailable components.

## 6. Security Validation Scope

Validation evidence includes:

- Terraform formatting checks
- Terraform configuration validation
- Terraform state inspection
- Terraform plan showing no changes
- Azure Portal NSG and subnet configuration
- Azure Activity Log records
- Azure Policy compliance results
- GitHub Actions workflow results
- Checkov security scan output

No claim is made that the environment has undergone a full penetration test or production security certification.
