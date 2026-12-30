# Roadmap

In order of priority. No dates: security updates come first, and nothing here may hold up a
monthly build. Work in progress stays on its own branch until it has run on a phone.

## Now

- [x] **Update without a wipe.** A second build flashed over the first one kept the data
      (2026-12-27, same LineageOS branch and patch level).
- [ ] **Finish the hardware checks:** VoLTE, 5G, NFC payments.
- [ ] **microG check:** installs from the Treble settings and passes its self-check, except for the
      optional Services Framework proxy. Erste, N26 and Alior run, Revolut
      does not. Push registration works, delivery over a longer time still to be watched.
- [x] **Tracker blocking with Advanced Privacy** from /e/OS. Without its fake location, which needs
      changes to the framework and to microG.
- [x] **Red button:** camera on a press, ringer mode on a long press, torch on a double tap, each to be
      changed under *System*, *Buttons*, without an extra app.
- [x] **Fewer default connections to Google:** the connectivity check of GrapheneOS and the NTP pool are
      on by default, and the keys of third-party IMS apps are no longer trusted.
- [x] **Updates over the air,** signed, with an automatic way back when a new system does not start.

## Next

1. **Going back to an older patch level.** When an update fails, the phone returns to the previous
   system. Still to be seen with the January patches: does the data stay readable then?
2. **"Make permanent" in the updater.** Written on the branch `permanent`, tested only in a
   simulation so far, with power cuts at every step. Not on a phone yet. An update runs from a file in `/data` and the system partition
   stays old. Once a new system has proved itself, copy it to the partition, check it, start from
   there and delete the file, which gives back 4 GB.
   - Once per update, and the updater keeps reminding until it is done.
   - Do not overwrite the old partition. Create a new one next to it, write and check it there, and
     only then swap the two in the partition table. There is room for that: 3.3 GB are free in
     `super`, an image takes 2.9 GB.
   - Only with at least 50 % battery or on a charger, although a power cut could then only hurt during
     the short swap. If it does, a cable helps.
   - Keep the file until the phone has started from the partition.
3. **Colours for the rear LEDs:** red, green and blue all light up. Find out what the lights HAL
   passes on, so that each app can have its own colour and speed.
4. **Face unlock as a build option**, off by default
   - Port the framework and Settings support from LineageOS 23.2 GSIs to Android 17.
   - It needs closed Megvii libraries. They are not part of this repository or of the published
     images: put them into a subdirectory yourself and the build picks them up. Without them the
     build is the same as today.
   - Stay on the lock screen after a match by default, so that notifications can be read without
     the phone opening by itself.
   - For convenience only. It is a plain camera picture, so banking apps and payments keep using
     the fingerprint.

## Later, maybe

- **Assisted GPS without Google:** find out where the phone takes its SUPL server from.
- **App compatibility layer of /e/OS 4**, if banking apps refuse to run. Needs a look at the
  code first.
- **Newer GKI kernel** (6.1.182 or later) together with the matching `system_dlkm`.
- **TWRP** based on the phone's own `vendor_boot`.
- **Backups:** check that Seedvault can write to a Nextcloud server.

## Not planned

- **Google apps** in the image.
- **Root and further Play Integrity workarounds.** They weaken the phone and break often. What the
  GSI base already does is described in the README.
- **Google Camera ports.** They install as ordinary apps and may not be redistributed here.
- **Launchers, app stores and other apps** that can simply be installed. Each one in the image
  is one more thing that can break a monthly update.
