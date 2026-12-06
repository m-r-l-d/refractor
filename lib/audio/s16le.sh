# Signed 16-bit little-endian PCM audio encoding plugin for refract.sh

aud_s16le_pixels_to_audio() {
	local pixels_file="$1" out_file="$2" total

	cp "$pixels_file" "$out_file"
	total=$(wc -c < "$out_file")
	if (( total % 2 )); then
		head -c 1 /dev/zero >> "$out_file"
	fi
}

aud_s16le_audio_to_pixels() {
	local audio_file="$1" bytes="$2" out_file="$3"
	head -c "$bytes" "$audio_file" > "$out_file"
}

aud_s16le_info() {
	echo "signed 16-bit LE PCM"
	echo "44100hz"
	echo "mono"
}
