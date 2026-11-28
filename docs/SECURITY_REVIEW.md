
# Security Review - Azure Cloud Security Lab

- **Review date:** November 28, 2026
- **Environment:** Microsoft Azure - Azure for Students
- **Resource Group:** `rg-majid-cloudsec-lab`
- **Region:** France Central
- **Virtual Network:** `vnet-majid-cloudsec`

## 1. Executive Summary

This document provides a security assessment of the Azure Cloud Security Lab.

The project demonstrates network segmentation, subnet-level access control, infrastructure-as-code adoption, and automated security validation.

The infrastructure was initially configured in Azure. Ten existing resources were subsequently imported into Terraform state.

A Terraform plan confirmed that the imported infrastructure matched the configuration at the time of validation.

GitHub Actions and Checkov provide automated configuration and security checks.

**Assessment boundary:** The project has undergone configuration review and static infrastructure security scanning. Network connectivity and workload-level security have not been tested using deployed VMs.

## 2. Protected Assets

| Segment | Address Space | Associated NSG | Security Role |
|---|---|---|---|
| Web | `10.10.1.0/24` | `nsg-majid-web` | Front-end network segment |
| Application | `10.10.2.0/24` | `nsg-majid-app` | Internal application segment |
| Management | `10.10.3.0/24` | `nsg-majid-management` | Administrative network segment |

All three subnets belong to:

`vnet-majid-cloudsec` - `10.10.0.0/16`

No application workloads or virtual machines are currently deployed in these segments.

## 3. NSG Security Configuration

### Web NSG

| Priority | Source | Destination | Port | Action |
|---|---|---|---|---|
| 200 | Management subnet | Web subnet | TCP/22 | Allow |
| 4000 | VirtualNetwork | Any | Any | Deny |

### Application NSG

| Priority | Source | Destination | Port | Action |
|---|---|---|---|---|
| 100 | Web subnet | Application subnet | TCP/443 | Allow |
| 200 | Management subnet | Application subnet | TCP/22 | Allow |
| 4000 | VirtualNetwork | Any | Any | Deny |

### Management NSG

| Priority | Source | Destination | Port | Action |
|---|---|---|---|---|
| 4000 | VirtualNetwork | Any | Any | Deny |

### Security Interpretation

Azure processes NSG rules in priority order.

Lower priority numbers are evaluated before higher numbers.

The configured SSH and HTTPS allow rules therefore take precedence over the custom inbound deny rules.

Azure's default NSG rules remain present and must be included when evaluating effective access.

The `VirtualNetwork` service tag may cover more address ranges than the three explicitly configured subnets.

**Important:** These rules document configured access intent, not experimentally verified traffic behavior.

## 4. Terraform Security Validation

### Existing Infrastructure Import

Ten existing Azure resources were imported into Terraform:

- 1 Virtual Network.
- 3 Subnets.
- 3 Network Security Groups.
- 3 Subnet-NSG Associations.

The import operation completed with:

```text
10 imported
0 added
0 changed
0 destroyed
```

### Configuration Drift Assessment

A subsequent Terraform plan reported:

```text
No changes.
Your infrastructure matches the configuration.
```

This provides evidence that Terraform detected no configuration drift during that validation.

### State Protection

Terraform state is excluded from Git through `.gitignore`.

Sensitive local configuration files, private keys, and credentials are also excluded.

The `.terraform.lock.hcl` provider dependency lock file is retained in version control.

Because state is not included in the repository, a fresh clone must not be assumed to manage the existing resources automatically.

## 5. Automated Security Validation

### Terraform CI

GitHub Actions automatically executes Terraform validation checks.

The workflow verifies:

- Terraform formatting.
- Terraform initialization for validation.
- Terraform configuration validity.

### Checkov Security Gate

The repository includes an automated Checkov workflow for Terraform security analysis.

The scan uses:

```yaml
framework: terraform
soft_fail: false
```

The security gate is configured to fail when Checkov reports failed security checks.

### Verified Checkov Results

```text
Passed checks: 17
Failed checks: 0
Skipped checks: 0
```

These results confirm that the evaluated checks passed.

They do not guarantee the absence of all vulnerabilities or configuration weaknesses.

## 6. Azure Policy and Governance

Azure Policy was used to assess security recommendations affecting the environment.

### Network Watcher

**Status: Compliant after reassessment**

The regional Azure Network Watcher resource was verified.

Following a policy evaluation refresh, the Network Watcher recommendation was reported compliant.

### Azure DDoS Protection

**Status: Non-compliant - Not remediated**

The Azure Policy assessment identified a recommendation to enable Azure DDoS Protection.

The paid protection configuration was not deployed.

