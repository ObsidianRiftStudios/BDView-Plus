<p align="center">
  <img src="assets/bdview-plus.png" alt="BDView+ logo" width="220">
</p>

# BDView+

![Rust](https://img.shields.io/badge/Written%20in-Rust-orange?logo=rust&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Linux-blue?logo=linux&logoColor=white)
![Debian](https://img.shields.io/badge/Debian-13-A81D33?logo=debian&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu-26.04-E95420?logo=ubuntu&logoColor=white)
![Fedora](https://img.shields.io/badge/Fedora-45-51A2DA?logo=fedora&logoColor=white)
![Arch](https://img.shields.io/badge/Arch-rolling-1793D1?logo=archlinux&logoColor=white)
![License](https://img.shields.io/badge/License-LGPL--2.1--or--later-green)
![Downloads](https://img.shields.io/github/downloads/ObsidianRiftStudios/BDView-Plus/total?label=Downloads)

**Blu-ray and Ultra HD disc analyzer for Linux.** By [Obsidian Rift Studios](https://github.com/ObsidianRiftStudios).

BDView+ shows you what is really on a Blu-ray or 4K UHD disc: every playlist, the video, audio and subtitle
streams inside it, and the measured bit rate of each one. It works on a disc in a drive, an ISO image or a
folder, and it has both a graphical window and a command-line mode. It is written in Rust and is based on
[BDInfo](https://github.com/UniqProject/BDInfo).

![Main window](docs/screenshots/main-window.png)

## Features

- **Playlists and streams.** Every playlist with its length and size, and its video, audio and subtitle streams
  with language, codec and format details (HDR10, Dolby Vision, Atmos, DTS:X and more).
- **Measured bit rates.** Scan the disc to find the real bit rate of every stream, not just the one the disc claims.
- **Bit rate charts.** Graph bit rate over time, frame sizes and frame types. Zoom, pan and save as a PNG.
- **Reports.** Open a full report in its own window, then copy it or save it to a text file.
- **Custom playlists.** Pick clips from a disc and build your own playlist to scan and chart.
- **Saved scans.** A finished scan is saved, so the same disc opens with its results next time.
- **Preview.** Play a playlist, a clip or any video file, with seeking, volume, and audio and subtitle selection.
- **libbluray and MakeMKV.** BDView+ integrates with both to play discs.

## Install

Download the package for your system from the
[Releases](https://github.com/ObsidianRiftStudios/BDView-Plus/releases) page, then install it from the folder you
saved it in.

**Debian 13 / Ubuntu 26.04**

```
sudo apt install ./bdview-plus_1.0.3_amd64.deb
```

**UltramarineOS 45 / Fedora 45**

```
sudo dnf install ./bdview-plus-1.0.3-1.fc45.x86_64.rpm
```

**Arch Linux**

```
sudo pacman -U ./bdview-plus-1.0.3-1-x86_64.pkg.tar.zst
```

BDView+ then appears in your application menu, or you can start it with `bdview-plus --gui`.

### Disc reading and preview

These libraries do the disc reading and video preview. Debian, Ubuntu and Fedora normally install them along with
BDView+. On Arch they are optional, so install them yourself.

| System | Command |
| --- | --- |
| Debian | `sudo apt install libbluray2 libmpv2` |
| Ubuntu | `sudo apt install libbluray3 libmpv2` |
| UltramarineOS / Fedora | `sudo dnf install libbluray mpv-libs` |
| Arch | `sudo pacman -S libbluray mpv` |

BDView+ uses [MakeMKV](https://www.makemkv.com/)'s library automatically when it is installed.

### Check your download

Each package has a `.sha256` file. Save both in the same folder and run:

```
sha256sum -c *.sha256
```

## Using BDView+

1. Start BDView+. The source box is filled in with your optical drive. You can also click **Folder...** or
   **ISO...**, or drag a disc folder or ISO onto the window.
2. The playlists are listed straight away. Click one to see its stream files and streams.
3. Tick the playlists you want to measure and click **Scan Bitrates**. A full disc can take a while.
4. Click **View Report...** for the text report, and open the bit rate charts from the report.
5. Use **Play List**, **Play Clip** or **Play File...** to preview video.

Everything can be resized, and the text size can be changed in **Settings...**.

![Bit rate chart](docs/screenshots/bitrate-chart.png)

![Report](docs/screenshots/report.png)

![Preview](docs/screenshots/preview.png)

## Command line

BDView+ can also print a report without opening a window, which is handy for scripts or over SSH.

```
bdview-plus <disc> [options]
```

`<disc>` is a disc folder (the `BDMV` folder or the folder above it), an ISO image, or a drive such as `/dev/sr0`.

| Option | What it does |
| --- | --- |
| `-l`, `--list` | List the playlists on the disc and exit |
| `-p`, `--playlists A,B` | Report only these playlists, for example `-p 00800,00801` |
| `-o`, `--output PATH` | Write the report to a file, or into a folder |
| `--all` | Include short (under 20 seconds) and looping playlists |
| `--sort` | Put the longest playlists first |
| `--quick` | Identify the streams only and skip the bit rate scan |
| `--no-diag` | Leave out the stream diagnostics table |
| `--extended` | Wait for HDR metadata before finishing HEVC streams |
| `--no-bluray` | Read stream files directly instead of through libbluray (unencrypted data only) |
| `-q`, `--quiet` | Hide progress output |
| `--gui [disc]` | Open the window, optionally with a disc already loaded |
| `-h`, `--help` | Show the help text |

```
bdview-plus /dev/sr0 -l                      # list the playlists on the disc in the drive
bdview-plus ~/rips/MyMovie.iso               # full report for all main playlists
bdview-plus ~/rips/MyMovie.iso --quick       # streams only, no bit rates
bdview-plus /mnt/bd -p 00800 -o report.txt   # report for one playlist, saved to a file
```

## Building from source

With a recent Rust toolchain:

```
cargo build --release
./target/release/bdview-plus
```

To build the packages:

| Package | Command | Needs | Output |
| --- | --- | --- | --- |
| Debian | `packaging/build-deb.sh` | cargo, dpkg-deb, ImageMagick | `releases/debian/` |
| Fedora / Ultramarine | `packaging/build-rpm.sh` | cargo, Podman or Docker | `releases/fedora/` |
| Arch | `packaging/build-arch.sh` | cargo, Podman or Docker | `releases/arch/` |

The Fedora and Arch packages are built inside containers, so those scripts work from any distribution.

## Support

Found a bug or have an idea? Open an [issue](https://github.com/ObsidianRiftStudios/BDView-Plus/issues) on GitHub,
or email [support@obsidianrift.net](mailto:support@obsidianrift.net).

## Good to know

- BDView+ reads Blu-ray and Ultra HD discs. Blu-ray 3D is not supported.
- Please respect copyrights. Only use BDView+ on discs you own.
- The preview needs libmpv. The rest of the program works without it.

## License and credits

BDView+ is released by Obsidian Rift Studios under the LGPL-2.1-or-later license (see `LICENSE`).

It is based on BDInfo by Cinema Squid, continued by the UniqProject developers, which is also LGPL-2.1.
Disc reading uses libbluray and MakeMKV's libmmbd, the preview uses libmpv, and the window is drawn with egui.
