#!/bin/bash
# The signed list that tells phones about a new image.
#   once:           ./ota-list.sh key
#   per release:    ./ota-list.sh offer dist/lineage-24.0-YYYYMMDD-UNOFFICIAL-jellymax-gsi <image url>
# Commit ota/ afterwards. Upload the image first: phones see the update as soon as it is pushed.
#
# The private key stays in $OTA_KEY, outside of this repository. Whoever has it can install a
# system on every phone that runs these images. Without it no phone takes an update any more.
set -euo pipefail

HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
OTA_KEY="${OTA_KEY:-$HOME/ota-key/ota_key.pem}"
PUB="$HERE/ota/ota_key.der"
LIST="$HERE/ota/ota.json"

die() { echo "ERROR: $*" >&2; exit 1; }

case "${1:-}" in
key)
    [ ! -e "$OTA_KEY" ] || die "$OTA_KEY already exists, not touching it"
    [ ! -e "$PUB" ] || die "$PUB already exists, phones already trust that key"
    umask 077
    mkdir -p "$(dirname "$OTA_KEY")"
    echo "Choose a password for the key."
    openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -aes-256-cbc -out "$OTA_KEY" ||
        { rm -f "$OTA_KEY"; die "no key made"; }
    umask 022
    mkdir -p "$HERE/ota"
    echo "Once more, to write the public part."
    openssl pkey -in "$OTA_KEY" -pubout -outform DER -out "$PUB.tmp" || { rm -f "$PUB.tmp"; die "wrong password?"; }
    mv "$PUB.tmp" "$PUB"
    echo "Private key: $OTA_KEY (back it up offline, never commit it)"
    echo "Public key:  $PUB (commit it)"
    ;;
offer)
    base=${2:-}; url=${3:-}
    [ -n "$base" ] && [ -n "$url" ] || die "usage: $0 offer <path without .img.xz> <image url>"
    [ -s "$OTA_KEY" ] && [ -s "$PUB" ] || die "no key, run: $0 key"
    [ -s "$base.img.xz" ] && [ -s "$base.build-info" ] || die "need $base.img.xz and $base.build-info"
    case $url in https://*/"$(basename "$base").img.xz") ;; *) die "the url is not https or not for this image" ;; esac
    get() { sed -n "s/^$1=//p" "$base.build-info"; }
    date=$(get build_date); variant=$(get variant); spl=$(get patch_level)
    raw_size=$(get raw_size); raw_sha=$(get raw_sha256)
    [[ $date =~ ^[0-9]+$ && $raw_size =~ ^[0-9]+$ && $raw_sha =~ ^[0-9a-f]{64}$ && -n $variant && -n $spl ]] ||
        die "$base.build-info is from an older build.sh"
    [ "$raw_size" -lt $((4 * 1024 * 1024 * 1024)) ] || die "the image does not fit into the 4 GiB that phh-ota reserves"
    echo "Checking the image..."
    [ "$(xz -dc "$base.img.xz" | sha256sum | cut -d' ' -f1)" = "$raw_sha" ] || die "$base.img.xz does not match its .build-info"

    tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
    cat > "$tmp/ota.json" <<JSON
{
  "version": "$(basename "$base" | grep -oE '[0-9]{8}'), patches $spl",
  "date": $date,
  "variants": [
    {
      "name": "$variant",
      "url": "$url",
      "size": $(stat -c %s "$base.img.xz"),
      "raw_size": $raw_size,
      "raw_sha256": "$raw_sha"
    }
  ]
}
JSON
    openssl dgst -sha256 -sign "$OTA_KEY" -out "$tmp/ota.json.sig" "$tmp/ota.json"
    openssl dgst -sha256 -verify "$PUB" -keyform DER -signature "$tmp/ota.json.sig" "$tmp/ota.json" ||
        die "the private key does not belong to $PUB"
    cp "$tmp/ota.json" "$tmp/ota.json.sig" "$HERE/ota/"
    cat "$LIST"
    ;;
*) sed -n '2,9s/^# \{0,1\}//p' "$0"; exit 1 ;;
esac
