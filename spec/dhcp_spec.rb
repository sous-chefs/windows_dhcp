# frozen_string_literal: true

require 'chef'
require 'open3'
require 'resolv'

{
  lease: %i(create delete),
  reservation: %i(create delete update),
  scope: %i(create delete),
}.each do |type, actions|
  describe "windows_dhcp_#{type}" do
    let(:resource_class) do
      Chef::Resource::LWRPBase.build_from_file('windows_dhcp', File.expand_path("../resources/#{type}.rb", __dir__), nil)
    end

    let(:resource) do
      item = resource_class.new('workstation')
      item.scopeid '192.168.1.0'
      if type == :scope
        item.startrange '192.168.1.10'
        item.endrange '192.168.1.250'
        item.subnetmask '255.255.255.0'
      else
        item.ipaddress '192.168.1.10'
        item.macaddress '02:00:00:00:00:10'
      end
      item
    end

    it 'defaults to IPv4 creation and exposes the documented actions' do
      expect(resource.version).to eq('4')
      expect(resource.action).to eq([:create])
      expect(resource_class.allowed_actions).to match_array([:nothing, *actions])
    end

    it 'rejects invalid scope addresses' do
      expect { resource.scopeid 'invalid' }.to raise_error(Chef::Exceptions::ValidationFailed)
    end

    provider_class = Chef::Provider::LWRPBase.build_from_file('windows_dhcp', File.expand_path("../providers/#{type}.rb", __dir__), nil)

    def parse_powershell(code)
      parser = <<~'POWERSHELL'
        $errors = $null
        [void][System.Management.Automation.Language.Parser]::ParseInput($env:DHCP_COMMAND, [ref]$null, [ref]$errors)
        if ($errors.Count) { $errors | Write-Error; exit 1 }
      POWERSHELL
      output, status = Open3.capture2e({ 'DHCP_COMMAND' => code }, 'pwsh', '-NoProfile', '-NonInteractive', '-Command', parser)
      expect(status.success?).to be(true), output
    end

    actions.each do |action|
      it "builds the IPv4 #{action} command without touching a DHCP server" do
        provider = provider_class.new(resource, nil)
        allow(provider).to receive(:node).and_return({ os_version: '6.3', 'os_version' => '6.3' })
        allow(provider).to receive(:exists?).and_return(action != :create)
        script = Chef::Resource::PowershellScript.new('capture')
        expect(provider).to receive(:powershell_script) { |_name, &block| script.instance_eval(&block) }
        provider.public_send("compile_action_#{action}")
        parse_powershell(script.code)
        verb = { create: 'Add', delete: 'Remove', update: 'Set' }.fetch(action)
        expect(script.code).to match(/\A#{verb}-DhcpServerv4#{type}\s/i)
        expect(script.code).to include(type == :scope && action == :delete ? '192.168.1.0' : '192.168.1.10')
        expect(script.code).to include('02-00-00-00-00-10') unless type == :scope || action == :delete
      end
    end
  end
end
