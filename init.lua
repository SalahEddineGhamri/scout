-- mod-version:3
-- Author: S.Ghamri----------------------------------------------------------------
local core = require("core")
local command = require("core.command")
local common = require("core.common")

-- TODO: handle files and directories
-- TODO: if directory is selected update the path and go again
-- TODO: if a key is - for example go to parent directory 

local root_dir = ""
local coroutine_running = false
local show_recent = false
-- local matching_files = 0

local function get_doc()
  local dv = core.active_view
  if not dv or not dv.doc then
    return nil
  end
  return dv.doc
end

local function getcwd()
  local doc = get_doc()
  if doc and doc.abs_filename then
    return doc.abs_filename:match("^(.*)[/\\][^/\\]+$") or ""
  else
    return system.getcwd()
  end
end

local function get_visited_files()
  return {}
end

local function show_scout()
    if not core.box_view then
       return
    end

    local files = system.list_dir(getcwd())
    local stat = #files

    core.box_view:enter("" , { 
      show_suggestions = true,
      label_fn = function()
          local idx = core.box_view.suggestion_idx or 0
          local stat_val = stat or 0
          local cwd = getcwd() or ""

          local label = "[" .. tostring(idx) .. "/" .. tostring(stat_val) .. "] Scout [" .. cwd .. "]: "
          return label
      end,
      submit = function(text, suggestion)
          if text == "" then return end
          -- TODO: sanitize path posix to open in windows and linux
          local filename = getcwd() .. "/" .. text
          core.root_view:open_doc(core.open_doc(filename))
      end,
      suggest = function(text)
        local results = {}
        if coroutine_running and #files == 0 then
          -- TODO: define recent base files results = base_files
        elseif text ~= "" then -- we have results
          results = common.fuzzy_match(files, text, true)
        else
          results = files
        end
        if show_recent then
          results = common.fuzzy_match_with_recents(results, get_visited_files(), text)
        end
        -- matching_files = #results
        return results
      end,
    })
    core.set_active_view(core.box_view)
end

command.add(nil, {
  ["scout:open"] = show_scout,
})

local keymap = require "core.keymap"

keymap.add {
  ["ctrl+p"] = "scout:open"
}
