# Planar RGB uncompressed TIFF format plugin for refract.sh

fmt_tifpl_ext() {
	echo "tif"
}

fmt_tifpl_pixel_bytes() {
	local w="$1" h="$2"
	echo $(( w * h * 3 ))
}

fmt_tifpl_to_raw() {
	local image="$1" out_file="$2" w="$3" h="$4"
	local tmp="${out_file}.ffmpeg.tif"

	ffmpeg -v quiet -i "$image" -pix_fmt rgb24 -compression_algo raw "$tmp"
	tiffcp -p separate -s -r "$h" "$tmp" "$out_file"

	rm -f "$tmp"
}

fmt_tifpl_extract_pixels() {
	local raw_file="$1" w="$2" h="$3" out_file="$4" tmp
	tmp="${raw_file}.tail"
	tail -c +9 "$raw_file" > "$tmp"
	head -c $(( w * h * 3 )) "$tmp" > "$out_file"
	rm -f "$tmp"
}

fmt_tifpl_insert_pixels() {
	local raw_file="$1" pixels_file="$2" w="$3" h="$4" n ifd tmp
	n=$(( w * h * 3 ))
	ifd="${raw_file}.ifd"
	tmp="${raw_file}.tmp"
	tail -c +"$(( 9 + n ))" "$raw_file" > "$ifd"
	{ head -c 8 "$raw_file"; cat "$pixels_file"; cat "$ifd"; } > "$tmp"
	rm -f "$ifd"
	mv -f "$tmp" "$raw_file"
}

fmt_tifpl_to_png() {
	local raw_file="$1" w="$2" h="$3" out_file="$4"
	local tmp="${raw_file}.contig.tif"
	tiffcp -p contig "$raw_file" "$tmp"
	ffmpeg -v quiet -i "$tmp" -y "$out_file"
	rm -f "$tmp"
}

fmt_tifpl_info() {
	echo "TIFF"
	echo "planar"
	echo "uncompressed"
	echo "8-bit"
	echo "rgb"
}
