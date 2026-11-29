require("mini.ai").setup({
  mappings = {
    around_cover = "as",
    inside_cover = "is",
    goto_left = "",
    goto_right = "",
  },
  custom_textobjects = {
    -- mini.ai makes this an alias for any type of bracket, which I'll
    -- realistically never use - I like using a specific bracket type
    b = false,

    -- ig -> entire buffer
    g = function(type)
      if type == "a" then
        return
      end
      local from = { line = 1, col = 1 }
      local to = {
        line = vim.fn.line("$"),
        col = math.max(vim.fn.getline("$"):len(), 1),
      }
      return { from = from, to = to }
    end,

    -- From https://github.com/juselara1/nvim/blob/74551d65446aef071df202aa679a4419e4e8b522/lua/juselara/plugins/miniai.lua#L16C12-L16C32
    -- We add this for all languages, since I still use codeblocks in languages
    -- where they aren't a feature (like git commit descriptions)
    ["C"] = { "```%S*%s()[^`]+()```" },
  },
})

local function tobj_exists(method, type, char)
  char = char or vim.fn.getcharstr()
  local opts = { n_times = vim.v.count1, search_method = method }
  return MiniAi.find_textobject(type, char, opts) ~= nil
end

local function goto_tobj(dir, method, type, char)
  char = char or vim.fn.getcharstr()
  local opts = { n_times = vim.v.count1, search_method = method }
  MiniAi.move_cursor(dir, type, char, opts)
end

-- Goto end of previous textobject
-- mnemonic: h to move left
vim.keymap.set({ "o", "x" }, "gh", function()
  -- Enable visual mode so that `l` at EOL still includes the
  -- newline.
  -- Since visual mode is inclusive, move one character to the left (over
  -- newlines if necessary) to not include the current character
  local prev = vim.o.whichwrap
  vim.o.whichwrap = "hl"
  vim.cmd("normal! hv")
  local char = vim.fn.getcharstr()
  if tobj_exists("prev", "a", char) then
    goto_tobj("right", "prev", "a", char)
    vim.cmd("normal! l")
  else
    -- Undo `hv` so the range is empty
    vim.cmd("normal! vl")
  end
  vim.o.whichwrap = prev
end)

-- Goto start of next textobject
-- mnemonic: l for moving right
vim.keymap.set({ "o", "x" }, "gl", function()
  goto_tobj("left", "next", "a")
end)

-- Goto start of surrounding textobject
-- mnemonic: b for begin
vim.keymap.set({ "o", "x" }, "gs", function()
  goto_tobj("left", "cover", "i")
end)

-- Goto end of surrounding textobject
-- mnemonic: e for end
vim.keymap.set({ "o", "x" }, "ge", function()
  -- Make motion inclusive
  vim.cmd("normal! v")
  goto_tobj("right", "cover", "i")
end)

-- Sentence textobject moved to S
vim.keymap.set({ "o", "x" }, "iS", "is")
vim.keymap.set({ "o", "x" }, "aS", "as")
