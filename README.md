# Windows DHCP cookbook

This cookbook installs the Windows DHCP Server role and its management tools.
It provides resources for IPv4 scopes, reservations and leases.

## Requirements

The original target platforms are Windows Server 2008 R2 and Windows Server
2012. The cookbook depends on the [Windows cookbook](https://github.com/chef-cookbooks/windows).
Check compatibility with your Windows Server and Chef versions before deployment.

## Usage

Include `windows_dhcp::default` in the node's run list.

```json
{
  "name": "my_node",
  "run_list": [
    "recipe[windows_dhcp]"
  ]
}
```

## Resources

Use a subnet address for `scopeid`. These examples use a /24 network and
assume the scope exists before managing reservations or leases. The resources
use a string for `version`, which defaults to `'4'`. The address validators
currently accept IPv4 addresses.

### windows_dhcp_scope

Use `:create` to create a scope and `:delete` to remove it. Supply the scope
name and `scopeid`. Set `startrange`, `endrange` and `subnetmask` when creating
the scope.

```ruby
windows_dhcp_scope 'Internal' do
  scopeid '192.168.1.0'
  startrange '192.168.1.10'
  endrange '192.168.1.250'
  subnetmask '255.255.255.0'
  action :create
end
```

### windows_dhcp_reservation

Use `:create`, `:update` or `:delete`. Each action requires `scopeid`,
`ipaddress` and `macaddress`. To change the device associated with an address,
supply the new MAC address and use `:update`.

```ruby
windows_dhcp_reservation 'workstation' do
  scopeid '192.168.1.0'
  ipaddress '192.168.1.10'
  macaddress '02-00-00-00-00-10'
  action :create
end
```

### windows_dhcp_lease

Use `:create` to add a lease or `:delete` to remove one. Both actions require
`scopeid`, `ipaddress` and `macaddress`.

```ruby
windows_dhcp_lease 'printer' do
  scopeid '192.168.1.0'
  ipaddress '192.168.1.20'
  macaddress '02-00-00-00-00-20'
  action :create
end
```

## Contributing

See the [contribution guide](CONTRIBUTING.md) and [testing instructions](TESTING.md).

## Licence and author

Derek Groh, Texas A&M. Distributed under the MIT licence.
