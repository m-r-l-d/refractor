# 8-bit RGB uncompressed SGI format plugin for refract.sh

fmt_sgi_ext() {
	echo "sgi"
}

fmt_sgi_pixel_bytes() {
	local w="$1" h="$2"
	echo $(( w * h * 3 ))
}

_sgi_byte() {
	local esc
	printf -v esc '\\%03o' "$1"
	printf '%b' "$esc"
}

fmt_sgi_to_raw() {
	local image="$1" out_file="$2" w="$3" h="$4" ch

	# 512-byte header for an uncompressed 8-bit 3-component SGI RGB file:
	{
		# [0..1] magic number 474 (0x01DA), big-endian
		_sgi_byte 1; _sgi_byte 218
		_sgi_byte 0    # [2]  rle flag: 0 = raw
		_sgi_byte 1    # [3]  bytes per channel
		# [4..5] dimension (number of color planes), big-endian
		_sgi_byte 0; _sgi_byte 3
		# [6..7] width, big-endian
		_sgi_byte $(( w >> 8 )); _sgi_byte $(( w & 255 ))
		# [8..9] height, big-endian
		_sgi_byte $(( h >> 8 )); _sgi_byte $(( h & 255 ))
		# [10..11] number of components, big-endian
		_sgi_byte 0; _sgi_byte 3
		# [12..511] rest of the header (min/max etc.), zero (500 bytes)
		head -c 500 /dev/zero
	} > "$out_file"

	for ch in r g b; do
		ffmpeg -v quiet -i "$image" -vf "format=rgb24,vflip,extractplanes=$ch" \
			-f rawvideo -pix_fmt gray "${out_file}.${ch}"
	done
	cat "${out_file}.r" "${out_file}.g" "${out_file}.b" >> "$out_file"
	rm -f "${out_file}.r" "${out_file}.g" "${out_file}.b"
}

_sgi_header_size() {
	echo 512
}

fmt_sgi_extract_pixels() {
	local raw_file="$1" w="$2" h="$3" out_file="$4" off
	off=$(_sgi_header_size)
	tail -c +"$((off + 1))" "$raw_file" > "$out_file"
}

fmt_sgi_insert_pixels() {
	local raw_file="$1" pixels_file="$2" w="$3" h="$4" off
	off=$(_sgi_header_size)
	{ head -c "$off" "$raw_file"; cat "$pixels_file"; } > "${raw_file}.tmp"
	mv -f "${raw_file}.tmp" "$raw_file"
}

fmt_sgi_to_png() {
	local raw_file="$1" out_file="$4"
	ffmpeg -v quiet -i "$raw_file" -y "$out_file"
}

fmt_sgi_info() {
	echo "SGI"
	echo "planar"
	echo "uncompressed"
	echo "8-bit"
	echo "bottom-up"
}
