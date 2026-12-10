--[[
Copyright: Ajatt-Tools and contributors; https://github.com/Ajatt-Tools
License: GNU GPL, version 3 or later; http://www.gnu.org/licenses/gpl.html

Encoder utilities tests.
]]

local h = require("helpers")
local eutils = require("encoder.utils")
local this = {}

local function test_expand_filename_template()
    --- Run tests for filename template expansion and backend routing.
    local fixed_date = { year = 2024, month = 3, day = 5, hour = 14, min = 7, sec = 9 }
    local timings = { ["start"] = 1.5, ["end"] = 4.25 }

    h.assert_equals(
        eutils.expand_filename_template("%n_%s-%e", "video", "video", timings, fixed_date),
        "video_00m01s500ms-00m04s250ms"
    )
    h.assert_equals(eutils.expand_filename_template("%d", "video", "video", timings, fixed_date), "00m02s750ms")
    h.assert_equals(
        eutils.expand_filename_template("%Y-%M-%D_%H-%I-%P-%N-%S", "v", "t", timings, fixed_date),
        "2024-03-05_14-02-pm-07-09"
    )
    h.assert_equals(
        eutils.expand_filename_template("clip_%t", "file", "My Title", timings, fixed_date),
        "clip_My Title"
    )
    h.assert_equals(
        eutils.expand_filename_template("%n_%t", "50% off", "100% Complete", timings, fixed_date),
        "50% off_100% Complete"
    )
    h.assert_equals(eutils.expand_filename_template("%n", "100%d clip", "title", timings, fixed_date), "100%d clip")
    h.assert_equals(eutils.expand_filename_template("%t", "file", "100%d title", timings, fixed_date), "100%d title")
    h.assert_equals(eutils.expand_filename_template("%x_%%", "file", "title", timings, fixed_date), "%x_%%")
end

local function test_clip_result_failed()
    h.assert_equals(eutils.clip_result_failed(nil), true)
    h.assert_equals(eutils.clip_result_failed({ status = 1, stdout = "", stderr = "error" }), true)
    h.assert_equals(eutils.clip_result_failed({ status = 0, stdout = "could not open file", stderr = "" }), true)
    h.assert_equals(eutils.clip_result_failed({ status = 0, stdout = "", stderr = "" }), false)
end

function this.run_tests()
    test_expand_filename_template()
    test_clip_result_failed()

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
