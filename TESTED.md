# What has been tested

One phone, one owner, normal use. Expect differences on the non-EEA model, on other stock versions
and with other carriers. Reports are welcome as issues: please add your stock version and the
build date.

**Phone:** Unihertz Jelly Max EEA, stock V01.00.07 underneath, bootloader unlocked, not rooted.
**Images:** `lineage-24.0-20261227` and `lineage-24.0-20261228`, Android 17, patch level 2026-12-01.
The vendor partition is still Unihertz's, with patch level 2025-10-05.
**Tested on:** 2026-12-27 and 2026-12-28. Most points were checked on the first day and not repeated
on the later builds.

## Works

| What | How it was checked |
|---|---|
| Boot, first setup | after a data wipe, coming from another GSI |
| Update without a wipe | several builds flashed over each other, data kept; all had the same patch level |
| Updates over the air | from a test build to 20261229 with the updater, over Wi-Fi, data kept |
| Making an update permanent | a test build of 2026-12-30 moved from `/data` to the system partition, data kept. The way back when it does not start from there has only been tried in a simulation |
| Going back after a failed update | a test build that hung was restarted twice after seven minutes, then the phone started the previous system by itself, data kept |
| Fingerprint reader | enrolled and used to unlock |
| Main and front camera | take photos |
| Telephoto camera | in the LineageOS camera and in another app, with the main lens covered |
| Calls | sound in both directions, no extra app or setting |
| SMS | works |
| Mobile data | works, has to be switched on after the first boot |
| Wi-Fi, Bluetooth | connect |
| GPS | position from satellites indoors; GPS, GLONASS, Galileo and BeiDou all seen |
| NFC | reads cards |
| Rear LEDs | pulse red when a charger is connected and for a notification. Green and blue light up too when switched on by hand |
| Tracker blocking | on mobile data: names on the list do not resolve, others do; lookups keep working with the app killed; filter is back after a reboot without opening the app |
| Red button | short press, double tap and long press do what is chosen under *System*, *Buttons*, also on the lock screen |
| microG, F-Droid | installed from the Treble settings, microG self-check passes |
| Push registration | works once *Google device registration* and *Cloud Messaging* are on |
| Google Maps | runs with microG and shows the position |

The microG self-check leaves two boxes empty: the Services Framework proxy, which is an old
optional part, and the permission for work profiles.

## Apps that are picky about the phone

All with microG and without root. Nothing was added to pass Play Integrity, but the GSI base reports
the bootloader as locked and the build as signed for release, and that switch was left at its default.
Some of these apps may depend on it.

| App | Result |
|---|---|
| Erste (Poland) | works; contactless BLIK could only be activated after Cloud Messaging was on |
| N26 | works |
| Alior Bank | works, activated on this phone |
| Revolut | does not work, refuses the unlocked bootloader |

Banks change their checks at any time. Keep a second way to reach your money.

## Does not work

- Anything that needs Play Integrity to pass, such as Google Wallet payments. Not tried, but the
  unlocked bootloader rules it out.
- The level line in the camera is visibly tilted out of the box. Being looked into: neither the cause
  nor a way to calibrate it is confirmed yet, and stock has not been compared.
- Rear LEDs for notifications in images up to 20261228: they stay dark. Fixed in newer ones.
- `adb root` in images up to 20261228: adb is gone until rooted debugging is switched off again. Fixed
  in newer ones.

## Not tested yet

- Paying at a terminal
- Advanced Privacy: hiding the IP address, behaviour with a hung (not killed) app
- VoLTE and 5G
- Photo quality compared with stock, video recording
- Battery life
- Update to a newer patch level (due in January 2027)
- Going back to stock with SP Flash Tool. Version 6.2316 failed to read this phone (`data_mux`
  timeout) on two computers, while [mtkclient](https://github.com/bkerler/mtkclient) on Linux could.
- Red button with the screen off
