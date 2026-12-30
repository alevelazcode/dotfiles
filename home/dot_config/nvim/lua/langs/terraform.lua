-- Terraform: terraform-ls + tflint; `terraform fmt` comes from the terraform binary (mise).
local fmt = { "terraform_fmt" }

---@type LangSpec
return {
  parsers = { "terraform", "hcl" },
  servers = { "terraformls", "tflint" },
  tools = { "terraform-ls", "tflint" },
  formatters = { terraform = fmt, tf = fmt, ["terraform-vars"] = fmt, hcl = fmt },
}
