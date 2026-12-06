# Butterworth high-pass filter at 10000 Hz effect for refract.sh.

HIGHPASS_FREQ="10000"
HIGHPASS_POLES="2"

effect_hp10000() {
	local audio_file="$1" raw_fmt="$2" rate="$3" channels="$4" in_spec="$5" prefilter="${6-}"
	local tmp="${audio_file}.hp10000.tmp"

	ffmpeg -v quiet \
		$in_spec -i "$audio_file" \
		-af "${prefilter:+$prefilter,}highpass=f=${HIGHPASS_FREQ}:poles=${HIGHPASS_POLES}" \
		-f "$raw_fmt" "$tmp"
	mv -f "$tmp" "$audio_file"
}

effect_hp10000_info() {
	echo "highpass"
	echo "freq=${HIGHPASS_FREQ}Hz"
	echo "poles=${HIGHPASS_POLES}"
}
