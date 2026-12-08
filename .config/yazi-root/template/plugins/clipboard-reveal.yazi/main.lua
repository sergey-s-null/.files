local function strip(text)
    return text:match("^%s*(.-)%s*$") or ""
end

return {
    entry = function()
        local output, err = Command("wl-paste")
            :arg("--no-newline")
            :output()

        if not output or not output.status.success then
            ya.notify({
                title = "'wl-paste' failed",
                content = tostring(err or (output and output.stderr)),
                level = "error",
                timeout = 3,
            })
            return
        end

        local lines = {}
        for line in (output.stdout .. "\n"):gmatch("(.-)\n") do
            lines[#lines + 1] = line
        end

        if #lines ~= 1 then
            ya.notify({
                title = "Clipboard Reveal",
                content = "Expected single line with path. Got " .. #lines .. " lines.",
                level = "error",
                timeout = 3,
            })
            return
        end

        local path = strip(lines[1])

        local check = Command("test")
            :arg("-e")
            :arg(path)
            :status()

        if not check or not check.success then
            ya.notify({
                title = "Clipboard Reveal",
                content = 'Path does not exist: "' .. path .. '".',
                level = "error",
                timeout = 3,
            })
            return
        end

        ya.emit("reveal", { path })
    end
}
