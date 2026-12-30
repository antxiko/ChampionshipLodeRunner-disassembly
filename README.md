# Championship Lode Runner - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Championship Lode Runner** (Broderbund / Sony, 1985) for the MSX, a 32 KB cartridge.

- **100 %** of the binary explained: 11,086 bytes of code and 21,682 of named data; not one byte unassigned.
- **41.2 %** of the instructions commented, 677 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The 61 whole levels, with the traps and hidden ladders in plain sight, and their passwords: [THE LEVELS](docs/THE-LEVELS.md).
- How the guards make up their minds: [THE GUARDS](docs/THE-GUARDS.md).
- The ending, the password that opens nothing and the piece of another game left inside: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/ChampionshipLodeRunner-disassembly/>
(in Spanish: <https://antxiko.github.io/ChampionshipLodeRunner-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `champloderunner.rom` (sha1 `650381b9...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
