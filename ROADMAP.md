# Roadmap

In order of priority. No dates: security updates come first, and nothing here may hold up a
monthly build. Work in progress stays on its own branch until it has run on a phone.

## Now

- [ ] **Update without a wipe.** Flash a new build over the old one and check that data,
      fingerprints and apps survive. Everything below relies on this.
- [ ] **Finish the hardware checks:** telephoto in the LineageOS camera, SMS, GPS, VoLTE, 5G,
      NFC payments.
- [ ] **microG check:** install microG and F-Droid from the Treble settings, run the microG
      self-check, try push messages and banking apps.

## Next

1. **Tracker blocking with Advanced Privacy** (from /e/OS), branch `advanced-privacy`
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
