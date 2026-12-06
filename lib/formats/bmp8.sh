# Fixed-cube 8-bit palette pal8 BI_RGB uncompressed BMP format plugin for refract.sh

fmt_bmp8_ext() {
	echo "bmp"
}

fmt_bmp8_pixel_bytes() {
	local w="$1" h="$2" stride
	stride=$(( (w + 3) / 4 * 4 ))
	echo $(( h * stride ))
}

fmt_bmp8_to_raw() {
	local image="$1" out_file="$2" w="$3" h="$4"
	ffmpeg -v quiet -i "$image" -vf format=rgb24 -pix_fmt pal8 "$out_file"
}

_bmp8_blob_offset() {
	echo 1078
}

fmt_bmp8_extract_pixels() {
	local raw_file="$1" w="$2" h="$3" out_file="$4" off
	off=$(_bmp8_blob_offset)
	tail -c +"$((off + 1))" "$raw_file" > "$out_file"
}

fmt_bmp8_insert_pixels() {
	local raw_file="$1" pixels_file="$2" w="$3" h="$4" off
	off=$(_bmp8_blob_offset)
	{ head -c "$off" "$raw_file"; cat "$pixels_file"; } > "${raw_file}.tmp"
	mv -f "${raw_file}.tmp" "$raw_file"
}

fmt_bmp8_to_png() {
	local raw_file="$1" out_file="$4"
	ffmpeg -v quiet -i "$raw_file" -y "$out_file"
}

fmt_bmp8_info() {
	echo "BMP"
	echo "bi_rgb"
	echo "uncompressed"
	echo "pal8"
	echo "fixed 256-color cube"
	echo "bottom-up"
	echo "stride 4-byte padded"
}
