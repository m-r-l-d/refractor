# Two-pole all-pass phase filter at 100 Hz effect for refract.sh.

PHASE100_FREQ="100"
PHASE100_TYPE="q"
PHASE100_WIDTH="2"

effect_phase100() {
	local audio_file="$1" raw_fmt="$2" rate="$3" channels="$4" in_spec="$5" prefilter="${6-}"
	local tmp="${audio_file}.phase100.tmp"

	ffmpeg -v quiet \
		$in_spec -i "$audio_file" \
		-af "${prefilter:+$prefilter,}allpass=f=${PHASE100_FREQ}:t=${PHASE100_TYPE}:w=${PHASE100_WIDTH}" \
		-f "$raw_fmt" "$tmp"
	mv -f "$tmp" "$audio_file"
}

effect_phase100_info() {
	echo "allpass"
	echo "freq=${PHASE100_FREQ}Hz"
	echo "type=${PHASE100_TYPE}"
	echo "width=${PHASE100_WIDTH}"
}
