local get_cwd = ya.sync(function()
    return tostring(cx.active.current.cwd)
end)

local get_hovered = ya.sync(function()
    return cx.active.current.hovered
end)

local has_selected = ya.sync(function()
    return #cx.active.selected > 0
end)

return {
    setup_header = function(self)
        local get_file_picker_state_text = function()
            local save = os.getenv("FILE_PICKER_SAVE")
            if save and save == "1" then
                return "save"
            end

            local multiple = os.getenv("FILE_PICKER_MULTIPLE")
            local directory = os.getenv("FILE_PICKER_DIRECTORY")

            if multiple == "0" and directory == "0" then
                return "open single file"
            elseif multiple == "0" and directory == "1" then
                return "open single directory"
            elseif multiple == "1" and directory == "0" then
                return "open multiple files"
            elseif multiple == "1" and directory == "1" then
                return "open multiple directories"
            else
                return "open"
            end
        end

        local get_file_picker_state = function()
            local text = get_file_picker_state_text()
            return ui.Span(" [" .. text .. "] "):fg("blue"):bold()
        end

        Header:children_add(get_file_picker_state, 500, Header.RIGHT)
    end,
    entry = function(self, job)
        local action = job.args.action

        if not action then
            self:__notify_error("Plugin action was not specified.")
            return
        end

        if action == "confirm" then
            self:__confirm()
        elseif action == "save_to_hovered" then
            self:__save_to_hovered()
        elseif action == "toggle" then
            self:__toggle()
        else
            self:__notify_error("Action is unknown: " .. action .. ".")
        end
    end,
    __confirm = function(self)
        local save = os.getenv("FILE_PICKER_SAVE")
        if save and save == "1" then
            self:__save()
        else
            self:__open()
        end
    end,
    __save = function(self)
        local chooser_file = self:__get_env("FILE_PICKER_CHOOSER_FILE")
        local default_file_name = self:__get_env("FILE_PICKER_SAVE_FILE_NAME")
        if not chooser_file or not default_file_name then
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

        local cha, _ = fs.cha(Url(save_path), true)
        if cha then
            if cha.is_dir then
                self:__notify_error("Specified path targets to directory.")
                return
            end

            if not self:__confirm_rewrite(save_path) then
                return
            end
        end

        if not self:__choose(chooser_file, save_path) then
            return
        end

        ya.emit("quit", {})
    end,
    __save_to_hovered = function(self)
        local save = os.getenv("FILE_PICKER_SAVE")
        local chooser_file = os.getenv("FILE_PICKER_CHOOSER_FILE")
        if not save or save ~= "1" or not chooser_file then
            return
        end

        local hovered = get_hovered()
        if not hovered or hovered.cha.is_dir then
            return
        end

        local hovered_path = tostring(hovered.url.path)
        if not self:__confirm_rewrite(hovered_path) then
            return
        end

        if not self:__choose(chooser_file, hovered_path) then
            return
        end

        ya.emit("quit", {})
    end,
    __open = function(self)
        if has_selected() then
            ya.emit("open", {})
        else
            local directory = self:__get_env("FILE_PICKER_DIRECTORY")
            if not directory then
                return
            end

            local hovered = get_hovered()
            if not hovered then
                return
            end

            if hovered.cha.is_dir == (directory == "1") then
                ya.emit("open", {})
            end
        end
    end,
    __toggle = function(self)
        local save = os.getenv("FILE_PICKER_SAVE")
        if save and save == "1" then
            return
        end

        local multiple = self:__get_env("FILE_PICKER_MULTIPLE")
        local directory = self:__get_env("FILE_PICKER_DIRECTORY")
        if not multiple or not directory or multiple ~= "1" then
            return
        end

        local hovered = get_hovered()
        if not hovered then
            return
        end

        if hovered.cha.is_dir == (directory == "1") then
            ya.emit("toggle", {})
            ya.emit("arrow", { 1 })
        end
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
    __confirm_rewrite = function(self, path)
        local pad_right = function(str, size)
            return string.format("%-" .. size .. "s", str)
        end

        local width = 60
        local inner_width = width - 2
        local dots = "..."
        local save_path_disp = #path > inner_width
            and dots .. string.sub(path, #path + 1 - inner_width + #dots, #path + 1)
            or pad_right(path, inner_width)
        return ya.confirm {
            pos = { "center", w = width, h = 8 },
            title = "Warning",
            body = pad_right("File already exist:", inner_width) .. "\n" .. save_path_disp .. "\n\nRewrite?",
        }
    end,
    __choose = function(self, chooser_file, path)
        local file, err = io.open(chooser_file, "w")
        if not file then
            self:__notify_error(tostring(err))
            return false
        end

        file:write(path)
        file:close()
        return true
    end,
    __get_env = function(self, name)
        local value = os.getenv(name)

        if not value then
            self:__notify_error("Environment variable is not specified: " .. name .. ".")
            return nil
        end

        return value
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
