# PLTE 8-bit pal8 BI_RGB uncompressed BMP format plugin for refract.sh

fmt_bmp8p_ext() {
	echo "bmp"
}

fmt_bmp8p_pixel_bytes() {
	local w="$1" h="$2" stride
	stride=$(( (w + 3) / 4 * 4 ))
	echo $(( h * stride ))
}

fmt_bmp8p_to_raw() {
	local image="$1" out_file="$2" w="$3" h="$4" img_type pal_tmp
	img_type=$(magick identify -format '%[type]' "$image" | sed -n 1p)
	if [ "$img_type" = "Palette" ]; then
		ffmpeg -v quiet -i "$image" -pix_fmt pal8 "$out_file"
	else
		pal_tmp="${out_file}.pal.png"
		magick "$image" -type Palette "$pal_tmp"
		ffmpeg -v quiet -i "$pal_tmp" -pix_fmt pal8 "$out_file"
		rm -f "$pal_tmp"
	fi
}

_bmp8p_blob_offset() {
	echo 1078
}

fmt_bmp8p_extract_pixels() {
	local raw_file="$1" w="$2" h="$3" out_file="$4" off
	off=$(_bmp8p_blob_offset)
	tail -c +"$((off + 1))" "$raw_file" > "$out_file"
}

fmt_bmp8p_insert_pixels() {
	local raw_file="$1" pixels_file="$2" w="$3" h="$4" off
	off=$(_bmp8p_blob_offset)
	{ head -c "$off" "$raw_file"; cat "$pixels_file"; } > "${raw_file}.tmp"
	mv -f "${raw_file}.tmp" "$raw_file"
}

fmt_bmp8p_to_png() {
	local raw_file="$1" out_file="$4"
	ffmpeg -v quiet -i "$raw_file" -y "$out_file"
}

fmt_bmp8p_info() {
	echo "BMP"
	echo "bi_rgb"
	echo "uncompressed"
	echo "pal8"
	echo "image palette"
	echo "bottom-up"
	echo "stride 4-byte padded"
}
