# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `gulkave.rom` (32,768 bytes, sha1 `ca5f14925a7d33d83dc581bbe2ff5258389bfba7`):

    make comprueba    # the sha256 of the dump
    make              # the listing, the byte for byte rebuild and the checks
    make test         # the tests (the ones on the game need gcc and an MSX BIOS)
    make web          # the pages, with Jekyll

## The figures

| | |
|---|---|
| bytes | 32,768 |
| of them, code | 16,284 |
| and data, with a name | 16,484 |
| unidentified bytes | 0 |
| instructions | 6,960 |
| commented instructions | 3,787 (54.4%) |
| routines and labels | 802 |

About half of the comments are placed by a program of ours that says which variable each instruction touches; the rest are written by hand.

**10,468 frames** of the game, painted from the ROM and compared with the cartridge running: 0 differ. Everything is measured on our emulator, not on an MSX. The GIFs show every sprite; on an MSX, more than four in a line flicker.

## The damaged byte

![right, and with the damaged byte](imagenes/byte_7fff_bien_y_mal.png)

The dump we disassembled, the most widespread, **has one byte changed**: at 0x7FFF there is an F0 where a CB belongs. It is in the middle of an instruction. The other four fortress guns have that same instruction, and in them it is right.

It does not hang, but the green gun appears with **the drawing of the nose of your ship**. On the left, as it should be; on the right, with that dump. It happens in fortresses 3 to 8. The listing reproduces the dump as it is; the pictures and the games were made with the right byte.

## How the background moves

The MSX moves background graphics eight pixels at a time. Gulkave does it **two at a time** (`intermedios`, 0x4EB2): at the start of the act it takes each pair of adjacent tiles and works out how they would look halfway. After that, moving the background is only a matter of changing the numbers in a row.

Each frame it moves a single strip, and they take turns.

## The waves

One byte per turn says which enemy comes out (`saca_oleada`, 0xAE4B). The lists for the 32 acts and the demonstration take up 1,298 bytes.

## The other dumps

| | |
|---|---|
| The one with the right byte | identical in everything else |
| Prosoft, Sammi, Crack Fm, Drake | copies that change the Sega line for their own name |
| Two Italian tapes | they rename it **Guardic** and translate it. They remove the telling-off, the credits and the code |

The real Guardic, also by Compile, is another game: they share only 7 pieces of 32 bytes out of 1,024.
