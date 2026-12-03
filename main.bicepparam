using './main.bicep'

param location = 'centralindia'
param namePrefix = 's2s-1nh24cs004'
param gatewaySku = 'VpnGw1AZ'
param onPremGatewayIp = '203.0.113.10'
param onPremAddressPrefixes = [
  '192.168.10.0/24'
]