# A15 Head Unit

Turns a **Galaxy A15 5G** into an **Android Auto screen for a car that doesn't have Android Auto**.
Your everyday phone (for example a Pixel 9) runs Android Auto, and the A15 shows it. You can
connect them **wirelessly**, through a **Carsifi adapter**, or with a **USB cable**.

**Raspberry Pi 4:** the same apps should also run on a Pi 4 with Android and a 7" HDMI touchscreen (not
tested yet). See
[docs/raspberry-pi-4.md](docs/raspberry-pi-4.md). A printable case for the Pi and screen is in
[case/](case/README.md).

This repo is a copy of [ats-headunit](https://github.com/packerd658/ats-headunit) with the
American Truck Simulator parts taken out. ats-headunit is a copy of
[Open Headunit](https://github.com/andreknieriem/open-headunit) (formerly Headunit Revived) by
André Rinas, which is based on Michael Reid's original Headunit. The original README, with every
setting and option, is in [UPSTREAM-README.md](UPSTREAM-README.md).

## What's different from Open Headunit

- **Start screen** (see [Start screen](#start-screen)): clock, connection status, and your speed
  from the A15's GPS. It's what the A15 shows when no phone is connected.
- **Head unit defaults:** it opens on boot, it's the phone's home app, and it uses landscape (see
  [Start on boot](#start-on-boot-and-fit-the-screen)).
- **Dashboard button:** opens the [Car Head Unit dashboard](#the-dashboard-app) (map, music, big
  shortcut tiles) if it's installed.

It uses the same Android package name as Open Headunit and ats-headunit, so only one of the three
can be installed on a phone at a time.

## The dashboard app

The [`dashboard/`](dashboard) folder holds a second, separate app for when you're driving
without Android Auto: a live map with your speed, music controls with album art, and big tiles
for Maps, Phone, Messages, Go home and the Assistant. Its **Android Auto** tile opens this head
unit app, and the start screen's **Dashboard** button opens it.

![Dashboard app](dashboard/app/src/test/snapshots/images/com.headunit.app_PreviewTest_driving.png)

*Rendered preview with sample data. The map area is a drawn stand-in.*

Install it from [`apk/CarHeadUnit.apk`](apk/CarHeadUnit.apk). Its setup, the hardware list and the
sound options are in [dashboard/README.md](dashboard/README.md).

## How it fits together

**Wireless (no adapter):**

```
Your phone (Android Auto)
   │  Bluetooth + Wi-Fi Direct
   ▼
Galaxy A15 running this app = the "car screen"
```

**Wireless (Carsifi):**

```
Your phone (Android Auto)
   │  Bluetooth + Wi-Fi
   ▼
Carsifi wireless Android Auto adapter
   │  USB
   ▼
Powered USB-C OTG hub  ◄── car charger
   │  USB-C
   ▼
Galaxy A15 running this app = the "car screen"
```

**Wired (USB cable):**

```
Your phone (Android Auto)
   │  USB-A to USB-C cable
   ▼
Powered USB-C OTG hub  ◄── car charger
   │  USB-C
   ▼
Galaxy A15 running this app = the "car screen"
```

| | Wireless (no adapter) | Wireless (Carsifi) | Wired (cable) |
|---|---|---|---|
| Extra hardware | None | Carsifi + powered hub | Cable + powered hub |
| A15 charges while connected | Yes, straight from the car charger | Yes, through the hub | Yes, through the hub |
| Your phone charges | No | No | Yes, slowly, from the hub |
| Plug in each time | No | No | Yes |
| Reliability | Good, depends on the phone's Android Auto version | Best wireless option (upstream says so) | Best |

## Sound

Android Auto's music and directions come out of the **A15**, so the A15 is what needs to reach the
car's speakers. Phone calls stay on your everyday phone, and the A15's microphone is used for
"Hey Google".

| Your car has | Use |
|---|---|
| **Bluetooth** | Pair the A15 with the car stereo. See below. |
| **An AUX input** | An AUX cable from the A15's 3.5 mm headphone jack. |
| **Neither** | A Bluetooth FM transmitter in the 12 V socket. Pair the A15 with it and tune the radio to its station. |

### Bluetooth to the car stereo

**First, check that the car plays music over Bluetooth.** Some older cars only use Bluetooth for
phone calls. Look for an audio source called **Bluetooth**, **BT Audio** or **Bluetooth Audio** on
the stereo's Source, Media or Audio screen. If there isn't one, use an FM transmitter or AUX instead.

**Pairing works the same way in every car:**

1. Park with the car on. Open the stereo's Bluetooth pairing screen (menu paths for common brands
   are below).
2. On the A15, open **Settings → Connections → Bluetooth** and tap the car's name when it appears.
3. Confirm that the code matches on both screens. If the car asks, allow it to use the A15 for
   **media/audio**.
4. On the stereo, switch the audio source to **Bluetooth**.
5. Optional: in the [dashboard app](#the-dashboard-app)'s Settings, tap **Choose car Bluetooth
   devices** and pick the car. Then the dashboard opens by itself when the car connects. This also
   needs **Display over other apps**, in the same Settings screen.

**Where to find pairing on common brands.** Menus change between model years, so treat these as
a starting point:

| Brand (system) | Where pairing usually is |
|---|---|
| **Ram, Dodge, Jeep, Chrysler** (Uconnect) | **Phone → Settings → Paired Phones and Audio Devices → Add Device**, or **Settings → Bluetooth** |
| **Toyota, Lexus** (Entune / Audio Multimedia) | **Setup → Bluetooth → Add New Device**, or press the **Setup** button, then **Bluetooth** |
| **Hyundai, Genesis** | **Setup → Bluetooth → Add New**, or press the **phone button** on the steering wheel when nothing is paired yet |
| **Kia** (UVO) | **Setup → Bluetooth → Bluetooth Connections → Add New** |
| **Honda, Acura** | **Settings → Phone → Bluetooth Device List → Add Bluetooth Device** (on older models: **Phone → Phone Setup**) |
| **Ford, Lincoln** (SYNC) | **Settings → Bluetooth → Add Device**, or on older SYNC: **Phone → Add Phone** |
| **Chevrolet, GMC, Buick** | **Phone → Pair Device**, or **Settings → Bluetooth → Pair New Device** |
| **Nissan, Infiniti** | **Settings → Bluetooth → Add New Device**, or **Phone → Connect Phone** |
| **Subaru** (Starlink) | **Settings → Phone → Bluetooth → Add Device** |
| **Mazda** (Connect) | **Settings → Devices → Bluetooth → Add Device** |
| **Volkswagen** | **Phone → Find Phone / Pair New Phone** |

If you can't find it, many cars also start pairing when you press the **phone button** on the
steering wheel and say **"Pair phone"**. The car's manual has the exact steps under *Bluetooth*.

**Phone calls:** calls ring on your everyday phone, not the A15. To hear calls through the car
too, pair your phone with the car as well (steps in
[Connect your phone to the car](#connect-your-phone-to-the-car)):

- **If the car keeps both phones connected at once,** you're set. Calls go through your phone, and
  music and directions go through the A15. Many newer cars let you set each device to *phone only*
  or *audio only* in their Bluetooth device list. If yours does, set the A15 to audio and your
  phone to phone.
- **If it keeps only one connected,** connect just the A15. Calls then ring on your phone's own
  speaker, so answer on speakerphone.

After pairing both, test one call. Check that the music comes back through the A15 when it ends.

```
Car charger ──► USB-C hub ◄── Carsifi ◄··(Bluetooth + Wi-Fi)··► your phone
                    │
                    ▼
                  A15 ··(Bluetooth audio)··► car stereo ──► speakers
```

## What you need

- **Galaxy A15 5G** (or any Android phone or tablet with USB host/OTG support).
- **A mount** that holds the A15 sideways where you can see it.
- **A USB-C PD car charger.**
- **For the Carsifi or a cable:** a **powered USB-C OTG hub** with a USB-A port and charging
  pass-through. The A15 has only one USB-C port, and the hub lets it be the USB host while it
  still charges.
- **For wired:** a good USB-A to USB-C data cable (not a charge-only one).

## Install

1. On the A15, open [`apk/A15-HeadUnit.apk`](apk/A15-HeadUnit.apk) in this repo, tap **Download raw file**
   (the download arrow), and open it. Allow installs from your browser when asked.
2. Open the app and go through its setup wizard (permissions and a video test).
3. Go to **Settings → Connection mode** and tick what you'll use: **WiFi** for wireless, **USB**
   for the Carsifi or a cable.
4. Leave **Settings → Vehicle information → Make** at its default, **Google**. Android Auto hides
   apps you installed from an APK (not from Google Play) when the head unit reports a real car brand.

### Wireless (no adapter)

1. In the app: **Settings → Wireless Mode → Native**, transport **WiFi Direct**.
2. Turn on Bluetooth on both phones and pair your phone with the A15 (see
   [Your everyday phone](#your-everyday-phone) for where that is on your brand).
3. Android Auto starts on the A15 when your phone connects.

If it won't connect: on your phone, open Android Auto's settings, tap **Version** 10 times, then
**⋮ → Start headunit server**. Put both phones on the same Wi-Fi or hotspot and tap the WiFi
button in the app.

### Wireless (Carsifi)

1. Plug the hub into the A15, and the charger and the Carsifi into the hub.
2. Turn on **Detect plugged-in phones/AA dongles**.
3. When Android asks which app should open the Carsifi, pick **Headunit Revived** and tick
   **Always**.
4. On your phone, pair with the Carsifi as you would in a car.

This is the setup that works on the Pixel 4 XL in ats-headunit.

### Wired (USB cable)

1. Plug your phone into the hub's USB-A port. Going through the hub makes the A15 the USB host, so
   your phone is the one that gets charged.
2. When the A15 asks which app should open the phone, pick **Headunit Revived** and tick **Always**.
3. If your phone asks what the USB connection is for, choose **Android Auto**.
4. The first time, allow the connection on both phones. After that it connects when plugged in.

## Your everyday phone

Any **Android phone with Android 10 or newer** works: Samsung, Google Pixel, Motorola, OnePlus,
Xiaomi/Redmi/POCO, OPPO, realme, Sony, Nothing and others. Android Auto is built into Android 10
and newer. On Android 9 or older, install **Android Auto** from the Play Store first.

**iPhone:** iPhones don't run Android Auto, so the Carsifi and the steps above won't work with
one. Open Headunit, which this app is built from, has *experimental* Apple CarPlay support. It's
untested here; see the [upstream wiki](https://github.com/andreknieriem/open-headunit/wiki). An
iPhone can still pair with the car for calls (see *Connect your phone to the car* below).

### Where Bluetooth and Android Auto settings are

Menus vary a little between Android versions. If you can't find something, use the search bar
at the top of the phone's Settings app and type **Bluetooth** or **Android Auto**.

| Phone brand | Bluetooth (to pair a new device) | Android Auto settings |
|---|---|---|
| **Samsung** | Settings → Connections → Bluetooth | Settings → Connected devices → Android Auto |
| **Google Pixel** | Settings → Connected devices → Pair new device | Settings → Connected devices → Connection preferences → Android Auto |
| **Motorola** | Settings → Connected devices → Pair new device | Settings → Connected devices → Connection preferences → Android Auto |
| **OnePlus** | Settings → Bluetooth & device connection → Bluetooth → Pair new device | Settings → Bluetooth & device connection → Android Auto |
| **Xiaomi, Redmi, POCO** | Settings → Bluetooth | Settings → Connection & sharing → Android Auto, or search Settings |
| **OPPO, realme** | Settings → Bluetooth → Pair new device | Settings → Other wireless connections → Android Auto, or search Settings |
| **Sony** | Settings → Device connection → Pair new device | Settings → Device connection → Connection preferences → Android Auto |
| **Nothing** | Settings → Connected devices → Pair new device | Settings → Connected devices → Connection preferences → Android Auto |
| **iPhone** (calls only) | Settings → Bluetooth | Not available |

### Connect your phone to the A15

Pick the same way you chose in [Install](#install):

- **Carsifi:** with the Carsifi plugged into the hub, open **Bluetooth** on your phone and pair with
  the device named **Carsifi** (or follow the Carsifi app's setup). Your phone then joins the
  Carsifi's Wi-Fi by itself and Android Auto starts on the A15.
- **Wireless, no adapter:** on the A15, open **Settings → Connections → Bluetooth**. On your phone,
  open **Bluetooth** and pair with the A15 (it shows the A15's name, for example *Galaxy A15 5G*).
  Accept the prompts on both phones, including any that ask to use Android Auto.
- **USB cable:** plug your phone into the hub's USB-A port. If your phone asks what the USB
  connection is for, choose **Android Auto**. Some phones (Xiaomi, OPPO, realme) ask "Charge only"
  first: pull down the notification shade, tap the USB notification, and pick **File transfer**
  or **Android Auto**.

**If Android Auto drops or won't start on Xiaomi, Redmi, POCO, OPPO, realme or OnePlus:** these
phones stop background apps aggressively. In **Settings → Apps → Android Auto**, allow
**Autostart** (if shown) and set **Battery** to **Unrestricted** or **No restrictions**.

**Developer menu (for the headunit server):** on any brand, open the Android Auto settings from
the table, scroll to the bottom and tap **Version** 10 times. Then use **⋮ → Start headunit server**.

### Connect your phone to the car

This is for **phone calls**. Calls ring on your phone, not the A15, so pair your phone with the car
too:

1. On the car's stereo, start pairing (see the brand table in
   [Bluetooth to the car stereo](#bluetooth-to-the-car-stereo)).
2. On your phone, open **Bluetooth** (from the table above) and tap the car's name.
3. Confirm the code on both screens, and allow contacts and call history if you want them on
   the car's screen.
4. If the car lets you choose what each device is for, set **your phone to phone/calls** and the
   **A15 to audio/media**.

If the car only keeps one device connected at a time, keep the A15 connected for sound and answer
calls on your phone's speakerphone.

## Start screen

When no phone is connected, the A15 shows its own start screen. It's the home app, so it's what
you see after boot and whenever you press Home. Android Auto opens over it as soon as a phone
connects.

![Start screen waiting for the phone](docs/car-start-waiting.png)

![Start screen with Android Auto running and GPS speed](docs/car-start-connected.png)

*Rendered previews of the real layout at the A15's screen size, with sample data. They aren't
screenshots from a phone.*

- **Clock and date.**
- **Connection status** from the head unit: waiting for your phone, a USB device or Carsifi
  plugged in, each connecting step, and "Android Auto is running". The big button becomes
  **Back to Android Auto** while a phone is connected.
- **Driving card:** speed and heading from the A15's GPS. Tap it to switch between mph and km/h
  (the first tap asks for location permission).
- **Head unit menu** opens the stock Open Headunit screen, with every option. **Settings** opens
  its settings. **Dashboard** opens the Car Head Unit dashboard app.

## Start on boot and fit the screen

This build changes three defaults, so the A15 behaves like a car's head unit:

| Setting | Upstream default | This build |
|---|---|---|
| Car launcher (be the home app) | Off | **On** |
| Auto-start on boot | Off | **On** |
| Screen orientation | Follow the system | **Landscape** |

The first time you press Home after installing, Android asks which home app to use: pick
**Headunit Revived** and **Always**.

**Fitting the screen needs no setup.** Resolution and DPI are on **Auto**. The app works out
margins, so Android Auto's 16:9 picture fills the A15's wider screen without stretching. To make
things bigger or smaller, use **Settings → Android Auto size** (DPI).

### Samsung settings worth changing

- **Protect battery** (*Settings → Battery → More battery settings*): charges only to 80%. A phone
  left charging in a hot car wears its battery out faster, so turn this on.
- **Never sleep apps:** add the app under *Settings → Battery → Background usage limits → Never
  sleeping apps*, so Samsung doesn't stop it in the background.

### One-time setup script

With the A15 plugged into a PC with USB debugging on:

```powershell
.\tools\car-setup.ps1 -Apk .\A15-HeadUnit.apk
```

It installs the APK, makes the app the home app, keeps the screen on while charging, and turns
off the swipe lock screen (only possible with no PIN set), so a reboot goes straight to the head
unit. Add `-Adb <path to adb.exe>` if adb isn't on your PATH.

To undo: **Settings → Apps → Choose default apps → Home app**, and pick One UI Home.

## If it doesn't connect

- **Wired: nothing happens when plugged in:** try another cable (many are charge-only). Make sure
  the phone is in the hub's USB-A port rather than plugged straight into the A15, and check that
  **Settings → Connection mode** includes USB.
- **Wired: your phone tries to charge the A15 instead:** this happens with a direct USB-C to USB-C
  cable. Use the hub, or on your phone pick "USB controlled by: connected device".
- **Carsifi:** in the Carsifi app, try the other USB modes and turn off **Intercept AA protocol**.
- **Stuck on "Android Auto is starting":** set the video codec to **H.264** in the app's settings.
- **Wireless stopped working after an Android Auto update:** Android Auto 17.4 and newer broke the
  older wireless methods (Self mode, Wireless Helper). Use Native mode, the headunit server, the
  Carsifi or a cable.

More troubleshooting is in the [upstream wiki](https://github.com/andreknieriem/open-headunit/wiki).

## Build

The head unit app (the dashboard app has its own steps in [dashboard/README.md](dashboard/README.md)):

```
# local.properties
sdk.dir=C\:\\path\\to\\Android\\Sdk
```

With JDK 21:

```
gradlew assembleGithubDebug
```

Gradle downloads the NDK and CMake it needs. The APK ends up in `app/build/outputs/apk/github/debug/`.

## Status

Not yet tested on a real A15. The connection code is unchanged from ats-headunit, where wired and
Carsifi Android Auto work on a Pixel 4 XL. The start screen's driving card is new.

## License

GNU AGPL v3, same as the original. See [LICENSE](LICENSE) and
[COPYRIGHT_MICHAEL_REID_GPLv3AFFERO.txt](COPYRIGHT_MICHAEL_REID_GPLv3AFFERO.txt). Android Auto is a
trademark of Google LLC; this project isn't affiliated with Google, Samsung or Carsifi.
