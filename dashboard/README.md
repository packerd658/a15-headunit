# Car Head Unit for a Galaxy A15 5G

Turns the phone into a dashboard screen for a car that doesn't have Android Auto.
It uses a big-button landscape layout: a live map that follows the car, with the clock and
GPS speed on top of it. The other side has now playing with album art, and tiles for Maps,
Music, Phone, Messages, Go home and the Assistant.

## The map

- It follows your car. Drag it to look around, and tap the blue target button to jump back.
- Hold a spot on the map to get turn-by-turn directions there in Google Maps.
- It's dark by default, for night driving. Turn off *Dark map* in Settings for the normal colors.
- It uses OpenStreetMap data (dark style by CARTO), so it needs no account or API key.
  It loads over mobile data. Areas you've already seen stay cached on the phone.

## Install the app

1. On the A15, open [`apk/CarHeadUnit.apk`](../apk/CarHeadUnit.apk) in this repository, tap
   **Download raw file** (the download arrow), and open it.
2. Open the file. Samsung asks you to allow installs from your browser or My Files.
   Turn that on, then tap **Install**.
3. Open **Car Head Unit**, then allow location (for speed) and Nearby devices (for Bluetooth).
4. Tap the sliders button next to the date and work through Settings:
   - **Allow notification access**: shows the song, album art and play state.
   - **Allow "Display over other apps"**: lets the app open itself when you get in the car.
   - **Choose car Bluetooth devices**: pick your car stereo, if it has Bluetooth.
   - **Home address**: used by the *Go home* tile.

Hold any tile to change which app it opens, for example Waze or Spotify.
Tap the speed to switch between MPH and KM/H.

## Android Auto from your everyday phone

The A15 can show **Android Auto** from your everyday phone. That gives you Google Maps,
Spotify, calls and messages from your phone on the A15's screen. The **A15 Head Unit** app,
at the top of this repository, handles that part. The dashboard's *Android Auto* tile opens it.
If it isn't installed, the tile opens the Play Store page for Open Headunit, the app A15 Head Unit
is built from.

**Set up (on the A15):**
1. Install A15 Head Unit from [`apk/A15-HeadUnit.apk`](../apk/A15-HeadUnit.apk). Its setup and the
   ways to connect your phone (wireless, Carsifi, USB cable) are in the [main README](../README.md).
   Where to find Bluetooth and Android Auto settings on Samsung, Pixel, Motorola, OnePlus, Xiaomi
   and other brands is in [Your everyday phone](#your-everyday-phone) below.
2. Optional: in the dashboard's Settings, turn on **Open Android Auto instead of this dashboard**.
   Then the A15 goes straight to Android Auto when the car connects.

The two apps work together. A15 Head Unit is the phone's home screen and has a **Dashboard**
button that opens this app. This app's *Android Auto* tile goes back to A15 Head Unit.

A15 Head Unit uses the same Android package name as Open Headunit and
[ats-headunit](https://github.com/packerd658/ats-headunit), so only one of the three can be installed at a time.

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

Pick the same way you chose in the main README's [Install](../README.md#install):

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
   [Sound over Bluetooth](#sound-over-bluetooth)).
2. On your phone, open **Bluetooth** (from the table above) and tap the car's name.
3. Confirm the code on both screens, and allow contacts and call history if you want them on
   the car's screen.
4. If the car lets you choose what each device is for, set **your phone to phone/calls** and the
   **A15 to audio/media**.

If the car only keeps one device connected at a time, keep the A15 connected for sound and answer
calls on your phone's speakerphone.

## Hardware

| Need | Good option |
|---|---|
| **Mount** | A dashboard or vent mount that holds the phone sideways (landscape). Put it where you can see it without looking away from the road. |
| **Power** | A USB-C PD car charger (25 W, since the A15 charges at up to 25 W) and a short cable. |
| **Sound** | Pick the first one your car can do: **1)** Car Bluetooth audio. **2)** An AUX cable, since the A15 5G has a 3.5 mm headphone jack. **3)** A Bluetooth-to-AUX receiver. **4)** A Bluetooth FM transmitter that plugs into the 12 V socket (this also charges the phone). **5)** A cassette adapter, for old tape decks. For Bluetooth, see [Sound over Bluetooth](#sound-over-bluetooth) below. |
| **Microphone** | Calls and "Hey Google" use the phone's own mic. Many FM transmitters have a better mic and a call button. |

## Sound over Bluetooth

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
5. Optional: in this app's Settings, tap **Choose car Bluetooth devices** and pick the car. Then
   the dashboard opens by itself when the car connects (see
   [Opening the app automatically](#opening-the-app-automatically)).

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

**Phone calls:** if your everyday phone is a different phone, calls ring on it, not the A15. To
hear calls through the car too, pair your phone with the car as well (steps for each phone brand
are in [Connect your phone to the car](#connect-your-phone-to-the-car)):

- **If the car keeps both phones connected at once,** you're set. Calls go through your phone, and
  music and directions go through the A15. Many newer cars let you set each device to *phone only*
  or *audio only* in their Bluetooth device list. If yours does, set the A15 to audio and your
  phone to phone.
- **If it keeps only one connected,** connect just the A15. Calls then ring on your phone's own
  speaker, so answer on speakerphone.

After pairing both, test one call. Check that the music comes back through the A15 when it ends.

With Android Auto from your phone (see the [main README](../README.md)):

```
Car charger ──► USB-C hub ◄── Carsifi ◄··(Bluetooth + Wi-Fi)··► your phone
                    │
                    ▼
                  A15 ··(Bluetooth audio)··► car stereo ──► speakers
```

## Phone settings worth changing

- **Protect battery**: *Settings → Battery → More battery settings → Protect battery* (stops
  charging at 80%). A phone left charging in a hot car wears its battery out faster, so turn this on.
- **Keep the screen on**: the app keeps the screen on while it is open.
- **Heat**: on hot days, keep the phone out of direct sun on the dash. A vent mount helps cool it.

## Opening the app automatically

The app opens by itself when the phone connects to a Bluetooth device you marked as the car.
It also opens for any device whose name contains a word from the Settings list. That list
starts with "carsifi". This needs "Display over other apps" turned on.

If your car has no Bluetooth, use **Modes and Routines** on the Samsung phone instead:
*Routines → + → If: Charging status is "Charging"* (or *Wi-Fi/Bluetooth device connected*),
*Then: Open app → Car Head Unit*.

## About Carsifi adapters

A Carsifi is a *wireless Android Auto* adapter. It plugs into the USB port of a car that **already
has wired Android Auto**, and removes the need for the cable. It cannot add Android Auto to a car
that never had it, because the car's own screen has to run Android Auto.

- **In a car that has Android Auto:** use the Carsifi as normal. You don't need this app there.
- **In a car without Android Auto:** the Carsifi has nothing to talk to, so it won't help there.
  This app is the replacement for that car.
- **With this setup, the Carsifi can be useful:** plug it into the A15 through a powered USB-C hub
  (see the [main README](../README.md)). The A15 becomes the "car" that the Carsifi connects your
  phone to. That's the same setup that works on the Pixel 4 XL in ats-headunit.
- **If the phone connects to the Carsifi over Bluetooth**, this app treats that as "in the car"
  and opens itself. That is because "carsifi" is in the device-name list. You can remove the word
  in Settings if you don't want that.

## Building it yourself

Requires JDK 17+ and the Android SDK (platform 35).

```
./gradlew assembleRelease
# APK: app/build/outputs/apk/release/app-release.apk
```

The APK is signed with a debug key. If a new build won't install over an old one,
uninstall the old one first. Your settings will reset when you do that.
