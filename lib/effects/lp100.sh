# Butterworth low-pass filter at 100 Hz effect for refract.sh.

LOWPASS_FREQ="100"
LOWPASS_POLES="2"

effect_lp100() {
	local audio_file="$1" raw_fmt="$2" rate="$3" channels="$4" in_spec="$5" prefilter="${6-}"
	local tmp="${audio_file}.lp100.tmp"

	ffmpeg -v quiet \
		$in_spec -i "$audio_file" \
		-af "${prefilter:+$prefilter,}lowpass=f=${LOWPASS_FREQ}:poles=${LOWPASS_POLES}" \
		-f "$raw_fmt" "$tmp"
	mv -f "$tmp" "$audio_file"
}

effect_lp100_info() {
	echo "lowpass"
	echo "freq=${LOWPASS_FREQ}Hz"
	echo "poles=${LOWPASS_POLES}"
}
