--[[
Copyright: Ajatt-Tools and contributors; https://github.com/Ajatt-Tools
License: GNU GPL, version 3 or later; http://www.gnu.org/licenses/gpl.html

Encoder backend selection tests.
]]

local h = require("helpers")
local this = {}
local fixtures = require("tests.fixtures")
local mpv_encoder = require("encoder.mpv")
local make_encoder = require("encoder.encoder")
local ffmpeg_encoder = require("encoder.ffmpeg")

function this.run_tests()
    local test_encoder = make_encoder.new()

    -- Backend routing depends only on config flags, so executable checks are skipped.
    local no_alive_checks = { check_alive = false }

    test_encoder.init(
        fixtures.make_config({ use_ffmpeg = false, copy_streams = false }),
        fixtures.make_timings(),
        no_alive_checks
    )
    h.assert_equals(test_encoder.active_backend().name, mpv_encoder.name)

    test_encoder.init(
        fixtures.make_config({ use_ffmpeg = true, copy_streams = false }),
        fixtures.make_timings(),
        no_alive_checks
    )
    h.assert_equals(test_encoder.active_backend().name, ffmpeg_encoder.name)

    test_encoder.init(
        fixtures.make_config({ use_ffmpeg = false, copy_streams = true }),
        fixtures.make_timings(),
        no_alive_checks
    )
    h.assert_equals(test_encoder.active_backend().name, ffmpeg_encoder.name)
end

return this
