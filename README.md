# G2Ray — Improved

A hardened, minimal VLESS proxy running on GitHub Codespaces.

---

## What's improved over the original

| | Original | This version |
|---|---|---|
| Base image | Debian (~80MB) | Alpine (~7MB) |
| Xray version | Hardcoded | Always fetches latest |
| UUID | Hardcoded in code | From secret or auto-generated |
| CPU cores | 2 (60h/month free) | 1 (120h/month free) |
| Error handling | None | Full, with clear messages |
| Config | Static | Template-based |
| VLESS link | Partially wrong | Complete and importable |
| Unnecessary features | github-cli, common-utils | Removed |

---

## Setup

### 1. Fork this repository
Use a secondary GitHub account — not your main one.

### 2. (Recommended) Set a stable UUID secret

Go to your repository → **Settings → Secrets and variables → Codespaces** → New secret:

```
Name:  VLESS_UUID
Value: (generate one at https://www.uuidgenerator.net)
```

Without this, a new UUID is generated every time the Codespace restarts, which means you'll need to re-import the VLESS link each time.

### 3. Create a Codespace

Click **Code → Codespaces → Create codespace on main**.

Wait 2–4 minutes for the build to complete.

### 4. Copy your VLESS link

Once ready, the terminal will print your complete VLESS link:

```
vless://your-uuid@xxxx-443.app.github.dev:443?encryption=none&security=tls&type=xhttp&mode=packet-up&sni=...#G2Ray
```

Import it into **V2RayNG** (Android) or **Clash Meta**.

---

## Free tier usage

GitHub gives each free account **120 core-hours/month**.

With a **1-core** Codespace (this config): **120 real hours/month** (~4 hours/day).

> ⚠️ Stop your Codespace when not in use to preserve your quota.  
> Settings → Codespaces → set **idle timeout** to 30 minutes.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| Build fails | Delete the Codespace and create a new one |
| VLESS link not printed | Check the terminal for `[ERR]` lines |
| Can't connect | Make sure port 443 is set to **Public** in the Ports tab |
| UUID changes every restart | Set the `VLESS_UUID` Codespace secret |
| Slow speeds | Try a different Codespace region |

---

## Disclaimer

This tool is provided for educational purposes. Users are responsible for complying with their local laws and GitHub's Terms of Service.
