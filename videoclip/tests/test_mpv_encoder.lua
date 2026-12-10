--[[
Copyright: Ajatt-Tools and contributors; https://github.com/Ajatt-Tools
License: GNU GPL, version 3 or later; http://www.gnu.org/licenses/gpl.html

mpv encoder backend tests.
]]

local h = require("helpers")
local this = {}
local mp = require("mp")
local fixtures = require("tests.fixtures")
local mpv_encoder = require("encoder.mpv")

--- Test video argument generation with exact list equality.
local function test_mkargs_video(opts)
    opts = opts or {}
    local config = fixtures.make_config({
        hdr_to_sdr = opts.hdr_to_sdr or false,
        video_fps = opts.video_fps or "auto",
        audio_format = opts.audio_format or "opus",
    })
    local test_encoder = mpv_encoder.new(config, fixtures.make_timings())
    local source_path = mp.get_property("path")
    local mute = opts.mute or "no"
    local args, volume, sub_delay = fixtures.with_properties(
        function()
            return test_encoder.mkargs_video("/tmp/out.mp4"), mp.get_property("volume"), mp.get_property("sub-delay")
        end,
        fixtures.make_pinned_properties(mute, opts.aid)
    )
    h.assert_equals(
        args,
        fixtures.expected_video_args({
            hdr_to_sdr = opts.hdr_to_sdr or false,
            mute = mute,
            aid = opts.aid,
            volume = volume,
            sub_delay = sub_delay,
            video_fps = opts.video_fps or "auto",
            audio_format = opts.audio_format or "opus",
            source_path = source_path,
        })
    )
end

local function test_mkargs_audio(opts)
    --- Test audio argument generation with exact list equality.
    opts = opts or {}
    local out_path = opts.out_path or "/tmp/out.opus"
    local config = fixtures.make_config({ audio_format = opts.audio_format or "opus" })
    local test_encoder = mpv_encoder.new(config, fixtures.make_timings())
    local source_path = mp.get_property("path")
    local args, volume = fixtures.with_properties(
        function()
            return test_encoder.mkargs_audio(out_path), mp.get_property("volume")
        end,
        { aid = "1", volume = "100", ["ytdl-format"] = "" }
    )
    h.assert_equals(
        args,
        fixtures.expected_audio_args({
            audio_format = opts.audio_format or "opus",
            out_path = out_path,
            volume = volume,
            source_path = source_path,
        })
    )
end

local function test_mk_out_paths()
    --- Test output path construction for video and audio clips.
    local test_encoder = mpv_encoder.new(fixtures.make_config({}), fixtures.make_timings())
    h.assert_equals(test_encoder.mk_out_path_video("clip"), "/tmp/clip.mp4")
    h.assert_equals(test_encoder.mk_out_path_audio("clip"), "/tmp/clip.opus")
end

function this.run_tests()
    --- Run tests for the mpv encoder backend.
    test_mk_out_paths()
    test_mkargs_video({ hdr_to_sdr = true, mute = "no" })
    test_mkargs_video({ hdr_to_sdr = true, mute = "yes" })
    test_mkargs_video({ hdr_to_sdr = false, mute = "no" })
    test_mkargs_video({ hdr_to_sdr = false, mute = "yes" })
    test_mkargs_video({ video_fps = "60" })
    test_mkargs_video({ audio_format = "aac" })
    -- Cover selected nondefault tracks and explicitly disabled audio independently of mute.
    for _, mute in ipairs({ "no", "yes" }) do
        for _, aid in ipairs({ "2", "no" }) do
            test_mkargs_video({ mute = mute, aid = aid })
        end
    end

    test_mkargs_audio({ audio_format = "opus", out_path = "/tmp/out.opus" })
    test_mkargs_audio({ audio_format = "aac", out_path = "/tmp/out.aac" })
end

return this
