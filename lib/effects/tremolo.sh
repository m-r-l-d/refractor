# 6 Hz amplitude tremolo (80% depth) effect for refract.sh.

TREMOLO_FREQ="6"
TREMOLO_DEPTH="0.8"

effect_tremolo() {
	local audio_file="$1" raw_fmt="$2" rate="$3" channels="$4" in_spec="$5" prefilter="${6-}"
	local tmp="${audio_file}.tremolo.tmp"

	ffmpeg -v quiet \
		$in_spec -i "$audio_file" \
		-af "${prefilter:+$prefilter,}tremolo=f=${TREMOLO_FREQ}:d=${TREMOLO_DEPTH}" \
		-f "$raw_fmt" "$tmp"
	mv -f "$tmp" "$audio_file"
}

effect_tremolo_info() {
	echo "tremolo"
	echo "freq=${TREMOLO_FREQ}Hz"
	echo "depth=${TREMOLO_DEPTH}"
}
