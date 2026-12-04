# Site-to-Site VPN Design — Ephemeral Azure VPN Gateway with Bicep & CI/CD

**Student Name:** Abhay Surya K S  
**USN:** 1NH24CS004  
**Course Assessment:** AAT Case Study — Site-to-Site VPN Design  

---

## Project Overview & Problem Statement

Modern hybrid cloud architectures frequently require secure, private connectivity between an on-premises local area network (LAN) and an Azure Virtual Network (VNet). Unlike a Point-to-Site (P2S) VPN—which connects individual client devices—a **Site-to-Site (S2S) VPN** establishes an encrypted IPsec/IKEv2 tunnel directly between an on-premises VPN appliance and an Azure Virtual Network Gateway so that entire subnets can communicate using private IP addresses.

### The Core Engineering Challenge
1. **Continuous Hourly Billing:** Azure Virtual Network Gateways incur hourly compute charges from the moment they are provisioned until they are deleted—even when zero network traffic passes through the tunnel. Leaving a test gateway running idle across a semester or month consumes substantial student/enterprise cloud credits.
2. **Long Provisioning Windows:** VPN Gateways take **20–45 minutes** to provision or delete, making manual portal reconfiguration slow and error-prone.
3. **Configuration Drift & Blast Radius:** Clicking through the Azure Portal manually makes it easy to misconfigure subnet names, CIDR blocks, or SKU tiers, or to leave orphaned public IPs behind after testing.

### Solution Summary
This project solves these challenges through **declarative Infrastructure-as-Code (Azure Bicep)** and **automated GitHub Actions CI/CD**:
* **Automated Pre-Flight Validation (`whatIf`):** Every push or pull request triggers a zero-cost dry-run preview (`azure/bicep-deploy@v2`) that audits resource creations, CIDR ranges, and gateway SKUs before any billable resource is provisioned.
* **Gated Live Deployment (`create`):** Actual gateway provisioning is isolated behind a manual `workflow_dispatch` trigger so resources are created strictly during the demonstration/testing window.
* **Atomic Same-Day Teardown (`teardown`):** All resources reside inside a dedicated Resource Group (`rg-s2s-vpn-aat`) that is deleted the same day via CI/CD immediately after verification, stopping hourly gateway charges.

---

## 2. Hybrid Network Architecture

```text
+-----------------------------------+                       +-------------------------------------------+
|       ON-PREMISES NETWORK         |                       |             AZURE CLOUD (VNet)            |
|        (192.168.10.0/24)          |                       |             (10.20.0.0/16)              |
|                                   |                       |                                           |
|  +-----------------------------+  |     IPsec / IKEv2     |  +-------------------------------------+  |
|  | On-Premises VPN Appliance   |  |    Encrypted Tunnel   |  | GatewaySubnet (10.20.255.0/27)      |  |
|  | (Public IP: 203.0.113.10)   |<=|=======================|=>|  +-------------------------------+  |  |
|  +-----------------------------+  |  (Over Public Internet|  |  | Virtual Network Gateway       |  |  |
|                                   |   via Standard PIP)   |  |  | (Route-Based, SKU: VpnGw1AZ)  |  |  |
|  [ On-Prem Servers / Workloads ]  |                       |  |  +-------------------------------+  |  |
|        (192.168.10.x)             |                       |  +-------------------------------------+  |
+-----------------------------------+                       |                     |                     |
                                                            |  +-------------------------------------+  |
                                                            |  | workload-subnet (10.20.1.0/24)      |  |
                                                            |  |  [ Azure VMs / Private Workloads ]  |  |
                                                            |  +-------------------------------------+  |
                                                            +-------------------------------------------+