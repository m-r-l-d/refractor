# Bit-crusher to 5-bit resolution with 2x make-up gain effect for refract.sh.

CRUSH2_BITS="5"
CRUSH2_LEVEL_OUT="2"

effect_crush2() {
	local audio_file="$1" raw_fmt="$2" rate="$3" channels="$4" in_spec="$5" prefilter="${6-}"
	local tmp="${audio_file}.crush2.tmp"

	ffmpeg -v quiet \
		$in_spec -i "$audio_file" \
		-af "${prefilter:+$prefilter,}acrusher=bits=${CRUSH2_BITS}:level_out=${CRUSH2_LEVEL_OUT}" \
		-f "$raw_fmt" "$tmp"
	mv -f "$tmp" "$audio_file"
}

effect_crush2_info() {
	echo "acrusher"
	echo "bits=${CRUSH2_BITS}"
	echo "level_out=${CRUSH2_LEVEL_OUT}"
}
