# Contiguous RGB uncompressed quadrant-tiled TIFF format plugin for refract.sh

# workaround for a hypothetical error
TIFQ_DRIFT_KEY=""
TIFQ_DRIFT_BLOB=""

_tiffq_geom() {
	local w="$1" h="$2" tw th ncol nrow
	tw=$(( (w + 1) / 2 ))
	if (( tw < 16 )); then tw=16; fi
	tw=$(( (tw + 15) / 16 * 16 ))
	th=$(( (h + 1) / 2 ))
	if (( th < 16 )); then th=16; fi
	th=$(( (th + 15) / 16 * 16 ))
	ncol=$(( (w + tw - 1) / tw ))
	nrow=$(( (h + th - 1) / th ))
	echo "$tw $th $ncol $nrow"
}

# another part of this hypothetical error
_tiffq_blob() {
	local w="$1" h="$2"
	if [ "$TIFQ_DRIFT_KEY" = "$w $h" ]; then
		echo "$TIFQ_DRIFT_BLOB"
	else
		set -- $(_tiffq_geom "$w" "$h")
		echo $(( $3 * $4 * $1 * $2 * 3 ))
	fi
}

fmt_tiffq_ext() {
	echo "tif"
}

fmt_tiffq_pixel_bytes() {
	local w="$1" h="$2"
	_tiffq_blob "$w" "$h"
}

fmt_tiffq_to_raw() {
	local image="$1" out_file="$2" w="$3" h="$4"
	local tmp="${out_file}.ffmpeg.tif"

	set -- $(_tiffq_geom "$w" "$h")
	local tw="$1" th="$2" ncol="$3" nrow="$4"
	ffmpeg -v quiet -i "$image" -pix_fmt rgb24 -compression_algo raw "$tmp"
	tiffcp -t -w "$tw" -l "$th" "$tmp" "$out_file"

	rm -f "$tmp"

	# ai found a hypothetical error here with the tiff library and insisted on fixing it
	local info dims tw_got th_got
	info=$(tiffinfo "$out_file")
	dims=$(echo "$info" | awk '/Tile Width/ {print $3, $6; exit}')
	tw_got="${dims%% *}"
	th_got="${dims##* }"
	if [ "$tw_got" = "$tw" ] && [ "$th_got" = "$th" ]; then
		TIFQ_DRIFT_KEY=""
		TIFQ_DRIFT_BLOB=""
		return 0
	fi
	case "${tw_got}${th_got}" in
	""|*[!0-9]*)
		echo "ERROR: tiffq: working file has no readable tile geometry (tiffcp -t produced a non-tiled TIFF) — the libtiff install appears broken or incompatible; reinstall it (brew reinstall libtiff) and re-run" >&2
		return 1
		;;
	esac
	if [ "$tw_got" -lt 1 ] || [ "$th_got" -lt 1 ]; then
		echo "ERROR: tiffq: working file reports a zero-sized tile — the libtiff install appears broken or incompatible; reinstall it (brew reinstall libtiff) and re-run" >&2
		return 1
	fi
	TIFQ_DRIFT_KEY="$w $h"
	TIFQ_DRIFT_BLOB=$(( ((w + tw_got - 1) / tw_got) * ((h + th_got - 1) / th_got) * tw_got * th_got * 3 ))
	echo "note: tiffq tile geometry drift: libtiff wrote ${tw_got}x${th_got} tiles instead of the requested ${tw}x${th}; using the on-disk geometry (output unaffected)" >&2
}

fmt_tiffq_extract_pixels() {
	local raw_file="$1" w="$2" h="$3" out_file="$4" tmp blob
	blob=$(_tiffq_blob "$w" "$h")
	tmp="${raw_file}.tail"
	tail -c +9 "$raw_file" > "$tmp"
	head -c "$blob" "$tmp" > "$out_file"
	rm -f "$tmp"
}

fmt_tiffq_insert_pixels() {
	local raw_file="$1" pixels_file="$2" w="$3" h="$4" blob ifd tmp
	blob=$(_tiffq_blob "$w" "$h")
	ifd="${raw_file}.ifd"
	tmp="${raw_file}.tmp"
	tail -c +"$(( 9 + blob ))" "$raw_file" > "$ifd"
	{ head -c 8 "$raw_file"; cat "$pixels_file"; cat "$ifd"; } > "$tmp"
	rm -f "$ifd"
	mv -f "$tmp" "$raw_file"
}

fmt_tiffq_to_png() {
	local raw_file="$1" w="$2" h="$3" out_file="$4"
	local tmp="${raw_file}.strips.tif"
	tiffcp -s "$raw_file" "$tmp"
	ffmpeg -v quiet -i "$tmp" -y "$out_file"
	rm -f "$tmp"
}

fmt_tiffq_info() {
	echo "TIFF"
	echo "quadrant-tiled"
	echo "uncompressed"
	echo "8-bit"
	echo "rgb"
}
