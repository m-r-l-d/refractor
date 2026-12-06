# 32-bit float little-endian PCM audio encoding plugin for refract.sh

aud_f32le_pixels_to_audio() {
	local pixels_file="$1" out_file="$2" total

	cp "$pixels_file" "$out_file"
	total=$(wc -c < "$out_file")
	if (( total % 4 )); then
		head -c $(( 4 - total % 4 )) /dev/zero >> "$out_file"
	fi
}

aud_f32le_audio_to_pixels() {
	local audio_file="$1" bytes="$2" out_file="$3"

	head -c "$bytes" "$audio_file" > "$out_file"
}

aud_f32le_info() {
	echo "32-bit float LE PCM"
	echo "44100hz"
	echo "mono"
}
