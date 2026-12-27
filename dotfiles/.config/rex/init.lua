-- Migrated from ~/.tmux.conf (prefix ctrl+j).

-- Send the prefix key itself
rex.bind("ctrl+j>ctrl+j", "pane.send_key", { key = "ctrl+j" })

-- Focus panes
rex.bind("ctrl+j>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+j>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+j>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+j>l", "pane.focus", { direction = "right" })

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

-- Cycle and move tabs
rex.bind("ctrl+j>n", "client.tab.next")
rex.bind("ctrl+j>p", "client.tab.previous")
rex.bind("ctrl+j>shift+,", "client.tab.move", { direction = "backward" })
rex.bind("ctrl+j>shift+.", "client.tab.move", { direction = "forward" })

-- Copy mode
rex.bind("ctrl+j>esc", "pane.copy_mode.enter")

-- Clear screen, reload config
rex.bind("ctrl+j>shift+c", "pane.send_key", { key = "ctrl+l" })
rex.bind("ctrl+j>r", "client.config.reload")
