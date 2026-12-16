local leader = "ctrl+a"
local hyper = "ctrl+alt"

local function unbind(action, old_keys)
    for _, old_key in ipairs(old_keys) do
        rex.unbind(old_key, action)
    end
end

local function prefix(key, action, ...)
    unbind(action, {...})
    rex.bind(leader .. ">" .. key, action)
    rex.bind(leader .. ">ctrl+" .. key, action)
end

local function chord(key, action, ...)
    unbind(action, {...})
    rex.bind(hyper .. "+" .. key, action)
end

-- Double-tap the leader to send it to the terminal
rex.bind(leader .. ">" .. leader, "pane.send_key", {
    key = leader
})

-- Sessions and tabs
prefix("s", "session.switch", "ctrl+k")
prefix("shift+n", "session.new", "ctrl+shift+n")
prefix("shift+4", "session.rename") -- $
prefix("c", "client.tab.new", "ctrl+shift+t")
prefix("n", "client.tab.next", "ctrl+tab", "ctrl+shift+]")
prefix("p", "client.tab.previous", "ctrl+shift+tab", "ctrl+shift+[")
prefix("shift+,", "client.tab.move.backward") -- <
prefix("shift+.", "client.tab.move.forward") -- >
prefix("w", "client.tab.switch", "ctrl+shift+f")
prefix(",", "client.tab.rename")
prefix("shift+7", "client.tab.close") -- &
rex.bind("ctrl+w", "client.close")
rex.bind("ctrl+shift+t", "session.undo_close")

-- 0 selects the rightmost tab
for digit = 0, 9 do
    if digit ~= 0 then
        rex.unbind("ctrl+shift+" .. digit, "client.tab.goto")
    end
    local args = {
        index = digit == 0 and -1 or digit
    }
    rex.bind(leader .. ">" .. digit, "client.tab.goto", args)
    rex.bind(leader .. ">ctrl+" .. digit, "client.tab.goto", args)
end

-- Panes
prefix("\\", "pane.split.right", "ctrl+d")
prefix("=", "pane.split.down", "ctrl+shift+d")
prefix("-", "pane.split.down")
prefix("shift+5", "pane.split.right") -- %
prefix("shift+'", "pane.split.down") -- "
prefix("z", "pane.zoom", "ctrl+shift+enter")
prefix("x", "pane.close", "ctrl+shift+w")
prefix("o", "pane.focus_next")
prefix("shift+o", "pane.focus_previous")
prefix("[", "pane.copy_mode.enter", "ctrl+shift+m")

-- Focus without Ctrl; resize with Ctrl
for key, direction in pairs({
    left = "left",
    h = "left",
    down = "down",
    j = "down",
    up = "up",
    k = "up",
    right = "right",
    l = "right"
}) do
    rex.bind(leader .. ">" .. key, "pane.focus." .. direction)
    rex.bind(leader .. ">ctrl+" .. key, "pane.resize", {
        direction = direction
    })
end

-- Rex controls
prefix("r", "client.config.reload")
chord("pageup", "client.scroll.page_up", "ctrl+pageup", "shift+pageup")
chord("pagedown", "client.scroll.page_down", "ctrl+pagedown", "shift+pagedown")
chord("home", "client.scroll.top", "ctrl+home")
chord("end", "client.scroll.bottom", "ctrl+end")
chord("p", "pane.go_to", "ctrl+p")
chord("shift+p", "client.palette.toggle", "ctrl+shift+p")
chord("f", "client.find.open", "ctrl+f")
chord("g", "client.favorite.goto", "ctrl+g")
chord("n", "client.window.new", "ctrl+n")
chord("q", "client.quick_terminal.toggle")
chord("/", "client.sidebar.toggle", "ctrl+/")
