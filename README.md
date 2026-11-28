# Majid Azure Cloud Security Lab

**A portfolio project demonstrating Azure network segmentation, NSG-based least-privilege inbound rules, and an Infrastructure-as-Code migration path using Terraform.**

> **Current status (2026-11-26):** Network resources and security rules are configured manually in Azure. The Terraform configuration in this repository is a **reviewed starting point**, not yet attached to existing Azure resources through Terraform state. The rules have **not been validated with test VMs or real traffic**.
>
> **Safety:** Do **not** run `terraform apply` or `terraform destroy` on this project until the import/state migration has been planned, the generated `terraform plan` has been reviewed, and you understand exactly what it will do. A normal plan **without imports** will propose creating duplicates of live Azure resources.

## 1. Project at a glance

| Attribute | Value |
| --- | --- |
| Cloud | Microsoft Azure (Azure for Students) |
| Resource group | `rg-majid-cloudsec-lab` (already exists; referenced as a data source) |
| Location | `francecentral` |
| Virtual network | `vnet-majid-cloudsec`, `10.10.0.0/16` |
| Segmentation | Web, App, Management subnets |
| Network controls | Three subnet-associated Network Security Groups (NSGs) |
| IaC | Terraform, AzureRM provider `4.80.0` |
| Current stage | Azure configuration complete; Terraform state import and verification pending |
| Deployment cost | No VMs deployed in this stage; keep monitoring the Azure for Students subscription and budget |

## 2. Architecture

```mermaid
flowchart TB
    V["Azure VNet: 10.10.0.0/16"]
    V --> W["Web: 10.10.1.0/24"]
    V --> A["App: 10.10.2.0/24"]
    V --> M["Management: 10.10.3.0/24"]
    W --- NW["nsg-majid-web"]
    A --- NA["nsg-majid-app"]
    M --- NM["nsg-majid-management"]
```

These are **logical network segments**. The configuration allows selected inbound traffic, but nothing in this project proves actual connectivity yet.

| Source | Destination | Service | Inbound rule on target | Priority | Configured intent |
| --- | --- | --- | --- | ---: | --- |
| Management `10.10.3.0/24` | Web `10.10.1.0/24` | TCP/22 (SSH) | `Allow-Mgmt-to-Web-SSH` | 200 | Permit management access to web hosts |
| Management `10.10.3.0/24` | App `10.10.2.0/24` | TCP/22 (SSH) | `Allow-Mgmt-to-App-SSH` | 200 | Permit management access to app hosts |
| Web `10.10.1.0/24` | App `10.10.2.0/24` | TCP/443 (HTTPS) | `Allow-Web-to-App-HTTPS` | 100 | Permit web-to-app HTTPS |
| `VirtualNetwork` service tag | Each subnet | Any | `Deny-VNet-Lateral-Inbound` | 4000 | Block other matching inbound VNet traffic |

The NSG **allow** rules have higher precedence than the custom **deny** rule because lower numerical priorities run first. Azure NSG default rules still exist. Review the effective rules rather than assuming the above implements full Zero Trust.

## 3. Repository structure

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and AzureRM provider version constraints |
| `providers.tf` | Azure provider and explicit subscription targeting |
| `variables.tf` | User-supplied subscription ID and existing resource group name |
| `locals.tf` | Current Azure tags, reproduced exactly for initial import |
| `network.tf` | Existing resource group lookup, VNet, three standalone subnets |
| `security_groups.tf` | Three NSGs and their inline inbound rules |
| `associations.tf` | Links each NSG to the matching subnet |
| `outputs.tf` | IDs of the VNet, subnets, and NSGs |
| `terraform.tfvars.example` | Example local subscription configuration |
| `imports.tf.example` | **Inactive** import map for existing resources |
| `.gitignore` | Excludes state, credentials, and local configuration |
| `docs/SECURITY_REVIEW.md` | Honest security assessment and testing plan |
| `docs/NEXT_STEPS.md` | Safe beginner-friendly continuation in VS Code |

## 4. Open the project in VS Code (GUI)

1. Extract the ZIP.
2. Open **VS Code** → **File → Open Folder** → choose `majid-azure-cloud-security-lab`.
3. Install the **Microsoft Terraform** extension if it is not already installed.
4. Open `network.tf` and then `security_groups.tf`; follow the names to understand each Azure resource.
5. For local use, copy `terraform.tfvars.example` to `terraform.tfvars`, then replace its placeholder with your Azure for Students subscription ID from the Azure portal. **Do not commit this file.**

No Azure deployment is required to read or study this configuration.

## 5. Existing Azure resources: safe Terraform adoption

**This is not a greenfield deployment.** All ten managed Terraform objects already exist:

- One VNet.
- Three subnets.
- Three NSGs (including their inline rules).
- Three subnet–NSG associations.

The resource group already exists as well, but is intentionally used as a **data source** and not imported as a managed Terraform resource.

The Terraform configuration exported from Azure Portal **does not, by itself, prove that your local state tracks the live resources**. The `imports.tf.example` file records the existing-resource IDs and intended Terraform addresses. Its `.example` suffix makes it **inactive** until deliberately copied to `imports.tf`.

**Do not activate imports or run `apply` yet.** First, inspect live resources, choose one state migration method, and review a plan for unexpected changes. See `docs/NEXT_STEPS.md`.

## 6. Known limitations and follow-up improvements

- **Configured ≠ tested:** no VMs/NICs, network traces, or connectivity test results yet.
- **Azure defaults matter:** a custom inbound deny does not replace a full review of effective inbound and outbound NSG rules, routes, Azure platform traffic, and access paths.
- **No automatic public access:** there is no public endpoint, load balancer, application workload, or application deployment here.
- **Private subnet setting:** the three existing subnets were exported with `default_outbound_access_enabled = false`. This setting is not a substitute for a complete outbound security policy.
- **Existing tag typo:** Azure currently uses `Poject = CloudSecurityLab`. It is intentionally preserved so an initial import doesn't rename tags unexpectedly. Correct it to `Project` later as a separate, reviewed change.
- **No evidence of full compliance / Zero Trust:** do not claim production security or validated isolation until testing and documentation are complete.

Future portfolio stages: import without drift; validate rule reachability; implement explicit outbound restrictions; logging and monitoring; infrastructure scanning; GitHub Actions checks; architecture diagram and test screenshots; optional low-cost disposable test workloads with careful budget controls.

## 7. Recommended project evidence for a CV

Once you have performed and documented actual tests, you can use a bullet such as:

> Designed an Azure network-segmentation lab with three subnets and subnet-level NSGs, defined least-privilege inbound SSH/HTTPS controls, and migrated its configuration toward Terraform-based Infrastructure as Code.

Avoid claiming that rules were penetration-tested, infrastructure was deployed by Terraform, or full Zero Trust was achieved unless you later produce evidence.

## 8. Source documentation

- [Microsoft: Export Azure resources to Terraform in Portal](https://learn.microsoft.com/en-us/azure/developer/terraform/azure-export-for-terraform/get-started-export-resources-portal)
- [Microsoft: Terraform VS Code extension](https://learn.microsoft.com/en-us/azure/developer/terraform/how-to-use-terraform-vscode-extension)
- [HashiCorp: AzureRM provider v4 subscription ID requirement](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/guides/4.0-upgrade-guide)
- [HashiCorp: Azure subnet resource](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet)
- [HashiCorp: Import existing infrastructure](https://developer.hashicorp.com/terraform/language/import)

**Owner:** Majid | **Focus:** Azure Cloud Security / Infrastructure as Code | **Purpose:** Education and portfolio.
