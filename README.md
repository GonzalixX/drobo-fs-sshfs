<p align="center">
  <img src="docs/media/banner.svg" alt="Drobo FS, reborn: a dead 2010 NAS turned into an encrypted network drive for a small studio" width="100%">
</p>

<p align="center">
  <img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-Windows%20clients-5391FE?logo=powershell&logoColor=white">
  <img alt="BusyBox sh" src="https://img.shields.io/badge/sh-BusyBox%20on%20ARM-4EAA25?logo=gnubash&logoColor=white">
  <img alt="OpenSSH" src="https://img.shields.io/badge/OpenSSH-key%20auth%20only-1f2328?logo=openssh&logoColor=white">
  <img alt="WinFsp + SSHFS-Win" src="https://img.shields.io/badge/WinFsp-SSHFS--Win-7aa2f7">
  <img alt="MIT license" src="https://img.shields.io/badge/license-MIT-bb9af7">
</p>

<p align="center">
  <b>A NAS whose maker went bankrupt, brought back as a self-mounting, SSH-encrypted <code>Z:</code> drive<br>for the five Windows laptops of a small family writing studio, at the office or from home.</b>
</p>

---

The studio had a **Drobo FS**: a 5-bay NAS from 2010 with its own data protection (*BeyondRAID*) and an embedded ARM Linux underneath. It was full of healthy disks and completely useless: it only spoke **SMB1** (disabled in Windows 10/11 for good reason), nobody remembered any credentials, and its manufacturer had been liquidated, taking firmware, support, downloads and the website with it.

The goal was simple to state: every person opens File Explorer and sees a drive called **Proyectos** that connects by itself at sign-in, anywhere, without learning any new software, and without exposing a never-patched box to the internet.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/media/timeline-dark.svg">
    <img src="docs/media/timeline-light.svg" alt="Timeline: Drobo FS launched April 2010; StorCentric bought Drobo in 2018; Chapter 11 in June 2022; support ended January 2023; liquidation April 2023; website gone February 2024; this project brought it back in August 2025" width="100%">
  </picture>
</p>

## Architecture

```mermaid
flowchart LR
    subgraph L["💻 Windows laptop (×5)"]
        direction TB
        E["File Explorer<br/><b>Z: Proyectos</b>"] --> S["SSHFS-Win"]
        S --> W["WinFsp<br/>(FUSE for Windows)"]
        K["🔑 ed25519 key<br/>one per laptop"]
    end
    subgraph R["🌐 Router"]
        N["NAT<br/>:2222 → :22"]
    end
    subgraph D["🗄️ Drobo FS · ARM + BusyBox"]
        direction TB
        O["OpenSSH DroboApp<br/>sshd + sftp-server<br/><i>public-key only</i>"] --> P["/mnt/DroboFS/Shares/<br/><b>Proyectos</b>"]
        A["~user/.ssh/authorized_keys"]
    end
    W -- "SFTP over SSH<br/>(office or home)" --> N --> O
    K -. "authenticates" .-> A

    classDef hot fill:#7aa2f7,stroke:#7aa2f7,color:#0d1117
    class E,P hot
```

**One encrypted service exposed, nothing else.** The Drobo only runs `sshd` + `sftp-server`; Windows sees a normal network drive; adding or removing a person is one line in `authorized_keys`; it works the same inside and outside the office.

## What I did

| Phase | Work |
|---|---|
| 🏺 **Archaeology** | Identify the exact model, recover Drobo Dashboard, understand the *DroboApps* framework (`.tgz` packages the firmware installs at boot) and track down archived community packages on GitHub, since the official site no longer exists. |
| 🐚 **Getting a shell** | First Dropbear, then the **OpenSSH** DroboApp (with `sftp-server`) plus **sudo**. From there on, it is admin work on an embedded Linux like any other. |
| 💽 **Storage** | Drop protection from *Dual Disk Redundancy* to single redundancy to win back usable capacity, with the risk written down ([docs/03](docs/03-almacenamiento-y-redundancia.md)). |
| 👥 **Users & keys** | One account per person on the Drobo and one ed25519 key per laptop. Passwords out of the daily workflow. |
| 🪟 **Windows client** | WinFsp + SSHFS-Win → the share mounted as a persistent network drive with a friendly name in Explorer, plus a reconnect task at sign-in. |
| 🔒 **Remote access** | Port forwarding on the router (external `2222` → internal `22`), hardened `sshd_config` (key-only, validated with `sshd -t`, auto-rollback on failure), SMB1 removed from every client. |
| 📦 **Hand-off** | A short [user guide](docs/guia-usuario.md) for the studio and scripts so onboarding a laptop is three commands. |

### Options I ruled out

| Option | Why not |
|---|---|
| **ownCloud** as a DroboApp | Installed but the web service never answered; ancient PHP/Apache on an unpatched box is attack surface; DB, TLS and `trusted_domains` are too much upkeep for 5 people; Windows' WebDAV client has file-size and self-signed-cert issues. |
| **WebDAV / SabreDAV** | No package available for this model among the ones I could recover. |
| **SMB1** (factory default) | Requires re-enabling a protocol Microsoft disabled for security on every laptop, and opening SMB to the internet is not an option. |
| ✅ **SSH + SSHFS** | One encrypted service, tiny footprint on the NAS, a normal drive for users, onboarding is one line, works anywhere. |

Full reasoning in [docs/07](docs/07-descartado.md).

