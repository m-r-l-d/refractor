# P6, 24-bit RGB PPM format plugin for refract.sh

fmt_ppm_ext() {
	echo "ppm"
}

fmt_ppm_pixel_bytes() {
	local w="$1" h="$2"
	echo $(( w * h * 3 ))
}

fmt_ppm_to_raw() {
	local image="$1" out_file="$2" w="$3" h="$4"

	printf 'P6\n%d %d\n255\n' "$w" "$h" > "$out_file"

	ffmpeg -v quiet -i "$image" -f rawvideo -pix_fmt rgb24 "${out_file}.pixels"
	cat "${out_file}.pixels" >> "$out_file"
	rm -f "${out_file}.pixels"
}

_ppm_header_size() {
	local w="$1" h="$2"
	echo $(( 3 + ${#w} + 1 + ${#h} + 1 + 4 ))
}

fmt_ppm_extract_pixels() {
	local raw_file="$1" w="$2" h="$3" out_file="$4" off
	off=$(_ppm_header_size "$w" "$h")
	tail -c +"$((off + 1))" "$raw_file" > "$out_file"
}

fmt_ppm_insert_pixels() {
	local raw_file="$1" pixels_file="$2" w="$3" h="$4" off
	off=$(_ppm_header_size "$w" "$h")
	{ head -c "$off" "$raw_file"; cat "$pixels_file"; } > "${raw_file}.tmp"
	mv -f "${raw_file}.tmp" "$raw_file"
}

fmt_ppm_to_png() {
	local raw_file="$1" out_file="$4"
	ffmpeg -v quiet -i "$raw_file" -y "$out_file"
}

fmt_ppm_info() {
	echo "PPM"
	echo "P6"
	echo "8-bit"
	echo "rgb"
}
