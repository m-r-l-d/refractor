# Bit-crusher to 5-bit resolution effect for refract.sh.

CRUSH_BITS="5"

effect_crush() {
	local audio_file="$1" raw_fmt="$2" rate="$3" channels="$4" in_spec="$5" prefilter="${6-}"
	local tmp="${audio_file}.crush.tmp"

	ffmpeg -v quiet \
		$in_spec -i "$audio_file" \
		-af "${prefilter:+$prefilter,}acrusher=bits=${CRUSH_BITS}" \
		-f "$raw_fmt" "$tmp"
	mv -f "$tmp" "$audio_file"
}

effect_crush_info() {
	echo "acrusher"
	echo "bits=${CRUSH_BITS}"
}
