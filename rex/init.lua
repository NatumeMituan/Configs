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
prefix("b", "client.navigate.back")
prefix("f", "client.navigate.forward")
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

    -- Let terminal editors handle Ctrl navigation.
    rex.unbind("ctrl+pageup", "client.scroll.page_up")
    rex.unbind("ctrl+pagedown", "client.scroll.page_down")
    rex.unbind("ctrl+home", "client.scroll.top")
    rex.unbind("ctrl+end", "client.scroll.bottom")

    -- Mirror macOS Command with Hyper, retaining compatible Windows defaults.
    -- Sessions and windows
    bind_hyper("k", "session.switch")
    bind_hyper("n", "session.new")
    bind_hyper("shift+n", "client.window.new")
    bind_hyper("w", "client.close")
    bind_hyper("shift+w", "client.window.close")

    -- Tabs
    bind_hyper("t", "client.tab.new")
    bind_hyper("shift+t", "session.undo_close")

    -- Like Command+9 on macOS, Hyper+9 selects the last tab.
    for digit = 1, 9 do
        rex.bind(hyper .. "+" .. digit, "client.tab.goto", {
            index = digit == 9 and -1 or digit,
        })
    end

    -- Panes and copy mode
    bind_hyper("d", "pane.split.right")
    bind_hyper("shift+d", "pane.split.down")
    bind_hyper("enter", "pane.split.auto")
    bind_hyper("shift+enter", "pane.zoom")
    bind_hyper("shift+c", "pane.copy_mode.enter")

    -- Navigation and search
    rex.bind("alt+win+[", "client.navigate.back")
    rex.bind("alt+win+]", "client.navigate.forward")
    bind_hyper("p", "pane.go_to")
    bind_hyper("shift+p", "client.palette.toggle")
    bind_hyper("f", "client.find.open")
    bind_hyper("g", "client.favorite.goto")

    -- Scrolling
    bind_hyper("pageup", "client.scroll.page_up")
    bind_hyper("pagedown", "client.scroll.page_down")
    bind_hyper("home", "client.scroll.top")
    bind_hyper("end", "client.scroll.bottom")

    -- Interface
    bind_hyper("/", "client.sidebar.toggle")
    bind_hyper("q", "client.quick_terminal.toggle")

elseif platform == "Darwin" then
    rex.bind("alt+q", "client.quick_terminal.toggle")
end
