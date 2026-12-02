local common = require("common")
local keys = require("config.keys")

local function create_special(name, key, dispatcher_string)
    return {
        name = name,
        ws_name = "special:" .. name,
        key = key,
        dispatcher_string = dispatcher_string,
    }
end

local calculator = create_special(
    "calc",
    keys.C,
    common.dspstr.launch("kitty -e ipython")
)
local music = create_special(
    "music",
    keys.U,
    -- common.dspstr.launch("kitty -e rmpc")
    common.dspstr.launch("tauon")
)
local knowledge = create_special(
    "knowledge",
    keys.K,
    common.dspstr.launch("obsidian vault=\"Main Storage\"")
)
local secrets = create_special(
    "secrets",
    keys.P,
    common.dspstr.launch("keepassxc")
)

local workspaces = {
    [calculator.ws_name] = calculator,
    [music.ws_name] = music,
    [knowledge.ws_name] = knowledge,
    [secrets.ws_name] = secrets,
}

for _, x in pairs(workspaces) do
    hl.bind("SUPER + " .. x.key, hl.dsp.workspace.toggle_special(x.name))
    hl.bind("SUPER + SHIFT + " .. x.key, hl.dsp.window.move({ workspace = "special:" .. x.name }))
end

hl.workspace_rule({
    workspace = calculator.ws_name,
    gaps_out = 40,
})

hl.workspace_rule({
    workspace = music.ws_name,
    gaps_out = 40,
})

hl.workspace_rule({
    workspace = knowledge.ws_name,
    gaps_out = 40,
})

hl.workspace_rule({
    workspace = secrets.ws_name,
    gaps_out = 80,
})

hl.on("workspace.created", function(hypr_ws)
    if not hypr_ws.is_empty then
        return
    end

    local ws = workspaces[hypr_ws.name]
    if not ws then
        return
    end

    hl.exec_cmd(ws.dispatcher_string)
end)
