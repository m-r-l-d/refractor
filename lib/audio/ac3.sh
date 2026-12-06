# AC-3 audio encoding plugin for refract.sh

aud_ac3_pixels_to_audio() {
	local pixels_file="$1" out_file="$2" pcm total

	pcm="${out_file}.pcm.tmp"
	cp "$pixels_file" "$pcm"
	total=$(wc -c < "$pcm")
	if (( total % 2 )); then
		head -c 1 /dev/zero >> "$pcm"
	fi
	head -c 512 /dev/zero >> "$pcm"

	ffmpeg -v quiet -f s16le -ar 44100 -ac 1 -i "$pcm" -f ac3 "$out_file"
	rm -f "$pcm"
}

aud_ac3_audio_to_pixels() {
	local audio_file="$1" bytes="$2" out_file="$3" pcm

	pcm="${out_file}.pcm.tmp"
	ffmpeg -v quiet -f ac3 -i "$audio_file" -af "atrim=start_sample=256" -f s16le "$pcm"
	head -c "$bytes" "$pcm" > "$out_file"
	rm -f "$pcm"
}

aud_ac3_ff_in() {
	echo "-f ac3"
}

aud_ac3_ff_prefilter() {
	echo "atrim=start_sample=256"
}

aud_ac3_info() {
	echo "AC-3"
	echo "44100hz"
	echo "mono"
}
