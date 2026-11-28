# Security Review — Azure Cloud Security Lab

**Scope:** `vnet-majid-cloudsec` in `rg-majid-cloudsec-lab`, France Central.

**Status:** Configuration reviewed against the user's Azure Portal Terraform export on 2026-11-26. **Not independently verified in Azure or by network testing.**

## 1. Assets and intended security boundaries

| Segment | Address | NSG | Intended trust level |
| --- | --- | --- | --- |
| Web | `10.10.1.0/24` | `nsg-majid-web` | Front-end network (no workload currently deployed) |
| App | `10.10.2.0/24` | `nsg-majid-app` | Internal application services |
| Management | `10.10.3.0/24` | `nsg-majid-management` | Administrative origin for SSH |

## 2. Rules recorded in export

### Web NSG

1. Priority 200: inbound TCP 22 from `10.10.3.0/24` to `10.10.1.0/24`, Allow.
2. Priority 4000: inbound any from `VirtualNetwork` to any, Deny.

### App NSG

1. Priority 100: inbound TCP 443 from `10.10.1.0/24` to `10.10.2.0/24`, Allow.
2. Priority 200: inbound TCP 22 from `10.10.3.0/24` to `10.10.2.0/24`, Allow.
3. Priority 4000: inbound any from `VirtualNetwork` to any, Deny.

### Management NSG

1. Priority 4000: inbound any from `VirtualNetwork` to any, Deny.

**Correction confirmed in the pasted export:** `Allow-Mgmt-to-App-SSH` now uses `destination_port_range = "22"`, not `"2"`.

## 3. Review findings

| Finding | Severity | Why it matters | Action / evidence required |
| --- | --- | --- | --- |
| No tested workloads | Medium | Rule intent has not been proven by actual traffic | Later add short-lived, low-cost isolated test machines and record results |
| Broad `VirtualNetwork` deny on all NSGs | Medium | The service tag may include more than the three subnets and can override lower-priority Azure defaults | Check NSG effective rules; assess Azure Load Balancer and platform service requirements before production use |
| Default inbound/outbound rules still exist | Medium | Custom inbound rules do not mean all inbound/outbound network paths are denied | Inspect all default/explicit rules and test egress separately |
| Private subnet outbound setting is false | Informational | Disables Azure's default outbound access, but outbound can still exist through explicit networking | Validate routing and egress policy independently |
| Tags use `Poject` typo | Low | Inconsistent tagging for governance/search | Rename only after initial import and a reviewed Terraform plan |
| Existing Azure resources have no Terraform state yet | High (change risk) | A naive `terraform apply` can propose duplicate resources | Import existing IDs and review a complete no-unwanted-change plan |
| No activity logs, flow telemetry or alert validation | Medium | No monitoring evidence | Add supported diagnostic collection and alerts in a budget-aware later stage |

## 4. Proposed evidence-driven tests (future, not yet performed)

| Test ID | Source | Destination | Expected result | How to document |
| --- | --- | --- | --- | --- |
| T-01 | Management host | Web host TCP 22 | Allow, if host/firewall/SSH are configured | IP Flow Verify + TCP test |
| T-02 | Management host | App host TCP 22 | Allow, if host/firewall/SSH are configured | IP Flow Verify + TCP test |
| T-03 | Web host | App host TCP 443 | Allow, if listener exists | IP Flow Verify + HTTPS/TCP test |
| T-04 | Web host | App host TCP 22 | Deny by custom NSG rule | IP Flow Verify + TCP test |
| T-05 | App host | Web host TCP 443 | Review default rules and custom deny; expected VNet deny inbound to web | IP Flow Verify + TCP test |
| T-06 | Any segment | Internet | Verify actual routing, NSG outbound, and private subnet settings; do not assume | Route inspection + controlled connection test |

**Cost safety:** Validate pricing before deploying VMs, IP addresses, or monitoring services. Shut down or remove test resources after recording evidence; stopping VMs does not necessarily remove all associated costs.

## 5. Evidence checklist

- [x] User-supplied Azure Portal screenshots and Terraform export confirm intended resources and SSH port correction.
- [ ] Import Terraform state for all ten managed objects.
- [ ] Complete no-unwanted-change `terraform plan` review.
- [ ] Validate effective NSG security rules.
- [ ] Execute and record T-01 through T-06.
- [ ] Add cost screenshots and resource clean-up record.
- [ ] Review all tags and security recommendations.
