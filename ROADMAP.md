# Roadmap

In order of priority. No dates: security updates come first, and nothing here may hold up a
monthly build. Work in progress stays on its own branch until it has run on a phone.

## Now

- [x] **Update without a wipe.** A second build flashed over the first one kept the data
      (2026-12-27, same LineageOS branch and patch level).
- [ ] **Finish the hardware checks:** VoLTE, 5G, NFC payments.
- [ ] **microG check:** installs from the Treble settings and passes its self-check, except for the
      optional Services Framework proxy. Erste, N26 and Alior run, Revolut
      does not. Push messages still to be tried.

## Next

1. **Tracker blocking with Advanced Privacy** (from /e/OS), on a branch that is not published yet
   - [x] DNS resolver hook that asks the app about every name and fails open
   - [x] SELinux rule that admits only apps signed with the platform key
   - [ ] build the whole image with both
   - [ ] build the app from source, without a crash reporting key
   - [ ] test on the phone, including with the app killed or hung
   - Not planned: fake location. It needs changes to the framework and to microG.
2. **Fewer default connections to Google:** connectivity check, network time, assisted GPS.
   Find out what the image contacts first, then choose replacements.
3. **Updates over the air** from the releases of this repository. Open questions: how to write
   the system partition safely on this phone, and how to go back when a build does not boot.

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

- **App compatibility layer of /e/OS 4**, if banking apps refuse to run. Needs a look at the
  code first.
- **Newer GKI kernel** (6.1.182 or later) together with the matching `system_dlkm`.
- **TWRP** based on the phone's own `vendor_boot`.
- **Backups:** check that Seedvault can write to a Nextcloud server.

## Not planned

- **Google apps** in the image.
- **Root and Play Integrity workarounds.** They weaken the phone and break often.
- **Google Camera ports.** They install as ordinary apps and may not be redistributed here.
- **Launchers, app stores and other apps** that can simply be installed. Each one in the image
  is one more thing that can break a monthly update.
