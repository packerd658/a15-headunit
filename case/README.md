# Printable case: Raspberry Pi 4 + 52Pi 7" screen

A two-part case that holds the Pi 4 and the 52Pi 7" HDMI touchscreen (1024x600). This first
version has **not been printed or test-fitted yet**.

![Assembled case](img/assembly.png)

| Inside the shell | Back |
| --- | --- |
| ![Shell](img/shell.png) | ![Back](img/shell-back.png) |

![Bezel with its snap clips (print side up)](img/bezel.png)

![Fan grille in the top wall](img/shell-fan.png)

- **Shell** ([shell.stl](shell.stl)): the back box. The Pi screws onto four standoffs on the back
  panel. The screen rests on four corner ledges.
- **Bezel** ([bezel.stl](bezel.stl)): the front frame. It clamps the screen in place and covers its
  edges, so the glass edges are not exposed. It **snaps on**: eight flexible clips on its back
  slide down channels in the shell walls and hook into small windows in the walls. No screws.
- **Source** ([pi-screen-case.scad](pi-screen-case.scad)): an OpenSCAD model where every size is a
  setting.

Outside size: about **180 × 115 × 47 mm** (shell 44.5 mm plus a 2.5 mm bezel).

## Measure your screen first

The screen sizes come from a retailer listing (about 165 × 100 × 8 mm), not from the
manufacturer. Measure yours with calipers, then change these settings at the top of
`pi-screen-case.scad`:

| Setting | What to measure |
| --- | --- |
| `scr_w`, `scr_h` | Screen outer width and height |
| `scr_t` | Thickness from the glass to the back of the driver board |
| `win_w`, `win_h` | The picture area. Keep the window a little bigger than the picture |
| `win_dx`, `win_dy` | Move the window if the picture isn't centred on the glass |
| `behind` | Room behind the screen. Raise it if your cables or adapters don't fit |

### Snap-fit settings

| Setting | Default | Change it if |
| --- | --- | --- |
| `hook` | 0.9 mm | The bezel pops off too easily (raise to 1.1) or is too hard to snap on (lower to 0.7) |
| `clip_t` | 1.6 mm | Clips snap off (raise to 1.8–2.0) or are too stiff to push in (lower to 1.4) |
| `hook_at` | 15 mm | The bezel is loose up and down: lower it by 0.2 mm |
| `snap` | true | Set to `false` to go back to four M3 corner screws |

### Fan settings

| Setting | Default | What it does |
| --- | --- | --- |
| `fan` | true | Set to `false` for no fan: the top wall gets plain vents instead |
| `fan_size` | 30 | 25, 30 or 40 mm. A 40 mm fan only fits if you raise `behind` (the model tells you) |
| `fan_x_off` | 0 | Moves the fan left (-) or right (+) along the top wall |

The clips are spread so none sit over the screen's corner ledges, vents or cable exits.

To re-export after changing settings (OpenSCAD is free from openscad.org):

```
openscad -D 'part="shell"' -o shell.stl pi-screen-case.scad
openscad -D 'part="bezel"' -o bezel.stl pi-screen-case.scad
```

Or open the .scad file in OpenSCAD, set `part` in the Customizer, render (F6) and export STL.

**Tip:** print only the bezel first (it's quick) and hold it over the screen to check the window
and outside size before you print the shell. To test the snap fit cheaply, cut a corner of the
shell in your slicer (or print just one wall) and try a clip in it.

## Print settings

| | Shell | Bezel |
| --- | --- | --- |
| Orientation | Back panel down on the bed (open side up) | Front face down on the bed, clips pointing up |
| Supports | Not needed | Not needed |
| Layer height | 0.2 mm | 0.2 mm |
| Walls / perimeters | 3 or more | 3 or more |
| Infill | 20–30% | 30% (the clips are solid walls anyway) |

**Material:** use **PETG or ASA**, not PLA. A car interior in the sun can pass 60 °C, which softens
PLA and warps the case. PETG is also better for the clips: it bends instead of snapping. PLA clips
are brittle and may break the first time.

The clips print standing up, so they bend across the layer lines, which is their weakest
direction. Print a little hotter than usual (for example 240–250 °C for PETG) and slowly for good
layer bonding. If a clip breaks, the bezel still holds with the rest, or reprint the bezel: it's
the quick part.

The bed must fit about 180 × 115 mm. The shell takes a few hours to print.

## Hardware

| Part | Qty | Used for |
| --- | --- | --- |
| M2.5 × 6 mm self-tapping screws | 4 | Pi to the standoffs |
| 1/4-20 hex nut | 1 | Optional tripod/phone-mount thread on the back |
| 30 mm 5 V fan (30 × 30 × 7 or 30 × 30 × 10, two-wire) | 1 | Exhaust fan in the top wall |
| M3 (or M2.5) × 12 mm screws with nuts, or the fan's own self-tapping screws | 4 | Fan to the top wall |
| Thin foam tape | some | Optional: stops the screen rattling |
| Short flexible micro-HDMI to HDMI cable, or right-angle adapters | 1 | The rigid adapter that comes with the screen may not fit |

## Assembly

1. **Nut:** press the 1/4-20 nut into the hex pocket on the inside of the back panel. A drop of
   glue keeps it in.
2. **Pi:** put the microSD card in. Screw the Pi onto the standoffs with the **microSD end toward
   the right wall** (seen from the front), so the card can come out through the slot in that wall.
   The USB ports face into the case.
3. **Fan:** hold the fan against the inside of the top wall, over the grille, so it **blows out**
   of the case. On most fans the air comes out of the side with the sticker and the motor struts,
   so the sticker faces the wall. Screw it on from outside: the screw heads sit in the
   counterbores. Plug its red wire into the Pi's GPIO **pin 4 (5 V)** and black into **pin 6
   (ground)**: in the row along the board's edge, the 2nd and 3rd pins from the end away from the
   USB ports. The fan then runs whenever
   the Pi is on.
4. **Cables:** plug in the HDMI cable, the screen's USB power/touch lead, and your USB devices
   (Carsifi, GPS, mic). Route the car power lead and anything that goes outside through the two
   cable exits on the left of the top and bottom walls.
5. **Screen:** lay the screen face up on the corner ledges. Add foam tape on the ledges if it moves.
6. **Bezel:** line the clips up with the channels in the shell walls and press the bezel straight
   down, all round the edges, until all eight clips click into their windows.

**To open it:** push a small flat screwdriver into one of the little windows on the outside of the
walls to press that hook in, and lift that side of the bezel a little. Do the same with the clip
next to it, then work your way round. Don't pry the bezel off by force or the clips will break.

## Heat

The fan in the top wall pulls air in through the bottom-wall vents and the back vents, over the
Pi, and pushes it out of the top, where hot air wants to go anyway. Mount the case the right way
up (fan on top) for this to work. Also fit a heatsink on the Pi's processor, and don't leave the
case in direct sun behind the windshield when parked.

The fan sits over where the Pi's processor should be, but that position is an estimate. If your
fan isn't over it, move the fan with `fan_x_off`.

A small fan on 5 V is audible in a quiet car. If it bothers you, use a 10 mm thick fan (quieter
than 7 mm ones at the same airflow) or a 5 V fan sold as "silent".

## Mounting

Use the 1/4-20 nut with any tripod-thread phone or camera mount, or glue a dash mount plate to the
back panel. The case and screen weigh more than a phone, so use a sturdy mount.
