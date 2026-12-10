--[[
Copyright: Ajatt-Tools and contributors; https://github.com/Ajatt-Tools
License: GNU GPL, version 3 or later; http://www.gnu.org/licenses/gpl.html

ffmpeg encoder backend tests.
]]

local h = require("helpers")
local eutils = require("encoder.utils")
local this = {}
local mp = require("mp")
local exec = require("encoder.executables")
local fixtures = require("tests.fixtures")
local ffmpeg_encoder = require("encoder.ffmpeg")

local VIDEO_OUTPUT_ARGS = { "-sn", "-dn", "-map_metadata", "-1", "-map_chapters", "-1" }
local AUDIO_ENCODE_ARGS = { "-c:a", "libopus", "-b:a", "32k", "-application", "voip", "-compression_level", "10" }

local function expected_input(source_path)
    --- Return the ffmpeg input prefix shared by all expected arg lists.
    return { exec.ffmpeg, "-hide_banner", "-nostdin", "-y", "-ss", "1.000", "-to", "2.000", "-i", source_path }
end

local function video_encode_args(video_fps)
    --- Return the video re-encode args; a fixed fps is folded into the -vf chain.
    local vf = "scale=-2:480"
    if not h.is_empty(video_fps) then
        vf = string.format("%s,fps=%s", vf, video_fps)
    end
    return { "-c:v", "libx264", "-b:v", "1M", "-crf", "23", "-preset", "faster", "-vf", vf .. ",format=yuv420p" }
end

local function test_copy_mode(source_path, video_map, audio_map)
    local copy_backend = ffmpeg_encoder.new(fixtures.make_config({ copy_streams = true }), fixtures.make_timings())

    -- Video, stream copy, unmuted.
    h.assert_equals(
        copy_backend.mkargs_video("/tmp/out.mkv"),
        fixtures.concat(
            expected_input(source_path),
            { "-map", video_map, "-c:v", "copy", "-map", audio_map, "-c:a", "copy", "-avoid_negative_ts", "make_zero" },
            VIDEO_OUTPUT_ARGS,
            { "/tmp/out.mkv" }
        )
    )

    -- Video, stream copy, muted.
    h.assert_equals(
        fixtures.with_properties(h.partial(copy_backend.mkargs_video, "/tmp/out.mkv"), { mute = "yes" }),
        fixtures.concat(
            expected_input(source_path),
            { "-map", video_map, "-c:v", "copy", "-an", "-avoid_negative_ts", "make_zero" },
            VIDEO_OUTPUT_ARGS,
            { "/tmp/out.mkv" }
        )
    )

    -- Audio, stream copy.
    h.assert_equals(
        copy_backend.mkargs_audio("/tmp/out.m4a"),
        fixtures.concat(expected_input(source_path), {
            "-map",
            audio_map,
            "-vn",
            "-sn",
            "-dn",
            "-c:a",
            "copy",
            "-avoid_negative_ts",
            "make_zero",
            "-map_metadata",
            "-1",
            "-map_chapters",
            "-1",
        }, { "/tmp/out.m4a" })
    )
end

local function test_reencode_mode(source_path, video_map, audio_map)
    local reencode_backend = ffmpeg_encoder.new(fixtures.make_config({ copy_streams = false }), fixtures.make_timings())

    -- Video, re-encode, unmuted.
    h.assert_equals(
        reencode_backend.mkargs_video("/tmp/out.mp4"),
        fixtures.concat(
            expected_input(source_path),
            { "-map", video_map, "-map", audio_map },
            AUDIO_ENCODE_ARGS,
            video_encode_args(nil),
            VIDEO_OUTPUT_ARGS,
            { "/tmp/out.mp4" }
        )
    )

    -- Video, re-encode, muted.
    h.assert_equals(
        fixtures.with_properties(h.partial(reencode_backend.mkargs_video, "/tmp/out.mp4"), { mute = "yes" }),
        fixtures.concat(
            expected_input(source_path),
            { "-map", video_map, "-an" },
            video_encode_args(nil),
            VIDEO_OUTPUT_ARGS,
            { "/tmp/out.mp4" }
        )
    )

    -- Video, re-encode, fixed FPS.
    local fixed_fps_backend =
        ffmpeg_encoder.new(fixtures.make_config({ copy_streams = false, video_fps = 60 }), fixtures.make_timings())
    h.assert_equals(
        fixed_fps_backend.mkargs_video("/tmp/out.mp4"),
        fixtures.concat(
            expected_input(source_path),
            { "-map", video_map, "-map", audio_map },
            AUDIO_ENCODE_ARGS,
            video_encode_args(60),
            VIDEO_OUTPUT_ARGS,
            { "/tmp/out.mp4" }
        )
    )

    -- Audio, re-encode.
    h.assert_equals(
        reencode_backend.mkargs_audio("/tmp/out.opus"),
        fixtures.concat(
            expected_input(source_path),
            { "-map", audio_map, "-vn", "-sn", "-dn", "-map_metadata", "-1", "-map_chapters", "-1" },
            AUDIO_ENCODE_ARGS,
            { "/tmp/out.opus" }
        )
    )
end

local function test_mk_out_paths()
    --- Test output path construction in re-encode and stream copy modes.
    local reencode_backend = ffmpeg_encoder.new(fixtures.make_config({ copy_streams = false }), fixtures.make_timings())
    h.assert_equals(reencode_backend.mk_out_path_video("clip"), "/tmp/clip.mp4")
    h.assert_equals(reencode_backend.mk_out_path_audio("clip"), "/tmp/clip.opus")

    -- Copy mode keeps the current source video container.
    local copy_backend = ffmpeg_encoder.new(fixtures.make_config({ copy_streams = true }), fixtures.make_timings())
    h.assert_equals(
        copy_backend.mk_out_path_video("clip"),
        "/tmp/clip" .. eutils.source_extension(mp.get_property("path"), "mkv")
    )

    -- Copy mode derives the audio extension from the selected track's codec.
    h.assert_equals(
        copy_backend.mk_out_path_audio("clip"),
        "/tmp/clip" .. eutils.audio_codec_to_extension(mp.get_property_native("current-tracks/audio/codec"))
    )
end

function this.run_tests()
    --- Run tests for the ffmpeg encoder backend.
    local source_path = mp.get_property("path")
    local video_map = eutils.ffmpeg_stream_map("video", "0:v:0")
    local audio_map = eutils.ffmpeg_stream_map("audio", "0:a:0?")

    test_mk_out_paths()
    -- Stream copy mode
    test_copy_mode(source_path, video_map, audio_map)
    -- Re-encode mode
    test_reencode_mode(source_path, video_map, audio_map)
end

return this
