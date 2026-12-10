-- Copyright: Ajatt-Tools and contributors; https://github.com/Ajatt-Tools
-- License: GNU GPL, version 3 or later; http://www.gnu.org/licenses/gpl.html
-- https://github.com/Ajatt-Tools/mpvacious/blob/7b9ed6c4a80dcb3a8a58920b2194a9866461413a/mpvacious/tests/suites.lua

local modules = {
    "tests.test_helpers",
    "tests.test_config",
    "tests.test_encoder_utils",
    "tests.test_mpv_encoder",
    "tests.test_ffmpeg_encoder",
    "tests.test_encoder",
}

--- Load suites only after the standalone stubs or the real player are ready.
local function make_test_suite_runner()
    local suites = {}
    for _, name in ipairs(modules) do
        suites[name] = require(name)
    end
    local runner = {}

    --- Run the same suites in the same order in every runtime.
    function runner.run_tests()
        for _, name in ipairs(modules) do
            print(string.format("Running %s tests...", name))
            suites[name].run_tests()
            print(string.format("%s tests passed.", name))
        end
    end

    return runner
end

return { new = make_test_suite_runner }
