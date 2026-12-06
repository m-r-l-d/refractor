#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INPUT_DIR="$SCRIPT_DIR/input"
OUTPUT_DIR="$SCRIPT_DIR/output"
LIB_DIR="$SCRIPT_DIR/lib"

# defaults
DEFAULT_FORMAT="tifpl"
DEFAULT_EFFECT="aecho"
DEFAULT_AUDIO="s16le"
FORMAT="$DEFAULT_FORMAT"
EFFECT="$DEFAULT_EFFECT"
AUDIO="$DEFAULT_AUDIO"
RATE=44100 # might make these arguments later?
CHANNELS=1

die() {
	echo "ERROR: $*" >&2
	exit 1
}

# pulls the plugin description from the first line of each file for --help
plugin_desc() {
	local file="$1" kind="$2" line
	line="$(head -n 1 "$file")"
	if [[ "$line" == \#* ]]; then
		line="${line#\# }"
	fi
	case "$kind" in
	format) line="${line% format plugin for refract.sh}" ;;
	effect) line="${line% effect for refract.sh*}" ;;
	audio) line="${line% audio encoding plugin for refract.sh}" ;;
	esac
	printf '%s' "$line"
}

# get plugin description list for --help
list_plugins() {
	local dir="$1" kind="$2" title="$3" flag="$4" def="$5"
	local file name desc maxw=0
	printf '\n%s (%s):\n' "$title" "$flag"
	shopt -s nullglob
	for file in "$dir"/*.sh; do
		name="${file##*/}"
		name="${name%.sh}"
		if ((${#name} > maxw)); then maxw=${#name}; fi
	done
	for file in "$dir"/*.sh; do
		name="${file##*/}"
		name="${name%.sh}"
		desc="$(plugin_desc "$file" "$kind")"
		if [[ "$name" == "$def" ]]; then
			if [[ -n "$desc" ]]; then
				desc="$desc (default)"
			else
				desc="(default)"
			fi
		fi
		if [[ -n "$desc" ]]; then
			printf '  %-*s  %s\n' "$maxw" "$name" "$desc"
		else
			printf '  %s\n' "$name"
		fi
	done
	shopt -u nullglob
}

# --help shows list of all options
show_help() {
	echo "Usage: $0 [f|--format <format>] [e|--effect <effect>] [a|--audio <encoding>] [-h|--help]"
	list_plugins "$LIB_DIR/formats" format "Formats" "-f|--format" "$DEFAULT_FORMAT"
	list_plugins "$LIB_DIR/effects" effect "Effects" "-e|--effect" "$DEFAULT_EFFECT"
	list_plugins "$LIB_DIR/audio" audio "Audio encodings" "-a|--audio" "$DEFAULT_AUDIO"
}

# parse args
while [[ $# -gt 0 ]]; do

	case "$1" in

	f | -f | --format)
		if [[ $# -ge 2 && -n "${2:-}" ]]; then
			FORMAT="$2"
			shift 2
		else
			echo "Error: Format argument missing" >&2
			exit 1
		fi
		;;

	e | -e | --effect)
		if [[ $# -ge 2 && -n "${2:-}" ]]; then
			EFFECT="$2"
			shift 2
		else
			echo "Error: Effect argument missing" >&2
			exit 1
		fi
		;;

	a | -a | --audio)
		if [[ $# -ge 2 && -n "${2:-}" ]]; then
			AUDIO="$2"
			shift 2
		else
			echo "Error: Audio argument missing" >&2
			exit 1
		fi
		;;

	h | -h | --help)
		show_help
		exit 0
		;;

	*)
		echo "Unknown option: $1" >&2
		exit 1
		;;

	esac

done

# error on missing dependencies or directories
[[ -d "$INPUT_DIR" ]] || die "Input directory not found."
[[ -d "$OUTPUT_DIR" ]] || die "Output directory not found."
command -v ffmpeg >/dev/null 2>&1 ||
	die "FFmpeg is not installed."
command -v ffprobe >/dev/null 2>&1 ||
	die "FFprobe is not installed."
command -v magick >/dev/null 2>&1 ||
	die "ImageMagick (magick) is not installed."
command -v tiffcp >/dev/null 2>&1 ||
	die "libtiff tools (tiffcp) are not installed."
command -v tiffinfo >/dev/null 2>&1 ||
	die "libtiff tools (tiffinfo) are not installed."

# collect input images, error if none found
shopt -s nullglob
images=("$INPUT_DIR"/*.{png,jpg,jpeg,bmp,tif,tiff,gif,webp})
shopt -u nullglob
if [[ ${#images[@]} -eq 0 ]]; then
	die "No image files found in $INPUT_DIR."
fi

# normalize options to lowercase
FORMAT="$(tr '[:upper:]' '[:lower:]' <<<"$FORMAT")"
EFFECT="$(tr '[:upper:]' '[:lower:]' <<<"$EFFECT")"
AUDIO="$(tr '[:upper:]' '[:lower:]' <<<"$AUDIO")"

# load selected plugins
[[ -f "$LIB_DIR"/formats/"$FORMAT".sh ]] || die "Unknown format: $FORMAT (expected lib/formats/$FORMAT.sh)"
# shellcheck source=/dev/null
source "$LIB_DIR"/formats/"$FORMAT".sh
[[ -f "$LIB_DIR"/effects/"$EFFECT".sh ]] || die "Unknown effect: $EFFECT (expected lib/effects/$EFFECT.sh)"
# shellcheck source=/dev/null
source "$LIB_DIR"/effects/"$EFFECT".sh
[[ -f "$LIB_DIR"/audio/"$AUDIO".sh ]] || die "Unknown audio encoding: $AUDIO (expected lib/audio/$AUDIO.sh)"
# shellcheck source=/dev/null
source "$LIB_DIR"/audio/"$AUDIO".sh

# validate no missing functions in plugin - helpful when adding new ones
for fn in ext pixel_bytes to_raw extract_pixels insert_pixels to_png; do
	declare -F "fmt_${FORMAT}_$fn" >/dev/null || die "Unknown format: $FORMAT (expected lib/formats/$FORMAT.sh defining fmt_${FORMAT}_$fn)"
done
declare -F "fmt_${FORMAT}_info" >/dev/null || die "Format $FORMAT is missing its info function (expected lib/formats/$FORMAT.sh defining fmt_${FORMAT}_info)"
declare -F "effect_$EFFECT" >/dev/null || die "Unknown effect: $EFFECT (expected lib/effects/$EFFECT.sh defining effect_$EFFECT)"
declare -F "effect_${EFFECT}_info" >/dev/null || die "Effect $EFFECT is missing its info function (expected lib/effects/$EFFECT.sh defining effect_${EFFECT}_info)"
for fn in pixels_to_audio audio_to_pixels; do
	declare -F "aud_${AUDIO}_$fn" >/dev/null || die "Unknown audio encoding: $AUDIO (expected lib/audio/$AUDIO.sh defining aud_${AUDIO}_$fn)"
done
declare -F "aud_${AUDIO}_info" >/dev/null || die "Audio encoding $AUDIO is missing its info function (expected lib/audio/$AUDIO.sh defining aud_${AUDIO}_info)"

# info bar text - format and audio must say something; an effect may echo
# nothing (noop) to omit its row from the bar
INFO_FORMAT="$(fmt_"${FORMAT}"_info)"
[[ -n "$INFO_FORMAT" ]] || die "fmt_${FORMAT}_info echoed no text"
INFO_EFFECT="$(effect_"${EFFECT}"_info)"
INFO_AUDIO="$(aud_"${AUDIO}"_info)"
[[ -n "$INFO_AUDIO" ]] || die "aud_${AUDIO}_info echoed no text"

# rate and channels needed as extra effect args for some audio formats
if declare -F "aud_${AUDIO}_ff_in" >/dev/null; then
	IN_SPEC="$(aud_"${AUDIO}"_ff_in)"
else
	IN_SPEC="-f $AUDIO -ar $RATE -ac $CHANNELS"
fi

# some effects need extra processing before running the filter (AC3)
if declare -F "aud_${AUDIO}_ff_prefilter" >/dev/null; then
	PREFILTER="$(aud_"${AUDIO}"_ff_prefilter)"
else
	PREFILTER=""
fi

# output image name, adds a number if there's a collision
output_path() {
	local name="$1" n=2
	while [[ -e "$OUTPUT_DIR/${name}-${FORMAT}-${AUDIO}-${EFFECT}.png" ]]; do
		name="${name}${n}"
		n=$((n + 1))
	done
	echo "$OUTPUT_DIR/${name}-${FORMAT}-${AUDIO}-${EFFECT}.png"
}

# main image processing pipeline
process_image() {
	local image="$1"
	local name raw pixels audio blob out dimensions

	# get original image dimensions
	dimensions="$(ffprobe -v error \
		-select_streams v:0 \
		-show_entries stream=width,height \
		-of csv=s=x:p=0 \
		"$image")"
	IFS=x read -r WIDTH HEIGHT <<<"$dimensions"

	name="${image##*/}"
	name="${name%.*}"
	out="$(output_path "$name")"
	raw="$WORK_DIR/$name.$(fmt_"${FORMAT}"_ext)"
	pixels="$WORK_DIR/$name.pixels"
	audio="$WORK_DIR/$name.audio"

	echo "processing $name as $FORMAT and extracting pixels..."
	"fmt_${FORMAT}_to_raw" "$image" "$raw" "$WIDTH" "$HEIGHT"
	"fmt_${FORMAT}_extract_pixels" "$raw" "$WIDTH" "$HEIGHT" "$pixels"

	echo "converting pixels to $AUDIO..."
	"aud_${AUDIO}_pixels_to_audio" "$pixels" "$audio"

	echo "applying $EFFECT effect..."
	"effect_$EFFECT" "$audio" "$AUDIO" "$RATE" "$CHANNELS" "$IN_SPEC" "$PREFILTER"

	echo "converting $AUDIO back to $FORMAT..."
	blob="$(fmt_"${FORMAT}"_pixel_bytes "$WIDTH" "$HEIGHT")"
	"aud_${AUDIO}_audio_to_pixels" "$audio" "$blob" "$pixels"
	"fmt_${FORMAT}_insert_pixels" "$raw" "$pixels" "$WIDTH" "$HEIGHT"

	echo "converting $FORMAT to png and building info bar..."
	"fmt_${FORMAT}_to_png" "$raw" "$WIDTH" "$HEIGHT" "$out"

	(build_info_bar "$out") || echo "Failed to add info bar" >&2

	echo "success! :D $out"
}

# split a signle row of text into multiple rows if needed
bar_wrap() {
	local first="$1" rest="$2" text="$3" line="" w b row=0
	WRAP=()
	set -f
	for w in $text; do
		b=$rest
		((row == 0)) && b=$first
		if [ -z "$line" ]; then
			line="$w"
			while ((${#line} > b)); do
				WRAP+=("${line:0:b}")
				line="${line:b}"
				row=$((row + 1))
				b=$rest
			done
		elif ((${#line} + 1 + ${#w} <= b)); then
			line="$line $w"
		else
			WRAP+=("$line")
			line="$w"
			row=$((row + 1))
			b=$rest
			while ((${#line} > b)); do
				WRAP+=("${line:0:b}")
				line="${line:b}"
				row=$((row + 1))
				b=$rest
			done
		fi
	done
	set +f
	WRAP+=("$line")
}

# add one line of bar text at (x, y) to the ImageMagick command
bar_text() {
	local y="$1" x="$2" text="$3" ch code x0 i
	for ((i = 0; i < ${#text}; i++)); do
		ch="${text:i:1}"
		printf -v code '%d' "'$ch"
		((code >= 128)) && continue # checks that the character exist in the font
		x0=$((x + i * 6 * S))
		cmd+=(\( "$LIB_DIR/font5x7.pbm" -crop "5x7+$((code * 5))+0" +repage
			-filter point -scale "${S}00%" \) -geometry "+${x0}+${y}" -composite)
	done
}

build_info_bar() {
	local png="$1"
	local W="$WIDTH" H="$HEIGHT"
	local S pitch padY B bar_x target L label labw gapx labx PADX adv
	local b0 b1 tsx shared total last i bar_t bar_y tsrow out
	local f_rows=() e_rows=() a_rows=() rows=() P
	local TS
	TS="$(date '+%d %b %Y')"

	# scale bar position and length - 50px increment or 20px for small images
	bar_x=$((W * 3 / 4))
	target=$((W / 5))
	if ((target >= 50)); then
		L=$((target / 50 * 50))
	else
		L=$((target / 20 * 20))
	fi

	# info bar scale factor
	S=$((W / 384))
	((S < 1)) && S=1

	# find the largest scale at which the wrapped info text fits below the image
	while :; do
		pitch=$((16 * S))
		padY=$((10 * S))
		adv=$((6 * S))
		label="${L}px"
		labw=$((${#label} * adv))
		gapx=$adv
		labx=$((bar_x - gapx - labw))
		PADX=$((16 * S))
		((W / 16 > PADX)) && PADX=$((W / 16))
		b0=$(((labx - PADX) / adv))  # chars on first row next to labels
		b1=$(((W - 2 * PADX) / adv)) # chars on full-width rows

		if ((b0 < 1 || b1 < 1)); then
			die "info bar: no scale fits W=$W H=$H (no text fits at this width)"
		fi

		# collect all info text wrapped for this width (an empty effect stream drops its row)
		bar_wrap "$b0" "$b1" "$INFO_FORMAT"
		f_rows=("${WRAP[@]}")
		if [[ -n "$INFO_EFFECT" ]]; then
			bar_wrap "$b1" "$b1" "$INFO_EFFECT"
			e_rows=("${WRAP[@]}")
		else
			e_rows=()
		fi
		bar_wrap "$b1" "$b1" "$INFO_AUDIO"
		a_rows=("${WRAP[@]}")
		rows=("${f_rows[@]}" ${e_rows[@]+"${e_rows[@]}"} "${a_rows[@]}")
		P=${#rows[@]}

		tsx=$((W - PADX - ${#TS} * adv))
		last="${rows[P - 1]}"
		shared=0
		if ((PADX + ${#last} * adv + adv <= tsx)); then shared=1; fi
		total=$P
		((shared == 0)) && total=$((P + 1))
		B=$((2 * padY + 7 * S + (total - 1) * pitch))

		if ((B <= H)); then break; fi
		if ((S <= 1)); then
			die "info bar: no scale fits W=$W H=$H (info bar would exceed original image height)"
		fi

		# run the loop again with a smaller scale factor
		S=$((S - 1))
	done

	# scale bar position/thickness and timestamp row
	local bar_t=$(((9 * S) / 2))
	local bar_y=$((padY + (7 * S - bar_t) / 2))
	local tsrow=$P
	((shared == 1)) && tsrow=$((P - 1))

	out="$WORK_DIR/bar_appended.png"

	# render the info bar below the image
	local cmd=(magick "$png" \( -size "${W}x${B}" xc:black)
	for ((i = 0; i < P; i++)); do
		bar_text $((padY + i * pitch)) "$PADX" "${rows[i]}"
	done
	bar_text "$padY" "$labx" "$label"
	bar_text $((padY + tsrow * pitch)) "$tsx" "$TS"
	cmd+=(-fill white -draw "rectangle ${bar_x},${bar_y} $((bar_x + L - 1)),$((bar_y + bar_t - 1))")
	cmd+=(\) -depth 8 -append "$out")
	"${cmd[@]}"
	mv "$out" "$png"
}

# delete the temp workspace
cleanup() {
	rm -rf "$WORK_DIR"
}

# create the temp workspace and setup traps
setup_workspace() {
	WORK_DIR=$(mktemp -d "${TMPDIR:-/tmp}/refractor.XXXXXX")

	# cleanup on every exit path
	trap cleanup EXIT
	trap 'exit 130' INT
	trap 'exit 143' TERM
}

# run pipeline for each image in the input directory
run_images() {
	for image in "${images[@]}"; do
		process_image "$image"
	done
}

# skip execution when sourced because it makes temp directories and cleanup weird
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
	setup_workspace
	run_images
fi
