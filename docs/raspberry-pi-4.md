# Raspberry Pi 4 as the head unit

The same two apps as the A15 (the **A15 Head Unit** app and the **dashboard**) should run on a
**Raspberry Pi 4 with Android**. This page sets one up with the **52Pi 7" HDMI touchscreen**
(1024×600 IPS) in a 3D-printed case. You can keep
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
| **52Pi 7" capacitive touchscreen** (1024×600 IPS, $59.99 at [Micro Center](https://www.microcenter.com/product/688945/52pi-7-inch-capacitive-touch-screen-with-mount-hole-for-raspberry-pi)) | HDMI for the picture, and one USB cable from the screen's USB-C port to the Pi for power and touch. Comes with a full-size HDMI cable and a micro-HDMI adapter for the Pi 4. See [The screen](#the-screen). |
| **microSD card, 32 GB or larger** | A *high endurance* card handles power cuts and heat better. Booting from a USB SSD is even more robust (see the build's FAQ). |
| **Power: 5.1 V, 3 A or more** | From the car, use a 12 V → 5 V converter rated 3–5 A with a USB-C plug, or a good USB-C car charger. The screen runs off the Pi, so everything shares this supply. A weak supply causes crashes and SD card damage. |
| **USB GPS receiver** | For the speed, the dashboard's map and the driving card. U-Blox 7 based ones are listed as working. |
| **USB microphone** | For "Hey Google" in Android Auto. The Pi has none built in. |
| **DS3231 RTC module** (optional) | Keeps the clock right when the Pi isn't online. Plugs onto the GPIO pins. |
| **Carsifi** (optional) | Plugs straight into a Pi USB-A port. No hub needed. |

## The screen

The **52Pi 7" capacitive touchscreen** suits this build:

- **HDMI** for the picture, and **one USB cable** for both its power and touch, so the Pi powers it.
- **The Pi mounts on its back** using the screen's mounting holes, which keeps the case compact.
- **1024×600 IPS** panel, so it stays readable from the driver's seat at an angle.
- LineageOS 24.0 lists **USB touchscreens** as working, so touch needs no driver.

Retailer listings describe power and touch going through the screen's USB-C port. Check the
manual in the box: if your unit has separate power and touch ports, plug both into the Pi's USB
ports.

### Wiring

```
                   ┌────────── 52Pi 7" screen ──────────┐
                   │  HDMI in            USB-C          │
                   └────┬──────────────────┬────────────┘
       HDMI cable +     │                  │  USB-C to USB-A cable
  micro-HDMI adapter    │                  │  (power + touch)
                   ┌────┴──────────────────┴────────────┐
                   │  HDMI 0             USB port        │
                   │         Raspberry Pi 4              │
                   │  USB-C power in     other USB ports │
                   └────┬──────────────────┬────────────┘
                        │                  └─ Carsifi, GPS, microphone
              5.1 V 3 A supply from the car
```

1. **HDMI:** the screen's HDMI cable, with the included micro-HDMI adapter, into the Pi's
   **HDMI 0** port (the micro-HDMI port next to the USB-C power port).
2. **Power and touch:** the screen's USB-C cable into any of the Pi's USB ports. The other three
   are left for the Carsifi, the GPS and the microphone.
3. **Pi power:** the 5.1 V 3 A supply into the Pi's USB-C port.

**Power budget:** the Pi 4's USB ports share about 1.2 A in total. A 7" screen draws only a few
watts (Waveshare rates a similar 7" panel at 2.5 W), so the screen, Carsifi, GPS and microphone
should fit. If the screen flickers or the Pi shows a lightning-bolt icon, the supply is too weak:
use a stronger one before adding anything else.

### Designing the case

A ready-made printable case is in [case/](../case/README.md). The notes below explain what it
was designed around, if you want to change it or make your own.

- **Screen size:** about **165 × 100 × 8 mm** according to a retailer listing. Measure your unit
  with calipers before you print, including the screen's mounting-hole positions.
- **Pi 4:** 85 × 56 mm board, mounted on standoffs on the case's back panel. Its mounting holes are
  58 × 49 mm apart (M2.5 screws).
- **Openings to leave:** the HDMI cable and adapter, the USB-C power lead, at least two USB ports
  (Carsifi, GPS) and the microSD slot so you can swap cards without opening the case.
- **Airflow:** the Pi 4 gets hot in a car, especially in summer. Leave vents over the CPU or fit a
  small heatsink and fan. Behind a windshield, a closed black case can get hot enough to throttle
  or shut down the Pi.
- **GPS:** put the GPS receiver where it can see the sky, not buried behind metal.
- **Mounting:** a standard 1/4-20 tripod nut or the mount from a dash phone holder works well
  printed into the back.

## Install Android

1. On a computer, download `lineage-24.0-xxxxxxxx-UNOFFICIAL-KonstaKANG-rpi4.zip` from the
   [build's page](https://konstakang.com/devices/rpi4/LineageOS24) and unzip it to get the `.img`.
2. Write the image to the microSD card with [Raspberry Pi Imager](https://www.raspberrypi.com/software/)
   (*Choose OS → Use custom*) or balenaEtcher.
3. **Set the screen resolution before the first boot.** The build uses 1920×1080 on HDMI by
   default. With the card still in the computer, open its boot partition and either:
   - edit `resolution.txt` to the 52Pi screen's resolution, **1024x600**, or
   - delete `resolution.txt`, so the Pi uses the screen's own preferred resolution.
4. Connect the screen (see [Wiring](#wiring)), insert the card and power on.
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
| Screen | 6.5" | 7" (52Pi, 1024×600) |
| Carsifi or cable | Needs a powered USB-C hub | Plugs straight into a USB-A port |
| Power cut when the truck turns off | Fine, it has a battery | Can corrupt the SD card; see above |
| GPS and microphone | Built in | USB add-ons |
| Clock without internet | Always right | Needs an RTC module |
| Mobile data (for the dashboard's map) | Its own SIM, or a hotspot | Wi-Fi only: use your phone's hotspot |
| Android version | One UI (Samsung) | LineageOS 24.0 (Android 17) |
