#!/bin/bash

# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2021-present Shanti Gilbert (https://github.com/shantigilbert)

# Source predefined functions and variables
. /etc/profile

# Add DraStic as an emulator choice for the nds system, keeping the libretro cores
# (melonds, desmume) selectable. DraStic becomes the default emulator.
drastic_add_to_es() {
	local CFG="${1}"
	local NDS="/systemList/system[name='nds']"

	if ! grep -q '<name>nds</name>' "${CFG}"; then
		echo 'Adding the nds system to es_systems.cfg'
		xmlstarlet ed --omit-decl --inplace \
			-s '//systemList' -t elem -n 'system' \
			-s '//systemList/system[last()]' -t elem -n 'name' -v 'nds' \
			-s '//systemList/system[last()]' -t elem -n 'fullname' -v 'Nintendo DS' \
			-s '//systemList/system[last()]' -t elem -n 'manufacturer' -v 'Nintendo' \
			-s '//systemList/system[last()]' -t elem -n 'release' -v '2004' \
			-s '//systemList/system[last()]' -t elem -n 'hardware' -v 'portable' \
			-s '//systemList/system[last()]' -t elem -n 'path' -v '/storage/roms/nds' \
			-s '//systemList/system[last()]' -t elem -n 'extension' -v '.nds .NDS .zip .ZIP .7z .7Z' \
			-s '//systemList/system[last()]' -t elem -n 'command' -v "emuelecRunEmu.sh %ROM% -P%SYSTEM% --core=%CORE% --emulator=%EMULATOR% --controllers=\"%CONTROLLERSCONFIG%\"" \
			-s '//systemList/system[last()]' -t elem -n 'platform' -v 'nds' \
			-s '//systemList/system[last()]' -t elem -n 'theme' -v 'nds' \
			"${CFG}"
	fi

	# make sure there is an <emulators> list
	if [ "$(xmlstarlet sel -t -v "count(${NDS}/emulators)" "${CFG}")" = "0" ]; then
		xmlstarlet ed --omit-decl --inplace -s "${NDS}" -t elem -n 'emulators' "${CFG}"
	fi

	# make sure the libretro cores are there (older DraStic installs removed them)
	if [ "$(xmlstarlet sel -t -v "count(${NDS}/emulators/emulator[@name='libretro'])" "${CFG}")" = "0" ]; then
		xmlstarlet ed --omit-decl --inplace \
			-s "${NDS}/emulators" -t elem -n 'emulator' \
			-i "${NDS}/emulators/emulator[last()]" -t attr -n 'name' -v 'libretro' \
			-s "${NDS}/emulators/emulator[@name='libretro']" -t elem -n 'cores' \
			-s "${NDS}/emulators/emulator[@name='libretro']/cores" -t elem -n 'core' -v 'melonds' \
			-s "${NDS}/emulators/emulator[@name='libretro']/cores" -t elem -n 'core' -v 'desmume' \
			"${CFG}"
	fi

	# DraStic first and default; remove any older DraStic entry and the other default flags
	xmlstarlet ed --omit-decl --inplace \
		-d "${NDS}/emulators/emulator[@name='drastic']" \
		-d "${NDS}/emulators/emulator/cores/core/@default" \
		"${CFG}"
	xmlstarlet ed --omit-decl --inplace \
		-i "${NDS}/emulators/emulator[1]" -t elem -n 'emulator_drastic_new' \
		"${CFG}"
	xmlstarlet ed --omit-decl --inplace \
		-r "${NDS}/emulators/emulator_drastic_new" -v 'emulator' \
		"${CFG}"
	xmlstarlet ed --omit-decl --inplace \
		-i "${NDS}/emulators/emulator[1]" -t attr -n 'name' -v 'drastic' \
		-s "${NDS}/emulators/emulator[@name='drastic']" -t elem -n 'cores' \
		-s "${NDS}/emulators/emulator[@name='drastic']/cores" -t elem -n 'core' -v 'drastic' \
		-i "${NDS}/emulators/emulator[@name='drastic']/cores/core" -t attr -n 'default' -v 'true' \
		"${CFG}"
}

function drastic_confirm() {
    text_viewer -y -w -t "Install Drastic" -f 24 -m "This will install Drastic and enable it on Emulationstation\n\nNOTE: You need to have an active internet connection and you will need to restart ES after this script ends, continue?"
        if [[ $? == 21 ]]; then
            if drastic_install; then
                text_viewer -w -t "Install Drastic Complete!" -f 24 -m "Drastic installation is done!, don't forget to install roms to /storage/roms/nds and restart Emulationstation!"
            else
                text_viewer -e -w -t "Install Drastic FAILED!" -f 24 -m "Drastic installation was not completed!, Are you sure you are connected to the internet?"
            fi
      fi
    ee_console disable
 }

function drastic_install() {
ee_console enable

if grep -q "aarch64" /etc/motd; then
    LINK="https://raw.githubusercontent.com/shantigilbert/binaries-1/master/drastic.tar.gz"
else
	LINK="https://raw.githubusercontent.com/shantigilbert/binaries/master/odroid-xu4/drastic.tar.gz"
fi

ES_FOLDER="/storage/.emulationstation"
LINKDEST="${ES_FOLDER}/scripts/drastic.tar.gz"
CFG="${ES_FOLDER}/es_systems.cfg"

mkdir -p "${ES_FOLDER}/scripts/"

wget -O ${LINKDEST} ${LINK}

[[ ! -f ${LINKDEST} ]] && return 1
tar xvf ${LINKDEST} -C "${ES_FOLDER}/scripts"
rm ${LINKDEST}

drastic_add_to_es "${CFG}"

read -d '' content <<EOF
#!/bin/bash

# Only run pixel if it exists, mainly for N2
if [ -f "/storage/.emulationstation/scripts/pixel.sh" ]; then
/storage/.emulationstation/scripts/pixel.sh
fi

cd /storage/.emulationstation/scripts/drastic/
./drastic "\${1}" > /dev/null 2>&1

EOF
echo "${content}" > ${ES_FOLDER}/scripts/drastic.sh
chmod +x ${ES_FOLDER}/scripts/drastic.sh

if [ "${EE_DEVICE}" == "OdroidGoAdvance" ] || [ "${EE_DEVICE}" == "GameForce" ]; then
# copy the correct config file depending on what OGA

DEVICE=$(oga_ver)
cd "/storage/.emulationstation/scripts/drastic/config"

case "${DEVICE}" in
    "OGS")
        cp -rf drastic_ogs.cfg drastic.cfg
    ;;
    "OGABE")
        cp -rf drastic_ogabe.cfg drastic.cfg
    ;;
    "OGA1")
        cp -rf drastic_oga.cfg drastic.cfg
    ;;
    "GF")
        cp -rf drastic_ogs.cfg drastic.cfg
    ;;
esac

fi

echo "Done, restart ES"
ee_console disable
rm /tmp/display > /dev/null 2>&1
return 0
}

drastic_confirm