## Onboarding a laptop

```mermaid
sequenceDiagram
    autonumber
    actor U as Laptop (PowerShell)
    actor A as Admin
    participant D as Drobo FS
    U->>U: 1-instalar-dependencias.ps1 (WinFsp + SSHFS-Win via winget)
    U->>U: 2-generar-clave.ps1 (ed25519, .pub to clipboard)
    U-->>A: send the public key
    A->>D: sudo sh alta-clave.sh <user> "<pub key>"
    U->>U: 3-montar-unidad.ps1 (Z: "Proyectos" + reconnect task)
    U->>D: SFTP over SSH, key auth
    D-->>U: Z:\ appears in File Explorer
```

```powershell
# 0) Fill in the installation parameters once (real values stay out of git)
Copy-Item config\drobo.config.example.ps1 config\drobo.config.ps1
notepad config\drobo.config.ps1

# 1) Install WinFsp and SSHFS-Win
.\scripts\windows\1-instalar-dependencias.ps1

# 2) Generate this laptop's key and send the .pub to the admin
.\scripts\windows\2-generar-clave.ps1

# 3) (Admin, on the Drobo) authorize the key — scripts copied over with scp, see docs/04
#    sudo sh ~/alta-clave.sh <user> "<contents of the .pub>"

# 4) Mount Z: as "Proyectos", reconnecting at every sign-in
.\scripts\windows\3-montar-unidad.ps1

# If anything fails: read-only health check (software, key, network, login, path, drive)
.\scripts\windows\diagnostico.ps1
```

If PowerShell blocks the scripts: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`.

## The device

| | |
|---|---|
| Model | Drobo FS · `DRDS2A21` (Data Robotics, later Drobo, Inc.) |
| Launched | April 2010 · $699 without disks |
| Bays / network | 5 × 3.5" SATA · 1 × Gigabit Ethernet |
| Factory protocols | CIFS/SMB (SMB1) and AFP |
| Protection | BeyondRAID, single or dual disk redundancy |
| Platform | Marvell ARM SoC, Linux + BusyBox, extensible with *DroboApps* |

## Repository map

```
docs/                               Full write-up (in Spanish)
  01-contexto.md                    The device, the problem, the starting point
  02-acceso-ssh-al-drobo.md         DroboApps, Dropbear → OpenSSH, sudo, first steps in the shell
  03-almacenamiento-y-redundancia.md  BeyondRAID, dual → single redundancy, accepted risk
  04-usuarios-y-claves.md           Adding people and public keys
  05-cliente-windows.md             WinFsp + SSHFS-Win, UNC prefixes, persistent drive
  06-acceso-remoto-y-seguridad.md   Router, sshd hardening, SMB1
  07-descartado.md                  ownCloud, WebDAV, SMB1… and why not
  08-resolucion-de-problemas.md     Real errors that came up, and their cause
  guia-usuario.md                   The deliverable for the studio (clean version)
scripts/
  windows/                          PowerShell, run on each laptop
    1-instalar-dependencias.ps1     WinFsp + SSHFS-Win (winget)
    2-generar-clave.ps1             ed25519 key in ~/.ssh/id_rsa, .pub to clipboard
    3-montar-unidad.ps1             Persistent Z: with friendly name (+ reconnect task)
    diagnostico.ps1                 Checks software, key, network, login and path; changes nothing
    desmontar-unidad.ps1 · desactivar-smb1.ps1
  drobo/                            BusyBox-compatible sh, run on the Drobo
    alta-clave.sh / baja-clave.sh   Manage authorized_keys with correct permissions
    endurecer-sshd.sh               Public-key only; validates with sshd -t and restores on failure
    estado.sh                       Capacity, apps, services, ports and keys
config/
  sshd_config.recomendado           Hardening directives
  ssh_config.ejemplo                "drobo" alias for the Windows OpenSSH client
  drobo.config.example.ps1          Installation parameters (copy to drobo.config.ps1)
```

> [!NOTE]
> The detailed documentation, script messages and the user guide are written in **Spanish**, because they were delivered to a Spanish studio.

## Troubleshooting highlights

Real problems from the rollout, each explained in [docs/08](docs/08-resolucion-de-problemas.md):

- `net use` → *System error 67: network name not found* (SSHFS-Win's generic error: key name, passphrase, `!` port syntax, path…)
- WinFsp installed in `Program Files (x86)` while SSHFS-Win is in `Program Files`
- SSH login works but `ls` shows nothing
- Still asks for a password after the key was added
- The DroboApp will not install
- The drive shows a red X after boot
- The drive name is absurdly long

## Sensitive data

This repository contains **no** public IPs, passwords or keys. Real values live in `config/drobo.config.ps1`, which is git-ignored. The original Word/PDF guide stays out of version control for the same reason; [docs/guia-usuario.md](docs/guia-usuario.md) is its sanitised version.

## Tools

Drobo Dashboard · DroboApps (OpenSSH, sudo, Dropbear) · BusyBox · OpenSSH for Windows · [WinFsp](https://github.com/winfsp/winfsp) · [SSHFS-Win](https://github.com/winfsp/sshfs-win) · PowerShell · consumer router with NAT

## License

[MIT](LICENSE).

---

<sub>Done in August 2025, leaning on community documentation and forums (archived DroboApps repos, WinFsp/SSHFS-Win issues, Super User) and on day-to-day Linux and terminal experience.</sub>
