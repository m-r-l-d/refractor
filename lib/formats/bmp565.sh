# 16-bit rgb565le BI_BITFIELDS uncompressed BMP format plugin for refract.sh

fmt_bmp565_ext() {
	echo "bmp"
}

fmt_bmp565_pixel_bytes() {
	local w="$1" h="$2" stride
	stride=$(( (w * 2 + 3) / 4 * 4 ))
	echo $(( h * stride ))
}

fmt_bmp565_to_raw() {
	local image="$1" out_file="$2" w="$3" h="$4"
	ffmpeg -v quiet -i "$image" -pix_fmt rgb565le "$out_file"
}

_bmp565_header_size() {
	echo 66
}

fmt_bmp565_extract_pixels() {
	local raw_file="$1" w="$2" h="$3" out_file="$4" off
	off=$(_bmp565_header_size)
	tail -c +"$((off + 1))" "$raw_file" > "$out_file"
}

fmt_bmp565_insert_pixels() {
	local raw_file="$1" pixels_file="$2" w="$3" h="$4" off
	off=$(_bmp565_header_size)
	{ head -c "$off" "$raw_file"; cat "$pixels_file"; } > "${raw_file}.tmp"
	mv -f "${raw_file}.tmp" "$raw_file"
}

fmt_bmp565_to_png() {
	local raw_file="$1" out_file="$4"
	ffmpeg -v quiet -i "$raw_file" -y "$out_file"
}

fmt_bmp565_info() {
	echo "BMP"
	echo "bi_bitfields"
	echo "uncompressed"
	echo "16-bit"
	echo "rgb565le"
	echo "bottom-up"
	echo "stride 4-byte padded"
}
