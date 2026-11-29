// Package assets embeds the mock camera media made by tools/make-assets.sh.
package assets

import (
	"embed"
	"fmt"
	"io/fs"
	"sort"
)

//go:embed media
var media embed.FS

// Frames are the MJPEG loop frames (640x360, 10 fps).
var Frames [][]byte

// FrameFPS is the native rate of Frames.
const FrameFPS = 10

// Clip is the sample event clip (MP4).
var Clip []byte

// ClipDurationS is the length of Clip.
const ClipDurationS = 10

// Live holds the H.264 Annex B loops per quality.
var Live = map[string][]byte{}

// LiveFPS is the frame rate of each Live loop.
var LiveFPS = map[string]int{"low": 8, "medium": 12, "high": 15}

// LiveKbps is the target bit rate of each Live loop (contract section 7.6).
var LiveKbps = map[string]int{"low": 300, "medium": 600, "high": 1200}

func init() {
	names, err := fs.Glob(media, "media/frames/*.jpg")
	if err != nil || len(names) == 0 {
		panic("assets: no frames embedded; run tools/make-assets.sh")
	}
	sort.Strings(names)
	for _, n := range names {
		Frames = append(Frames, must(media.ReadFile(n)))
	}
	Clip = must(media.ReadFile("media/clip.mp4"))
	for q := range LiveFPS {
		Live[q] = must(media.ReadFile(fmt.Sprintf("media/live_%s.h264", q)))
	}
}

func must(b []byte, err error) []byte {
	if err != nil {
		panic(err)
	}
	return b
}
