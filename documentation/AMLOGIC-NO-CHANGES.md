# EmuELEC Amlogic-no – list of changes

The tested boxes are listed in the [README](../README.md#tested-boxes). Paths are relative to the root of the repository. Later entries can change earlier ones.

## A. Build fixes
1. `packages/addons/addon-depends/system-tools-depends/evtest/package.mk` – fixes an early build failure of the evtest package so the full image can finish.
2. `packages/sx05re/emulators/hatarisa/portaudio/package.mk` – fixes the portaudio build failure used by Hatari/ecwolf.

## B. Emulators
3. `packages/sx05re/emulators/PPSSPPSDL/patches/PPSSPPSDL-06-opaque-backbuffer-alpha.patch` (new) – standalone PPSSPP showed a black screen after the splash because the Mali window surface used its alpha channel. The patch forces the backbuffer alpha to opaque (masks alpha on clears/blends), so the picture shows.
4. `projects/Amlogic-ce/devices/Amlogic-no/options` – appends `LIBRETRO_CORES+=" ppsspp"` so the libretro PPSSPP core is built into the image (it was missing for this device).
5. `packages/sx05re/emuelec-emulationstation/config/es_systems.json` – standalone emulator is now the default for PSP, fbneo, intellivision, mvem, n64, atomiswave, dreamcast, naomi, neogeo, psx, ti99; libretro cores stay selectable. The `default` flags on the libretro entries were removed so each system has exactly one default (checked with the generator).

## C. EmulationStation UI
7. `.../emuelec-emulationstation/patches/emuelec-emulationstation-skyscraper-scraper.patch` (new) – adds Skyscraper as a scraper in the scraper menu (SkyscraperScraper.h/.cpp, registered next to ScreenScraper, CMake entries), with the same item selection (images, thumbnails, logos, videos, ratings, region) as ScreenScraper.
8. `packages/sx05re/tools/scrapers/Skyscraper/scripts/skyscraper-es-one.sh` (new, executable) – helper ES calls per game: gathers with `-s screenscraper`, then generates with `-f emulationstation`; credentials are read from a private file, never the command line.
9. `.../emuelec-emulationstation/patches/emuelec-emulationstation-auto-emulator-label.patch` (new) – emulator selection shows `AUTO (name)` so you can see which emulator "automatic" actually uses.
10. The opaque-alpha ES patch (green tint test) was removed again; the TV was the cause.

## D. Wi-Fi / Bluetooth (MT7663 SDIO)
11. `projects/Amlogic-ce/devices/Amlogic-no/packages/linux-drivers/amlogic/mt76/patches/mt76-enable-btmtksdio-mt7663.patch` (new) – enables the MT7663 entry in the standard `btmtksdio` driver (MT7668 stays disabled). This replaced the vendor Bluetooth driver, which hung boot.
12. `.../filesystem/usr/lib/modprobe.d/bt-mt7668-blacklist.conf` (new) – blacklists the vendor `bt_mt7668` module so it cannot hang boot.
13. `.../filesystem/usr/lib/kernel-overlays/base/lib/firmware/mediatek/` (new) – ships `mt7663pr2h.bin`, `mt7663pr2h_rebb.bin`, `mt7663_n9_v3.bin`, `mt7663_n9_rebb.bin` so Wi-Fi and Bluetooth find their firmware without a manual copy.

## E. Front display and remote
14. `.../openvfd-driver/scripts/openvfd-start` and `.../amremote/scripts/remote-config` – marked executable; without it the front-display and IR-remote services failed at boot.

## G. Not changed / reverted
The green tint experiments (HDMI RGB 8-bit, plane blend, colour properties) were all reverted; the problem was on the TV side.

## H. Wi-Fi boot workaround (added after testing the first new image)
15. `projects/Amlogic-ce/devices/Amlogic-no/filesystem/usr/bin/mt7663-wifi-fix` and `.../usr/lib/systemd/system/mt7663-wifi-fix.service` (new) - on this box the MT7663 Wi-Fi firmware load fails on the first attempt at boot ("Failed to get patch semaphore"), most likely because the chip is not ready yet. About 30 s after boot the service checks the kernel log and, only if that failure is present, reloads `mt7663s` once and rescans. `scripts/image` enables every device `*.service` automatically. Tested on the box as a `/storage/.config` copy: Wi-Fi came up after a reboot.

## I. Scraper fixes (tested on an S905W2 box)
16. `packages/sx05re/emuelec-emulationstation/patches/emuelec-emulationstation-skyscraper-scraper.patch` - Skyscraper media were never saved: EmulationStation's downloader only accepts HTTP replies with status 200-299, and a local `file://` copy reports status 0, so every file was dropped without an error on screen. The scraper now copies Skyscraper's files straight into the game's `images`/`videos` folders with the names EmulationStation uses, and respects the OVERWRITE MEDIAS switch. It also maps EmuELEC's FinalBurn Neo system `fbn` to Skyscraper's `fba` (FBNeo was shown as unsupported), adds `neocd`, `supergrafx`, `tg16` and `tg16cd` aliases, and about 50 more systems whose names match a Skyscraper platform.
17. `packages/sx05re/emuelec-emulationstation/patches/emuelec-emulationstation-httpreq-accept-encoding.patch` (new) - ArcadeDB always answers gzip-compressed, which EmulationStation could not parse ("Error parsing JSON"), so ArcadeDB never returned anything. The downloader now lets libcurl decode compressed replies. This applies to every scraper.

## J. OpenBOR black screen (tested on an S905W2 box)
18. `packages/sx05re/emulators/openbor/patches/emuelec-aarch64/openbor-03-opaque-alpha.patch` and `packages/sx05re/emulators/openbor/openborff/patches/emuelec-aarch64/openbor-03-opaque-alpha.patch` (new) - OpenBOR opened to a black screen with audio, for three reasons: it drew with alpha 0, which the Amlogic Mali display shows as black; it drew a full-screen brightness overlay every frame, which became a solid black layer once the frame was opaque; and its built-in OpenGL path needs desktop OpenGL, which Mali (GLES only) does not have. The patch uses a 32-bit texture without alpha, clears with opaque black, draws the overlay only when brightness is changed, and always uses SDL's GLES2 renderer.
    Note: OpenBOR v4 (`OpenBOR`) removed some script constants older paks use (for example `PLAYER_MIN_Z`, needed by Bad Schoolgirls). Those paks run on `OpenBORff` (v3 build 6330): pick it as the game's core.

## K. EEROMS partition defaults to exFAT
19. `packages/sysutils/busybox/scripts/fs-resize`, `packages/sysutils/busybox/scripts/init`, `packages/sx05re/emuelec/bin/mount_romfs.sh` - On first boot the EEROMS partition is now formatted as exFAT instead of FAT32 when `/flash/ee_fstype` is missing. Writing `vfat` (or `fat32`), `ntfs`, `ext4`, `exfat` or `no` to `/flash/ee_fstype` before the first boot still picks the filesystem as before; an unknown value falls back to exFAT. After formatting, the filesystem used is written to `/flash/ee_fstype`. The early boot mount tries the other FAT flavour if the first attempt fails, so older installs with a FAT32 EEROMS and no `ee_fstype` file still mount; `mount_romfs.sh` keeps correcting the file to the real filesystem.

## L. Boot script permissions
20. `packages/sysutils/busybox/scripts/fs-resize`, `.../busybox/scripts/init`, `packages/sx05re/emuelec/bin/mount_romfs.sh` - these files had lost their executable bit in the exFAT change. `fs-resize` is copied into the image as it is, so the first-boot resize service could not run it and the first boot hung at the logo. The executable bit is restored.

## M. ScreenScraper with your own developer login
21. `packages/sx05re/emuelec-emulationstation/package.mk` and `.../patches/emuelec-emulationstation-screenscraper-scrambled-login.patch` (new) - if `api_keys.txt` (git-ignored, never committed) contains `-DSCREENSCRAPER_DEV_LOGIN=devid=...&devpassword=...`, the login is passed to the build as XOR-ed bytes with a random key and decoded only when ScreenScraper is called. It does not appear as readable text in the program or in the build log. This only makes casual extraction harder. Users still enter their own ScreenScraper account in the scraper settings, as in the official build.

## N. DraStic installer keeps the other NDS emulators
22. `packages/sx05re/emuelec/bin/scripts/setup/install_drastic.sh` - the installer deleted the whole `nds` system from `es_systems.cfg` and re-created it without an emulator list, so melonDS and DeSmuME disappeared. It now adds DraStic as an extra emulator (the default) and keeps the libretro cores, restoring them on installs the old script had already stripped.

## O. Some defaults back to libretro
23. `packages/sx05re/emuelec-emulationstation/config/es_systems.json` - after testing, seven systems went back to a libretro core as the default: FinalBurn Neo (`fbn`) and Neo Geo use `fbalpha2012`, N64 uses `mupen64plus_32b`, Intellivision uses `freeintv`, MVEM and TI-99 use `mame` (their upstream defaults), and MAME uses the libretro `mame` core instead of AdvanceMAME. PSP, PSX, Dreamcast, NAOMI and Atomiswave keep their standalone emulators as the default. The standalone emulators stay selectable.

## P. Realtek SDIO Wi-Fi on G12A (S905X2 / S905Y2)
24. `projects/Amlogic-ce/devices/Amlogic-no/filesystem/usr/lib/modprobe.d/rtw88-sdio-g12a.conf` (new) - on an S905X2 box (KM9PRO, RTL8821CS Wi-Fi, SDIO 024c:c821) the rtw88 SDIO driver hangs while powering the chip on: the SDIO write never completes, the watchdog panics the kernel and the box reboots about 50 s after boot, showing only the logo. The rule keeps the rtw88 SDIO drivers (`rtw_sdio`, `rtw_8821cs`, `rtw_8822cs`, `rtw_8822bs`, `rtw_8723cs`, `rtw_8723ds`) from loading on G12A chips only; other chips keep them. Ethernet works; Wi-Fi on those boxes stays off (it does not work under NextOS's newer kernel on the same box either).

## Q. Front display and IR remote scripts really executable now
25. The `openvfd-start` and `remote-config` scripts were marked executable in the source earlier (item 14), but their packages were never rebuilt, so the images still had them without the executable bit ("Permission denied" at boot). Those packages were rebuilt.

## R. Dolphin (standalone) controllers fully mapped
26. `packages/sx05re/emulators/dolphinSA/scripts/set_dolphin_joy.sh` - when "Dolphin auto gamepad" is on, the script turns the EmulationStation controller setup into Dolphin's GCPadNew.ini / WiimoteNew.ini. It used SDL numbering, but the Dolphin build (2409, evdev input) numbers things differently, so controllers only partly worked: the D-pad was written as `Hat 0 N/S/E/W`, which Dolphin does not have (it sees the D-pad as two axes), and on pads that also report keyboard keys (a USB Zikway pad reports volume and power keys) every button was off by those extra keys. The script now reads each controller's capabilities from `/sys/class/input/jsN/device/capabilities` and writes the button and axis numbers Dolphin really uses. Triggers use their full travel (`Axis N-+`), and the rumble line is written correctly (it used to come out empty). Tested with a USB Zikway pad and a Bluetooth PS4 controller.

## S. ROM folders for every system on first boot
27. `packages/sx05re/emuelec/tmpfiles.d/emuelec-dirs.conf` - the list of ROM folders created at boot was missing 69 of the systems in EmulationStation, among them `gamecube` and `wii` (even though the image ships Dolphin for both), 3DS, N-Gage, Atari Jaguar CD, MSX2+/turboR, Sufami Turbo, Satellaview, CD-i and many computers and handhelds, so users had to make those folders by hand. Every system whose path is under `/storage/roms` now gets its folder at boot (including the nested `ports/doom`, `ports/ecwolf/games` and `ports/gmloader`). EmulationStation still hides systems whose folder is empty.

## T. Save and load states from the controller in standalone N64, FBNeo and Dolphin
"Hotkey" below is Select or Home (either one works).
28. `packages/sx05re/emulators/mupen64plussa/mupen64plussa-core/set_mupen64_joy.sh` - the mupen64plus hotkeys were fixed button numbers from another controller (`J0B7/B5` and so on), so on most pads saving/loading did nothing, and L1+R1 together quit the game. The script now writes them from player 1's own mapping: Hotkey + R1 save state, Hotkey + L1 load state, Hotkey + D-pad up next slot, Hotkey + Start exit; the stray pause combo is cleared.
29. FBNeo standalone (`packages/sx05re/emulators/fbneoSA/`) only saves/loads states from the keyboard (F10/F9). A new gptokeyb profile `fbneo.gptk` (installed to `/usr/config/emuelec/configs/gptokeyb/`, used by `emuelecRunEmu.sh` for FbneoSA) turns Hotkey + R1 / L1 into F10 / F9 and sends nothing for any other button, so the game's own controls are untouched. `fbneo.sh` now runs FBNeo from `/emuelec/configs/fbneo`: FBNeo writes quick saves, NVRAM/EEPROM, hiscores and per-game settings to `config/games/` relative to where it starts, and from EmulationStation that was a read-only place, so nothing was ever kept (it still said "State Saved").
30. `packages/sx05re/emulators/dolphinSA/scripts/set_dolphin_joy.sh` - Dolphin's built-in hotkeys (Hotkey + R save, Hotkey + L load, Hotkey + D-pad up/down slot, Hotkey + Start exit) already worked once the controller numbering was fixed (item 26); Select now works as the hotkey too, not only Home.

## U. FBNeo standalone D-pad for players 2-4
31. `packages/sx05re/emulators/fbneoSA/scripts/fbneo.sh` - the D-pad setup files (`p2defaults.ini` to `p4defaults.ini`) pointed every player at joystick 0, so player 1's D-pad moved all players and the other players' D-pads did nothing. Each player now uses its own joystick (player 2 `0x41xx`, player 3 `0x42xx`, player 4 `0x43xx`); files left by older versions are corrected on the next launch (only those exact old lines, anything the user changed is kept).

## V. Wii Home menu no longer opens when saving in Dolphin
32. `packages/sx05re/emulators/dolphinSA/scripts/set_dolphin_joy.sh` - in Wii games the Home button of the emulated Classic Controller was on the same Home/guide button as the save/load hotkey, so Home + R saved the state and opened the Wii Home menu at the same moment, and the game crashed. Wii Home is now written as `hold(..., 1)`: a quick Hotkey + R / L only saves or loads, and holding Home on its own for a moment opens the Wii Home menu. Tested on an H96 Max M12 (S928X) running with the Ugoos SK1 device tree.

## W. RetroAchievements enabled again
33. `packages/sx05re/emuelec/bin/setsettings.sh` - since official commit f6df85dee7 the check was `if [[ $(array_contains ...) && "${2}" == "1" ]]`. `array_contains` answers through its return code and prints nothing, so the test was always false and every game got `cheevos_enable = "false"`. It now tests the return code and accepts `1` or `true`. Tested with a real account: Contra III (snes9x) logs in and loads its 30 achievements. Sent upstream as [EmuELEC pull request 1708](https://github.com/EmuELEC/EmuELEC/pull/1708).

## X. xz 5.8.4
34. `packages/compress/xz/` - the old download link (tukaani.org) returns 403, so a clean build failed. Updated to 5.8.4 from GitHub, taken from [EmuELEC pull request 1705](https://github.com/EmuELEC/EmuELEC/pull/1705) by Dargor. The image now also includes `liblzma.so.5.8.4`.

## Y. u-boot-tools download link
35. `projects/Amlogic-ce/devices/Amlogic-no/packages/tools/u-boot-tools/package.mk` - the old FTP link (ftp.denx.de) times out, so a clean build failed. u-boot-tools 2016.03 now downloads from git.u-boot-project.org, with the matching checksum, taken from [EmuELEC pull request 1706](https://github.com/EmuELEC/EmuELEC/pull/1706) by Dargor. Same version, so `mkimage` and `fw_printenv` are unchanged.
