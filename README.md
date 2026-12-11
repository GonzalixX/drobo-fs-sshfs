<p align="center">
  <img src="docs/media/banner.svg" alt="Drobo FS" width="100%">
</p>

A small family writing studio (5 people, Windows laptops) had an old Drobo FS, a 5-bay NAS from 2010, sitting unused. The disks were fine, but the box only spoke SMB1, which Windows 10/11 disable for security, nobody remembered the passwords, and the company that made it had been liquidated in 2023, so there were no downloads, no support and no website left.

I got it working again as a network drive. Now everyone sees a `Z:` drive called *Proyectos* in File Explorer that connects by itself when they log in, at the office or from home, over SSH with key authentication.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/media/timeline-dark.svg">
    <img src="docs/media/timeline-light.svg" alt="Timeline: Drobo FS launched April 2010; StorCentric bought Drobo in 2018; Chapter 11 in June 2022; support ended January 2023; liquidation April 2023; website gone February 2024; this project in August 2025" width="100%">
  </picture>
</p>

## How it's set up

```mermaid
flowchart LR
    subgraph L["Windows laptop (×5)"]
        direction TB
        E["File Explorer<br/>Z: Proyectos"] --> S["SSHFS-Win"]
        S --> W["WinFsp"]
        K["ed25519 key<br/>(one per laptop)"]
    end
    subgraph R["Router"]
        N["NAT<br/>:2222 → :22"]
    end
    subgraph D["Drobo FS (ARM + BusyBox)"]
        direction TB
        O["OpenSSH DroboApp<br/>sshd + sftp-server<br/>keys only"] --> P["/mnt/DroboFS/Shares/<br/>Proyectos"]
        A["~user/.ssh/authorized_keys"]
    end
    W -- "SFTP over SSH" --> N --> O
    K -. "auth" .-> A
```

The only thing exposed to the internet is SSH on one port. The Drobo just runs `sshd` and `sftp-server`, Windows sees an ordinary network drive, and adding or removing someone is one line in `authorized_keys`.

## What I did

1. Find out what it was: identify the exact model, get Drobo Dashboard back, and figure out the *DroboApps* system (`.tgz` packages the firmware installs on boot). The official site is gone, so the packages came from community archives on GitHub.
2. Get a shell: first Dropbear, then the OpenSSH DroboApp (which includes `sftp-server`) and sudo. From there it's a small embedded Linux.
3. Storage: switch the protection from dual to single disk redundancy to get usable space back. The risk is written down in [docs/03](docs/03-almacenamiento-y-redundancia.md).
4. Users and keys: one account per person on the Drobo and one ed25519 key per laptop, so nobody types passwords day to day.
5. Windows: WinFsp + SSHFS-Win to mount the share as a persistent drive with a readable name, plus a task that reconnects it at login.
6. Remote access: port forward on the router (external `2222` → internal `22`), `sshd_config` set to keys only (the script checks it with `sshd -t` and rolls back if it fails), and SMB1 turned off on the laptops.
7. Hand-off: a short [guide for the users](docs/guia-usuario.md) and scripts so setting up a new laptop is three commands.

I also tried ownCloud as a DroboApp (it installed but the web service never responded, and an old PHP/Apache stack on an unpatched box isn't something I wanted on the internet), WebDAV (no package for this model) and SMB1 (would mean turning an insecure protocol back on in every laptop, and it's useless for remote access). Details in [docs/07](docs/07-descartado.md).

## Setting up a laptop

```powershell
# 0) Fill in the parameters once (the real values stay out of git)
Copy-Item config\drobo.config.example.ps1 config\drobo.config.ps1
notepad config\drobo.config.ps1

# 1) Install WinFsp and SSHFS-Win
.\scripts\windows\1-instalar-dependencias.ps1

# 2) Create the laptop's key and send the .pub to the admin
.\scripts\windows\2-generar-clave.ps1

# 3) (Admin, on the Drobo) authorize the key; see docs/04 for copying the scripts over with scp
#    sudo sh ~/alta-clave.sh <user> "<contents of the .pub>"

# 4) Mount Z: as "Proyectos", reconnecting at every login
.\scripts\windows\3-montar-unidad.ps1

# If something fails: checks software, key, network, login, path and drive without changing anything
.\scripts\windows\diagnostico.ps1
```

If PowerShell blocks the scripts: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`.

## Repository

The full write-up, the script messages and the user guide are in Spanish, since that's what the studio uses.

```
docs/
  01-contexto.md                      the device, the problem and the starting point
  02-acceso-ssh-al-drobo.md           DroboApps, Dropbear → OpenSSH, sudo
  03-almacenamiento-y-redundancia.md  BeyondRAID and the redundancy change
  04-usuarios-y-claves.md             adding people and keys
  05-cliente-windows.md               WinFsp + SSHFS-Win, UNC paths, persistent drive
  06-acceso-remoto-y-seguridad.md     router, sshd hardening, SMB1
  07-descartado.md                    what I tried and dropped
  08-resolucion-de-problemas.md       errors that came up and what caused them
  guia-usuario.md                     the guide for the studio
scripts/windows/                      PowerShell, run on each laptop
scripts/drobo/                        BusyBox sh, run on the Drobo (keys, sshd hardening, status)
config/                               sshd_config, ssh_config and the parameters template
```

Some of the problems that came up, all explained in [docs/08](docs/08-resolucion-de-problemas.md): `net use` failing with *System error 67* (SSHFS-Win's catch-all error: wrong key name, a passphrase, `!` instead of `:` for the port, the path…), WinFsp and SSHFS-Win installed in different `Program Files` folders, still being asked for a password after adding the key, and the drive showing a red X after boot.

## The device

| | |
|---|---|
| Model | Drobo FS, `DRDS2A21` (Data Robotics, later Drobo, Inc.) |
| Released | April 2010, $699 without disks |
| Bays / network | 5 × 3.5" SATA, 1 × Gigabit Ethernet |
| Protocols | CIFS/SMB (SMB1) and AFP |
| Protection | BeyondRAID, single or dual disk redundancy |
| Platform | Marvell ARM SoC, Linux + BusyBox, DroboApps |

## Sensitive data

There are no public IPs, passwords or keys in this repo. The real values go in `config/drobo.config.ps1`, which is in `.gitignore`. The original Word/PDF guide isn't in git for the same reason; [docs/guia-usuario.md](docs/guia-usuario.md) is a cleaned-up version.

## License

[MIT](LICENSE). Done in August 2025, with a lot of help from community docs and forums (the archived DroboApps repos, the WinFsp/SSHFS-Win issues, Super User).
