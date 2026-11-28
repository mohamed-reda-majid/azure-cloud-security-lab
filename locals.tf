locals {
  # Preserve EXACT current Azure tags during initial import. "Poject" is
  # intentionally misspelled in Azure; rename it to "Project" ONLY in a
  # separately reviewed change after a no-drift import.
  existing_tags = {
    Environment = "Lab"
    Owner       = "Majid"
    Poject      = "CloudSecurityLab"
  }
}
