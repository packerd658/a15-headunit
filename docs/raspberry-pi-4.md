# Raspberry Pi 4 as the head unit

The same two apps as the A15 (the **A15 Head Unit** app and the **dashboard**) should run on a
**Raspberry Pi 4 with Android**. This page sets one up with a 10" HDMI touchscreen. You can keep
using the A15 in the car while you build it. Every connection method, setting and Bluetooth step
in the [main README](../README.md) works the same way on the Pi, except where this page says
otherwise.

> **Status:** not tested on a Pi yet. The Android build lists everything the apps need as
> working (see below), but nobody has run Android Auto through this app on it.

## Which Android build

Use **LineageOS 24.0 (Android 17) by KonstaKANG**, the newest build for the Pi 4 (November 2026):
<https://konstakang.com/devices/rpi4/LineageOS24>

It's an unofficial build, free for personal use. Its page lists as working everything this setup
needs:

| Needed for | Listed as working |
|---|---|
| Android Auto's picture | Hardware H.264 video decoding |
| Touch | USB touchscreens (and the official 7" display) |
| Wireless Android Auto without the Carsifi | Wi-Fi, Bluetooth, and **Wi-Fi Direct (new in 24.0)** |
| The Carsifi, a cable, GPS, microphone | USB host on the Pi's USB-A ports |
| Speed, map, the start screen's driving card | GPS from an external USB module (for example U-Blox 7) |
| "Hey Google" | USB microphones |
| Sound | 3.5 mm jack, HDMI, Bluetooth |
| Correct time with no internet | An external RTC clock module (DS3231) |

You don't need Google apps (GApps) on the Pi. Android Auto runs on your phone, and both apps are
installed from APK files.

## What you need

| Part | Notes |
|---|---|
| **Raspberry Pi 4** | Yours has 8 GB, which is plenty. 2 GB is the build's minimum. |
| **SunFounder 10" HDMI touchscreen** | HDMI for the picture, plus a USB cable from the screen to the Pi for touch. Power the screen the way its manual says. |
| **microSD card, 32 GB or larger** | A *high endurance* card handles power cuts and heat better. Booting from a USB SSD is even more robust (see the build's FAQ). |
| **Power: 5 V, 3 A or more** | From the car, use a 12 V → 5 V converter rated 3–5 A with a USB-C plug, or a good USB-C car charger. A weak supply causes crashes and SD card damage. |
| **USB GPS receiver** | For the speed, the dashboard's map and the driving card. U-Blox 7 based ones are listed as working. |
| **USB microphone** | For "Hey Google" in Android Auto. The Pi has none built in. |
| **DS3231 RTC module** (optional) | Keeps the clock right when the Pi isn't online. Plugs onto the GPIO pins. |
| **Carsifi** (optional) | Plugs straight into a Pi USB-A port. No hub needed. |

## Install Android

1. On a computer, download `lineage-24.0-xxxxxxxx-UNOFFICIAL-KonstaKANG-rpi4.zip` from the
   [build's page](https://konstakang.com/devices/rpi4/LineageOS24) and unzip it to get the `.img`.
2. Write the image to the microSD card with [Raspberry Pi Imager](https://www.raspberrypi.com/software/)
   (*Choose OS → Use custom*) or balenaEtcher.
3. **Set the screen resolution before the first boot.** The build uses 1920×1080 on HDMI by
   default. With the card still in the computer, open its boot partition and either:
   - edit `resolution.txt` to your screen's resolution (SunFounder's 10" screens are usually
     **1280x800**; check yours), or
   - delete `resolution.txt`, so the Pi uses the screen's own preferred resolution.
4. Plug the screen's HDMI cable into the Pi's **HDMI 0** port (the micro-HDMI next to the USB-C
   power port), and its touch USB cable into any USB port. Then insert the card and power on.
5. Go through Android's first-time setup.

If you only see a rainbow screen, the resolution is the problem. Go back to step 3.

## Pi settings

Most of these are in **Settings → System → Raspberry Pi settings**. Most need a reboot to apply.

- **Audio device:** the 3.5 mm jack is the default. Bluetooth audio to the car switches over
  automatically once it's connected (see [Sound](../README.md#sound)).
- **GPS:** if the USB GPS isn't picked up, set its serial device and baud rate here (options added
  in the 23.2 builds).
- **Real time clock:** turn on if you fitted a DS3231. Then set its time once from a computer with
  `adb root` and `adb shell hwclock -w -f /dev/rtc0`.
- **Power button:** see [Turning it off safely](#turning-it-off-safely).

Also turn on **Settings → Display → Screen timeout → Never** (or the longest option), so the screen
doesn't sleep while you drive.

## Install the apps

1. On the Pi, open a browser, go to this repository, and download
   [`apk/A15-HeadUnit.apk`](../apk/A15-HeadUnit.apk) and
   [`apk/CarHeadUnit.apk`](../apk/CarHeadUnit.apk) (tap **Download raw file** on each).
2. Open each one and allow installs from the browser when asked.
3. Set up the head unit app as in the main README's [Install](../README.md#install). The first time
   you press Home, pick **Headunit Revived** and **Always**.

**From a computer instead:** turn on **Raspberry Pi settings → ADB**, find the Pi's IP address in
**Settings → About tablet**, then run the setup script with the Pi's address:

```powershell
adb connect 192.168.1.50
.\tools\car-setup.ps1 -Apk .\apk\A15-HeadUnit.apk -Serial 192.168.1.50:5555
```

The script's "turn off the lock screen" and "stay awake while charging" steps work the same way
on the Pi. Turn ADB off again afterwards.

## Connecting your phone

The same three ways as the A15 (see [Install](../README.md#install) and
[Your everyday phone](../README.md#your-everyday-phone)):

- **Carsifi:** plug it into one of the Pi's USB-A ports. You don't need the hub.
- **Wireless, no adapter:** Wireless Mode **Native**, transport **WiFi Direct**. Wi-Fi Direct is
  new in LineageOS 24.0, so this is the least proven option on the Pi.
- **USB cable:** plug your phone into a Pi USB-A port. The Pi is always the USB host, so your phone
  charges from it (slowly).

Sound goes to the car over Bluetooth exactly as on the A15: pair the Pi with the stereo (see
[Bluetooth to the car stereo](../README.md#bluetooth-to-the-car-stereo)). Or use the Pi's 3.5 mm
jack with AUX if the car has it.

## Turning it off safely

This is the biggest difference from the A15. **The Pi has no battery,** so turning the truck off
cuts its power instantly. That can corrupt the SD card over time.

Ways to deal with it, from simplest:

- **Use a high-endurance SD card or a USB SSD, and keep a backup image** of the card once it's set
  up, so recovering takes minutes.
- **A DIY power button:** connecting GPIO21 to ground acts as Android's power button (turn it on in
  **Raspberry Pi settings → Power button**). Holding it while powering on boots to recovery
  instead, so don't wire anything that keeps GPIO21 grounded at startup.
- **A car power controller or UPS board** that keeps the Pi powered for a short time after the
  ignition goes off. Most are written for Raspberry Pi OS, not Android, so check that the one you
  pick works with Android before buying.

None of these have been tried with this setup yet.

## Differences from the A15 at a glance

| | Galaxy A15 | Raspberry Pi 4 |
|---|---|---|
| Screen | 6.5" | 10" |
| Carsifi or cable | Needs a powered USB-C hub | Plugs straight into a USB-A port |
| Power cut when the truck turns off | Fine, it has a battery | Can corrupt the SD card; see above |
| GPS and microphone | Built in | USB add-ons |
| Clock without internet | Always right | Needs an RTC module |
| Mobile data (for the dashboard's map) | Its own SIM, or a hotspot | Wi-Fi only: use your phone's hotspot |
| Android version | One UI (Samsung) | LineageOS 24.0 (Android 17) |
