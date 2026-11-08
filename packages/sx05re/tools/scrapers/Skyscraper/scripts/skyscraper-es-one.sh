#!/bin/bash
# Scrape ONE game with Skyscraper (ScreenScraper source) and write an EmulationStation gamelist for it.
# usage: skyscraper-es-one.sh <platform> <rom path> <output dir> [credentials file: line 1 = user, line 2 = password] [region=<code>] [videos=1]
PLATFORM="$1"; ROM="$2"; OUT="$3"; CREDS="$4"
SSUSER=""; SSPASS=""; REGION=""; VIDEOS=0
for opt in "${@:5}"; do case "$opt" in region=*) REGION="${opt#region=}";; videos=1) VIDEOS=1;; esac; done
if [ -n "$CREDS" ] && [ -f "$CREDS" ]; then SSUSER="$(sed -n 1p "$CREDS")"; SSPASS="$(sed -n 2p "$CREDS")"; rm -f "$CREDS"; fi
# drop results from earlier runs (media files are copied by EmulationStation right after each search)
find /tmp/skyscraper-es -mindepth 1 -maxdepth 1 -mmin +15 -exec rm -rf {} + 2>/dev/null
[ -n "$PLATFORM" ] && [ -f "$ROM" ] && [ -n "$OUT" ] || { echo "usage: $0 platform rom outdir [user] [pass]" >&2; exit 2; }

CACHE="/storage/.config/skyscraper/cache/$PLATFORM"
ROMDIR="$(dirname "$ROM")"
rm -rf "$OUT"; mkdir -p "$OUT/media" "$CACHE"
CFG="$OUT/config.ini"
umask 077
{
  echo "[main]"
  echo "artworkXml=\"/usr/share/skyscraper/artwork.xml\""
  echo "unattend=\"true\""
  [ "$VIDEOS" = "1" ] && echo "videos=\"true\""
  if [ -n "$SSUSER" ] && [ -n "$SSPASS" ]; then
    echo "[screenscraper]"
    echo "userCreds=\"$SSUSER:$SSPASS\""
  fi
} > "$CFG"

# Folders are passed on the command line so Skyscraper uses them exactly as given.
COMMON=(-c "$CFG" -p "$PLATFORM" -i "$ROMDIR" -d "$CACHE" -g "$OUT" -o "$OUT/media")
[ -n "$REGION" ] && COMMON+=(--region "$REGION")

# 1) gather: look the game up on ScreenScraper and store the result in Skyscraper's cache
Skyscraper "${COMMON[@]}" -s screenscraper --flags unattend "$ROM" > "$OUT/gather.log" 2>&1
# 2) generate: write an EmulationStation gamelist.xml + media for this one game from the cache
Skyscraper "${COMMON[@]}" -f emulationstation --flags unattend "$ROM" > "$OUT/generate.log" 2>&1
rc=$?
rm -f "$CFG"   # never leave the account password lying around
[ -s "$OUT/gamelist.xml" ] || exit 1
exit $rc