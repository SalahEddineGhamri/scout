-- mod-version:3
-- Author: S.Ghamri----------------------------------------------------------------
local core = require("core")
local command = require("core.command")
local common = require("core.common")

-- TODO: are not opening check submit
-- TODO: handle files and directories
-- TODO: if directory is selected update the path and go again
-- TODO: if a key is - for example go to parent directory 
-- TODO: we can have current folder or root_dir after its detection
-- TODO: get current directory
-- TODO: list all files:
--       local files = system.list_dir(project_directory)
-- TODO: pass them to box
-- TODO: get user selection
-- TODO: open the file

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

local function show_soryn()
    if not core.box_view then
       return
    end

    local files = system.list_dir(getcwd())
    local label = "Scout [" .. getcwd() .. "]"

    core.box_view:enter(label , { -- TODO: prompt shall show the search directory 
      show_suggestions = true, -- enusre suggestions are showing
      submit = function(text, suggestion)
          if text == "" then return end
          -- TODO: sanitize path posix to open in windows and linux
          local filename = getcwd() .. "/" .. text
          core.log("filename: %s ", filename)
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
      end
    })
    core.set_active_view(core.box_view)
end

command.add(nil, {
  ["scout:open"] = show_soryn,
})

