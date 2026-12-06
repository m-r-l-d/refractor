# Decaying echo effect for refract.sh.

AECHO_IN_GAIN="0.5"
AECHO_OUT_GAIN="0.25"
AECHO_DELAYS="80|160|240|320"
AECHO_DECAYS="0.45|0.4|0.35|0.3"

effect_aecho() {
	local audio_file="$1" raw_fmt="$2" rate="$3" channels="$4" in_spec="$5" prefilter="${6-}"
	local tmp="${audio_file}.aecho.tmp"

	ffmpeg -v quiet \
		$in_spec -i "$audio_file" \
		-af "${prefilter:+$prefilter,}aecho=in_gain=${AECHO_IN_GAIN}:out_gain=${AECHO_OUT_GAIN}:delays=${AECHO_DELAYS}:decays=${AECHO_DECAYS}" \
		-f "$raw_fmt" "$tmp"
	mv -f "$tmp" "$audio_file"
}

effect_aecho_info() {
	echo "aecho"
	echo "in_gain=${AECHO_IN_GAIN}"
	echo "out_gain=${AECHO_OUT_GAIN}"
	echo "delays=${AECHO_DELAYS}"
	echo "decays=${AECHO_DECAYS}"
}
