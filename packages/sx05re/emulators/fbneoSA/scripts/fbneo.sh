#!/bin/bash

# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2022-present Shanti Gilbert (https://github.com/shantigilbert)

# Source predefined functions and variables
. /etc/profile

add_player_hat()
{
    local pl=${1}
    local pf="/storage/.local/share/fbneo/config/p${pl}defaults.ini"
    # FBNeo joystick input codes: 0x4000 + (joystick << 8) + 0x10 + hat direction
    # (0 left, 1 right, 2 up, 3 down). Player N uses joystick N-1.
    local base=$(( 0x4010 + (pl - 1) * 0x100 ))
    local up=$(printf "0x%x" $(( base + 2 )))
    local down=$(printf "0x%x" $(( base + 3 )))
    local left=$(printf "0x%x" $(( base + 0 )))
    local right=$(printf "0x%x" $(( base + 1 )))

    if [ ! -f "${pf}" ]; then
      echo "version 0x100003" > ${pf}
      echo "macro \"P${pl} Up\" switch ${up}" >> ${pf}
      echo "macro \"P${pl} Down\" switch ${down}" >> ${pf}
      echo "macro \"P${pl} Left\" switch ${left}" >> ${pf}
      echo "macro \"P${pl} Right\" switch ${right}" >> ${pf}
    elif [ "${pl}" != "1" ]; then
      # Older versions pointed every player's D-pad at joystick 0 (player 1's pad).
      sed -i -e "s/^macro \"P${pl} Up\" switch 0x4012$/macro \"P${pl} Up\" switch ${up}/" \
             -e "s/^macro \"P${pl} Down\" switch 0x4013$/macro \"P${pl} Down\" switch ${down}/" \
             -e "s/^macro \"P${pl} Left\" switch 0x4010$/macro \"P${pl} Left\" switch ${left}/" \
             -e "s/^macro \"P${pl} Right\" switch 0x4011$/macro \"P${pl} Right\" switch ${right}/" "${pf}"
    fi
}

mkdir -p /emuelec/configs/fbneo/config
mkdir -p /storage/.local/share

if [ -d "/storage/.local/share/fbneo/" ]; then
    mv -f /storage/.local/share/fbneo/* /emuelec/configs/fbneo
    rm -rf /storage/.local/share/fbneo
    ln -sf /emuelec/configs/fbneo /storage/.local/share/fbneo
fi

if [ ! -L "/storage/.local/share/fbneo" ]; then
    ln -sf /emuelec/configs/fbneo /storage/.local/share/fbneo
fi

add_player_hat 1
add_player_hat 2
add_player_hat 3
add_player_hat 4

# TODO: Allow settings from ES 
#case "$@" in
#EXTRAOPTS=

if [ "${2}" == "NCD" ]; then
    echo . > /dev/null
    #EXTRAOPTS=CDOPTS?
fi

ROM=$(basename -- "${1}")
ROM="${ROM%.*}"
DIR=$(dirname ${1})

sed -i "s|szAppRomPaths\[0\].*|szAppRomPaths\[0\] ${DIR}/|" /emuelec/configs/fbneo/config/fbneo.ini

export LIBGL_NOBANNER=1
export LIBGL_SILENTSTUB=1

# FBNeo writes quick saves, NVRAM/EEPROM and hiscores to paths relative to the
# working directory ("config/games/"), so run it from its own config folder.
mkdir -p /emuelec/configs/fbneo/config/games
cd /emuelec/configs/fbneo

fbfix $( emuelec-utils getmainfb )
fbneo -joy -fullscreen "${ROM}" ${EXTRAOPTS} >> /emuelec/logs/emuelec.log 2>&1
