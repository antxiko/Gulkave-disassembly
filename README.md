# Gulkave - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Gulkave** (Sega / Compile / Pony Canyon, 1986) for the MSX, a 32 KB cartridge.

- **100 %** of the binary explained: 16,284 bytes of code and 16,484 of named data; not one byte unassigned.
- **54.4 %** of the instructions commented, 802 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The 46 enemies, with their paths: [THE ENEMIES](docs/THE-ENEMIES.md). The 32 acts and the eight fortresses: [THE ACTS](docs/THE-ACTS.md).
- The test mode code, the hidden life and the message to whoever copies the ROM: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/Gulkave-disassembly/>
(in Spanish: <https://antxiko.github.io/Gulkave-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `gulkave.rom` (sha1 `ca5f1492...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
