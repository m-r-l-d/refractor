# 32-bit BI_RGB uncompressed BMP format plugin for refract.sh

fmt_bmp32_ext() {
	echo "bmp"
}

fmt_bmp32_pixel_bytes() {
	local w="$1" h="$2"
	echo $(( w * h * 4 ))
}

fmt_bmp32_to_raw() {
	local image="$1" out_file="$2" w="$3" h="$4"
	ffmpeg -v quiet -i "$image" -pix_fmt bgra "$out_file"
}

_bmp32_header_size() {
	echo 54
}

fmt_bmp32_extract_pixels() {
	local raw_file="$1" w="$2" h="$3" out_file="$4" off
	off=$(_bmp32_header_size)
	tail -c +"$((off + 1))" "$raw_file" > "$out_file"
}

fmt_bmp32_insert_pixels() {
	local raw_file="$1" pixels_file="$2" w="$3" h="$4" off
	off=$(_bmp32_header_size)
	{ head -c "$off" "$raw_file"; cat "$pixels_file"; } > "${raw_file}.tmp"
	mv -f "${raw_file}.tmp" "$raw_file"
}

fmt_bmp32_to_png() {
	local raw_file="$1" out_file="$4"
	ffmpeg -v quiet -i "$raw_file" -y "$out_file"
}

fmt_bmp32_info() {
	echo "BMP"
	echo "bi_rgb"
	echo "uncompressed"
	echo "32-bit"
	echo "BGRA"
	echo "bottom-up"
}
