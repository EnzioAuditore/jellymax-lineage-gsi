#!/bin/bash
# LineageOS GSI for the Unihertz Jelly Max.
#   first time:  ./build.sh init && ./build.sh sync && ./build.sh keys
#                ./build.sh patch && ./build.sh image
#   monthly:     ./build.sh update    (= sync, patch, image)
# Source tree: $SRC (default: ./src). Output: ./dist
set -euo pipefail

HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
SRC="${SRC:-$HERE/src}"
DIST="${DIST:-$HERE/dist}"
SYNC_JOBS="${SYNC_JOBS:-4}"
# shellcheck source=pins.env
. "$HERE/pins.env"

die() { echo "ERROR: $*" >&2; exit 1; }
need_tree() { [ -d "$SRC/.repo" ] || die "no source tree in $SRC, run: $0 init"; }

write_manifests() {
    local tmp
    tmp=$(mktemp -d)
    git clone -q "$TREBLE_MANIFEST_URL" "$tmp/m"
    git -C "$tmp/m" checkout -q "$TREBLE_MANIFEST_REV"
    mkdir -p "$SRC/.repo/local_manifests"
    # repo reads these in name order: upstream first, then our pins
    cp "$tmp/m/manifest.xml" "$SRC/.repo/local_manifests/10-treble.xml"
    cp "$HERE/manifest/20-jellymax.xml" "$SRC/.repo/local_manifests/"
    rm -rf "$tmp"
}

cmd_init() {
    local tool
    for tool in repo git git-lfs patch curl openssl ccache; do
        command -v "$tool" >/dev/null || die "missing tool: $tool"
    done
    git config user.email >/dev/null || die "set git user.name and user.email first (git am needs them)"
    mkdir -p "$SRC"
    cd "$SRC"
    repo init -u https://github.com/LineageOS/android.git -b "$LINEAGE_BRANCH" --git-lfs
    write_manifests
}

cmd_sync() {
    need_tree
    cd "$SRC"
    write_manifests
    # Drop the patches of the previous build, including a "git am" that was interrupted
    if [ -f "$SRC/.repo/project.list" ]; then
        # shellcheck disable=SC2016
        repo forall -c 'git am --abort >/dev/null 2>&1; git reset -q --hard; git clean -fdq' || true
    fi
    rm -f "$SRC/.jellymax-patched"
    repo sync --force-sync --optimized-fetch --no-tags --no-clone-bundle --prune -j"$SYNC_JOBS"
    # Exact revision of every project, to be able to reproduce this build. Taken before patching:
    # afterwards patched projects sit on local commits that nobody else can fetch.
    repo manifest -r -o "$SRC/.repo/jellymax-revisions.xml"
}

