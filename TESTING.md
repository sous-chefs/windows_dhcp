# Testing Windows DHCP

Install Cinc Workstation and PowerShell 7 (`pwsh`). Run these commands from
the cookbook root.

```shell
cinc exec rspec spec/dhcp_spec.rb
cinc exec cookstyle --lint metadata.rb recipes providers resources
cinc exec cookstyle spec/dhcp_spec.rb
```

The Windows job loads the Chef resource and provider definitions. It stubs
the DHCP server lookup and captures each generated command for parsing by
PowerShell. It does not install the DHCP role or execute any DHCP commands.

The Linux job checks YAML, Markdown, GitHub Actions, Ruby lint rules for the
legacy cookbook and full Cookstyle rules for the new specs. Full style
migration of the legacy providers and native DHCP server convergence remain
separate work.
