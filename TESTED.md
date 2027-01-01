# What has been tested

What is still open is under [To test](#to-test).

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
| Sharing files without Google | with [Bada](https://github.com/kyujin-cho/Bada), an open Quick Share app: both ways with a Fairphone, and to Google's own Quick Share on another phone |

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

## To test

The working list. A line stays here with its result, so that both sides can be seen: what was tried
and what came out of it.

⬜ not tested yet · ✅ works · ⚠️ works in part · ❌ does not work

### Everyday use

| | What | How to check | Result |
|---|---|---|---|
| ⬜ | Loudspeaker in a call | switch to it, then use the volume keys: does the volume change? | |
| ⬜ | Screen in a call | goes dark at the ear, comes back when the phone is taken away | |
| ⬜ | Network during a call | does the icon stay on 4G or 5G, or fall back to 3G or 2G? | |
| ⬜ | 5G data | a place with coverage, load a page | |
| ⬜ | Two SIM cards | call in and out on each card, text messages on each, data on either | |
| ✅ | Bluetooth headset, one ear: media | sound of a video | works, 2027-01-01, on kernel 6.1.182 |
| ✅ | Double tap to wake | light taps on the dark screen | works as on stock, 2027-01-01, with *Double tap to wake* on (Treble settings, *Misc*, *Other*). Images up to 20261229 have it off, newer ones have it on |
| ⬜ | Bluetooth headset, one ear: call | both sides hear each other | |
| ⬜ | Bluetooth headphones, stereo | music for half an hour, then a call with the microphone | |
| ✅ | Headphones on USB-C, the analog adapter from the box | music, unplugged and plugged in again while playing | works, 2027-01-01, with *Use alternate way to detect headsets* on (Treble settings, *Misc*, *Audio*) and a restart. Images up to 20261229 have it off and stay silent, newer ones have it on. The message that the device is not compatible is wrong and can be ignored |
| ⬜ | The same adapter: call | the microphone of the headset, either side of the plug | |
| ⬜ | Headphones on USB-C, adapter with its own DAC | music and a call | |
| ⬜ | Wi-Fi hotspot | another device goes online through it | |
| ⬜ | Paying at a terminal | contactless BLIK or a bank's own app | |
| ⬜ | Video | record with both cameras, play it back with sound | |
| ⬜ | Photos compared with stock | the same scene on both systems | |
| ⬜ | Level line in the camera | compare with a real spirit level, and with stock | |
| ⬜ | Auto-rotate, compass | turn the phone, compare north with a map | |
| ⬜ | Alarm | rings in the morning after a night without a charger | |
| ⬜ | File transfer over USB | copy a file to a computer and back | |
| ⬜ | Push messages over a longer time | arrive within minutes after hours with the screen off | |
| ⬜ | Red button with the screen off | short press, double tap, long press | |
| ⬜ | Battery life | a normal day, percent lost overnight | |
| ⬜ | Advanced Privacy | hiding the IP address, behaviour with a hung (not killed) app | |

### January 2027 image

| | What | How to check | Result |
|---|---|---|---|
| ⬜ | Update to a newer patch level | over the air, data kept | |
| ⬜ | Going back to the older patch level | return to the previous system: does the data stay readable? Back up first | |
| ⬜ | "Make permanent" with that image | starts from the partition, data kept | |
| ⬜ | Headphones on the USB-C adapter | play without touching a setting, no message about an incompatible device | |
| ⬜ | Double tap to wake | on after a fresh install, without touching a setting | |
| ⬜ | The two stacked buttons in the updater | readable, both work | |
| ✅ | Newer kernel: load when idle | `top` and the waiting threads after 26 hours without a restart | processor nearly idle, 20 °C, 2027-01-01. A load average of 12 to 13 is normal: 12 kernel threads of the vendor's drivers and watchdogs always count as waiting |
| ⬜ | Newer kernel, 6.1.182 | runs on the phone since 2026-12-30. Repeat on it: calls, Bluetooth, camera, payment | |

### Planned features, not in any image yet

| | What | How to check | Result |
|---|---|---|---|
| ⬜ | Calls over 4G | with one SIM, then with two: in, out, hold, second call. **Never call an emergency number as a test** | |
| ⬜ | Charging limit | stops at the highest level, starts again, still works after a reboot | |
| ⬜ | Charging by the alarm | at night waits at the lower level and is done by the alarm; no alarm: charges on. In the daytime an alarm changes nothing | |
| ⬜ | Wi-Fi Aware | two phones find each other, normal Wi-Fi stays connected | |

### Repair

| | What | How to check | Result |
|---|---|---|---|
| ❌ | Reading the phone with SP Flash Tool | version 6.2316, on two computers | `data_mux` timeout. [mtkclient](https://github.com/bkerler/mtkclient) on Linux could read it |
| ⬜ | Going back to stock | the whole way, with a working tool | |
