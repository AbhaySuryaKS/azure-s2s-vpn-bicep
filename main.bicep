targetScope = 'resourceGroup'

@description('Azure region for all resources')
param location string = resourceGroup().location

@description('Prefix for resource naming')
param namePrefix string = 's2s-1nh24cs004'

@description('Azure Virtual Network CIDR')
param vnetAddressPrefix string = '10.20.0.0/16'

@description('Dedicated GatewaySubnet CIDR (must be named GatewaySubnet)')
param gatewaySubnetPrefix string = '10.20.255.0/27'

@description('Workload subnet CIDR')
param workloadSubnetPrefix string = '10.20.1.0/24'

@description('VPN Gateway SKU')
@allowed([
  'Basic'
  'VpnGw1AZ'
  'VpnGw2AZ'
])
param gatewaySku string = 'VpnGw1AZ'

@description('Public IP address of the simulated on-premises VPN device')
param onPremGatewayIp string

@description('On-premises address spaces routed through the VPN tunnel')
param onPremAddressPrefixes array = [
  '192.168.10.0/24'
]

@secure()
@description('Pre-Shared Key (PSK) for the IPsec/IKEv2 tunnel')
param sharedKey string

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: '${namePrefix}-vnet'
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [vnetAddressPrefix]
    }
    subnets: [
      {
        name: 'GatewaySubnet'
        properties: {
          addressPrefix: gatewaySubnetPrefix
        }
      }
      {
        name: 'workload-subnet'
        properties: {
          addressPrefix: workloadSubnetPrefix
        }
      }
    ]
  }
}

resource gatewayPip 'Microsoft.Network/publicIPAddresses@2024-05-01' = {
  name: '${namePrefix}-vpngw-pip'
  location: location
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
  }
}

resource vpnGateway 'Microsoft.Network/virtualNetworkGateways@2024-05-01' = {
  name: '${namePrefix}-vpngw'
  location: location
  properties: {
    gatewayType: 'Vpn'
    vpnType: 'RouteBased'
    enableBgp: false
    sku: {
      name: gatewaySku
      tier: gatewaySku
    }
    ipConfigurations: [
      {
        name: 'default'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: gatewayPip.id
          }
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', vnet.name, 'GatewaySubnet')
          }
        }
      }
    ]
  }
}

resource localNetworkGateway 'Microsoft.Network/localNetworkGateways@2024-05-01' = {
  name: '${namePrefix}-lngw'
  location: location
  properties: {
    gatewayIpAddress: onPremGatewayIp
    localNetworkAddressSpace: {
      addressPrefixes: onPremAddressPrefixes
    }
  }
}

resource vpnConnection 'Microsoft.Network/connections@2024-05-01' = {
  name: '${namePrefix}-s2s-conn'
  location: location
  properties: {
    connectionType: 'IPsec'
    virtualNetworkGateway1: {
      id: vpnGateway.id
      properties: {}
    }
    localNetworkGateway2: {
      id: localNetworkGateway.id
      properties: {}
    }
    sharedKey: sharedKey
    connectionProtocol: 'IKEv2'
    routingWeight: 10
  }
}

output azureVpnPublicIp string = gatewayPip.properties.ipAddress
output gatewayResourceId string = vpnGateway.id