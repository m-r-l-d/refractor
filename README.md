# Refractor

![refractor preview](preview.gif)

Beam photos through a metaphorical prism and see what comes out the other side. 

`original image --> raw image --> audio --> audio effect --> raw image --> png`

This was written and tested on a mac. If you have something else, you're on your own.

## Dependencies and setup

- `bash` 3.2+
- `ffmpeg` and `ffprobe`
- `imagemagick 7`
- `libtiff`

```sh
brew install ffmpeg imagemagick libtiff
```

## Folder structure

```
refractor/
├── refract.sh              # main script
├── input/                  # input images
├── output/                 # output images
└── lib/                    # plugins live in here
```

I recommend also creating an `originals/` and a `finals/` directory in here, because it's an easy way to keep `input/` and `output/` clean. Only move the images you want to run the script on into `input/` when you're ready, then move all your keepers into `finals/`. 

## Run it!

```sh
git clone https://github.com/username/refractor.git
cd refractor

chmod +x refract.sh
```

Only run from the `refractor/` directory because i was too lazy to make it actually work from anywhere else.

1. Put one or more images in `input/` with any of the following extensions (case-sensitive, i think)
    - png
    - jpg
    - jpeg
    - bmp
    - tif
    - tiff
    - gif (not tested, good luck)
    - webp (not tested, good luck)
2. Run:

```sh
cd refractor

./refract.sh                      
```

It will loop over every image in `input/` and apply the same effect. 

| Flag | Meaning | Default |
|---|---|---|
| `-f, --format <fmt>` | container format the pixels are moshed through | `tifpl` |
| `-e, --effect <eff>` | audio-domain effect applied to the sample stream | `aecho` |
| `-a, --audio <enc>` | audio encoding the pixel bytes are interpreted as | `s16le` |
| `-h, --help` | usage plus a listing of all plugins | — |

Examples:

```sh
./refract.sh -f ppm -e hp1000 -a u8
./refract.sh -f bmp32 -e stretch99 -a s24le
./refract.sh -f bmp8p -e noop -a f32le
```

## Options

### Formats (`-f, --format`)

| Plugin | Description |
|---|---|
| `bmp` | 24-bit BI_RGB uncompressed BMP |
| `bmp32` | 32-bit BI_RGB uncompressed BMP |
| `bmp565` | 16-bit rgb565le BI_BITFIELDS uncompressed BMP |
| `bmp8` | Fixed-cube 8-bit palette pal8 BI_RGB uncompressed BMP |
| `bmp8p` | PLTE 8-bit pal8 BI_RGB uncompressed BMP |
| `bmptd` | Top-down 24-bit BI_RGB uncompressed BMP |
| `pcx` | 24-bit 3-plane RAW uncompressed PCX |
| `ppm` | P6, 24-bit RGB PPM |
| `sgi` | 8-bit RGB uncompressed SGI |
| `tga` | 24-bit truecolor uncompressed TGA |
| `tiff` | Contiguous RGB strips uncompressed TIFF |
| `tiffq` | Contiguous RGB uncompressed quadrant-tiled TIFF |
| `tiffy` | YCbCr 4:2:0 uncompressed TIFF |
| `tifpl` | Planar RGB uncompressed TIFF (default) |

### Effects (`-e, --effect`)

| Plugin | Description |
|---|---|
| `aecho` | Decaying echo (default) |
| `crush` | Bit-crusher to 5-bit resolution |
| `crush2` | Bit-crusher to 5-bit resolution with 2x make-up gain |
| `hp100` | Butterworth high-pass filter at 100 Hz |
| `hp1000` | Butterworth high-pass filter at 1000 Hz |
| `hp10000` | Butterworth high-pass filter at 10000 Hz |
| `lp100` | Butterworth low-pass filter at 100 Hz |
| `lp1000` | Butterworth low-pass filter at 1000 Hz |
| `lp10000` | Butterworth low-pass filter at 10000 Hz |
| `noop` | None |
| `phase100` | Two-pole all-pass phase filter at 100 Hz |
| `phase1000` | Two-pole all-pass phase filter at 1000 Hz |
| `stretch90` | Tempo stretch to 0.9x speed |
| `stretch99` | Tempo stretch to 0.99x speed |
| `tremolo` | 6 Hz amplitude tremolo (80% depth) |
| `vibrato` | 6 Hz pitch vibrato (80% depth) |

### Audio encodings (`-a, --audio`)

| Plugin | Description |
|---|---|
| `ac3` | AC-3 |
| `adts` | AAC-LC in raw ADTS |
| `alaw` | G.711 A-law |
| `f32be` | 32-bit float big-endian PCM |
| `f32le` | 32-bit float little-endian PCM |
| `mp2` | MPEG audio layer 2 |
| `mulaw` | G.711 Mu-law |
| `s16be` | Signed 16-bit big-endian PCM |
| `s16le` | Signed 16-bit little-endian PCM (default) |
| `s24be` | Signed 24-bit big-endian PCM |
| `s24le` | Signed 24-bit little-endian PCM |
| `s32be` | Signed 32-bit big-endian PCM |
| `s32le` | Signed 32-bit little-endian PCM |
| `u8` | Unsigned 8-bit PCM |

## Other stuff

When I was a baby college student in 2015 I got really excited about the datamoshing you could do in audacity, and had a lot of fun with that for a while. But it was so finicky - you would import the entirety of a raw image, and would have to be careful not to select any non-pixel data and apply an effect over it, which would land you a broken image and wasted time. I always wanted to build an image editor that would handle all the pixel extraction and audio effects for you. I know similar things have already been done before (see: sockbend, which i discovered while i was making this) since datamoshing in the audio domain has been around forever. but I wanted to make my own.

This repo is the proof-of-concept (an excuse to learn Bash for the first time, and to start learning about data formats and codecs) before I attempt to make a full GUI for this with more controls and options. It's very fun to play with even with not that many options. There are over 3000 combinations of arguments. You should try them all! 

If you want to mess around with adding more effects or data types, follow the format of the existing plugins. If you add them to the proper folder and all the necessary functions are in place, you don't have to make any changes to the main script. 
