# Homelab private-server retarget (WoW Forever)

Makes this WolkaraForever build talk to our ForeverCore server instead of Blizzard's beta.

Integrated here (iteration 1):
- `homelab-ca.der` — our server CA, appended to the guest trust roots by
  `tools/export_system_anchors.m` (so the client trusts our TLS).
- `../runtime/HomelabPortalDNS.m` — interposes getaddrinfo in the app: the portal host
  `trinity.actual.battle.net` (and any `*.actual.battle.net`) resolves to `bypass.khuong.ca`
  (our dynamic WAN), fresh each call. Override with `FOREVER_PORTAL_TARGET`.

Still required (NOT in this build):
- **Portal**: on-device `_classic_beta_/WTF/Config.wtf` must contain
  `SET portal "trinity.actual.battle.net"` (matches our cert). Set during the Mac-side install.
- **Region key-swap** (iteration 2): overwrite the region-group-8 signing key with ours
  (`02596F0D…BAFC69`) in the guest arena via gm_write, after the client's unpacking
  initializer runs. Without it the client reaches our server but fails the signature check.
  Build-specific inputs are in the Mac patch set (client-profile.h / discovery.json).
