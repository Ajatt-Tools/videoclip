--[[
Copyright: Ajatt-Tools and contributors; https://github.com/Ajatt-Tools
License: GNU GPL, version 3 or later; http://www.gnu.org/licenses/gpl.html

Encoder utilities tests.
]]

local h = require('helpers')
local eutils = require('encoder.utils')
local this = {}

function this.run_tests()
    --- Run unit tests for encoder utility functions.
    h.assert_equals(eutils.toms(1), "1.000")
    h.assert_equals(eutils.toms(1.23456), "1.235")

    h.assert_equals(eutils.strip_url_suffix("file.txt?x=1"), "file.txt")
    h.assert_equals(eutils.strip_url_suffix("file.txt#section"), "file.txt")
    h.assert_equals(eutils.strip_url_suffix("file.txt?x=1#section"), "file.txt")

    h.assert_equals(eutils.source_extension("file.txt?x=1", "mkv"), ".txt")
    h.assert_equals(eutils.source_extension("file.txt#section", "mkv"), ".txt")
    h.assert_equals(eutils.source_extension("file.txt?x=1#section", "mkv"), ".txt")
    h.assert_equals(eutils.source_extension("file", "mkv"), ".mkv")

    local audio_index = eutils.current_track_ff_index("audio")
    local video_index = eutils.current_track_ff_index("video")

    if not h.is_empty(audio_index) then
        h.assert_equals(eutils.ffmpeg_stream_map("audio", "0:a:0?"), "0:" .. audio_index)
    end
    if not h.is_empty(video_index) then
        h.assert_equals(eutils.ffmpeg_stream_map("video", "0:v:0"), "0:" .. video_index)
    end

    h.assert_equals(eutils.audio_codec_to_extension("aac"), ".m4a")
    h.assert_equals(eutils.audio_codec_to_extension("opus"), ".opus")
    h.assert_equals(eutils.audio_codec_to_extension("mp3"), ".mp3")
    h.assert_equals(eutils.audio_codec_to_extension("vorbis"), ".ogg")
    h.assert_equals(eutils.audio_codec_to_extension("ac3"), ".ac3")
    h.assert_equals(eutils.audio_codec_to_extension("eac3"), ".eac3")
    h.assert_equals(eutils.audio_codec_to_extension("flac"), ".flac")
    h.assert_equals(eutils.audio_codec_to_extension("unknown"), ".mka")

    h.assert_equals(eutils.result_to_str({ status = 0, stdout = "ok", stderr = "" }), "ok")
    h.assert_equals(eutils.result_to_str({ status = 0, stdout = "", stderr = "err" }), "err")
    h.assert_equals(eutils.result_to_str({ status = 1, stdout = "bad", stderr = "err" }), "")
end

return this
