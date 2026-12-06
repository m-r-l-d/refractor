# 24-bit 3-plane RAW uncompressed PCX format plugin for refract.sh

fmt_pcx_ext() {
	echo "pcx"
}

fmt_pcx_pixel_bytes() {
	local w="$1" h="$2" 
	echo $(( w * h * 3 ))
}

_pcx_byte() {
	local esc
	printf -v esc '\\%03o' "$1"
	printf '%b' "$esc"
}

fmt_pcx_to_raw() {
	local image="$1" out_file="$2" w="$3" h="$4"

	# 128-byte header for a 24-bit 3-plane RAW (uncompressed) PCX:
	{
		_pcx_byte 10   # [0]  manufacturer
		_pcx_byte 5    # [1]  version
		_pcx_byte 0    # [2]  encoding: 0 = raw - RLE is variable-length and
		               #      a corrupted run marker could desync decoding;
		               #      raw mode is mandatory
		_pcx_byte 8    # [3]  bits per pixel per plane
		# [4..7]   xmin, ymin, zero
		_pcx_byte 0; _pcx_byte 0; _pcx_byte 0; _pcx_byte 0
		# [8..9]   xmax = W-1, little-endian
		_pcx_byte $(( (w - 1) & 255 )); _pcx_byte $(( (w - 1) >> 8 ))
		# [10..11] ymax = H-1, little-endian
		_pcx_byte $(( (h - 1) & 255 )); _pcx_byte $(( (h - 1) >> 8 ))
		# [12..13] hres = 1, [14..15] vres = 1, little-endian
		_pcx_byte 1; _pcx_byte 0; _pcx_byte 1; _pcx_byte 0
		# [16..64] palette (49 bytes), all zero
		head -c 49 /dev/zero
		_pcx_byte 3    # [65] nplanes
		# [66..67] bytes per line = W, little-endian
		_pcx_byte $(( w & 255 )); _pcx_byte $(( w >> 8 ))
		# [68..127] rest of the header, zero (60 bytes)
		head -c 60 /dev/zero
	} > "$out_file"

	ffmpeg -v quiet -i "$image" \
		-filter_complex "[0:v]format=rgb24,split=3[s0][s1][s2];[s0]extractplanes=r[r];[s1]extractplanes=g[g];[s2]extractplanes=b[b];[r][g][b]hstack=inputs=3" \
		-f rawvideo -pix_fmt gray "${out_file}.data"
	cat "${out_file}.data" >> "$out_file"
	rm -f "${out_file}.data"
}

_pcx_header_size() {
	echo 128
}

fmt_pcx_extract_pixels() {
	local raw_file="$1" w="$2" h="$3" out_file="$4" off
	off=$(_pcx_header_size)
	tail -c +"$((off + 1))" "$raw_file" > "$out_file"
}

fmt_pcx_insert_pixels() {
	local raw_file="$1" pixels_file="$2" w="$3" h="$4" off
	off=$(_pcx_header_size)
	{ head -c "$off" "$raw_file"; cat "$pixels_file"; } > "${raw_file}.tmp"
	mv -f "${raw_file}.tmp" "$raw_file"
}

fmt_pcx_to_png() {
	local raw_file="$1" out_file="$4"
	ffmpeg -v quiet -i "$raw_file" -y "$out_file"
}

fmt_pcx_info() {
	echo "PCX"
	echo "raw"
	echo "uncompressed"
	echo "8-bit"
	echo "row-planar"
}
