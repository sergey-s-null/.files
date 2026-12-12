local get_cwd = ya.sync(function()
    return tostring(cx.active.current.cwd)
end)


return {
    entry = function(self, job)
        local action = job.args.action

        if not action then
            self:__notify_error("Plugin action was not specified.")
            return
        end

        if action == "confirm" then
            local save = os.getenv("FILE_PICKER_SAVE")
            if save and save == "1" then
                self:__save()
            else
                self:__notify_error("CONFIRM ACTION IS NOT IMPLEMENTED FOR NOT SAVE")
            end
        else
            self:__notify_error("Action is unknown: " .. action .. ".")
        end
    end,
    __save = function(self)
        local chooser_file_env = "FILE_PICKER_CHOOSER_FILE"
        local save_file_name_env = "FILE_PICKER_SAVE_FILE_NAME"
        local chooser_file = os.getenv(chooser_file_env)
        local default_file_name = os.getenv(save_file_name_env)

        if not chooser_file then
            self:__notify_error("Environment variable is not specified: " .. chooser_file_env .. ".")
            return
        end

        if not default_file_name then
            self:__notify_error("Environment variable is not specified: " .. save_file_name_env .. ".")
            return
        end

        local cwd = get_cwd()

        local file_name, event = self:__input_save_file_name(cwd, default_file_name)
        if event ~= 1 or not file_name then
            return
        end

        if file_name == "" then
            self:__notify_error("File name is empty.")
            return
        end

        local save_path = cwd .. "/" .. file_name

        local file, err = io.open(chooser_file, "w")
        if not file then
            self:__notify_error(tostring(err))
            return
        end

        file:write(save_path)
        file:close()

        ya.emit("quit", {})
    end,
    __input_save_file_name = function(self, cwd, default_file_name)
        local input_title_prefix = "Save file: "
        local dots = "..."
        local input_width = 60
        local reserved = 2 --[[Left and right borders]] + #input_title_prefix + 1 --[[Slash at the end]]
        local free = input_width - reserved
        local cwd_display = #cwd > free
            and dots .. string.sub(cwd, #cwd + 1 - free + #dots, #cwd + 1)
            or cwd
        return ya.input {
            pos = {
                "center",
                w = input_width,
            },
            title = "Save file: " .. cwd_display .. "/",
            value = default_file_name,
        }
    end,
    __notify_error = function(self, msg)
        ya.notify({
            title = "Error",
            content = self._id .. ": " .. msg,
            timeout = 5,
            level = "error",
        })
    end
}
