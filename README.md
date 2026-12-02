# InstallSCWvueWeewx.com

Saratoga weather template site for **https://sancapweather.com** (and www) in Sanibel, Florida, fed by **WeeWX**
from a Davis **Vantage Vue** station. It replaced the Cumulus-based site on 2026-12-01.

This repository is built the same way as [InstallNwRtlSdr.com](https://github.com/jkozik/InstallNwRtlSdr.com)
(Saratoga Base-USA + WEEWX-plugin), using the site settings from
[InstallSCWvue.com](https://github.com/jkozik/InstallSCWvue.com) (the older Cumulus-based sancapweather.com).

- Image: `jkozik/scwvueweewx.com`, `FROM php:8.4-apache`. Docker Hub has version tags only (`v1.0`, `v1.1`, `v1.2`, ...).
- **Production:** Kubernetes cluster (deployment `scwvueweewx`), reached through the Cloudflare
  **homelan** tunnel: `sancapweather.com` / `www` → `http://192.168.100.209:30458` (the cluster
  port is shared and routed by Host header).
- **Local testing only:** `docker compose` on port `8087` (8084 = scwvue.com, 8085 = nw.com, 8086 = nwrtlsdr.com).
  It was the first test site, new.sancapweather.com, until the cluster took over. Bring it up only to test a build.
- Webcam: `/mount/webcam/sancap-bayou-view.jpg` and `camera_status.txt` are uploaded every 5 minutes by the
  `ringcam` cron job on 192.168.100.128 (picture from Home Assistant/ring-mqtt on osprey) by FTP to the cluster.

## Release steps
1. Change files and commit.
2. `docker build --no-cache --pull -t jkozik/scwvueweewx.com:vX.Y .`
3. Test it locally against the live share, e.g.
   `docker run --rm -d --name scw-test -p 8097:80 -v /mnt/weewxscwvue_share:/var/www/html/mount jkozik/scwvueweewx.com:vX.Y`,
   then load the pages and look for PHP `Deprecated` / `Warning` output.
4. `docker push jkozik/scwvueweewx.com:vX.Y`, then update the image tag of the cluster deployment.

## Weather data share

WeeWX ftps its output (`clientraw*.txt`, `WEEWXtags.php`, `gauge-data.txt`, `NOAA/`, graph `.png`s)
to the ftp server at 192.168.100.153. That directory is NFS mounted on the docker host:

```
# /etc/fstab
192.168.100.153:/home/nfs/weather-stations/sancapvueweewx/public_html  /mnt/weewxscwvue_share  nfs  defaults,_netdev  0 0
```

The server exports the parent `/home/nfs/weather-stations` to 192.168.100.0/24, so the subdirectory mounts directly.

```bash
sudo mkdir -p /mnt/weewxscwvue_share
sudo mount /mnt/weewxscwvue_share
ls /mnt/weewxscwvue_share      # expect clientraw.txt, WEEWXtags.php, gauge-data.txt, NOAA/, *.png
```

Inside the container the share is `/var/www/html/mount`, and `customizeSettings.sh` points the
template at `./mount/...`.

## Build and run

```bash
docker compose build --no-cache --pull
docker compose up -d
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:8087/index.php
```

The build log is long. Look for `sed:` / `mv:` errors from `customizeSettings.sh` and test the
pages for PHP `Deprecated` / `Warning` output after each Saratoga release.

## customizeSettings.sh

Started from the InstallNwRtlSdr.com script (WeeWX paths, PHP 8 fixes, davcon WD mode, Steel
Gauges reading `gauge-data.txt`) with the InstallSCWvue.com site values swapped in:

- SanCapWeather.com, Sanibel FL, lat/long, `America/New_York`, NWS zone FLZ165 / county FLC071,
  radar TBW, METAR KFMY plus the nearby SW Florida METAR list, the SanCap external links menu
- Vantage Vue station-specific changes:
  - `$SITE['UV']` / `$SITE['SOLAR']` = false, Steel Gauges UV and Solar gauges off
  - davcon console set to `VUE` (menu caption "Vue Console"), `$vp2Plus = 'N'`
  - `ajax-gizmo.php`: default `$VPuv` to `'--'` (WEEWXtags.php does not define it without a UV sensor)
- `wxstatus.php`: the WeeWX NOAA report age limit is 24h+15m (the template's Cumulus value) instead of 5:15.
  WeeWX only uploads the NOAA files when their contents change, so a 20-60 minute age is normal.
- Extra pages: `wxtides.php` (Captiva Sound tides), `wxweatherlink.php`, `wxwebcam.php` (from InstallSCWvue.com)
