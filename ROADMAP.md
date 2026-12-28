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

## Next

1. **Updates over the air** from the releases of this repository. The updater of the GSI
   base, with signed updates and an automatic way back added. Work is on the branch `ota`. Open
   question: does the data stay readable when the phone goes back to an older patch level?
2. **Fewer default connections to Google:** connectivity check, network time, assisted GPS.
   The Treble settings already have switches for the first two, turn them on by default. Also stop
   trusting the keys of third-party IMS apps by default, which are in the same menu.
3. **Face unlock as a build option**, off by default
   - Port the framework and Settings support from LineageOS 23.2 GSIs to Android 17.
   - It needs closed Megvii libraries. They are not part of this repository or of the published
     images: put them into a subdirectory yourself and the build picks them up. Without them the
     build is the same as today.
   - Stay on the lock screen after a match by default, so that notifications can be read without
     the phone opening by itself.
   - For convenience only. It is a plain camera picture, so banking apps and payments keep using
     the fingerprint.

## Later, maybe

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
