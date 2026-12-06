# Tempo stretch to 0.9x speed effect for refract.sh.

STRETCH90_TEMPO="0.9"

effect_stretch90() {
	local audio_file="$1" raw_fmt="$2" rate="$3" channels="$4" in_spec="$5" prefilter="${6-}"
	local tmp="${audio_file}.stretch90.tmp"

	ffmpeg -v quiet \
		$in_spec -i "$audio_file" \
		-af "${prefilter:+$prefilter,}atempo=${STRETCH90_TEMPO}" \
		-f "$raw_fmt" "$tmp"
	mv -f "$tmp" "$audio_file"
}

effect_stretch90_info() {
	echo "atempo"
	echo "tempo=${STRETCH90_TEMPO}"
}
