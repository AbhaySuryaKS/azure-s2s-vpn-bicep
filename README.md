# Site-to-Site VPN Design (Azure Bicep + GitHub Actions CI/CD)

**Student:** Abhay Surya K S (`1NH24CS004`)  
**Course:** Cloud Native App Development (AAT)

## Architecture
- **Azure VNet:** `10.20.0.0/16` (`GatewaySubnet`: `10.20.255.0/27`, `workload-subnet`: `10.20.1.0/24`)
- **Virtual Network Gateway:** Route-Based (`VpnGw1AZ`) with Standard Static Public IP
- **Local Network Gateway:** Simulated On-Premises Peer (`203.0.113.10` / `192.168.10.0/24`)
- **Connection:** IPsec / IKEv2

## CI/CD Pipeline Modes
1. **Push / PR:** Automatically runs Azure Resource Manager `what-if` preview (zero gateway cost).
2. **`workflow_dispatch` -> `create`:** Provisions live VPN Gateway resources in `rg-s2s-vpn-aat`.
3. **`workflow_dispatch` -> `teardown`:** Deletes `rg-s2s-vpn-aat` the same day to stop hourly billing.