local leader = "ctrl+a"
local hyper = "ctrl+alt"

-- Accept the second key with Ctrl released or still held.
local function prefix(key, action, args)
    rex.bind(leader .. ">" .. key, action, args)
    rex.bind(leader .. ">ctrl+" .. key, action, args)
end

-- Double-tap the leader to send it to the terminal
rex.bind(leader .. ">" .. leader, "pane.send_key", { key = leader })

-- Sessions
prefix("s", "session.switch")
prefix("shift+n", "session.new")
prefix("shift+4", "session.rename") -- $

-- Tabs
prefix("c", "client.tab.new")
prefix(",", "client.tab.rename")
prefix("shift+7", "client.tab.close") -- &

prefix("p", "client.tab.previous")
prefix("n", "client.tab.next")
prefix("shift+,", "client.tab.move.backward") -- <
prefix("shift+.", "client.tab.move.forward")  -- >

-- 0 selects the rightmost tab
for digit = 0, 9 do
    prefix(digit, "client.tab.goto", { index = digit == 0 and -1 or digit })
end

-- Pane splits
prefix("\\", "pane.split.right")
prefix("shift+5", "pane.split.right") -- %
prefix("=", "pane.split.down")
prefix("-", "pane.split.down")
prefix("shift+'", "pane.split.down")  -- "

-- Pane controls
prefix("z", "pane.zoom")
prefix("x", "pane.close")
prefix("[", "pane.copy_mode.enter")
prefix("o", "pane.focus_next")
prefix("shift+o", "pane.focus_previous")

-- Focus without Ctrl, resize with Ctrl
local directions = { h = "left", j = "down", k = "up", l = "right" }
for vim_key, direction in pairs(directions) do
    for _, key in ipairs({ direction, vim_key }) do
        rex.bind(leader .. ">" .. key, "pane.focus." .. direction)
        rex.bind(leader .. ">ctrl+" .. key, "pane.resize", { direction = direction })
    end
end

-- Navigation and configuration
prefix("w", "pane.go_to")
prefix("r", "client.config.reload")

-- Desktop apps load their bundled server's config, even for remote sessions.
local function desktop_os()
    if package.config:sub(1, 1) == "\\" then
        return "Windows"
    end

    local uname = rex.exec({ "uname", "-s" })
    return uname and uname.stdout:match("%S+")
end

local platform = desktop_os()

if platform == "Windows" then
    local function bind_hyper(key, action)
        rex.bind(hyper .. "+" .. key, action)
    end

    local function move_to_hyper(key, action, old_key)
        rex.unbind("ctrl+" .. (old_key or key), action)
        bind_hyper(key, action)
    end

    -- Sessions and windows
    move_to_hyper("k", "session.switch")
    move_to_hyper("n", "session.new", "shift+n")
    move_to_hyper("shift+n", "client.window.new", "n")
    bind_hyper("w", "client.close")
    bind_hyper("shift+w", "client.window.close")

    -- Tabs
    move_to_hyper("t", "client.tab.new", "shift+t")
    bind_hyper("shift+t", "session.undo_close")
    rex.unbind("ctrl+shift+f", "client.tab.switch")

    -- Panes and copy mode
    move_to_hyper("d", "pane.split.right")
    move_to_hyper("shift+d", "pane.split.down")
    bind_hyper("enter", "pane.split.auto")
    move_to_hyper("shift+enter", "pane.zoom")
    move_to_hyper("shift+c", "pane.copy_mode.enter", "shift+m")

    -- Navigation and search
    move_to_hyper("p", "pane.go_to")
    move_to_hyper("shift+p", "client.palette.toggle")
    move_to_hyper("f", "client.find.open")
    move_to_hyper("g", "client.favorite.goto")

    -- Scrolling
    move_to_hyper("pageup", "client.scroll.page_up")
    move_to_hyper("pagedown", "client.scroll.page_down")
    move_to_hyper("home", "client.scroll.top")
    move_to_hyper("end", "client.scroll.bottom")

    -- Interface
    move_to_hyper("/", "client.sidebar.toggle")
    bind_hyper("q", "client.quick_terminal.toggle")

elseif platform == "Darwin" then
    rex.bind("alt+q", "client.quick_terminal.toggle")
end
