#!/bin/bash
# Builds the Advanced Privacy app of /e/OS (GPL-3.0) for the Jelly Max image.
#   ./build-advanced-privacy.sh <clone of e/os/advanced-privacy> <Android source tree>
# The APK gets a test signature here. The image build replaces it with the platform key.
set -euo pipefail
die() { echo "ERROR: $*" >&2; exit 1; }

[ $# -eq 2 ] || die "usage: $0 <advanced-privacy clone> <source tree>"
[ "$(id -u)" -ne 0 ] || die "do not run this as root"
APP=$(readlink -f "$1")
SRC=$(readlink -f "$2")
OUT="$PWD/AdvancedPrivacy"

[ -d "$APP/.git" ] || die "$APP is not a git clone"
[ -d "$SRC/treble_app/sdk/licenses" ] || die "no treble_app/sdk/licenses in $SRC"
JAVA_HOME="$SRC/prebuilts/jdk/jdk21/linux-x86"
[ -x "$JAVA_HOME/bin/java" ] || JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
[ -x "$JAVA_HOME/bin/java" ] || die "no JDK 21, neither in the source tree nor in the system"
export JAVA_HOME PATH="$JAVA_HOME/bin:$PATH"

# Outside the source tree, because "build.sh sync" cleans that one. Gradle downloads the missing
# SDK packages by itself once the license files are there.
export ANDROID_HOME="$HOME/.cache/jellymax-android-sdk"
mkdir -p "$ANDROID_HOME/licenses"
cp "$SRC"/treble_app/sdk/licenses/* "$ANDROID_HOME/licenses/"

# Work on a fresh copy, so the clone stays untouched
WORK=$(mktemp -d "$HOME/.cache/advanced-privacy.XXXXXX")
git clone -q "$APP" "$WORK"
cd "$WORK"
rev=$(git rev-parse HEAD)

# Release builds hide the icon: /e/OS opens the app from its settings, LineageOS does not
sed -i 's/android\.intent\.category\.INFO/android.intent.category.LAUNCHER/' app/build.gradle
if grep -q 'category\.INFO' app/build.gradle; then die "could not change the launcher category"; fi
# JDK 21 no longer compiles for Java 7
sed -i 's/VERSION_1_7/VERSION_1_8/' permissionseos/libs/hidden-apis-stub/build.gradle

# No key, no crash reports. The map key only serves the fake location map, which we do not use.
export SENTRY_DSN="" MAPBOX_KEY="none"
./gradlew --no-daemon :app:assembleEosRelease

apk=$(find app/build/outputs/apk/eos/release -name '*arm64-v8a*.apk' | head -1)
[ -n "$apk" ] || die "no arm64 APK in app/build/outputs/apk/eos/release"
mkdir -p "$OUT"
cp "$apk" "$OUT/AdvancedPrivacy.apk"
cp privapp-permissions-foundation.e.advancedprivacy.xml "$OUT/"
git diff > "$OUT/changes.diff"
echo "$rev" > "$OUT/SOURCE_REVISION"
echo
ls -lh "$OUT"
echo "Done. Source revision: $rev"
echo "The work copy in $WORK is no longer needed."
