# YCbCr 4:2:0 uncompressed TIFF format plugin for refract.sh

# the size of the image might need to be rounded up to an even number	
_tiffy_geom() {
	local w="$1" h="$2"
	[ $(( w % 2 )) -eq 0 ] || w=$(( w + 1 ))
	[ $(( h % 2 )) -eq 0 ] || h=$(( h + 1 ))
	echo "$w $h"
}

fmt_tiffy_ext() {
	echo "tif"
}

fmt_tiffy_pixel_bytes() {
	local w="$1" h="$2"
	set -- $(_tiffy_geom "$w" "$h")
	echo $(( $1 * $2 / 2 * 3 ))
}

fmt_tiffy_to_raw() {
	local image="$1" out_file="$2" w="$3" h="$4" fc
	set -- $(_tiffy_geom "$w" "$h")
	if [ "$1" -eq "$w" ] && [ "$2" -eq "$h" ]; then
		ffmpeg -v quiet -i "$image" -pix_fmt yuv420p -compression_algo raw "$out_file"
		return 0
	fi

	# needs even dimensions, so we copy over an extra row of pixels if needed
	if [ "$1" -gt "$w" ] && [ "$2" -gt "$h" ]; then
		fc="[0:v]format=rgb24,split=4[m][rc][bc][cr];[rc]crop=1:ih:iw-1:0[c];[m][c]hstack[wm];[bc]crop=iw:1:0:ih-1[r];[cr]crop=1:1:iw-1:ih-1[k];[r][k]hstack[rx];[wm][rx]vstack[out]"
	elif [ "$1" -gt "$w" ]; then
		fc="[0:v]format=rgb24,split=2[m][e];[e]crop=1:ih:iw-1:0[c];[m][c]hstack[out]"
	else
		fc="[0:v]format=rgb24,split=2[m][e];[e]crop=iw:1:0:ih-1[r];[m][r]vstack[out]"
	fi
	ffmpeg -v quiet -i "$image" -filter_complex "$fc" -map "[out]" -pix_fmt yuv420p -compression_algo raw "$out_file"
}

fmt_tiffy_extract_pixels() {
	local raw_file="$1" w="$2" h="$3" out_file="$4" blob tmp
	set -- $(_tiffy_geom "$w" "$h")
	blob=$(( $1 * $2 / 2 * 3 ))
	tmp="${raw_file}.tail"
	tail -c +9 "$raw_file" > "$tmp"
	head -c "$blob" "$tmp" > "$out_file"
	rm -f "$tmp"
}

fmt_tiffy_insert_pixels() {
	local raw_file="$1" pixels_file="$2" w="$3" h="$4" blob ifd tmp
	set -- $(_tiffy_geom "$w" "$h")
	blob=$(( $1 * $2 / 2 * 3 ))
	ifd="${raw_file}.ifd"
	tmp="${raw_file}.tmp"
	tail -c +"$(( 9 + blob ))" "$raw_file" > "$ifd"
	{ head -c 8 "$raw_file"; cat "$pixels_file"; cat "$ifd"; } > "$tmp"
	rm -f "$ifd"
	mv -f "$tmp" "$raw_file"
}

fmt_tiffy_to_png() {
	local raw_file="$1" w="$2" h="$3" out_file="$4"
	if [ $(( w % 2 )) -ne 0 ] || [ $(( h % 2 )) -ne 0 ]; then
		# crop the padded row/column off restoring the original size
		ffmpeg -v quiet -i "$raw_file" -vf "format=rgb24,crop=$w:$h" -y "$out_file"
	else
		ffmpeg -v quiet -i "$raw_file" -y "$out_file"
	fi
}

fmt_tiffy_info() {
	echo "TIFF"
	echo "ycbcr"
	echo "yuv420p"
	echo "8-bit"
	echo "lossy round-trip"
}
