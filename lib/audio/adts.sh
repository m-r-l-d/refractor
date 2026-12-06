# AAC-LC in raw ADTS audio encoding plugin for refract.sh

aud_adts_pixels_to_audio() {
	local pixels_file="$1" out_file="$2" pcm total

	pcm="${out_file}.pcm.tmp"
	cp "$pixels_file" "$pcm"
	total=$(wc -c < "$pcm")
	if (( total % 2 )); then
		head -c 1 /dev/zero >> "$pcm"
	fi

	ffmpeg -v quiet -f s16le -ar 44100 -ac 1 -i "$pcm" -f adts "$out_file"
	rm -f "$pcm"
}

aud_adts_audio_to_pixels() {
	local audio_file="$1" bytes="$2" out_file="$3" pcm

	pcm="${out_file}.pcm.tmp"
	ffmpeg -v quiet -f aac -i "$audio_file" -af "atrim=start_sample=1024" -f s16le "$pcm"
	head -c "$bytes" "$pcm" > "$out_file"
	rm -f "$pcm"
}

aud_adts_ff_in() {
	echo "-f aac"
}

aud_adts_ff_prefilter() {
	echo "atrim=start_sample=1024"
}

aud_adts_info() {
	echo "AAC-LC raw ADTS"
	echo "44100hz"
	echo "mono"
}
