#!/bin/sh
set -eu
for faction in Alliance Horde; do
    for class in PALADIN SHAMAN DRUID PRIEST HUNTER ROGUE WARLOCK WARRIOR MAGE; do
        GRIMOIRE_GUIDES=1 GRIMOIRE_CLASS=$class GRIMOIRE_FACTION=$faction lua5.1 tests/check.lua "${1:-BurgersGrimoire}"
    done
done
