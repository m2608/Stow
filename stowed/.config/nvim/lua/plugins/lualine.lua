-- [nfnl] fnl/plugins/lualine.fnl
local function _1_()
  local setup = require("lualine").setup
  local _2_
  if vim.g.neovide then
    _2_ = "auto"
  else
    _2_ = "16color"
  end
  return setup({options = {theme = _2_, component_separators = {left = "|", right = "|"}, section_separators = {left = "", right = ""}, icons_enabled = false}, sections = {lualine_c = {{"filename", path = 1}}}})
end
return {"nvim-lualine/lualine.nvim", dependencies = {"nvim-tree/nvim-web-devicons"}, config = _1_}
