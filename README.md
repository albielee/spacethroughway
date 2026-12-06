# Spacethroughway

A small Godot 3 game about a spaceman fixing a solar system's power grid.

Every planet has an energy socket with a cable. Walk up to a socket to grab its
plug, then carry it to the socket of the same colour on another planet. Connect
all five cables to power the system.

* Planets orbit the sun, so wait for them to line up: cables snap if stretched too far.
* Jump off a planet to fly with your jetpack. You only have oxygen for about 25
  seconds in space; standing on a planet refills it.
* Space sharks hunt you in open space. Three bites and you respawn on your home planet.
* Don't fly into the sun.

## Controls

| Key | Action |
| --- | --- |
| Arrows / WASD | Walk on planets, jetpack in space |
| Up / W / Space | Jump |
| E | Drop the plug you are carrying |
| Esc | Pause (Q from the pause screen quits to the title) |

## Running

Open the folder in **Godot 3.x** (tested with 3.6) and press F5.

To build for the web: Project > Export > HTML5 (preset included), which writes to `build/web/`.

The HUD uses DejaVu Sans Mono (see `fonts/DejaVu-LICENSE.txt`).
