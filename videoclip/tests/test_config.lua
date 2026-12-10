--[[
Copyright: Ajatt-Tools and contributors; https://github.com/Ajatt-Tools
License: GNU GPL, version 3 or later; http://www.gnu.org/licenses/gpl.html

Configuration validation and encoding settings tests.
]]

local h = require("helpers")
local this = {}
local defaults = require("config.defaults")
local cfg_mgr = require("config.config")

local function test_video_fps(config_value, applied_value)
    --- Assert that validate_config normalizes config_value into applied_value.
    local test_config = defaults.get_default()
    test_config.video_fps = config_value
    cfg_mgr.validate_config(test_config)
    h.assert_equals(test_config.video_fps, applied_value)
end

local function test_config_field(field, config_value, applied_value)
    --- Assert that validate_config normalizes one config field into applied_value.
    local test_config = defaults.get_default()
    test_config[field] = config_value
    cfg_mgr.validate_config(test_config)
    h.assert_equals(test_config[field], applied_value)
end

local function test_encoding_settings(video_format, expected_video_codec, expected_video_extension)
    --- Assert codec/extension derivation for a video format and both audio formats.
    for audio_format, audio in pairs({ aac = { "aac", ".aac" }, opus = { "libopus", ".opus" } }) do
        local test_config = defaults.get_default()
        test_config.video_format = video_format
        test_config.audio_format = audio_format
        cfg_mgr.set_encoding_settings(test_config)
        h.assert_equals(test_config.video_codec, expected_video_codec)
        h.assert_equals(test_config.video_extension, expected_video_extension)
        h.assert_equals(test_config.audio_codec, audio[1])
        h.assert_equals(test_config.audio_extension, audio[2])
    end
end

function this.run_tests()
    --- Run tests for config validation.
    test_video_fps("60", 60)
    test_video_fps(60, 60)
    test_video_fps("auto", "auto")
    -- Fractional values are truncated to whole numbers.
    test_video_fps("60.5", 60)
    test_video_fps("30.0", 30)
    test_video_fps("23.976", 23)
    -- Invalid values fall back to FALLBACK_VIDEO_FPS.
    for _, invalid_fps in ipairs({ "", "abc", "0", "-1", "0.5" }) do
        test_video_fps(invalid_fps, cfg_mgr.FALLBACK_VIDEO_FPS)
    end
    test_video_fps(nil, cfg_mgr.FALLBACK_VIDEO_FPS)

    -- Audio bitrate normalization.
    test_config_field("audio_bitrate", "32", "32k")
    test_config_field("audio_bitrate", "64k", "64k")
    test_config_field("audio_bitrate", 32, "32k")
    test_config_field("audio_bitrate", "junk", "32k")
    -- Video bitrate validation.
    test_config_field("video_bitrate", "1M", "1M")
    test_config_field("video_bitrate", "500k", "500k")
    test_config_field("video_bitrate", "junk", "1M")
    -- Preset validation.
    test_config_field("preset", "slow", "slow")
    test_config_field("preset", "insane", "faster")

    -- Codec/extension derivation for each supported format pair.
    test_encoding_settings("mp4", "libx264", ".mp4")
    test_encoding_settings("vp9", "libvpx-vp9", ".webm")
    test_encoding_settings("vp8", "libvpx", ".webm")
end

return this
