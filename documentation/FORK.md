# EmuELEC fork for Amlogic-no (tested on S905Y4, S905W2, S905X2 and S928X)

This is an unofficial fork of [EmuELEC](https://github.com/EmuELEC/EmuELEC). It is not affiliated with or supported by the EmuELEC team. Please do not report problems from this fork to the EmuELEC team. Open an issue on this fork instead.

- Branch: `amlogic-no`, based on the upstream `dev` branch.
- Target: `PROJECT=Amlogic-ce DEVICE=Amlogic-no ARCH=aarch64`. It has been tested on TV boxes with an S905Y4 (MediaTek MT7663 Wi-Fi/Bluetooth), an S905W2 (Amlogic W1 Wi-Fi/Bluetooth), an S905X2 (Realtek RTL8821CS Wi-Fi) and an S928X (Ugoos SK1).
- Every change is listed, with the reason for it, in [AMLOGIC-NO-CHANGES.md](AMLOGIC-NO-CHANGES.md).

## What is different from upstream

### Emulators
- **Standalone PPSSPP:** fixed the black screen with audio on Mali GPUs. The window is now always drawn opaque.
- **Libretro PPSSPP core:** now built for this device.
- **Default emulators:** standalone emulators are the default for PSP (PPSSPP), PSX (DuckStation), Dreamcast, NAOMI and Atomiswave (Flycast). FinalBurn Neo and Neo Geo default to the libretro FB Alpha 2012 core, N64 to the libretro Mupen64Plus 32-bit core, Intellivision to FreeIntv, and MAME, MVEM and TI-99 to the libretro MAME core. Every other emulator stays selectable.
- **OpenBOR and OpenBORff:** fixed the black screen with audio. Both now draw opaque frames, draw the brightness overlay only when brightness is changed, and always use the SDL (OpenGL ES 2) renderer instead of desktop OpenGL, which Mali does not have.
- **Dolphin:** controllers are mapped with Dolphin's own button and axis numbers, so the D-pad and every button work. Select or Home is the hotkey. In Wii games the Home menu needs a short hold of Home, so saving no longer opens it.
- **Nintendo 64 and FBNeo (standalone):** states can be saved and loaded from the controller.
- **FBNeo (standalone):** saves, high scores and settings are kept, and players 2 to 4 have their own D-pad.

### EmulationStation
- **Skyscraper scraper:** added to the scraper menu, with the same choice of media as ScreenScraper. It uses your ScreenScraper account, and media is copied straight into the game's `images` and `videos` folders.
- **FinalBurn Neo with Skyscraper:** now supported (the system is named `fbn`). About 50 more systems are mapped to Skyscraper platforms.
- **ArcadeDB scraper:** works again. The server always sends gzip-compressed replies, and the downloader now decompresses them.
- **Emulator selection:** shows `AUTO (name)`, so you can see which emulator "automatic" uses.

### Hardware
- **MT7663 Wi-Fi and Bluetooth (S905Y4 box):**
  - the firmware is included;
  - Bluetooth uses the standard `btmtksdio` driver, and the vendor `bt_mt7668` driver is blocked because it hangs the boot;
  - a boot service reloads the Wi-Fi driver if its first firmware load fails.
- **Realtek SDIO Wi-Fi on G12A boxes (S905X2/S905Y2):** the rtw88 driver is not loaded on these chips, because it hangs the kernel and makes the box reboot at the logo. Ethernet works.
- **Front display and IR remote:** their scripts are now executable, so both start at boot.

### Scrapers and installers
- **Built-in ScreenScraper scraper:** can be built with your own ScreenScraper developer login, kept out of the source in the git-ignored `api_keys.txt`. The login is stored scrambled in the program. Users sign in with their own ScreenScraper account, as in the official build.
- **DraStic installer:** adds DraStic as the default NDS emulator but keeps melonDS and DeSmuME selectable.

### System
- **EEROMS (ROM) partition:** formatted as exFAT by default on first boot. `/flash/ee_fstype` still selects `vfat`/`fat32`, `ntfs`, `ext4`, `exfat` or `no`.
- **ROM folders:** every system in EmulationStation gets its folder at boot (69 were missing, among them GameCube and Wii).

## Building

Build on Debian/Ubuntu (Ubuntu 22.04 in WSL2 works). Install the packages listed in the [build guide](BUILDING.md), then:

```bash
git clone https://github.com/josemarprete/EmuELEC.git EmuELEC
cd EmuELEC
git checkout amlogic-no
PROJECT=Amlogic-ce DEVICE=Amlogic-no ARCH=aarch64 DISTRO=EmuELEC make image
```

The images are written to `target/`. One build produces several variants (`Generic`, `Alta`, `Khadas_VIM1S`, `Khadas_VIM4`, `Odroid_C4`, `Odroid_N2`, `Radxa_Zero`, `Radxa_Zero2`, `Solitude`). For TV boxes, use the `Generic` image.

A full build from scratch takes several hours and needs a lot of disk space: plan for about 200 GB free. Later builds are much faster because of ccache.

### ScreenScraper (optional)
The built-in ScreenScraper scraper needs a ScreenScraper developer login, and this fork does not include one. If you have your own, create `packages/sx05re/emuelec-emulationstation/api_keys.txt` (git ignores it) with one line and no spaces, using the **Dev Username** and **Password** from your ScreenScraper developer page:

```
-DSCREENSCRAPER_DEV_LOGIN=devid=<Dev Username>&devpassword=<Password>
```

The build stores the login scrambled in the program, so it is not readable as plain text, but anyone who takes the program apart can still recover it. Before releasing images built this way, check that ScreenScraper allows your developer access in distributed software. Without a developer login, use the Skyscraper scraper with your normal ScreenScraper account.

## Flashing and first boot

1. Write the `Generic` image to an SD card or USB drive with balenaEtcher or a similar tool. Use a card of 8 GB or more if you want a separate ROM partition.
2. On first boot the system resizes itself and creates the `EEROMS` partition, formatted as exFAT. To get a different filesystem, create `/flash/ee_fstype` (on the `EMUELEC` boot partition) before the first boot, containing one of these values: `vfat`, `fat32`, `ntfs`, `ext4`, `exfat`, or `no` for no ROM partition.
3. On the `Generic` image, copy the file for your box from the `device_trees` folder to the root of the `EMUELEC` partition as `dtb.img` before the first boot. Match the chip and the RAM, for example `s4_s905y4_4g.dtb`.

The default SSH login is `root` / `emuelec`. Change it if the box is reachable from outside your home network.

## Known issues

- **Wi-Fi on S905X2/S905Y2 boxes with a Realtek SDIO chip** (for example RTL8821CS) is off: the rtw88 driver hangs these boards, so it is blocked on G12A. Use Ethernet or a USB Wi-Fi adapter.
- **5 GHz Wi-Fi on the MT7663 (S905Y4 box):** the box never gets a reply to its connection attempts, on two different networks tested. 2.4 GHz works. Probably related: the Wi-Fi regulatory database is loaded before the firmware files are available, so the country code cannot be set.
- **MT7663 Wi-Fi at boot:** the first firmware load fails with "Failed to get patch semaphore". The `mt7663-wifi-fix` service works around it by reloading the driver about 30 seconds after boot.
- **Amlogic W1 Bluetooth (S905W2 box):** it does not work. The firmware loads and the chip answers basic commands, but it stops responding when asked to scan or become discoverable. Bluetooth also does not work on that box under Android, so it may be a hardware limitation. Use a USB Bluetooth dongle known to work on Linux instead.
- **Older OpenBOR games:** OpenBOR v4 removed some script constants that older games use (for example `PLAYER_MIN_Z`, which Bad Schoolgirls needs). Set those games to the `OpenBORff` core (v3, build 6330) in the game's options.
- **Colours:** a green tint seen on one TV turned out to be caused by the TV's own settings, not by the image.
- **System update:** the built-in update looks for official EmuELEC releases, not this fork's. Do not use it.

## Keeping up with upstream

```bash
git remote add upstream https://github.com/EmuELEC/EmuELEC.git
git fetch upstream
git rebase upstream/dev        # or: git merge upstream/dev
```

The fork's changes are small, separate commits, so conflicts should stay limited. After updating, rebuild the packages whose patches changed, or simply build the full image.

## Credits

All credit for EmuELEC goes to the EmuELEC team and the upstream projects it builds on: CoreELEC, LibreELEC, Lakka, Batocera, Skyscraper, PPSSPP, OpenBOR and many others. This fork only adds device fixes on top of their work.

## License

Same as upstream: GPLv2 (and GPLv2-or-later for EmuELEC's own files), plus the non-commercial restrictions and branding terms described in the main [README](../README.md). Patches to upstream projects keep their project's license.
