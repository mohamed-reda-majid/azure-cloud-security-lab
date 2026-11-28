# Azure Cloud Security Lab — Evidence Register

This register links to **20 curated, privacy-redacted screenshots** from the Azure Cloud Security Lab. These images document the lab's configuration, Terraform adoption, Azure control-plane audit trail, policy findings, and Infrastructure-as-Code security checks.

> **Evidence boundaries:** Screenshots show configuration and tool output at the time captured. They do **not** establish application-level availability, successful network reachability, production readiness, full Zero Trust, or universal Azure Policy compliance. No VMs were available for end-to-end traffic testing in this Azure for Students lab.

## 1. Azure network architecture and segmentation

| Evidence | What it demonstrates |
| --- | --- |
| [01 — Resource group inventory](evidence/01-resource-group-inventory.png) | Existing resource group and deployed network/NSG objects in France Central. |
| [02 — VNet address space](evidence/02-vnet-address-space.png) | `vnet-majid-cloudsec` address space: `10.10.0.0/16`. |
| [03 — Subnet segmentation](evidence/03-vnet-subnet-segmentation.png) | Three logical segments: Web `10.10.1.0/24`, App `10.10.2.0/24`, Management `10.10.3.0/24`, each associated with an NSG. |
| [04 — Web NSG inbound rules](evidence/04-nsg-web-inbound-rules.png) | Management-to-Web SSH allow rule and custom VNet lateral inbound deny. |
| [05 — App NSG inbound rules](evidence/05-nsg-app-inbound-rules.png) | Web-to-App TCP/443 and Management-to-App TCP/22 allow rules preceding the custom lateral deny. |
| [06 — Management NSG inbound rules](evidence/06-nsg-management-inbound-rules.png) | Custom inbound deny for VNet-originated traffic with Azure default rules still present. |
| [07 — Web NSG association](evidence/07-nsg-web-subnet-association.png) | `nsg-majid-web` associated with `snet-web`. |
| [08 — App NSG association](evidence/08-nsg-app-subnet-association.png) | `nsg-majid-app` associated with `snet-app`. |
| [09 — Management NSG association](evidence/09-nsg-management-subnet-association.png) | `nsg-majid-management` associated with `snet-management`. |
| [10 — Default outbound rule review](evidence/10-nsg-default-outbound-review.png) | Built-in NSG outbound rules were inspected. **This is not evidence of restricted egress**; default allow rules remain visible. |

## 2. Terraform migration and drift review

| Evidence | What it demonstrates |
| --- | --- |
| [11 — Existing infrastructure imported](evidence/11-terraform-import-success.png) | Terraform terminal result: **10 imported, 0 added, 0 changed, 0 destroyed**. |
| [12 — Drift-free plan](evidence/12-terraform-no-drift-plan.png) | Terraform reported **No changes** for the imported configuration at the time of the check. |
| [13 — Terraform state inventory](evidence/13-terraform-state-inventory.png) | Managed resources listed in Terraform state; the resource group is a data source, not one of the ten imported objects. |

The three Terraform screenshots are intentionally **tight crops of the original console output**. Surrounding lines exposed subscription identifiers and a local Windows account path. The visible output is not retyped or reconstructed. For reproducibility, see the committed Terraform source files and GitHub Actions workflow.

## 3. Auditing, Azure Policy, and governance

| Evidence | What it demonstrates |
| --- | --- |
| [14 — Azure Activity Log](evidence/14-azure-activity-log-audit.png) | Azure control-plane operations such as network security rule changes and deployment validation events, shown as succeeded. Does not establish traffic-flow logging. |
| [15 — Policy compliance baseline](evidence/15-azure-policy-baseline.png) | Initial policy view showed **0% resource compliance, 2 non-compliant resources, and 23 non-compliant policies** in the displayed scope. |
| [16 — Cloud Security Benchmark assessment](evidence/16-security-benchmark-findings.png) | Categories and findings under the assigned Microsoft cloud security benchmark. This snapshot is a gap assessment, not a compliance certificate. |
| [17 — VNet policy findings before reassessment](evidence/17-vnet-policy-findings-before-scan.png) | Network Watcher and Azure DDoS Protection both initially appeared as non-compliant for the VNet. |
| [18 — Regional Network Watcher](evidence/18-network-watcher-francecentral.png) | Network Watcher resource exists in France Central for the Azure for Students subscription. |
| [19 — VNet policy after reassessment](evidence/19-vnet-policy-after-scan.png) | The Network Watcher finding changed to **Compliant**; Azure DDoS Protection remains **Non-compliant**, so the VNet is not fully policy compliant. |

The policy views were captured before and after triggering a reassessment using:

```bash
az policy state trigger-scan --resource-group rg-majid-cloudsec-lab
```

The CLI invocation triggered evaluation; the subsequent Azure Policy UI displays the reported results. The remaining DDoS finding is retained transparently; a paid feature was **not** enabled merely to improve a portfolio metric.

## 4. DevSecOps / Infrastructure-as-Code scan

| Evidence | What it demonstrates |
| --- | --- |
| [20 — Enforced Checkov security gate](evidence/20-checkov-enforced-security-gate.png) | Successful Checkov job against Terraform source: **17 passed, 0 failed, 0 skipped**. The command does **not** include `--soft-fail`, consistent with the later `soft_fail: false` workflow configuration. |

Checkov performs **static IaC analysis**. A zero-finding run for 17 checked rules is **not** a guarantee of secure Azure runtime behavior or that all relevant policies have been tested. See the repository's `.github/workflows/` configuration for the actual automation.

## 5. Known limits and next validation work

- **No runtime traffic verification:** Azure for Students restrictions prevented the test VMs from being deployed. Inbound rules are configured but reachability is not proven.
- **Outbound traffic:** Azure NSG default outbound allows are still present; no comprehensive egress policy or route-level test is documented.
- **Azure governance:** one VNet-level DDoS Protection recommendation remains non-compliant. Other Azure Security Benchmark findings also need review.
- **Audit scope:** Activity Log screenshots show management operations, not packet captures, NSG flow logs, or alert coverage.
- **Terraform safety:** imports and one no-change plan were observed. Always inspect a fresh `terraform plan` before any future `apply`; never commit Terraform state or local secrets.

## 6. Evidence handling / privacy

- Screenshots were curated from the lab owner's supplied captures. The original files were left unchanged.
- The public copies use **opaque, irreversible pixel masks and/or crops** for the account email, Azure subscription ID, operation actor identity, or Windows local username/path where visible.
- The screenshots were **not AI-generated or redrawn**. No false success messages or compliance states were added.
- The original full screenshots should **not** be committed to a public GitHub repository.

**Scope:** Azure for Students / `rg-majid-cloudsec-lab` / France Central.  
**Review:** 28 November 2026.  
**Project:** Educational Cloud Security and DevSecOps portfolio lab.
