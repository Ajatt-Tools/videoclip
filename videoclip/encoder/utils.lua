--[[
Copyright: Ajatt-Tools and contributors; https://github.com/Ajatt-Tools
License: GNU GPL, version 3 or later; http://www.gnu.org/licenses/gpl.html

Encoder utilities shared between the mpv and ffmpeg backends.
]]

local mp = require('mp')
local h = require('helpers')
local utils = require('mp.utils')

local this = {}

--- Trim timestamp down to milliseconds.
--- Examples:
---    1 → "1.000"
---    1.23456 → "1.235"
function this.toms(timestamp)
    return string.format("%.3f", timestamp)
end

--- Strip URL query and fragment suffixes from a source path.
--- Examples:
---    "file.txt?x=1" → "file.txt"
---    "file.txt#section" → "file.txt"
---    "file.txt?x=1#section" → "file.txt"
function this.strip_url_suffix(src_path)
    return (src_path or ''):gsub('[?#].*$', '')
end

--- Extract the file extension from a source path after stripping URL suffixes.
--- Returns default_ext if no extension can be determined.
--- Examples:
---    "file.txt?x=1" → ".txt"
---    "file.txt#section" → ".txt"
---    "file.txt?x=1#section" → ".txt"
function this.source_extension(src_path, default_ext)
    local cleaned = this.strip_url_suffix(src_path)
    local ext = cleaned:match('%.(%w+)$')
    if ext and #ext > 0 and #ext <= 5 then
        return "." .. string.lower(ext)
    end
    return "." .. default_ext
end

--- Return the ffmpeg stream index of the currently selected track of the given type.
--- Returns nil when the property is unavailable.
--- Examples:
---    current_track_ff_index("audio") → "1"
---    current_track_ff_index("video") → "0"
function this.current_track_ff_index(track_type)
    local value = mp.get_property_native(string.format("current-tracks/%s/ff-index", track_type))
    if h.is_empty(value) then
        return nil
    end
    return tostring(value)
end

--- Build a `-map` argument for the selected track of the given type.
--- Uses the fallback (e.g. "0:v:0") when the selected track is unknown.
--- Examples:
---    ffmpeg_stream_map("audio", "0:a:0?") → "0:1"   (when the audio ff-index is 1)
---    ffmpeg_stream_map("video", "0:v:0") → "0:v:0"  (when the video ff-index is unknown, fallback is returned)
function this.ffmpeg_stream_map(track_type, fallback)
    local ff_index = this.current_track_ff_index(track_type)
    if ff_index ~= nil then
        return string.format("0:%s", ff_index)
    end
    return fallback
end

--- Map a codec name reported by mpv to a sensible audio container extension.
--- Examples:
---    "aac" → ".m4a"
---    "opus" → ".opus"
---    "unknown" → ".mka"
function this.audio_codec_to_extension(codec)
    codec = (codec or ''):lower()
    if codec == 'aac' then
        return '.m4a'
    elseif codec == 'opus' then
        return '.opus'
    elseif codec == 'mp3' then
        return '.mp3'
    elseif codec == 'vorbis' then
        return '.ogg'
    elseif codec == 'ac3' then
        return '.ac3'
    elseif codec == 'eac3' then
        return '.eac3'
    elseif codec == 'flac' then
        return '.flac'
    end
    return '.mka'
end

--- Convert a subprocess result to combined stdout and stderr text on success.
--- Returns an empty string when the command failed.
--- Examples:
---    { status = 0, stdout = "ok", stderr = "" } → "ok"
---    { status = 1, stdout = "", stderr = "err" } → ""
function this.result_to_str(result)
    if result and result.status == 0 then
        return (result.stdout or "") .. (result.stderr or "")
    end
    return ""
end

--- Return the ordered list of video filters shared by both backends.
--- The fps filter is omitted when video_fps == 'auto' (keep source FPS).
--- Each element is a bare ffmpeg/mpv filter expression (e.g. "scale=-2:480").
--- Examples:
---    video_filter_chain({ video_width = -2, video_height = 480, video_fps = 'auto' })
---      → { "scale=-2:480", "format=yuv420p" }
---    video_filter_chain({ video_width = -2, video_height = 480, video_fps = 60 })
---      → { "scale=-2:480", "fps=60", "format=yuv420p" }
function this.video_filter_chain(config)
    local filters = { table.concat { 'scale=', config.video_width, ':', config.video_height } }
    if config.video_fps ~= 'auto' then
        table.insert(filters, table.concat { 'fps=', config.video_fps })
    end
    table.insert(filters, 'format=yuv420p')
    return filters
end

function this.mk_out_path(clip_filename_noext, output_folder_path, file_extension)
    --- Return the output path for a re-encoded audio/video clip.
    return utils.join_path(h.expand_path(output_folder_path), clip_filename_noext .. file_extension)
end

--- Expand a filename template by substituting the available tags.
--- Available tags: %n = filename, %t = title, %s = start, %e = end, %d = duration,
---                 %Y = year, %M = month, %D = day, %H = hours (24), %I = hours (12),
---                 %P = am/pm, %N = minutes, %S = seconds.
--- Examples:
---    expand_filename_template('%n_%s-%e', 'video', 'video', {start=0, ['end']=1}, os.date('*t'))
function this.expand_filename_template(template, filename, title, timings, date)
    local twelve = h.twelve_hour(date.hour)
    -- Expand tags in one pass so tag-like text inside substituted values stays literal.
    local substitutions = {
        n = h.truncate_utf8_bytes(filename, 200),
        t = h.truncate_utf8_bytes(title, 200),
        s = h.human_readable_time(timings['start']),
        e = h.human_readable_time(timings['end']),
        d = h.human_readable_time(timings['end'] - timings['start']),
        Y = tostring(date.year),
        M = h.two_digit(date.month),
        D = h.two_digit(date.day),
        H = h.two_digit(date.hour),
        I = h.two_digit(twelve.hour),
        P = tostring(twelve.sign),
        N = h.two_digit(date.min),
        S = h.two_digit(date.sec),
    }
    return (template:gsub("%%(.)", substitutions))
end

function this.clip_result_failed(ret)
    --- Return true when the encoder process did not produce a successful result.
    return ret == nil or ret.status ~= 0 or string.match(ret.stdout or "", "could not open") ~= nil
end

return this
