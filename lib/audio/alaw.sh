# G.711 A-law audio encoding plugin for refract.sh

aud_alaw_pixels_to_audio() {
	local pixels_file="$1" out_file="$2"
	cp "$pixels_file" "$out_file"
}

aud_alaw_audio_to_pixels() {
	local audio_file="$1" bytes="$2" out_file="$3"
	head -c "$bytes" "$audio_file" > "$out_file"
}

aud_alaw_info() {
	echo "G.711 a-law"
	echo "44100hz"
	echo "mono"
}
