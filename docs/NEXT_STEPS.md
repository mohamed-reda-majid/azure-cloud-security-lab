# Next steps — Learn with the GUI, protect the existing lab

## Right now (no commands needed)

1. Extract the project ZIP.
2. Open its folder in **VS Code**.
3. Install **Microsoft Terraform** extension under Extensions.
4. Open `network.tf` to see the VNet and subnet address ranges.
5. Open `security_groups.tf` to see the exact inbound access and deny rules.
6. Open `associations.tf` to see which NSG protects which subnet.
7. Open `terraform.tfvars.example`; when you are ready to run checks, create a local copy named `terraform.tfvars` and replace the placeholder with the correct Azure subscription ID.

## Before connecting Terraform to Azure

- Confirm Azure CLI still shows the **Azure for Students** subscription.
- Do not use **Apply** or **Destroy** buttons or commands.
- Do not activate the `imports.tf.example` import plan until ready.
- Decide whether to use the **Microsoft Terraform extension's export/import workflow** or the explicit Terraform import blocks. **Do not blend two different state files.**
- Check that the 3 NSGs, 3 subnet CIDRs, VNet, and NSG associations still match Azure Portal exactly.
- Check `docs/SECURITY_REVIEW.md` for known traffic and drift risks.

## Later, with review and supervision

The explicit import template is `imports.tf.example` and covers:

| Terraform address | Existing Azure object |
| --- | --- |
| `azurerm_virtual_network.cloudsec` | `vnet-majid-cloudsec` |
| `azurerm_subnet.web` | `snet-web` |
| `azurerm_subnet.app` | `snet-app` |
| `azurerm_subnet.management` | `snet-management` |
| `azurerm_network_security_group.web` | `nsg-majid-web` |
| `azurerm_network_security_group.app` | `nsg-majid-app` |
| `azurerm_network_security_group.management` | `nsg-majid-management` |
| `azurerm_subnet_network_security_group_association.web` | Web NSG binding |
| `azurerm_subnet_network_security_group_association.app` | App NSG binding |
| `azurerm_subnet_network_security_group_association.management` | Management NSG binding |

The command-line vocabulary to learn later is small:

| Command | Meaning | Safe at this stage? |
| --- | --- | --- |
| `terraform fmt` | Format Terraform code | Yes; it edits only the Terraform text files |
| `terraform init` | Download provider plugins and initialize a local working directory | Usually yes; do not configure a remote backend without review |
| `terraform validate` | Check configuration structure | Yes, after init |
| `terraform plan` | Show what Terraform would do | Read-only for Azure infrastructure, but it may create a local plan file and refresh state; inspect closely |
| `terraform apply` | Make/import changes and save state | **Not yet**; requires an approved plan |
| `terraform destroy` | Destroy managed infrastructure | **Never for this live lab without explicit approval** |

**Safety note:** `terraform plan` **without imported state / imports configured** will propose new Azure resources even though identical names already exist. Do not treat that as an instruction to create them.

## GitHub checklist

- [ ] Include `README.md`, `.tf` files, and docs.
- [ ] Review `terraform.tfvars` and secrets are excluded by `.gitignore`.
- [ ] Do not commit `terraform.tfstate`, backups, plan files, `.terraform/`, SSH keys, `.env` or credentials.
- [ ] Commit `.terraform.lock.hcl` **after** a safe `terraform init` generates it.
- [ ] Add architecture and validation screenshots only after redacting sensitive information.
- [ ] Add a truthful status, cost notes, and test evidence.
