-- Migrated from ~/.tmux.conf (prefix ctrl+j).

-- Send the prefix key itself
rex.bind("ctrl+j>ctrl+j", "pane.send_key", { key = "ctrl+j" })

-- Focus panes
rex.bind("ctrl+j>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+j>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+j>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+j>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+j>left", "pane.focus", { direction = "left" })
rex.bind("ctrl+j>down", "pane.focus", { direction = "down" })
rex.bind("ctrl+j>up", "pane.focus", { direction = "up" })
rex.bind("ctrl+j>right", "pane.focus", { direction = "right" })
rex.bind("ctrl+j>o", "pane.focus_next")
rex.bind("ctrl+j>;", "client.navigate.back")

-- Resize panes
rex.bind("ctrl+j>shift+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+j>shift+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("ctrl+j>shift+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("ctrl+j>shift+l", "pane.resize", { amount = 5, direction = "right" })

-- Repeat mode, in place of tmux's bind -r: ctrl+j then ctrl+r enters, enter or escape leaves
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+j>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/shift+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("repeat/shift+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("repeat/shift+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("repeat/shift+l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("repeat/n", "client.tab.next")
rex.bind("repeat/p", "client.tab.previous")
rex.bind("repeat/shift+,", "client.tab.move", { direction = "backward" })
rex.bind("repeat/shift+.", "client.tab.move", { direction = "forward" })

-- Splits, tabs, layout
rex.bind("ctrl+j>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+j>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+j>c", "client.tab.new")
rex.bind("ctrl+j>shift+1", "pane.move_to_new_tab")
rex.bind("ctrl+j>z", "pane.zoom")
rex.bind("ctrl+j>shift+\\", "pane.balance")
rex.bind("ctrl+j>shift+-", "pane.balance")
rex.bind("ctrl+j>shift+e", "pane.balance")
rex.bind("ctrl+j>x", "pane.close")
rex.bind("ctrl+j>shift+7", "client.tab.close")
rex.bind("ctrl+j>shift+2", "pane.move_to_tab")
rex.bind("ctrl+j>shift+[", "pane.move", { direction = "left" })
rex.bind("ctrl+j>shift+]", "pane.move", { direction = "right" })

-- Cycle and move tabs
rex.bind("ctrl+j>n", "client.tab.next")
rex.bind("ctrl+j>p", "client.tab.previous")
rex.bind("ctrl+j>shift+,", "client.tab.move", { direction = "backward" })
rex.bind("ctrl+j>shift+.", "client.tab.move", { direction = "forward" })

-- Go to tab by number
for i = 1, 9 do
  rex.bind("ctrl+j>" .. i, "client.tab.goto", { index = i })
end

-- Sessions, search, rename
rex.bind("ctrl+j>s", "session.switch")
rex.bind("ctrl+j>shift+9", "session.previous")
rex.bind("ctrl+j>shift+0", "session.next")
rex.bind("ctrl+j>,", "client.tab.rename")
rex.bind("ctrl+j>shift+4", "session.rename")
rex.bind("ctrl+j>.", "pane.rename")

-- Panes of the current tab, numbered as in tmux: left to right, top to bottom, from 1
local function tab_panes()
  local view, err = rex.session.view{}
  if view == nil then error(err, 0) end
  local panes = {}
  local function walk(node, labels)
    if node.split then
      walk(node.split.before, labels)
      walk(node.split.after, labels)
    else
      panes[#panes + 1] = { id = node.block_id, label = labels[node.block_id] }
    end
  end
  for _, window in ipairs(view.windows) do
    if window.window_id == view.active_window_id then
      for _, layer in ipairs(window.layers) do
        if layer.kind == "tiled" then
          local labels = {}
          for _, block in ipairs(layer.blocks) do labels[block.block_id] = block.label end
          walk(layer.layout, labels)
        end
      end
    end
  end
  return panes
end

-- Pane numbers: q shows them in the pane headers for 2 seconds, a number jumps to that pane.
-- The numbers are temporary pane labels; sleep is the timer, as config Lua has no other.
local numbers_shown
rex.action{
  name  = "show_pane_numbers",
  title = "Show Pane Numbers",
  run   = function(ctx, args)
    if numbers_shown then return end
    local panes = tab_panes()
    local _, err = rex.call("client.perform", { client_id = ctx.client_id, action = "client.mode.enter", args = { name = "panes", once = true } })
    if err ~= nil then error(err, 0) end
    local shown = { timer = rex.exec.start{ "/bin/sleep", "2" } }
    numbers_shown = shown
    for i, pane in ipairs(panes) do
      rex.session.set_block_label{ block_id = pane.id, label = tostring(i) }
    end
    if shown.timer then shown.timer:wait() end
    for _, pane in ipairs(panes) do
      rex.session.set_block_label{ block_id = pane.id, label = pane.label }
    end
    numbers_shown = nil
    if not shown.picked then rex.call("client.perform", { client_id = ctx.client_id, action = "client.mode.exit" }) end
  end,
}
rex.action{
  name  = "focus_pane",
  title = "Go to Pane by Number",
  args  = { index = "integer" },
  run   = function(ctx, args)
    if numbers_shown then
      numbers_shown.picked = true
      if numbers_shown.timer then numbers_shown.timer:kill() end
    end
    local pane = tab_panes()[args.index]
    if pane == nil then return end
    local _, err = rex.session.focus_block{ block_id = pane.id }
    if err ~= nil then error(err, 0) end
  end,
}
rex.bind("ctrl+j>q", "show_pane_numbers")
for i = 1, 9 do
  rex.bind("panes/" .. i, "focus_pane", { index = i })
end

-- Pick a pane of the current tab by name, then zoom it
rex.action{
  name  = "pick_pane",
  title = "Pick Pane and Zoom…",
  run   = function(ctx, args)
    local items = {}
    for i, pane in ipairs(tab_panes()) do
      local name = pane.label
      if name == nil or name == "" or name == "shell" then
        local result = rex.block.call("com.superlogical.terminal", "title", { block_id = pane.id })
        if result and result.title and result.title ~= "" then name = result.title end
      end
      items[i] = { id = pane.id, title = i .. ": " .. (name or "shell"), icon = "terminal" }
    end
    local id = rex.ui.pick{ title = "Pick pane", items = items }
    if id == nil then return end
    local _, err = rex.session.zoom_block{ block_id = id, zoom = true }
    if err ~= nil then error(err, 0) end
  end,
}
rex.bind("ctrl+j>e", "pick_pane")

-- Every tab in every session, as in tmux's choose-tree. Rex's own pane.go_to refuses to
-- run in 1.0.2 ("isn't available here right now"). Config Lua can only view its own
-- session, so this asks the rex command.
local rex_cli = os.getenv("HOME")
  .. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
local function rex_json(...)
  local result, err = rex.exec({ rex_cli, ... }, { timeout = 5 })
  if result == nil then error(err, 0) end
  if not result.ok then error(result.stderr, 0) end
  return rex.json.decode(result.stdout)
end
local function all_tabs()
  local list, err = rex.call("session.list")
  if list == nil then error(err, 0) end
  local tabs = {}
  for _, session in ipairs(list.sessions) do
    local view = rex_json("session", "inspect", session.session_id, "--json")
    for _, window in ipairs(type(view.windows) == "table" and view.windows or {}) do
      local name = window.label
      if name:match("^Window %x+$") then
        local title = rex_json("block", "call", "-s", session.session_id, "-b", window.focused_block_id, "title").title
        if title and title ~= "" then name = title end
      end
      tabs[#tabs + 1] = { session = session, window = window, title = session.label .. ": " .. name }
    end
  end
  return tabs
end

rex.action{
  name  = "pick_tab",
  title = "Go to Tab…",
  run   = function(ctx, args)
    local tabs, items = all_tabs(), {}
    for i, tab in ipairs(tabs) do
      items[i] = { id = tostring(i), title = tab.title, icon = "terminal" }
    end
    local id = rex.ui.pick{ title = "Go to tab", items = items }
    if id == nil then return end
    local tab = tabs[tonumber(id)]
    local _, err = rex.call("client.perform", {
      client_id = ctx.client_id,
      action    = "session.select",
      args      = { session_id = tab.session.session_id, window_id = tab.window.window_id },
    })
    if err ~= nil then error(err, 0) end
  end,
}
rex.bind("ctrl+j>w", "pick_tab")
rex.bind("ctrl+j>f", "pick_tab")

-- Copy mode, paste
rex.bind("ctrl+j>esc", "pane.copy_mode.enter")
rex.bind("ctrl+j>[", "pane.copy_mode.enter")
rex.bind("ctrl+j>]", "pane.paste")

-- Clear screen and scrollback, reload config
rex.bind("ctrl+j>shift+c", "com.superlogical.terminal.clear")
rex.bind("ctrl+j>r", "client.config.reload")
