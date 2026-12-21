# Printable case: Raspberry Pi 4 + 52Pi 7" screen

A two-part case that holds the Pi 4 and the 52Pi 7" HDMI touchscreen (1024x600). This first
version has **not been printed or test-fitted yet**.

![Assembled case](img/assembly.png)

| Inside the shell | Back |
| --- | --- |
| ![Shell](img/shell.png) | ![Back](img/shell-back.png) |

- **Shell** ([shell.stl](shell.stl)): the back box. The Pi screws onto four standoffs on the back
  panel. The screen rests on four corner ledges.
- **Bezel** ([bezel.stl](bezel.stl)): the front frame. It clamps the screen in place and covers its
  edges, so the glass edges are not exposed. Four M3 screws go through the bezel into the shell's
  corners.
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

To re-export after changing settings (OpenSCAD is free from openscad.org):

```
openscad -D 'part="shell"' -o shell.stl pi-screen-case.scad
openscad -D 'part="bezel"' -o bezel.stl pi-screen-case.scad
```

Or open the .scad file in OpenSCAD, set `part` in the Customizer, render (F6) and export STL.

**Tip:** print only the bezel first (it's quick) and hold it over the screen to check the window
and outside size before you print the shell.

## Print settings

| | Shell | Bezel |
| --- | --- | --- |
| Orientation | Back panel down on the bed (open side up) | Front face down on the bed |
| Supports | Not needed | Not needed |
| Layer height | 0.2 mm | 0.2 mm |
| Walls / perimeters | 3 or more | 3 or more |
| Infill | 20–30% | 30% |

**Material:** use **PETG or ASA**, not PLA. A car interior in the sun can pass 60 °C, which softens
PLA and warps the case.

The bed must fit about 180 × 115 mm. The shell takes a few hours to print.

## Hardware

| Part | Qty | Used for |
| --- | --- | --- |
| M3 × 10 mm countersunk self-tapping screws | 4 | Bezel to shell |
| M2.5 × 6 mm self-tapping screws | 4 | Pi to the standoffs |
| 1/4-20 hex nut | 1 | Optional tripod/phone-mount thread on the back |
| Thin foam tape | some | Optional: stops the screen rattling |
| Short flexible micro-HDMI to HDMI cable, or right-angle adapters | 1 | The rigid adapter that comes with the screen may not fit |

## Assembly

1. **Nut:** press the 1/4-20 nut into the hex pocket on the inside of the back panel. A drop of
   glue keeps it in.
2. **Pi:** put the microSD card in. Screw the Pi onto the standoffs with the **microSD end toward
   the right wall** (seen from the front), so the card can come out through the slot in that wall.
   The USB ports face into the case.
3. **Cables:** plug in the HDMI cable, the screen's USB power/touch lead, and your USB devices
   (Carsifi, GPS, mic). Route the car power lead and anything that goes outside through the two
   cable exits on the left of the top and bottom walls.
4. **Screen:** lay the screen face up on the corner ledges. Add foam tape on the ledges if it moves.
5. **Bezel:** put the bezel on and screw it down with the four M3 screws. Don't overtighten: the
   plastic threads strip easily.

## Heat

The back vents sit over the Pi, and the top and bottom walls have vents too. Fit a heatsink on the
Pi. If it still throttles in summer, add a small 5 V 30 mm fan and don't leave the case in direct
sun behind the windshield when parked.

## Mounting

Use the 1/4-20 nut with any tripod-thread phone or camera mount, or glue a dash mount plate to the
back panel. The case and screen weigh more than a phone, so use a sturdy mount.
