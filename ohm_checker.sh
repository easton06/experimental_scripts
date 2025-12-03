#!/usr/bin/env bash
# e.g. `ohm_checker black red green gold`
#
# 3 bands -> <SF1> <SF2> <Multiplier>
# 4 bands -> <SF1> <SF2> <Multipler> <Tolerance>
# 5 bands -> <SF1> <SF2> <SF3> <Multiplier> <Tolerance>
# 6 bands -> <SF1> <SF2> <SF3> <Multiplier> <Tolerance> <Temp. Coeff>
#
# ─────────────────────────────────────────────────────────────────────────────
#  Resistor Color Code Reference
#
#  Color    | Significant Figures | Multiplier | Tolerance     | Temp. Coeff.
# ─────────────────────────────────────────────────────────────────────────────
#  Black    | 0                   | ×1         |               | 250 ppm/K (U)
#  Brown    | 1                   | ×10        | ±1%  (F)      | 100 ppm/K (S)
#  Red      | 2                   | ×100       | ±2%  (G)      | 50 ppm/K  (R)
#  Orange   | 3                   | ×1K        | ±0.05%(W)     | 15 ppm/K (P)
#  Yellow   | 4                   | ×10K       | ±0.02%(P)     | 25 ppm/K (Q)
#  Green    | 5                   | ×100K      | ±0.5% (D)     | 20 ppm/K (Z)
#  Blue     | 6                   | ×1M        | ±0.25%(C)     | 10 ppm/K (Z)
#  Violet   | 7                   | ×10M       | ±0.1% (B)     | 5 ppm/K  (M)
#  Grey     | 8                   | ×100M      | ±0.01%(L)     | 1 ppm/K  (K)
#  White    | 9                   | ×1G        |               |
#  Gold     |                     | ×0.1       | ±5%  (J)      |
#  Silver   |                     | ×0.01      | ±10% (K)      |
#  None     |                     |            | ±20% (M)      |
# ─────────────────────────────────────────────────────────────────────────────

BANDNUM=$#

if ((BANDNUM < 3)); then
	echo "Please input 3 to 6 bands"
	exit 1
fi

CURLSTRING="https://www.calculator.net/resistor-calculator.html?bandnum=$BANDNUM"

if ((BANDNUM > 5)); then
	CURLSTRING+="&band1=$1&band2=$2&band3=$3&multiplier=$4&tolerance=$5&temperatureCoefficient=$6&type=c&x=Calculate"
elif ((BANDNUM > 4)); then
	CURLSTRING+="&band1=$1&band2=$2&band3=$3&multiplier=$4&tolerance=$5&temperatureCoefficient=$1&type=c&x=Calculate"
elif ((BANDNUM > 3)); then
	CURLSTRING+="&band1=$1&band2=$2&band3=$1&multiplier=$3&tolerance=$4&temperatureCoefficient=$1&type=c&x=Calculate"
else
	CURLSTRING+="&band1=$1&band2=$2&band3=$1&multiplier=$3&tolerance=$1&temperatureCoefficient=$1&type=c&x=Calculate"
fi

HTMLSTRING=$(curl -s "$CURLSTRING")

OHM=$(echo "$HTMLSTRING" |
	grep 'class="verybigtext"' |
	sed -E 's/.*<b>\s*([0-9]+[[:space:]]*[A-Za-z]*).*/\1/')

TOLERANCE=$(echo "$HTMLSTRING" |
	grep 'class="verybigtext"' |
	sed -E 's/.*(&#177;|&plusmn;)\s*([0-9]+% \([A-Za-z]\)).*/\2/')

echo "${OHM}Ω ±${TOLERANCE}"
