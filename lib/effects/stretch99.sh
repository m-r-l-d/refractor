# Tempo stretch to 0.99x speed effect for refract.sh.

STRETCH99_TEMPO="0.99"

effect_stretch99() {
	local audio_file="$1" raw_fmt="$2" rate="$3" channels="$4" in_spec="$5" prefilter="${6-}"
	local tmp="${audio_file}.stretch99.tmp"

	ffmpeg -v quiet \
		$in_spec -i "$audio_file" \
		-af "${prefilter:+$prefilter,}atempo=${STRETCH99_TEMPO}" \
		-f "$raw_fmt" "$tmp"
	mv -f "$tmp" "$audio_file"
}

effect_stretch99_info() {
	echo "atempo"
	echo "tempo=${STRETCH99_TEMPO}"
}
