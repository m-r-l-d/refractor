# Top-down 24-bit BI_RGB uncompressed BMP format plugin for refract.sh

fmt_bmptd_ext() {
	echo "bmp"
}

fmt_bmptd_pixel_bytes() {
	local w="$1" h="$2" stride
	stride=$(( (w * 3 + 3) / 4 * 4 ))
	echo $(( h * stride ))
}

_bmptd_byte() {
	local esc
	printf -v esc '\\%03o' "$1"
	printf '%b' "$esc"
}

fmt_bmptd_to_raw() {
	local image="$1" out_file="$2" w="$3" h="$4"
	local off stride tmp blob i
	off=$(_bmptd_header_size)
	stride=$(( (w * 3 + 3) / 4 * 4 ))

	tmp="${out_file}.tmp.bmp"
	ffmpeg -v quiet -i "$image" -pix_fmt rgb24 "$tmp"

	blob="${out_file}.blob"
	tail -c +"$((off + 1))" "$tmp" > "$blob"

	{
		head -c 22 "$tmp"
		_bmptd_byte $(( (-h) & 255 ))
		_bmptd_byte $(( (-h >> 8) & 255 ))
		_bmptd_byte $(( (-h >> 16) & 255 ))
		_bmptd_byte $(( (-h >> 24) & 255 ))
		dd if="$tmp" bs=1 skip=26 count=$(( off - 26 )) 2>/dev/null
		for (( i = h - 1; i >= 0; i-- )); do
			head -c "$(( (i + 1) * stride ))" "$blob" | tail -c "$stride"
		done
	} > "$out_file"

	rm -f "$tmp" "$blob"
}

_bmptd_header_size() {
	echo 54
}

fmt_bmptd_extract_pixels() {
	local raw_file="$1" w="$2" h="$3" out_file="$4" off
	off=$(_bmptd_header_size)
	tail -c +"$((off + 1))" "$raw_file" > "$out_file"
}

fmt_bmptd_insert_pixels() {
	local raw_file="$1" pixels_file="$2" w="$3" h="$4" off
	off=$(_bmptd_header_size)
	{ head -c "$off" "$raw_file"; cat "$pixels_file"; } > "${raw_file}.tmp"
	mv -f "${raw_file}.tmp" "$raw_file"
}

fmt_bmptd_to_png() {
	local raw_file="$1" out_file="$4"
	ffmpeg -v quiet -i "$raw_file" -y "$out_file"
}

fmt_bmptd_info() {
	echo "BMP"
	echo "bi_rgb"
	echo "uncompressed"
	echo "8-bit"
	echo "BGR"
	echo "top-down"
	echo "stride 4-byte padded"
}
