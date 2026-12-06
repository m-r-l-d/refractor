# 24-bit truecolor uncompressed TGA format plugin for refract.sh

fmt_tga_ext() {
	echo "tga"
}

fmt_tga_pixel_bytes() {
	local w="$1" h="$2"
	echo $(( w * h * 3 ))
}

_tga_byte() {
	local esc
	printf -v esc '\\%03o' "$1"
	printf '%b' "$esc"
}

fmt_tga_to_raw() {
	local image="$1" out_file="$2" w="$3" h="$4"

	# 18-byte header for a type-2 (uncompressed truecolor) TGA with
	# no ID chunk, no colormap, 24 bits per pixel:
	{
		_tga_byte 0    # [0]  ID length
		_tga_byte 0    # [1]  color map type
		_tga_byte 2    # [2]  image type: uncompressed truecolor
		# [3..7]   colormap spec (5 bytes), all zero
		_tga_byte 0; _tga_byte 0; _tga_byte 0; _tga_byte 0; _tga_byte 0
		# [8..11]  origin X/Y, zero
		_tga_byte 0; _tga_byte 0; _tga_byte 0; _tga_byte 0
		# [12..13] width, little-endian
		_tga_byte $(( w & 255 )); _tga_byte $(( w >> 8 ))
		# [14..15] height, little-endian
		_tga_byte $(( h & 255 )); _tga_byte $(( h >> 8 ))
		_tga_byte 24   # [16] bits per pixel
		# [17] image descriptor: bit 5 = origin at top-left, since rows
		# are written top-down (0 alpha bits otherwise)
		_tga_byte 32
	} > "$out_file"

	# Pixel data: bgr24 rawvideo appended after the header.
	ffmpeg -v quiet -i "$image" -f rawvideo -pix_fmt bgr24 "${out_file}.pixels"
	cat "${out_file}.pixels" >> "$out_file"
	rm -f "${out_file}.pixels"
}

_tga_header_size() {
	echo 18
}

fmt_tga_extract_pixels() {
	local raw_file="$1" w="$2" h="$3" out_file="$4" off
	off=$(_tga_header_size)
	tail -c +"$((off + 1))" "$raw_file" > "$out_file"
}

fmt_tga_insert_pixels() {
	local raw_file="$1" pixels_file="$2" w="$3" h="$4" off
	off=$(_tga_header_size)
	{ head -c "$off" "$raw_file"; cat "$pixels_file"; } > "${raw_file}.tmp"
	mv -f "${raw_file}.tmp" "$raw_file"
}

fmt_tga_to_png() {
	local raw_file="$1" out_file="$4"
	ffmpeg -v quiet -i "$raw_file" -y "$out_file"
}

fmt_tga_info() {
	echo "TGA"
	echo "uncompressed"
	echo "8-bit"
	echo "bgr"
	echo "top-left"
}
