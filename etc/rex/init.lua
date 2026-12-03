local function prefix(key, action, args)
  rex.bind("ctrl+a>" .. key, action, args)
end

prefix("ctrl+a", "pane.send_key", { key = "ctrl+a" })

prefix("shift+'", "pane.split", { direction = "down" })
prefix("shift+5", "pane.split", { direction = "right" })
prefix("c", "client.tab.new")
prefix("w", "session.switch")

prefix("shift+h", "pane.resize", { direction = "left" })
prefix("shift+j", "pane.resize", { direction = "down" })
prefix("shift+k", "pane.resize", { direction = "up" })
prefix("shift+l", "pane.resize", { direction = "right" })

prefix("ctrl+h", "pane.move", { direction = "left" })
prefix("ctrl+l", "pane.move", { direction = "right" })

prefix("ctrl+j", "client.tab.previous")
prefix("ctrl+k", "client.tab.next")
prefix("ctrl+o", "client.navigate.back")

prefix("e", "pane.balance")
prefix("shift+e", "pane.balance")

prefix("s", "client.config.reload")

prefix("down", "pane.focus", { direction = "down" })
prefix("left", "pane.focus", { direction = "left" })
prefix("right", "pane.focus", { direction = "right" })
prefix("up", "pane.focus", { direction = "up" })
prefix("o", "pane.focus_next")

prefix(",", "client.tab.rename")
prefix("[BracketLeft]", "pane.copy_mode.enter")
prefix("n", "client.tab.next")
prefix("p", "client.tab.previous")
prefix("shift+4", "session.rename")
prefix("shift+7", "client.tab.close")
prefix("x", "pane.close")
prefix("z", "pane.zoom")

for index = 1, 9 do
  prefix(tostring(index), "client.tab.goto", { index = index })
end

rex.bind("alt+t", "pane.new_floating")

rex.action({
  name = "apply_settings",
  title = "Apply Settings",
  run = function()
    rex.client.queue("client.theme.import", {
      path = os.getenv("HOME") .. "/.config/ghostty/themes/main",
    })

    local settings = {
      ["interface.active_panes.active_border"] = false,
      ["interface.animation.style"] = "off",
      ["interface.appearance.scheme"] = "dark",
      ["interface.pane_padding.horizontal"] = 8,
      ["interface.pane_padding.vertical"] = 8,
      ["interface.panes.density"] = "compact",
      ["interface.panes.headers"] = "hidden",
      ["interface.toolbar.auto_hide_toolbar"] = "always_show",
      ["terminal.advanced_fonts.ligatures"] = true,
      ["terminal.cursor.blink"] = "off",
      ["terminal.cursor.style"] = "block",
      ["terminal.keyboard.option"] = "sends_alt",
      ["terminal.selection.copy_on_select"] = true,
      ["terminal.typography.font"] = "CaskaydiaCove Nerd Font",
      ["terminal.typography.size"] = 12,
      ["terminal.typography.style"] = "SemiBold",
    }

    for name, value in pairs(settings) do
      rex.client.queue("client.setting." .. name, { value = value })
    end
  end,
})
