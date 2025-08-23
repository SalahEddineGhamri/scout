-- mod-version:3
-- Author: S.Ghamri----------------------------------------------------------------
local core = require("core")
local command = require("core.command")
local common = require("core.common")

-- TODO: add keymapping to go to parent
-- TODO: sorting for example show directories first

-- DONE: handle directories
-- DONE: show directories with / 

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

local function list_files(dir)
  local entries = system.list_dir(dir) or {}
  local files = {}

  for _, name in ipairs(entries) do
    local path = dir .. "/" .. name
    local info = system.get_file_info(path)
    if info and info.type == "dir" then
      table.insert(files, name .. "/")
    else
      table.insert(files, name)
    end
  end

  return files
end

local function get_parent(dir)
  local abs = system.absolute_path(dir) 
  return abs:match("(.+)/[^/]+$") or abs
end

-- TODO: who is keeping track of recent files 
local function get_visited_files()
  return {}
end

local function show_scout(dir)
    if not core.box_view then
       return
    end

    local files = list_files(dir)
    table.insert(files, 1, "../") -- always at top
    local stat = #files

    core.box_view:enter("" , { 
      show_suggestions = true,
      label_fn = function()
          local idx = core.box_view.suggestion_idx or 0
          local stat_val = stat or 0
          local cwd = system.absolute_path(dir) or ""

          local label = "[" .. tostring(idx) .. "/" .. tostring(stat_val) .. "] Scout [" .. cwd .. "]: "
          return label
      end,
      submit = function(text, suggestion)
          if text == "" then return end
          core.log(text)
          -- TODO: sanitize path posix to open in windows and linux
          if text == "../" then
            local parent = get_parent(dir)
            show_scout(parent)
          else
            local user_choice = dir .. "/" .. text
            local path_stat, _ = system.get_file_info(user_choice)
            if path_stat.type == 'file' then
                core.root_view:open_doc(core.open_doc(user_choice))
            elseif path_stat.type == 'dir' then
                show_scout(user_choice)
            end
          end
      end,
      suggest = function(text)
        local results = {}
        if coroutine_running and #files == 0 then
        elseif text ~= "" then -- we have results
          results = common.fuzzy_match(files, text, true)
        else
          results = files
        end

        if show_recent then
          results = common.fuzzy_match_with_recents(results, get_visited_files(), text)
        end

        return results
      end,
    })
    core.set_active_view(core.box_view)
end

command.add(nil, {
  ["scout:open"] = function()
    show_scout(getcwd()) 
  end,
})

local keymap = require "core.keymap"

keymap.add {
  ["ctrl+p"] = "scout:open"
}