cmd_patch() {
    need_tree
    cd "$SRC"
    [ ! -e .jellymax-patched ] || die "tree is already patched, run: $0 sync"
    [ -s "$HERE/AdvancedPrivacy/AdvancedPrivacy.apk" ] ||
        die "no AdvancedPrivacy/AdvancedPrivacy.apk, run build-advanced-privacy.sh first"
    mkdir -p "$DIST"
    local log="$DIST/patch.log" p
    bash patches/apply-patches.sh . 2>&1 | tee "$log"
    # The upstream script reports a patch that does not apply and carries on. For a security
    # build that is not good enough: stop instead of shipping an image with parts missing.
    if grep '### FAILED' "$log" >&2; then
        die "the patches above did not apply. See 'When patches stop applying' in README.md"
    fi
    # patches/<path in the source tree>/*.patch
    while IFS= read -r p; do
        git -C "$(dirname "$p")" am "$HERE/patches/$p"
    done < <(cd "$HERE/patches" && find . -name '*.patch' | sort)
    mkdir -p vendor/jellymax
    cp "$HERE"/vendor/jellymax/* "$HERE/AdvancedPrivacy/AdvancedPrivacy.apk" vendor/jellymax/
    # Updates over the air: the image trusts one key and asks one address. Without a key there is
    # no updater in the image.
    if [ -s "$HERE/ota/ota_key.der" ]; then
        mkdir -p treble_app/app/src/main/res/raw
        cp "$HERE/ota/ota_key.der" treble_app/app/src/main/res/raw/
        echo "PRODUCT_SYSTEM_PROPERTIES += ro.system.ota.json_url=$OTA_URL" > vendor/jellymax/ota.mk
    fi
    touch .jellymax-patched
}

cmd_keys() {
    need_tree
    [ ! -e "$SRC/vendor/lineage-priv/keys" ] || die "keys already exist, not touching them"
    [ -d "$SRC/build/make" ] || die "run '$0 sync' first"
    local rev=cfe02e5fc746b5d936a091c3846120ff3a50a81c
    curl -fsSL "https://raw.githubusercontent.com/3Rr0rExE404/LineageOS_gsi/$rev/keygen.sh" -o "$SRC/keygen.sh"
    cd "$SRC"
    bash keygen.sh
}

cmd_image() {
    need_tree
    [ -e "$SRC/.jellymax-patched" ] || die "tree is not patched, run: $0 patch"
    [ -e "$SRC/vendor/lineage-priv/keys/platform.pk8" ] ||
        die "no signing keys, run: $0 keys (or restore your backup to $SRC/vendor/lineage-priv/keys)"
    [ -s "$SRC/.repo/jellymax-revisions.xml" ] || die "no list of revisions, run: $0 sync"
    cd "$SRC"

    local ram cpus jobs spl name img prop
    ram=$(awk '/MemTotal/ {print int($2 / 1048576)}' /proc/meminfo)
    cpus=$(nproc)
    jobs=$(( cpus < ram / 8 ? cpus : ram / 8 ))
    jobs=$(( jobs > 0 ? jobs : 1 ))
    export NINJA_HIGHMEM_NUM_JOBS=$(( ram / 16 > 0 ? ram / 16 : 1 ))
    export SOONG_BUILD_GOMEMLIMIT="${SOONG_BUILD_GOMEMLIMIT:-40GiB}"
    export USE_CCACHE=1 CCACHE_MAXSIZE="${CCACHE_MAXSIZE:-50G}"
    CCACHE_EXEC="$(command -v ccache)"
    export CCACHE_EXEC
    # The build sandbox mounts this directory, so it has to exist beforehand
    mkdir -p "$(ccache -k cache_dir)"
    export GRADLE_OPTS=-Dorg.gradle.daemon=false

    ./treble_app/build.sh
    # envsetup.sh is not written for "set -eu"
    set +eu
    # shellcheck disable=SC1091
    . build/envsetup.sh
    breakfast "$BUILD_TARGET" || die "breakfast failed"
    make systemimage -j"$jobs" || die "build failed"
    img="$OUT/system.img"
    set -eu
    [ -s "$img" ] || die "no image at $img"

    prop="$(dirname "$img")/system/build.prop"
    spl=$(sed -n 's/^ro.build.version.security_patch=//p' "$prop" | head -1)
    name="lineage-24.0-$(date +%Y%m%d)-UNOFFICIAL-jellymax-gsi"
    mkdir -p "$DIST"
    cp "$img" "$DIST/$name.img"
    xz -T0 -f "$DIST/$name.img"
    cp .repo/jellymax-revisions.xml "$DIST/$name.manifest.xml"
    # What this image was built from, for the release notes
    {
        echo "commit=$(git -C "$HERE" describe --always --abbrev=40 --match='' --dirty)"
        echo "patch_level=$spl"
        # For ota-list.sh
        echo "build_date=$(sed -n 's/^ro.system.build.date.utc=//p' "$prop" | head -1)"
        echo "variant=$(sed -n 's/^ro.build.flavor=//p' "$prop" | head -1 | sed 's/-user\(debug\)\?$//')"
        echo "raw_size=$(stat -c %s "$img")"
        echo "raw_sha256=$(sha256sum "$img" | cut -d' ' -f1)"
    } > "$DIST/$name.build-info"
    # Advanced Privacy is GPL-3.0: keep its exact source next to the image
    {
        echo "Advanced Privacy, GPL-3.0, https://gitlab.e.foundation/e/os/advanced-privacy"
        echo "Revision: $(cat "$HERE/AdvancedPrivacy/SOURCE_REVISION")"
        echo "Changes made for this image:"
        cat "$HERE/AdvancedPrivacy/changes.diff"
    } > "$DIST/$name.advanced-privacy.txt"
    (cd "$DIST" && sha256sum "$name.img.xz" > "$name.img.xz.sha256")
    echo
    echo "Done: $DIST/$name.img.xz"
    echo "Security patch level: ${spl:-unknown}"
}

case "${1:-}" in
    init|sync|patch|keys|image) "cmd_$1" ;;
    update) cmd_sync; cmd_patch; cmd_image ;;
    *) sed -n '2,6s/^# \{0,1\}//p' "$0"; exit 1 ;;
esac
