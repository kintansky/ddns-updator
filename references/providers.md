# DDNS Provider References

## dynv6

### Update API

**Endpoint:** `https://dynv6.com/api/update`

| Parameter     | Required | Description                                      |
|---------------|----------|--------------------------------------------------|
| `zone` / `hostname` | ✅ | Your dynv6 zone name (e.g. `mydomain.dynv6.net`) |
| `token`       | ✅ | HTTP token for this zone                         |
| `ipv4`        | ❌ | IPv4 address / `auto` / `-` (delete)             |
| `ipv6`        | ❌ | IPv6 address / `auto` / `6to4` / `-` (delete)    |
| `ipv6prefix`  | ❌ | IPv6 prefix in CIDR / `auto` / `6to4` / `-`      |

**Auto-detection by protocol version:**
- IPv4 only: `https://ipv4.dynv6.com/api/update?ipv4=auto&token=...`
- IPv6 only: `https://ipv6.dynv6.com/api/update?ipv6=auto&token=...`

### Getting your token

1. Log into [dynv6.com](https://dynv6.com)
2. Navigate to your Zone → **Instructions** tab
3. Copy the **Password** value — this is your HTTP token

### Official docs

- Update API: https://dynv6.com/docs/apis
- REST API spec: https://dynv6.github.io/api-spec/

---

## Other Providers (reference / extensibility)

### DuckDNS
```
GET https://www.duckdns.org/update
  ?domains={domain}
  &token={token}
  &ip={ipv4}
  &ipv6={ipv6}
```

### Cloudflare
Use the Cloudflare API v4 with an API Token:
```
GET https://api.cloudflare.com/client/v4/zones/{zone_id}/dns_records/{record_id}
```
Requires `Authorization: Bearer <token>` header.

### No-IP
```
GET https://dynupdate.no-ip.com/nic/update
  ?hostname={hostname}
  &myip={ip}
```
Requires HTTP Basic Auth (username/password).
