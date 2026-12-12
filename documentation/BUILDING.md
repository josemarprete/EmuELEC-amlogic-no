# Building this fork (Amlogic-no)

This guide builds the `Amlogic-no` images of this fork. The steps were used on Ubuntu 22.04 running under WSL2 on Windows. A native Ubuntu or Debian machine works the same way.

## 1. What you need
- A 64-bit x86 PC with at least 8 GB of RAM. More cores make the build much faster.
- About 200 GB of free disk space.
- An internet connection: the first build downloads several GB of sources.
- Several hours for the first build. Later builds reuse ccache and are much faster.

## 2. Set up Ubuntu (Windows users: WSL2)
On Windows, open PowerShell as administrator and install Ubuntu 22.04:
```
wsl --install -d Ubuntu-22.04
```
Open the Ubuntu shell, create your user, and build inside the Linux file system (for example `~/EmuELEC`). Building on a Windows drive (`/mnt/c/...`) is very slow and breaks file permissions. If your Windows system drive is small, move the WSL disk to a bigger drive with `wsl --export` / `wsl --import`.

## 3. Install the build dependencies
```
sudo apt update
sudo apt install gcc make git unzip wget xz-utils libsdl2-dev libsdl2-mixer-dev libfreeimage-dev libfreetype6-dev libcurl4-openssl-dev rapidjson-dev libasound2-dev libgl1-mesa-dev build-essential libboost-all-dev cmake fonts-droid-fallback libvlc-dev libvlccore-dev vlc-bin texinfo premake4 golang libssl-dev curl patchelf xmlstarlet default-jre xsltproc libvpx-dev rdfind tzdata xfonts-utils lzop
```

## 4. Get the source
```
git clone https://github.com/josemarprete/EmuELEC-amlogic-no.git EmuELEC
cd EmuELEC
git checkout amlogic-no
```

## 5. Build the images
```
PROJECT=Amlogic-ce DEVICE=Amlogic-no ARCH=aarch64 DISTRO=EmuELEC make image
```
When the build finishes, the images are in `target/`, named like `EmuELEC-Amlogic-no.aarch64-4.8-<date>-<board>.img.gz`, each with a `.sha256` file. For TV boxes use the `Generic` image. Check the download with `sha256sum -c <file>.sha256`.

## 6. Rebuild one package after a change
You don't need a full rebuild to test a change. Clean and build just that package, then copy the result to a running box or build the image again:
```
PROJECT=Amlogic-ce DEVICE=Amlogic-no ARCH=aarch64 DISTRO=EmuELEC ./scripts/clean emuelec-emulationstation
PROJECT=Amlogic-ce DEVICE=Amlogic-no ARCH=aarch64 DISTRO=EmuELEC ./scripts/build emuelec-emulationstation
```
The built files are in `build.EmuELEC-Amlogic-no.aarch64-*/install_pkg/<package>-*/`.

## 7. If the build fails
- Look for `FAILED` or `Error` in the output. The build wrapper does not always stop with an error code, so also check that the expected files exist.
- Network errors while downloading sources: run the same command again, and it resumes.
- To retry a broken package: `./scripts/clean <package>`, then run the image build again.

## 8. Flash and first boot
See the install steps in the [README](../README.md#install).
