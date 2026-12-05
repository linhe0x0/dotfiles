-- Custom actions used by the bindings in keys.lua.

local M = {}

local state = { last_window_id = nil }
M.state = state

local hostname = nil
local h = rex.exec({ "hostname" })
if h ~= nil and h.stdout ~= nil then
  hostname = h.stdout:gsub("%s+", ""):lower()
end

-- Convert a terminal pwd URI ("file://host/path") into a local filesystem
-- path. Returns nil for paths on other hosts or unparseable URIs.
local function local_path(uri)
  if type(uri) ~= "string" then
    return nil
  end
  local host, path = uri:match("^file://([^/]+)(.*)$")
  if host == nil or path == nil or path == "" then
    return nil
  end
  host = host:lower():gsub("%.local$", "")
  if hostname ~= nil and host ~= hostname then
    return nil
  end
  return (path:gsub("%%(%x%x)", function(hex)
    return string.char(tonumber(hex, 16))
  end))
end

local function focused_path()
  local t, err = rex.block.call("com.superlogical.terminal", "pwd", {})
  if err ~= nil or t == nil then
    return nil
  end
  return local_path(t.pwd)
end

local function remember_active_window()
  local view, err = rex.session.view{}
  if err == nil and view ~= nil then
    state.last_window_id = view.active_window_id
  end
end

local function window_exists(view, window_id)
  for _, w in ipairs(view.windows or {}) do
    if w.window_id == window_id then
      return true
    end
  end
  return false
end

-- Switch to the window focused before the current one.
function M.last_window()
  local view, err = rex.session.view{}
  if err ~= nil or view == nil then
    return true
  end
  local active = view.active_window_id
  local target = state.last_window_id
  if target ~= nil and target ~= active and window_exists(view, target) then
    local _, ferr = rex.session.focus_window{ window_id = target }
    if ferr == nil then
      state.last_window_id = active
      return true
    end
  end
  state.last_window_id = active
  return true
end

for _, d in ipairs({
  { "tab_previous", "Previous Tab", "client.tab.previous" },
  { "tab_next", "Next Tab", "client.tab.next" },
}) do
  rex.action{
    name = d[1],
    title = d[2],
    category = "Tmux",
    repeats = true,
    run = function()
      remember_active_window()
      rex.client.queue(d[3])
    end,
  }
end

local function tiled_blocks(view, window_id)
  for _, w in ipairs(view.windows or {}) do
    if w.window_id == window_id and w.layers ~= nil then
      local layer = w.layers[1]
      if layer ~= nil and layer.kind == "tiled" and layer.blocks ~= nil then
        return layer.blocks
      end
    end
  end
  return nil
end

local function focused_block_id(view, ctx)
  if ctx.block_id ~= nil then
    return ctx.block_id
  end
  for _, w in ipairs(view.windows or {}) do
    if w.window_id == view.active_window_id then
      return w.focused_block_id
    end
  end
  return nil
end

local function swap_pane(ctx, offset)
  local view, err = rex.session.view{}
  if err ~= nil or view == nil then
    return
  end
  local blocks = tiled_blocks(view, view.active_window_id)
  if blocks == nil or #blocks < 2 then
    return
  end
  local focused = focused_block_id(view, ctx)
  if focused == nil then
    return
  end
  local index
  for i, b in ipairs(blocks) do
    if b.block_id == focused then
      index = i
      break
    end
  end
  if index == nil then
    return
  end
  local count = #blocks
  local target = ((index - 1 + offset) % count) + 1
  local _, serr = rex.session.swap_blocks{
    block_id = focused,
    other_block_id = blocks[target].block_id,
  }
  if serr ~= nil then
    error(serr, 0)
  end
end

for _, d in ipairs({
  { "swap_pane_next", "Swap Pane with Next", 1 },
  { "swap_pane_previous", "Swap Pane with Previous", -1 },
}) do
  rex.action{
    name = d[1],
    title = d[2],
    category = "Tmux",
    run = function(ctx)
      swap_pane(ctx, d[3])
    end,
  }
end

-- repeats keeps the action firing while the key is held.
for _, d in ipairs({
  { "up", "Up" },
  { "down", "Down" },
  { "left", "Left" },
  { "right", "Right" },
}) do
  rex.action{
    name = "pane_focus_" .. d[1],
    title = "Focus Pane " .. d[2],
    category = "Tmux",
    repeats = true,
    run = function()
      rex.client.queue("pane.focus." .. d[1])
    end,
  }
  rex.action{
    name = "pane_resize_" .. d[1],
    title = "Resize Pane " .. d[2],
    category = "Tmux",
    repeats = true,
    run = function()
      rex.client.queue("pane.resize", { direction = d[1] })
    end,
  }
end

local function open_popup(options)
  local _, err = rex.session.new_layer{
    bounds = { 0.1, 0.15, 0.8, 0.7 },
    focus = true,
    layout = rex.layout.block{
      flavor = "com.superlogical.terminal.shell",
      options = options,
    },
  }
  if err ~= nil then
    error(err, 0)
  end
end

rex.action{
  name = "lazygit_popup",
  title = "Lazygit Popup",
  category = "Tmux",
  run = function()
    open_popup({ command = { "lazygit" }, cwd = focused_path() })
  end,
}

