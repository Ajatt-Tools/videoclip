--[[
Copyright: Ajatt-Tools and contributors; https://github.com/Ajatt-Tools
License: GNU GPL, version 3 or later; http://www.gnu.org/licenses/gpl.html

Encoder facade that routes clip creation to mpv or ffmpeg backends.
]]

local mp = require("mp")
local h = require("helpers")
local p = require("platform")

--- Create the encoder facade.
--- Routes clip creation to the mpv or ffmpeg backend based on the current config.
local function make_uploader()
    local this = { config = nil }
    local pub = {}

    ------------------------------------------------------------
    --- Private

    local function upload_to_catbox(outfile)
        local endpoint = this.config.litterbox and "https://litterbox.catbox.moe/resources/internals/api.php"
            or "https://catbox.moe/user/api.php"
        h.notify(
            "Uploading to " .. (this.config.litterbox and "litterbox.catbox.moe..." or "catbox.moe..."),
            "info",
            9999
        )

        -- This uses cURL to send a request to the cat-/litterbox API.
        -- cURL is included on Windows 10 and up, most Linux distributions and macOS.

        local r = h.subprocess({ -- This is technically blocking, but I don't think it has any real consequences ..?
            p.curl_exe,
            "-s",
            "-F",
            "reqtype=fileupload",
            "-F",
            "time=" .. this.config["litterbox_expire"],
            "-F",
            'fileToUpload=@"' .. outfile .. '"',
            endpoint,
        })

        -- Exit codes in the range [0, 99] are returned by cURL itself.
        -- Any other exit code means the shell failed to execute cURL.
        if r.status < 0 or r.status > 99 then
            h.notify_error("Error: Failed to upload. Make sure cURL is installed and in your PATH.", "error", 3)
            return
        elseif r.status ~= 0 then
            h.notify_error(
                "Error: Failed to upload to " .. (this.config.litterbox and "litterbox.catbox.moe" or "catbox.moe"),
                "error",
                2
            )
            return
        end

        mp.msg.info("Catbox URL: " .. r.stdout)
        -- Copy to clipboard
        p.copy_or_open_url(r.stdout)
    end

    local function upload_to_custom(outfile)
        h.notify("Upload to custom destination", "info", 9999)

        local raw_args = h.parse_command_args(this.config.custom_upload_command)
        local exec_args = {}

        for _, arg in ipairs(raw_args) do
            local clean_arg = arg:gsub("%%f", function()
                return outfile
            end)
            table.insert(exec_args, clean_arg)
        end

        local r = h.subprocess(exec_args)

        if r.status ~= 0 then
            h.notify_error("Error: Upload failed with exit code " .. r.status, "error", 2)
            mp.msg.error("Upload stderr: " .. (r.stderr or ""))
            return
        end

        -- Assumes the command outputs the URL to stdout
        mp.msg.info("Upload URL: " .. r.stdout)
        local url = h.strip(r.stdout)
        p.copy_or_open_url(url)
    end

    ------------------------------------------------------------
    --- Public

    function pub.upload_video(outfile)
        if this.config.custom_upload_command ~= "" then
            upload_to_custom(outfile)
        else
            upload_to_catbox(outfile)
        end
    end

    function pub.fmt_upload_dest()
        local upload_dest
        if this.config.custom_upload_command ~= "" then
            upload_dest = "custom upload"
        elseif this.config.litterbox then
            upload_dest = "litterbox.catbox.moe (" .. this.config.litterbox_expire .. ")"
        else
            upload_dest = "catbox.moe"
        end

        return upload_dest
    end

    function pub.init(config)
        --- Initialize encoder backends with shared config and timings state.
        --- Pass { check_alive = false } to skip executable availability checks.
        this.config = config
        return pub
    end

    return pub
end

return {
    new = make_uploader,
}
