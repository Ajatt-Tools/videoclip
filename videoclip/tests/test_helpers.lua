--[[
Copyright: Ajatt-Tools and contributors; https://github.com/Ajatt-Tools
License: GNU GPL, version 3 or later; http://www.gnu.org/licenses/gpl.html

Helper and command argument parser tests.
]]

local h = require("helpers")
local utils = require("mp.utils")
local this = {}

--- Exercise command grouping without involving a shell or starting an upload.
local function test_parse_command_args()
    for _, case in ipairs({
        { "curl -F file=@x", { "curl", "-F", "file=@x" } },
        { 'curl -F "a b"', { "curl", "-F", "a b" } },
        -- This is the documented custom-upload form. Shell quotes must not survive in argv.
        { "curl -F'file=@%f' https://0x0.st", { "curl", "-Ffile=@%f", "https://0x0.st" } },
        -- Quotes group argv text, not shell input. Empty groups still occupy an argument.
        { [[tool 'with spaces']], { "tool", "with spaces" } },
        { [[tool pre'with spaces'post]], { "tool", "prewith spacespost" } },
        { [[tool "don't split"]], { "tool", "don't split" } },
        { [[tool 'say "hi"']], { "tool", 'say "hi"' } },
        { [[tool 'one'"two"three]], { "tool", "onetwothree" } },
        { [[tool '' ""]], { "tool", "", "" } },
        { "", {} },
        { "  a  b  ", { "a", "b" } },
    }) do
        h.assert_equals(h.parse_command_args(case[1]), case[2])
    end
end

--- Preserve the small parser's limits instead of silently adding shell behavior.
local function test_command_args_parser_limits()
    for _, case in ipairs({
        { [[tool 'unfinished text]], { "tool", "unfinished text" } },
        { [[tool "unfinished text]], { "tool", "unfinished text" } },
        { [[tool a\ b]], { "tool", [[a\]], "b" } },
        { [[tool "C:\clip folder\video.mp4"]], { "tool", [[C:\clip folder\video.mp4]] } },
        { [[tool '$HOME;$(echo unsafe)']], { "tool", "$HOME;$(echo unsafe)" } },
        { [[tool pre''post]], { "tool", "prepost" } },
        { "tool\t'a b'\nend", { "tool", "a b", "end" } },
        { "  \t\n  ", {} },
    }) do
        h.assert_equals(h.parse_command_args(case[1]), case[2])
    end
end

--- Unfinished quotes and returned arrays must not carry state into later calls.
local function test_command_args_parser_isolation()
    for _, command in ipairs({ [[tool 'unfinished]], [[tool "unfinished]], [[tool '']] }) do
        local first = h.parse_command_args(command)
        local second = h.parse_command_args("next value")
        assert(first ~= second)
        first[1] = "changed"
        h.assert_equals(second, { "next", "value" })
        h.assert_equals(h.parse_command_args(""), {})
    end
end

function this.run_tests()
    --- Run unit tests for helper functions.
    h.assert_equals(h.is_empty(nil), true)
    h.assert_equals(h.is_empty(""), true)
    h.assert_equals(h.is_empty({}), true)
    h.assert_equals(h.is_empty("x"), false)

    h.assert_equals(h.remove_extension("video.mkv"), "video")
    h.assert_equals(h.remove_text_in_brackets("a [b] c"), "a  c")
    h.assert_equals(h.remove_special_characters("a-b_c!"), "a b c")
    h.assert_equals(h.strip("  abc  "), "abc")
    h.assert_equals(h.two_digit(7), "07")
    h.assert_equals(h.twelve_hour(13).hour, 1)
    h.assert_equals(h.twelve_hour(13).sign, "pm")

    h.assert_equals(h.human_readable_time(-1), "empty")
    h.assert_equals(h.human_readable_time(61.234), "01m01s234ms")
    h.assert_equals(h.clean_forbidden_characters("a:b?c"), "a.b.c")
    h.assert_equals(h.repr({ a = 1 }), utils.format_json({ a = 1 }))
    h.assert_equals(h.repr({ a = 1 }), '{"a":1}')
    h.assert_equals(h.equal({ a = 1 }, { a = 1 }), true)
    h.assert_equals(h.truncate_utf8_bytes("abcdef", 3), "abc")

    local function greet(greeting, name)
        return greeting .. ", " .. name
    end

    h.assert_equals(h.partial(greet, "Hello")("Lua"), "Hello, Lua")

    test_parse_command_args()
    test_command_args_parser_limits()
    test_command_args_parser_isolation()
end

return this