-- One dev-layout pane: a shell in dir, optionally with input typed in at
-- startup, like tmux's send-keys.
local function dev_pane(dir, initial)
  return rex.layout.block{
    flavor = "com.superlogical.terminal.shell",
    options = { cwd = dir, initial_input = initial },
  }
end

-- The window's tiled layer, the one that fills the window.
local function tiled_layer(w)
  for _, layer in ipairs(w.layers or {}) do
    if layer.kind == "tiled" then
      return layer
    end
  end
end

-- The window's tiled layer root as an anchor id: its split when the
-- window already has panes, or its single block when it doesn't.
local function tiled_root_id(view, window_id)
  for _, w in ipairs(view.windows or {}) do
    if w.window_id == window_id then
      local layer = tiled_layer(w)
      if layer ~= nil and layer.layout ~= nil then
        local node = layer.layout.split ~= nil and layer.layout.split or layer.layout
        return node.split_id ~= nil and node.split_id or node.block_id
      end
    end
  end
end

-- Dev layout: the focused pane becomes the full-width top pane at a
-- quarter of the height; below it the left pane starts the `ai` command
-- and the right pane is a plain terminal. The window is labeled after the
-- name argument (dev-<repo> for the shell `rdl` alias). A window with
-- that label is focused when it already exists. Otherwise the layout is
-- built in the focused pane's window, falling back to a new window when
-- the action runs without a focused block.
rex.action{
  name = "dev_layout",
  title = "Open Dev Layout",
  category = "Dev",
  args = { name = "string", dir = "string?" },
  run = function(ctx, args)
    if ctx.session_id == nil then
      error("requires a session; run it inside Rex.app", 0)
    end
    local view, err = rex.session.view{}
    if err ~= nil or view == nil then
      error(err or "no session view", 0)
    end

    -- The focused block's window is where the layout gets built.
    local anchor = ctx.block_id
    if anchor == nil and view.active_window_id ~= nil then
      for _, w in ipairs(view.windows or {}) do
        if w.window_id == view.active_window_id then
          anchor = w.focused_block_id
        end
      end
    end
    local win
    if anchor ~= nil then
      local described, derr = rex.session.describe_block{ block_id = anchor }
      win = derr == nil and described ~= nil and described.block.window_id or nil
    end

    -- A window already in the dev layout is focused.
    for _, w in ipairs(view.windows or {}) do
      if w.label == args.name then
        local _, ferr = rex.session.focus_window{ window_id = w.window_id }
        if ferr ~= nil then
          error(ferr, 0)
        end
        return { window_id = w.window_id }
      end
    end

    if win ~= nil then
      local _, lerr = rex.session.set_window_label{ window_id = win, label = args.name }
      if lerr ~= nil then
        error(lerr, 0)
      end
      -- Shrink the window's whole layout into the top quarter, full
      -- width; anchoring at the root split keeps the top pane full-width
      -- even in a window that already has panes.
      local below, serr = rex.session.new_split{
        anchor_id = tiled_root_id(view, win) or anchor,
        direction = "vertical",
        side = "after",
        ratio = 0.25,
        layout = dev_pane(args.dir),
      }
      if serr ~= nil then
        error(serr, 0)
      end
      -- Split the lower area: `ai` on the left, a plain shell on the
      -- right.
      local below_id = (below.block_ids or {})[1]
      if below_id == nil then
        error("the split did not return the new block", 0)
      end
      local ai, aerr = rex.session.new_split{
        anchor_id = below_id,
        direction = "horizontal",
        side = "before",
        ratio = 0.5,
        layout = dev_pane(args.dir, "ai\r"),
      }
      if aerr ~= nil then
        error(aerr, 0)
      end
      -- Keep the focus on the ai pane, like the tmux dev layout does.
      local ai_id = (ai.block_ids or {})[1]
      if ai_id ~= nil then
        rex.session.focus_block{ block_id = ai_id }
      end
      return { window_id = win }
    end

    local w, werr = rex.session.new_window{
      window_label = args.name,
      layout = rex.layout.vertical(0.25, dev_pane(args.dir),
        rex.layout.horizontal(0.5, dev_pane(args.dir, "ai\r"), dev_pane(args.dir))),
    }
    if werr ~= nil then
      error(werr, 0)
    end
    -- Blocks come in layout order: top, left, right. Focus the left pane,
    -- like the tmux dev layout does.
    local left = (w.block_ids or {})[2]
    if left ~= nil then
      rex.session.focus_block{ block_id = left }
    end
    return { window_id = w.window_id }
  end,
}

-- The selection is typed into the calling pane.
rex.action{
  name = "find_files_popup",
  title = "Find Files Popup",
  category = "Tmux",
  run = function(ctx)
    if ctx.session_id == nil or ctx.block_id == nil then
      error("requires a focused terminal", 0)
    end
    local command = "fzf | grep . | xargs -I{} rex send -s "
      .. ctx.session_id .. " -b " .. ctx.block_id .. " '{}'"
    open_popup({ command = { "sh", "-c", command }, cwd = focused_path() })
  end,
}

return M
