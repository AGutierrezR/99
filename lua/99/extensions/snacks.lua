local pickers_util = require("99.extensions.pickers")

local M = {}

-- move the current value to the top of the list so snacks opens with it focused
--- @param list string[]
--- @param current string
--- @return string[]
local function promote_current(list, current)
  local out = {}
  for i, item in ipairs(list) do
    table.insert(out, item)
  end
  for i, item in ipairs(out) do
    if item == current then
      table.remove(out, i)
      table.insert(out, 1, current)
      break
    end
  end
  return out
end

--- @param provider _99.Providers.BaseProvider?
function M.select_model(provider)
  local ok, snacks = pcall(require, "snacks")
  if not ok then
    vim.notify(
      "99: snacks.nvim is required for this extension",
      vim.log.levels.ERROR
    )
    return
  end

  pickers_util.get_models(provider, function(models, current)
    -- Use snacks.picker.select to show a list of models
    -- on_choice must be the 3rd positional arg, not a table key
    -- promote_current moves the selected model to the top of the list
    local current_model = current or "opencode/claude-sonnet-4-5"
    local promoted = promote_current(models, current_model)
    snacks.picker.select(promoted, { prompt = "99: Select Model (current: " .. current_model .. ")>" }, function(model)
      if model and model ~= "" then
        pickers_util.on_model_selected(model)
      end
    end)
  end)
end

function M.select_provider()
  local ok, snacks = pcall(require, "snacks")
  if not ok then
    vim.notify(
      "99: snacks.nvim is required for this extension",
      vim.log.levels.ERROR
    )
    return
  end

  local info = pickers_util.get_providers()
  local current_provider = info.current or "OpenCodeProvider"

  snacks.picker.select(info.names, { prompt = "99: Select Provider (current: " .. current_provider .. ")>" }, function(model)
    if model and model ~= "" then
      pickers_util.on_provider_selected(model, info.lookup)
    end
  end)
end

return M