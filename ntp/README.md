## NTP Cloudflare sync
Installs a LaunchDaemon that syncs system time every 60 seconds via `sntp`, preferring `time.cloudflare.com` with fallback to `time.nist.gov`.

### Install
```shell
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/homcenco/setup/main/ntp/setup.sh)"
```

### Files
- `/usr/local/bin/ntp-sync-cloudflare.sh` — sync script
- `/Library/LaunchDaemons/com.user.ntp-cloudflare.plist` — LaunchDaemon
- `/var/log/ntp-cloudflare.log` — stdout/stderr
