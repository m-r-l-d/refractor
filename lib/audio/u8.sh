# Unsigned 8-bit PCM audio encoding plugin for refract.sh

aud_u8_pixels_to_audio() {
	local pixels_file="$1" out_file="$2"
	cp "$pixels_file" "$out_file"
}

aud_u8_audio_to_pixels() {
	local audio_file="$1" bytes="$2" out_file="$3"
	head -c "$bytes" "$audio_file" > "$out_file"
}

aud_u8_info() {
	echo "unsigned 8-bit PCM"
	echo "44100hz"
	echo "mono"
}