This finding remains documented.

The absence of public application endpoints limits the immediate exposure of the current lab, but does not resolve the policy requirement.

### Policy Assessment Limitation

Azure Policy compliance is not equivalent to a complete security assessment.

Recommendations must be interpreted according to the actual deployed resources and project scope.

## 7. Audit and Monitoring Evidence

### Azure Activity Log

Azure Activity Log records were reviewed.

Available evidence includes successful resource creation and configuration operations.

This provides management-plane audit information.

### Network Watcher

Network Watcher availability was verified.

However, the project does not claim completion of:

- Network packet captures.
- Traffic-flow analysis.
- Connection Monitor tests.
- Effective NSG rule validation using deployed NICs.
- Alert generation and response validation.

Activity Logs and network traffic telemetry serve different purposes and should not be considered interchangeable.

## 8. Security Findings and Residual Risks

| ID | Finding | Assessment | Status |
|---|---|---|---|
| F-01 | No VM-based network traffic testing | Intended access rules have not been verified through actual host traffic | Open |
| F-02 | Default NSG rules and outbound access | Effective inbound and outbound paths require further review | Review pending |
| F-03 | Broad VirtualNetwork deny rules | Potential effects on platform or future application traffic require evaluation | Review pending |
| F-04 | DDoS Protection recommendation | Azure Policy still reports non-compliance | Open |
| F-05 | Limited network monitoring validation | No packet-flow or alert-testing evidence | Open |
| F-06 | Existing `Poject` tag typo | Inconsistent resource metadata | Accepted temporarily |
| F-07 | Local Terraform state dependency | Fresh clones lack the imported infrastructure state | Operational safeguard required |

The findings are documented without claiming that they have all been remediated.

## 9. Planned Network Validation Tests

The following tests are proposed but have not been executed.

| Test | Source | Destination | Expected NSG Behavior | Status |
|---|---|---|---|---|
| T-01 | Management | Web TCP/22 | Allowed by configured inbound rule | Not tested |
| T-02 | Management | App TCP/22 | Allowed by configured inbound rule | Not tested |
| T-03 | Web | App TCP/443 | Allowed by configured inbound rule | Not tested |
| T-04 | Web | App TCP/22 | Denied by configured inbound rule | Not tested |
| T-05 | App | Web TCP/443 | Expected to match Web inbound deny | Not tested |
| T-06 | Any subnet | Internet | Requires route and outbound rule inspection | Not tested |

Actual connectivity also depends on routing, effective security rules, workload firewalls, and listening services.

Tests must not be marked successful until supported by real evidence.

## 10. Deployment Constraints

VM deployment attempts encountered subscription, quota, VM-size availability, and region restrictions.

The Azure for Students subscription did not permit the attempted VM deployment configurations.

As a result, the lab continued without:

- Virtual Machines.
- Azure Bastion.
- Azure Firewall.
- Workload-based connectivity testing.

These services are not represented as deployed project components.

## 11. Evidence Checklist

### Completed

- [x] Azure Virtual Network and subnet configuration reviewed.
- [x] Three NSGs and their subnet associations verified.
- [x] Ten resources imported into Terraform.
- [x] Terraform state inventory inspected.
- [x] Terraform plan reported no changes.
- [x] Terraform formatting and validation passed.
- [x] GitHub Actions Terraform CI implemented.
- [x] Checkov security scanning implemented.
- [x] Checkov security gate enforced.
- [x] Azure Activity Log evidence collected.
- [x] Azure Policy findings reviewed.
- [x] Network Watcher recommendation verified as compliant.
- [x] Architecture documentation created.
- [x] Published 20 redacted screenshots with descriptions in [`docs/EVIDENCE_INDEX.md`](EVIDENCE_INDEX.md).

### Outstanding

- [ ] Execute real network connectivity tests when workloads are available.
- [ ] Review effective NSG rules and outbound connectivity.
- [ ] Validate network traffic logging and alerting.
- [ ] Resolve or formally document the DDoS Protection policy exception.
- [ ] Correct the existing resource tag typo through a reviewed change.
- [ ] Record resource cleanup after completing the lab.

## 12. Final Assessment

The project demonstrates a functioning Azure network security foundation, successful Terraform adoption, and automated infrastructure security validation.

The evidence supports claims of:

- Configured network segmentation.
- Subnet-associated NSG controls.
- Successful Terraform imports.
- No detected configuration drift during the recorded plan.
- Automated Terraform validation.
- Passing Checkov security checks.
- Azure governance and audit review.

The project does not claim production security certification, completed penetration testing, or experimentally verified network isolation.

All outstanding findings remain documented for future improvement.
