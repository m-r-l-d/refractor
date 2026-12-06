# Contiguous RGB strips uncompressed TIFF format plugin for refract.sh

fmt_tiff_ext() {
	echo "tif"
}

fmt_tiff_pixel_bytes() {
	local w="$1" h="$2"
	echo $(( w * h * 3 ))
}

fmt_tiff_to_raw() {
	local image="$1" out_file="$2"
	ffmpeg -v quiet -i "$image" -pix_fmt rgb24 -compression_algo raw "$out_file"
}

fmt_tiff_extract_pixels() {
	local raw_file="$1" w="$2" h="$3" out_file="$4" tmp
	tmp="${raw_file}.tail"
	tail -c +9 "$raw_file" > "$tmp"
	head -c $(( w * h * 3 )) "$tmp" > "$out_file"
	rm -f "$tmp"
}

fmt_tiff_insert_pixels() {
	local raw_file="$1" pixels_file="$2" w="$3" h="$4" n ifd tmp
	n=$(( w * h * 3 ))
	ifd="${raw_file}.ifd"
	tmp="${raw_file}.tmp"
	tail -c +"$(( 9 + n ))" "$raw_file" > "$ifd"
	{ head -c 8 "$raw_file"; cat "$pixels_file"; cat "$ifd"; } > "$tmp"
	rm -f "$ifd"
	mv -f "$tmp" "$raw_file"
}

fmt_tiff_to_png() {
	local raw_file="$1" out_file="$4"
	ffmpeg -v quiet -i "$raw_file" -y "$out_file"
}

fmt_tiff_info() {
	echo "TIFF"
	echo "strip"
	echo "uncompressed"
	echo "8-bit"
	echo "rgb"
}
