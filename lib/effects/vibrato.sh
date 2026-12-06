# 6 Hz pitch vibrato (80% depth) effect for refract.sh.

VIBRATO_FREQ="6"
VIBRATO_DEPTH="0.8"

effect_vibrato() {
	local audio_file="$1" raw_fmt="$2" rate="$3" channels="$4" in_spec="$5" prefilter="${6-}"
	local tmp="${audio_file}.vibrato.tmp"

	ffmpeg -v quiet \
		$in_spec -i "$audio_file" \
		-af "${prefilter:+$prefilter,}vibrato=f=${VIBRATO_FREQ}:d=${VIBRATO_DEPTH}" \
		-f "$raw_fmt" "$tmp"
	mv -f "$tmp" "$audio_file"
}

effect_vibrato_info() {
	echo "vibrato"
	echo "freq=${VIBRATO_FREQ}Hz"
	echo "depth=${VIBRATO_DEPTH}"
}
