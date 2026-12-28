# Linux Hardening

Two small Bash scripts I use on my Kali laptop: one checks common security settings, the other tightens a few of them.

## Use it

Read the scripts before running them.

```bash
bash check.sh                 # look only, changes nothing
sudo bash harden.sh           # apply the settings
sudo bash harden.sh --undo    # restore the previous settings
```

## What it changes

| Setting | Why |
|---|---|
| `kernel.yama.ptrace_scope = 1` | A program can normally only inspect processes it started, so malware has a harder time reading secrets from other apps |
| `kernel.dmesg_restrict = 1` | Kernel logs can reveal details that help an attacker |
| `kernel.kptr_restrict = 1` | Hides kernel addresses, which makes kernel exploits harder |
| LLMNR off | Stops attackers on the same network from answering name lookups falsely (MITRE ATT&CK T1557.001) |

## Limits

- Made for Debian-based systems with systemd. I use it on Kali.
- `dmesg` and attaching a debugger to a running program will need `sudo`.
- It does not encrypt your disk, set up a firewall or install updates.
- An active service is not proof that it is configured well.

## License

[MIT](LICENSE)
