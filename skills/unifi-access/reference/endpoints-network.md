# network API - endpoint catalog
base: https://api.ui.com/v1/connector/consoles/{consoleId}/proxy/network/integration , https://{consoleIP}/proxy/network/integration 
| Method | Path | Summary | Body | Params |
|---|---|---|---|---|
| GET | `/v1/countries` | List Countries | False | offset:query,limit:query,filter:query |
| GET | `/v1/dpi/applications` | List DPI Applications | False | offset:query,limit:query,filter:query |
| GET | `/v1/dpi/categories` | List DPI Application Categories | False | offset:query,limit:query,filter:query |
| GET | `/v1/info` | Get Application Info | False | : |
| GET | `/v1/pending-devices` | List Devices Pending Adoption | False | offset:query,limit:query,filter:query |
| GET | `/v1/sites` | List Local Sites | False | offset:query,limit:query,filter:query |
| GET | `/v1/sites/{siteId}/acl-rules` | List ACL Rules | False | offset:query,limit:query,filter:query,siteId:path |
| POST | `/v1/sites/{siteId}/acl-rules` | Create ACL Rule | True | siteId:path |
| DELETE | `/v1/sites/{siteId}/acl-rules/{aclRuleId}` | Delete ACL Rule | False | aclRuleId:path,siteId:path |
| GET | `/v1/sites/{siteId}/acl-rules/{aclRuleId}` | Get ACL Rule | False | aclRuleId:path,siteId:path |
| PUT | `/v1/sites/{siteId}/acl-rules/{aclRuleId}` | Update ACL Rule | True | aclRuleId:path,siteId:path |
| GET | `/v1/sites/{siteId}/acl-rules/ordering` | Get User-Defined ACL Rule Ordering | False | siteId:path |
| PUT | `/v1/sites/{siteId}/acl-rules/ordering` | Reorder User-Defined ACL Rules | True | siteId:path |
| GET | `/v1/sites/{siteId}/clients` | List Connected Clients | False | offset:query,limit:query,filter:query,siteId:path |
| GET | `/v1/sites/{siteId}/clients/{clientId}` | Get Connected Client Details | False | clientId:path,siteId:path |
| POST | `/v1/sites/{siteId}/clients/{clientId}/actions` | Execute Client Action | True | clientId:path,siteId:path |
| GET | `/v1/sites/{siteId}/device-tags` | List Device Tags | False | offset:query,limit:query,filter:query,siteId:path |
| GET | `/v1/sites/{siteId}/devices` | List Adopted Devices | False | offset:query,limit:query,filter:query,siteId:path |
| POST | `/v1/sites/{siteId}/devices` | Adopt Devices | True | siteId:path |
| DELETE | `/v1/sites/{siteId}/devices/{deviceId}` | Remove (Unadopt) Device | False | siteId:path,deviceId:path |
| GET | `/v1/sites/{siteId}/devices/{deviceId}` | Get Adopted Device Details | False | siteId:path,deviceId:path |
| POST | `/v1/sites/{siteId}/devices/{deviceId}/actions` | Execute Adopted Device Action | True | siteId:path,deviceId:path |
| POST | `/v1/sites/{siteId}/devices/{deviceId}/interfaces/ports/{portIdx}/actions` | Execute Port Action | True | portIdx:path,siteId:path,deviceId:path |
| GET | `/v1/sites/{siteId}/devices/{deviceId}/statistics/latest` | Get Latest Adopted Device Statistics | False | siteId:path,deviceId:path |
| GET | `/v1/sites/{siteId}/dns/policies` | List DNS Policies | False | offset:query,limit:query,filter:query,siteId:path |
| POST | `/v1/sites/{siteId}/dns/policies` | Create DNS Policy | True | siteId:path |
| DELETE | `/v1/sites/{siteId}/dns/policies/{dnsPolicyId}` | Delete DNS Policy | False | dnsPolicyId:path,siteId:path |
| GET | `/v1/sites/{siteId}/dns/policies/{dnsPolicyId}` | Get DNS Policy | False | dnsPolicyId:path,siteId:path |
| PUT | `/v1/sites/{siteId}/dns/policies/{dnsPolicyId}` | Update DNS Policy | True | dnsPolicyId:path,siteId:path |
| GET | `/v1/sites/{siteId}/firewall/policies` | List Firewall Policies | False | offset:query,limit:query,filter:query,siteId:path |
| POST | `/v1/sites/{siteId}/firewall/policies` | Create Firewall Policy | True | siteId:path |
| DELETE | `/v1/sites/{siteId}/firewall/policies/{firewallPolicyId}` | Delete Firewall Policy | False | firewallPolicyId:path,siteId:path |
| GET | `/v1/sites/{siteId}/firewall/policies/{firewallPolicyId}` | Get Firewall Policy | False | firewallPolicyId:path,siteId:path |
| PATCH | `/v1/sites/{siteId}/firewall/policies/{firewallPolicyId}` | Patch Firewall Policy | True | firewallPolicyId:path,siteId:path |
| PUT | `/v1/sites/{siteId}/firewall/policies/{firewallPolicyId}` | Update Firewall Policy | True | firewallPolicyId:path,siteId:path |
| GET | `/v1/sites/{siteId}/firewall/policies/ordering` | Get User-Defined Firewall Policy Ordering | False | sourceFirewallZoneId:query,destinationFirewallZoneId:query,siteId:path |
| PUT | `/v1/sites/{siteId}/firewall/policies/ordering` | Reorder User-Defined Firewall Policies | True | sourceFirewallZoneId:query,destinationFirewallZoneId:query,siteId:path |
| GET | `/v1/sites/{siteId}/firewall/zones` | List Firewall Zones | False | offset:query,limit:query,filter:query,siteId:path |
| POST | `/v1/sites/{siteId}/firewall/zones` | Create Custom Firewall Zone | True | siteId:path |
| DELETE | `/v1/sites/{siteId}/firewall/zones/{firewallZoneId}` | Delete Custom Firewall Zone | False | firewallZoneId:path,siteId:path |
| GET | `/v1/sites/{siteId}/firewall/zones/{firewallZoneId}` | Get Firewall Zone | False | firewallZoneId:path,siteId:path |
| PUT | `/v1/sites/{siteId}/firewall/zones/{firewallZoneId}` | Update Firewall Zone | True | firewallZoneId:path,siteId:path |
| DELETE | `/v1/sites/{siteId}/hotspot/guests` | End Hotspot Guest Access by Filter | False | filter:query,siteId:path |
| GET | `/v1/sites/{siteId}/hotspot/guests` | List Hotspot Guests | False | offset:query,limit:query,filter:query,siteId:path |
| DELETE | `/v1/sites/{siteId}/hotspot/guests/{guestId}` | End Hotspot Guest Access | False | guestId:path,siteId:path |
| GET | `/v1/sites/{siteId}/hotspot/guests/{guestId}` | Get Hotspot Guest Details | False | guestId:path,siteId:path |
| DELETE | `/v1/sites/{siteId}/hotspot/guests/{guestId}/personal-wifi-password` | Revoke Personal WiFi Password | False | guestId:path,siteId:path |
| POST | `/v1/sites/{siteId}/hotspot/guests/{guestId}/personal-wifi-password` | Issue Personal WiFi Password | False | guestId:path,siteId:path |
| DELETE | `/v1/sites/{siteId}/hotspot/vouchers` | Delete Vouchers | False | filter:query,siteId:path |
| GET | `/v1/sites/{siteId}/hotspot/vouchers` | List Vouchers | False | offset:query,limit:query,filter:query,siteId:path |
| POST | `/v1/sites/{siteId}/hotspot/vouchers` | Generate Vouchers | True | siteId:path |
| DELETE | `/v1/sites/{siteId}/hotspot/vouchers/{voucherId}` | Delete Voucher | False | voucherId:path,siteId:path |
| GET | `/v1/sites/{siteId}/hotspot/vouchers/{voucherId}` | Get Voucher Details | False | voucherId:path,siteId:path |
| GET | `/v1/sites/{siteId}/networks` | List Networks | False | offset:query,limit:query,filter:query,siteId:path |
| POST | `/v1/sites/{siteId}/networks` | Create Network | True | siteId:path |
| DELETE | `/v1/sites/{siteId}/networks/{networkId}` | Delete Network | False | networkId:path,force:query,siteId:path |
| GET | `/v1/sites/{siteId}/networks/{networkId}` | Get Network Details | False | networkId:path,siteId:path |
| PUT | `/v1/sites/{siteId}/networks/{networkId}` | Update Network | True | networkId:path,siteId:path |
| GET | `/v1/sites/{siteId}/networks/{networkId}/references` | Get Network References | False | networkId:path,siteId:path |
| GET | `/v1/sites/{siteId}/radius/profiles` | List Radius Profiles | False | offset:query,limit:query,filter:query,siteId:path |
| GET | `/v1/sites/{siteId}/switching/lags` | List LAGs | False | offset:query,limit:query,filter:query,siteId:path |
| GET | `/v1/sites/{siteId}/switching/lags/{lagId}` | Get LAG Details | False | lagId:path,siteId:path |
| GET | `/v1/sites/{siteId}/switching/mc-lag-domains` | List MC-LAG Domains | False | offset:query,limit:query,filter:query,siteId:path |
| GET | `/v1/sites/{siteId}/switching/mc-lag-domains/{mcLagDomainId}` | Get MC-LAG Domain | False | mcLagDomainId:path,siteId:path |
| GET | `/v1/sites/{siteId}/switching/switch-stacks` | List Switch Stacks | False | offset:query,limit:query,filter:query,siteId:path |
| GET | `/v1/sites/{siteId}/switching/switch-stacks/{switchStackId}` | Get Switch Stack | False | switchStackId:path,siteId:path |
| GET | `/v1/sites/{siteId}/traffic-matching-lists` | List Traffic Matching Lists | False | offset:query,limit:query,filter:query,siteId:path |
| POST | `/v1/sites/{siteId}/traffic-matching-lists` | Create Traffic Matching List | True | siteId:path |
| DELETE | `/v1/sites/{siteId}/traffic-matching-lists/{trafficMatchingListId}` | Delete Traffic Matching List | False | trafficMatchingListId:path,siteId:path |
| GET | `/v1/sites/{siteId}/traffic-matching-lists/{trafficMatchingListId}` | Get Traffic Matching List | False | trafficMatchingListId:path,siteId:path |
| PUT | `/v1/sites/{siteId}/traffic-matching-lists/{trafficMatchingListId}` | Update Traffic Matching List | True | trafficMatchingListId:path,siteId:path |
| GET | `/v1/sites/{siteId}/vpn/servers` | List VPN Servers | False | offset:query,limit:query,filter:query,siteId:path |
| GET | `/v1/sites/{siteId}/vpn/site-to-site-tunnels` | List Site-To-Site VPN Tunnels | False | offset:query,limit:query,filter:query,siteId:path |
| GET | `/v1/sites/{siteId}/wans` | List WAN Interfaces | False | offset:query,limit:query,siteId:path |
| GET | `/v1/sites/{siteId}/wifi/broadcasts` | List Wifi Broadcasts | False | offset:query,limit:query,filter:query,siteId:path |
| POST | `/v1/sites/{siteId}/wifi/broadcasts` | Create Wifi Broadcast | True | siteId:path |
| DELETE | `/v1/sites/{siteId}/wifi/broadcasts/{wifiBroadcastId}` | Delete Wifi Broadcast | False | wifiBroadcastId:path,force:query,siteId:path |
| GET | `/v1/sites/{siteId}/wifi/broadcasts/{wifiBroadcastId}` | Get Wifi Broadcast Details | False | wifiBroadcastId:path,siteId:path |
| PUT | `/v1/sites/{siteId}/wifi/broadcasts/{wifiBroadcastId}` | Update Wifi Broadcast | True | wifiBroadcastId:path,siteId:path |
