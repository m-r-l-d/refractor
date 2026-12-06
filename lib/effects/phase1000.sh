# Two-pole all-pass phase filter at 1000 Hz effect for refract.sh.

PHASE1000_FREQ="1000"
PHASE1000_TYPE="q"
PHASE1000_WIDTH="2"

effect_phase1000() {
	local audio_file="$1" raw_fmt="$2" rate="$3" channels="$4" in_spec="$5" prefilter="${6-}"
	local tmp="${audio_file}.phase1000.tmp"

	ffmpeg -v quiet \
		$in_spec -i "$audio_file" \
		-af "${prefilter:+$prefilter,}allpass=f=${PHASE1000_FREQ}:t=${PHASE1000_TYPE}:w=${PHASE1000_WIDTH}" \
		-f "$raw_fmt" "$tmp"
	mv -f "$tmp" "$audio_file"
}

effect_phase1000_info() {
	echo "allpass"
	echo "freq=${PHASE1000_FREQ}Hz"
	echo "type=${PHASE1000_TYPE}"
	echo "width=${PHASE1000_WIDTH}"
}
