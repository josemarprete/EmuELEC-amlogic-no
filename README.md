# EmuELEC – Amlogic-no fork

**English** | [Português (Brasil)](README.pt-BR.md)

[![Release](https://img.shields.io/github/v/release/josemarprete/EmuELEC-amlogic-no)](https://github.com/josemarprete/EmuELEC-amlogic-no/releases/latest)
[![GPL-2.0 Licensed](https://shields.io/badge/license-GPL2-blue)](licenses/GPL-2.0-only.txt)

Retro emulation for Amlogic TV boxes and boards.

**Discord:** join the [discord server](https://discord.com/invite/nUYf23cEZx) for help and news.

**Installation video** (in Portuguese, click to watch):

<a href="https://www.youtube.com/watch?v=VjWARO0Yuow"><img src="https://img.youtube.com/vi/VjWARO0Yuow/maxresdefault.jpg" alt="Installation video (in Portuguese)" width="560"></a>

> **This is an unofficial fork of [EmuELEC](https://github.com/EmuELEC/EmuELEC).** It is not affiliated with or supported by the EmuELEC team. Please do not report problems from this fork to them.

The fork is based on EmuELEC's `dev` branch and builds the `Amlogic-no` device (Linux kernel 5.15.153, 64-bit). It adds fixes for black screens, controllers, saving, RetroAchievements, scrapers, Wi-Fi and Bluetooth, listed below.

**EmuELEC is free. It must not be sold, or bundled with hardware or ROMs.** No ROMs or BIOS files are included.

## Download

Get the images from the [latest release](https://github.com/josemarprete/EmuELEC-amlogic-no/releases/latest).

| Image | Use it for | Chip |
|---|---|---|
| `Generic` | **TV boxes** | S905X2, S905Y2, S905X3, S905X4, S905Y4, S905W2, S922X, S928X |
| `Khadas_VIM1S` | Khadas VIM1S | S905Y4 |
| `Khadas_VIM4` | Khadas VIM4 | A311D2 |
| `Odroid_C4` | Odroid C4 | S905X3 |
| `Odroid_N2` | Odroid N2 / N2+ | S922X |
| `Radxa_Zero` | Radxa Zero | S905Y2 |
| `Radxa_Zero2` | Radxa Zero 2 | A311D |
| `Alta` | Libre Computer Alta | A311D |
| `Solitude` | Libre Computer Solitude | S905D3 |

The board images come from the same build as `Generic` but have not been tested.

### Tested boxes

The `Generic` image was tested on:

| Chip | Box |
|---|---|
| S905Y4 | Tanix KP1, Izy Play 4K, Hako Pro |
| S905W2 | Aquário STV 3000 Plus |
| S905X2 | Super Console X2 Pro, Mecool KM9 |
| S905X3 | T95 Max Plus, H96 Max X3, Vontar X3 |
| S905X4 | Tanix X4 |
| S922X | Beelink GT King |
| S928X | H96 Max M12 (with `s5_s928x_ugoos_sk1_8g.dtb`) |

Other boxes with these chips should work too, but may need a different device tree file (see step 2 below).

## Install

1. Write the image to an SD card or USB drive. [Raspberry Pi Imager](https://www.raspberrypi.com/software/) accepts the `.img.gz` file directly. This erases the card or drive.
2. **`Generic` image only:** open the `EMUELEC` partition on your computer. Copy the file for your box from the `device_trees` folder to the root of the partition and rename it to `dtb.img`. Match the chip and the amount of RAM, for example `s4_s905y4_4g.dtb` for an S905Y4 with 4 GB.
3. Boot the box from the card or drive. The first boot resizes the system and creates the `EEROMS` partition for your games, formatted as exFAT.
4. Copy your games to the folder of each system on `EEROMS`. Systems with an empty folder stay hidden.

To use another filesystem for the games, create a file named `ee_fstype` on the `EMUELEC` partition before the first boot, containing `vfat`, `ntfs`, `ext4`, `exfat`, or `no` for no separate partition.

The SSH login is `root` / `emuelec`.

> **Do not use the built-in system update.** It looks for official EmuELEC releases, not this fork's. To update, download a new image from this page.

## What was changed and fixed

### Emulators
- **PPSSPP (PSP):** fixed the black screen with sound. The libretro PPSSPP core is now included too.
- **OpenBOR and OpenBORff:** fixed the black screen with sound.
- **Dolphin (GameCube/Wii):**
  - Controllers are now mapped correctly. Before, the D-pad did nothing, and on some pads every button was wrong.
  - Saving in a Wii game no longer opens the Wii Home menu, which crashed the game.
- **Nintendo 64 (standalone):** you can now save and load from the controller. Pressing L1 + R1 no longer quits the game.
- **FBNeo (standalone):**
  - You can now save and load from the controller.
  - Save states, high scores and per-game settings are now really kept.
  - Players 2 to 4 each have their own D-pad.
- **DraStic installer (Nintendo DS):** no longer removes melonDS and DeSmuME.
- **Default emulators:** chosen again after testing. Every other emulator can still be selected.

| System | Default emulator |
|---|---|
| PSP | PPSSPP (standalone) |
| PlayStation | DuckStation (standalone) |
| Dreamcast, NAOMI, Atomiswave | Flycast (standalone) |
| Nintendo 64 | Mupen64Plus 32-bit (libretro) |
| FinalBurn Neo, Neo Geo | FB Alpha 2012 (libretro) |
| MAME, MVEM, TI-99 | MAME (libretro) |
| Intellivision | FreeIntv (libretro) |

### EmulationStation
- **Skyscraper** added to the scraper menu. It works with your normal ScreenScraper account.
- **Screenscraper** working on the available images.
- **ArcadeDB scraper** works again.
- The emulator selection shows **`AUTO (name)`**, so you can see which emulator is used.

### System
- **RetroAchievements:** works again. A bug inherited from official EmuELEC kept it switched off in every game, whatever the setting. The fix was also [sent to official EmuELEC](https://github.com/EmuELEC/EmuELEC/pull/1708).
- **RetroAchievements menu:** shows your profile instead of an "Unauthenticated" error. If you build your own image, type your web API key (from retroachievements.org/settings) in the new **WEB API KEY** field.
- **Game folders:** every system now gets its folder on first boot. 69 were missing, including GameCube, Wii and 3DS.
- **Games partition:** exFAT by default, so it can hold files larger than 4 GB and opens on Windows, macOS and Linux.

### Hardware
- **MediaTek MT7663 Wi-Fi and Bluetooth:** the firmware is included, the driver that froze the boot is blocked, and Wi-Fi is retried if it fails at boot.
- **S905X2 / S905Y2 with Realtek SDIO Wi-Fi:** the box no longer restarts in a loop at the logo. Wi-Fi stays off on these boxes.
- **Front display and IR remote:** both services now start at boot.

The full technical list is in [documentation/AMLOGIC-NO-CHANGES.md](documentation/AMLOGIC-NO-CHANGES.md).

## Save and load with the controller

Hold **Select** or **Home**, then press the second button:

| Action | Nintendo 64 (standalone) | FBNeo (standalone) | Dolphin (GameCube/Wii) |
|---|---|---|---|
| Save state | R1 | R1 | R2 |
| Load state | L1 | L1 | L2 |
| Next slot | D-pad up | – | D-pad up/down changes the slot |
| Exit | Start | Start | Start |

In Wii games use **Home** as the first button, because Select is also the Wii **–** button. To open the Wii Home menu, hold Home by itself for a moment.

## Known issues

- **S905X2 / S905Y2 with Realtek SDIO Wi-Fi** (for example RTL8821CS): Wi-Fi does not work. Use Ethernet or a USB adapter.
- **MT7663:** 5 GHz networks do not connect. 2.4 GHz works, and Wi-Fi can take about 30 seconds to come up after boot.
- **Amlogic W1 Bluetooth** (S905W2 box): does not work. Use a USB Bluetooth adapter.
- **Dolphin:** too heavy for the weaker chips, where games can crash.
- **Older OpenBOR games:** some need the `OpenBORff` core, set in the game's options.
- **RetroAchievements in arcade games:** some log in but load no achievements, because the FB Alpha 2012 and FBNeo cores do not share the game's memory (for example 1944). Console games work.
- **RetroAchievements in PPSSPP (PSP):** PPSSPP does not follow the global hardcore setting and comes with its own hardcore mode turned on. To use save states, turn off hardcore mode in PPSSPP's **Tools** settings.
- **Double inputs, or holding a button does nothing:** check that your controller's turbo function is off.

## Build it yourself

On Ubuntu 22.04 (WSL2 works), with about 200 GB free:

```bash
git clone -b amlogic-no https://github.com/josemarprete/EmuELEC-amlogic-no.git
cd EmuELEC-amlogic-no
PROJECT=Amlogic-ce DEVICE=Amlogic-no ARCH=aarch64 DISTRO=EmuELEC make image
```

The images are written to `target/`. The xz and u-boot-tools packages now download from working links, because the old ones are dead (EmuELEC pull requests [1705](https://github.com/EmuELEC/EmuELEC/pull/1705) and [1706](https://github.com/EmuELEC/EmuELEC/pull/1706) by Dargor). See the [build guide](documentation/BUILDING.md) for the required packages and troubleshooting, and [documentation/FORK.md](documentation/FORK.md) for developer notes.

## Credits

EmuELEC is made by the [EmuELEC team](https://github.com/EmuELEC/EmuELEC), and all credit for it goes to them. It is based on [CoreELEC](https://github.com/CoreELEC/CoreELEC) and [Lakka](https://github.com/libretro/Lakka-LibreELEC), with parts from [Batocera](https://github.com/batocera-linux/batocera.linux) and many standalone emulators. This fork only adds fixes on top of their work.

For the official project, its forum and its wiki, go to [EmuELEC/EmuELEC](https://github.com/EmuELEC/EmuELEC) and [emuelec.org](https://emuelec.org/).

## License

EmuELEC is based on CoreELEC, which in turn is licensed under the GPLv2 (and GPLv2-or-later). All original files created by the EmuELEC team are licensed as GPLv2-or-later and marked as such.

However, the distro contains many non-commercial emulators/libraries/cores/binaries and therefore **cannot be sold, bundled, offered, included in commercial products/applications or anything similar, including but not limited to Android devices, smart TVs, TV boxes, handheld devices, computers, SBCs or anything else that can run EmuELEC** with the included emulators/libraries/cores/binaries.

Also note the license section from the README from the CoreELEC team, which has been adapted for EmuELEC:

As EmuELEC includes code from many upstream projects it includes many copyright owners. EmuELEC makes NO claim of copyright on any upstream code. Patches to upstream code have the same license as the upstream project, unless specified otherwise. For a complete copyright list please checkout the source code to examine license headers. Unless expressly stated otherwise all code submitted to the EmuELEC project (in any form) is licensed under GPLv2-or-later. You are absolutely free to retain copyright. To retain copyright simply add a copyright header to each submitted code page. If you submit code that is not your own work it is your responsibility to place a header stating the copyright.

### Branding

All EmuELEC related logos, videos, images and branding in general are the sole property of EmuELEC. They are all copyrighted by the EmuELEC team and may not be included in any commercial application without proper permission (yes, that includes EmuELEC bundled with ROMS for donations!).

However, you have permission to include/modify them in your forks/projects as long as they are fully open source and freely available (i.e. not under a bunch of "click on this sponsored ad to get the link!" buttons) and do not violate any copyright laws, even if you receive donations for such a project (we are not against donations for honest people!), we just ask that you give us the appropriate credits and if possible a link to this repo.
