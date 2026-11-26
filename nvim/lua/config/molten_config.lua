---------------
--- KEYMAPS ---
---------------
vim.keymap.set("n", "<localleader>mi", ":MoltenInit<CR>", { desc = "initialize Molten", silent = true })
vim.keymap.set(
  "n",
  "<localleader>mr",
  ":MoltenRestart!<CR>",
  { desc = "Restart kernel and clear outputs", silent = true }
)

vim.keymap.set("n", "<localleader>e", ":MoltenEvaluateOperator<CR>", { desc = "evaluate operator", silent = true })
vim.keymap.set(
  "n",
  "<localleader>os",
  ":noautocmd MoltenEnterOutput<CR>",
  { desc = "open output window", silent = true }
)
vim.keymap.set("n", "<localleader>rr", ":MoltenReevaluateCell<CR>", { desc = "re-eval cell", silent = true })
vim.keymap.set(
  "v",
  "<localleader>r",
  ":<C-u>MoltenEvaluateVisual<CR>gv",
  { desc = "execute visual selection", silent = true }
)
vim.keymap.set("n", "<localleader>oh", ":MoltenHideOutput<CR>", { desc = "close output window", silent = true })
vim.keymap.set("n", "<localleader>dc", ":MoltenDelete<CR>", { desc = "delete Molten cell", silent = true })

vim.keymap.set("n", "<localleader>oi", ":MoltenImagePopup<CR>", { desc = "open image in pop-up window", silent = true })

vim.keymap.set("n", "<localleader>oe", function()
  local source_win = vim.api.nvim_get_current_win()
  vim.cmd("noautocmd MoltenEnterOutput")

  local output_buf = vim.api.nvim_get_current_buf()
  local output_lines = vim.api.nvim_buf_line_count(output_buf)
  local output_win = vim.api.nvim_get_current_win()
  if output_win == source_win then
    return
  end

  local config = vim.api.nvim_win_get_config(output_win)
  if config.relative == "" then
    return
  end

  local width = math.floor(vim.o.columns * 0.9)
  local display_height = math.floor(vim.o.lines)
  local height = output_lines + 1

  vim.api.nvim_win_set_config(output_win, {
    relative = "editor",
    anchor = "NW",
    width = width,
    height = height,
    col = math.floor((vim.o.columns - width) / 2),
    row = math.floor((display_height - height) / 2),
    border = "rounded",
    mouse = true,
    style = "minimal",
    title = "🌋",
    title_pos = "center",
  })
  vim.opt.wrap = false
  vim.opt_local.signcolumn = "yes"
  vim.o.cursorline = true
end, { desc = "Open centered Molten output" })

-- Provide a command to create a blank new Python notebook
-- note: the metadata is needed for Jupytext to understand how to parse the notebook.
-- if you use another language than Python, you should change it in the template.
local default_notebook = [[
  {
    "cells": [
     {
      "cell_type": "markdown",
      "metadata": {},
      "source": [
        ""
      ]
     }
    ],
    "metadata": {
     "kernelspec": {
      "display_name": "Python 3",
      "language": "python",
      "name": "python3"
     },
     "language_info": {
      "codemirror_mode": {
        "name": "ipython"
      },
      "file_extension": ".py",
      "mimetype": "text/x-python",
      "name": "python",
      "nbconvert_exporter": "python",
      "pygments_lexer": "ipython3"
     }
    },
    "nbformat": 4,
    "nbformat_minor": 5
  }
]]

local function new_notebook(filename)
  local path = filename .. ".ipynb"
  local file = io.open(path, "w")
  if file then
    file:write(default_notebook)
    file:close()
    vim.cmd("edit " .. path)
  else
    print("Error: Could not open new notebook file for writing.")
  end
end

vim.api.nvim_create_user_command("NewNotebook", function(opts)
  new_notebook(opts.args)
end, {
  nargs = 1,
  complete = "file",
})
