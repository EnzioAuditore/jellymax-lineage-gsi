# LineageOS 24 (Android 17) GSI for the Unihertz Jelly Max

Build scripts for an unofficial LineageOS image for the Jelly Max (MT6878, `g78v78c2k`),
meant to be rebuilt every month so the Android side of the phone keeps getting security patches.

> **Status:** in daily use on one Jelly Max EEA with stock V01.00.07 underneath, since 2026-12-27.
> Going back to stock has not been tried yet, see [Installing](#installing).

This is a GSI: it replaces the system partition only. Kernel, vendor and modem stay Unihertz's.
Not affiliated with LineageOS or Unihertz.

**Download:** [releases](https://github.com/EnzioAuditore/jellymax-lineage-gsi/releases). Read
[Before you trust an image](#before-you-trust-an-image) and [Installing](#installing) first.

**Questions and reports:** [thread on XDA](https://xdaforums.com/t/gsi-17-unofficial-ota-lineageos-24-for-the-unihertz-jelly-max.4815494/).

Plans are in [ROADMAP.md](ROADMAP.md).

Why this exists: [WHY_WHY_WHY.md](WHY_WHY_WHY.md).

## Hardware status

| Feature | Status |
|---|---|
| Fingerprint reader | works |
| Main and front camera | take photos, quality not compared with stock |
| Telephoto camera | works, also in the LineageOS camera |
| Calls, SMS | work without extra steps |
| Mobile data | works, off by default after the first boot |
| Wi-Fi, Bluetooth | work |
| NFC | reads cards, payments not tested |
| GPS | works (GPS, GLONASS, Galileo, BeiDou) |
| VoLTE, 5G | not tested on this build yet |
| Red button | short press, double tap and long press can be set under *System*, *Buttons* |
| Rear LEDs | pulse red while charging and for notifications (not in the image 20261228) |
| Play Integrity | not possible, the bootloader stays unlocked |
| Tracker blocking | works system-wide through Advanced Privacy, without using the VPN slot |
| Banking apps (with microG) | Erste, N26 and Alior work, Revolut refuses the unlocked bootloader |

Details, the list of tried apps and the list of what is still to be tested are in
[TESTED.md](TESTED.md).

## Before you trust an image

- The images in the releases are signed with my keys, and you take my word for what is in them.
  If that is not enough, build your own. Switching between my images and your own means wiping the
  phone, because the keys differ.
- The bootloader stays unlocked. Whoever has the phone in their hands can flash something else.
- It is a `userdebug` build, like most unofficial ones: once USB debugging is allowed for a
  computer, that computer can do more than on a stock phone.
- The GSI base can treat apps signed by two well-known GSI developers like system apps, for their
  IMS add-ons. Calls work here without those apps, so it is off. In the image 20261228 it is still
  on: Treble settings, *Misc*, *Security*, turn off both *Trust apps signed by...* switches and
  reboot.
- The GSI base reports the bootloader as locked to apps, although it is not. That is a property
  only, real attestation still shows the truth.
- If the phone has not finished booting after three minutes, the GSI base opens `adb` without asking,
  so that a hanging build can be repaired. It closes again once the boot completes.

## Building

Needs 64 GB of RAM (a little less works better with zram) and 400 GB of disk, 500 GB with
ccache. The commands are for Debian 13 / LMDE 7. Build as a normal user, not as root.

Packages, as root:

```bash
apt install bc bison build-essential ccache curl erofs-utils flex \
  g++-multilib gcc-multilib git git-lfs gnupg gperf imagemagick kmod \
  protobuf-compiler python3-protobuf lib32readline-dev lib32z1-dev libdw-dev \
  libelf-dev libgnutls28-dev lz4 libsdl1.2-dev libssl-dev libxml2 libxml2-utils \
  lzop pngcrush rsync schedtool squashfs-tools xsltproc xxd zip zlib1g-dev \
  python-is-python3 patch unzip xz-utils
```

`repo` and git, as the build user:

```bash
mkdir -p ~/bin
curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o ~/bin/repo
chmod a+x ~/bin/repo
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc && source ~/.bashrc
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git lfs install
```

First time:

```bash
git clone https://github.com/EnzioAuditore/jellymax-lineage-gsi.git
cd jellymax-lineage-gsi
./build.sh init
./build.sh sync
./build.sh keys     # back up src/vendor/lineage-priv/keys offline, never publish it
git clone https://gitlab.e.foundation/e/os/advanced-privacy.git ../advanced-privacy
./build-advanced-privacy.sh ../advanced-privacy src
./build.sh patch
./build.sh image
```

Every month: `./build.sh update`. The result is in `dist/`: the image, its checksum and a
manifest with the exact revision of every project.

Losing the keys means wiping the phone for the next build. An encrypted copy:

```bash
tar cz -C src/vendor/lineage-priv keys | gpg -c -o ~/jellymax-keys.tar.gz.gpg
```

If the build is killed for lack of memory, try `SOONG_BUILD_GOMEMLIMIT=24GiB ./build.sh image`.

### When patches stop applying

LineageOS follows its branch, everything else is pinned in `manifest/20-jellymax.xml`. The
upstream patch script only prints a patch that does not apply and carries on. `build.sh` stops
there instead, so an image never ships with fixes missing.

If that happens, look for newer revisions of `treble_patches` and the TrebleDroid projects and
move the pins together. TrebleDroid reworked its `android-17.0` branch on 2026-12-22/23 for
`android-17.0.0_r2`. When LineageOS moves to that tag, the pins have to move too.

## Installing

**This wipes the phone.** Before you start:

- Download the stock firmware for your region (EEA or non-EEA), matching the version on your
  phone or newer. Without it there is no way back.
- Know that the way back is untested. SP Flash Tool 6.2316 could not read this phone on two
  computers. [mtkclient](https://github.com/bkerler/mtkclient) on Linux could, so make a backup of
  the partitions with it first, above all `nvram`, `nvdata`, `nvcfg`, `proinfo`, `protect1` and
  `protect2`. They hold the IMEI and calibration data. Keep them private.
- Do not use *Format All + Download* in SP Flash Tool. It erases the IMEI and calibration data.
- Never lock the bootloader while this image is installed.

1. Enable *OEM unlocking* and *USB debugging*, then:
   ```bash
   adb reboot bootloader
   fastboot flashing get_unlock_ability   # must say true
   fastboot flashing unlock               # press volume up within 5 seconds
   fastboot getvar unlocked               # must say yes
   ```
   The screen stays on the boot logo in this mode. If the ability is false, *OEM unlocking* is
   off: `unlock` then fails with "Prohibit unlock operation", or says OKAY and does nothing.
2. Flash `vbmeta.img` from the stock firmware of the version on the phone:
   ```bash
   fastboot --disable-verity --disable-verification flash vbmeta vbmeta.img
   ```
3. Download the image and its `.sha256` file from the releases, check and unpack it:
   ```bash
   sha256sum -c lineage-24.0-XXXXXXXX-UNOFFICIAL-jellymax-gsi.img.xz.sha256
   unxz -k lineage-24.0-XXXXXXXX-UNOFFICIAL-jellymax-gsi.img.xz
   ```
4. Flash the system from fastbootd:
   ```bash
   fastboot reboot fastboot
   fastboot flash system lineage-24.0-XXXXXXXX-UNOFFICIAL-jellymax-gsi.img
   ```
   If it reports too little space, delete the stock `product` partition of the active slot
   (`fastboot getvar current-slot`) with `fastboot delete-logical-partition product_a` or
   `product_b`, then flash again.
5. Choose *Enter recovery*, wipe data, reboot.

Monthly updates: steps 3 and 4 only, then `fastboot reboot`, no wipe, as long as the keys are the same.

### Updates over the air

In images newer than 20261228. Coming from that one or an older one, flash once more with a cable.

*Treble settings*, *Updater* downloads the image and writes it to a second copy of the system in
`/data`, which takes 4 GB, and twice that while updating. The phone then runs from that copy. The
system partition stays as you flashed it.

- The list of updates is signed, and the image is checked again after it has been written.
- If a new system does not finish booting twice in a row, the phone goes back to the previous one.
  A hanging boot is restarted after seven minutes.
- While the phone runs from such a copy, `fastboot flash system` has no visible effect. Choose
  *Delete OTA files* in the updater first.
- The partition grows old meanwhile, and the phone needs it when the copy is lost. Builds from
  2026-12-30 on have *Make permanent* in the updater for that. Use it once you are happy with the new
  system, because you cannot go back to the previous one afterwards. It writes the system to a new
  partition, compares it with the published checksum and only then lets it take the place of the old
  one. After a restart the phone runs from there, and the 4 GB in `/data` are free again. If it does
  not start that way, it goes back to the copy by itself. The updater reminds you once a day until
  this is done.
- *Make permanent* refuses a system that has been changed, for example with root.

For your own images: `./ota-list.sh key` once, set `OTA_URL` in `pins.env`, commit `ota/`, build, and
run `./ota-list.sh offer` for every release. Without a key the build has no updater.

### microG and F-Droid

Not in the image. Open the Treble settings and choose *microG*, *Install microG and F-Droid*:

```bash
adb shell am start -n me.phh.treble.app/.SettingsActivity
```

Push messages are off after that. In the microG settings turn on *Google device registration*
first, then *Cloud Messaging*, which cannot be switched on before it. Do this before installing
messengers and banking apps: they register for push when they start.

### Advanced Privacy

The tracker blocker of /e/OS is part of the image and on by default. A small patch lets the
system's DNS resolver ask the app about every name, so it works for all apps and next to a VPN. If
the app is not running or does not answer, lookups go through unfiltered.

It only knows the names on the /e/OS list. That list leaves out some big ones, such as
`graph.facebook.com` and `app-measurement.com`, and apps that bring their own encrypted DNS are not
filtered. Its fake location feature does not work here. Hiding the IP address goes through Tor and
does use the VPN slot; it has not been tested.

## Kernel

The stock kernel is a Google GKI build (`6.1.145-android14-11`). Google keeps releasing
[newer android14-6.1 builds](https://source.android.com/docs/core/architecture/kernel/gki-android14-6_1-release-builds)
(6.1.182 in December 2026). Moving to one is a separate step for later: the modules in
`system_dlkm` belong to one kernel build, so both have to change together, and nobody has
tried this on the Jelly Max yet.

## Do not commit

Signing keys, Google apps, Unihertz firmware or vendor files.

## Credits

[LineageOS](https://github.com/LineageOS), [TrebleDroid](https://github.com/TrebleDroid) and
phhusson, [3Rr0rExE404](https://github.com/3Rr0rExE404/LineageOS_gsi) (patch set and build
setup), [MisterZtr](https://github.com/MisterZtr), [cawilliamson](https://github.com/cawilliamson)
(Jelly Max camera), [Peter Cai](https://typeblog.net/gsi) (Jelly Max fingerprint reader).

## License

The files in this repository are under [Apache-2.0](LICENSE), like most of Android and LineageOS.
That covers the scripts, the manifest and the patches written for the Jelly Max, nothing else.

The upstream manifest, patches and key script are downloaded at build time, not copied here. They,
and everything else that ends up in an image, keep their own licenses. Some of the TrebleDroid
and GSI repositories state none. [SOURCES.md](SOURCES.md) says where to get the source code of an
image.
