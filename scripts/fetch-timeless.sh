#!/usr/bin/env bash
# Downloads Timeless Sans from Timeless's official release and puts it at
# assets/fonts/TimelessSansVF.woff2.
#
# The Timeless Free Font License 1.2 allows embedding the font in a website but
# not keeping it in a public repository, so the file is git-ignored and fetched
# here instead: by the Pages workflow on every deploy, or by hand for local work.
#
# Usage: bash scripts/fetch-timeless.sh
set -euo pipefail

url=https://media.timeless.co/type/Timeless-Type-Family-1.094.zip
member=Timeless-Type-Family-1.094/Sans-Grotesk/TimelessSansVF.woff2
checksum=353b3fbb75b8e9b927db12d520ff8d446d89c36897b47a90d70dbe36e9eeb23a
font="$(cd "$(dirname "$0")/.." && pwd)/assets/fonts/TimelessSansVF.woff2"

sha() { shasum -a 256 "$1" | cut -d' ' -f1; }

if [[ -f "$font" && "$(sha "$font")" == "$checksum" ]]; then
  echo "TimelessSansVF.woff2 is already in place"
  exit 0
fi

temporary=$(mktemp -d)
trap 'rm -rf "$temporary"' EXIT

curl --fail --silent --show-error --location --retry 3 "$url" --output "$temporary/timeless.zip"
unzip -p "$temporary/timeless.zip" "$member" > "$temporary/TimelessSansVF.woff2"

if [[ "$(sha "$temporary/TimelessSansVF.woff2")" != "$checksum" ]]; then
  echo "TimelessSansVF.woff2 doesn't match the expected checksum" >&2
  exit 1
fi

mv "$temporary/TimelessSansVF.woff2" "$font"
echo "Fetched TimelessSansVF.woff2"
