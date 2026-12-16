local ns = vim.api.nvim_create_namespace("nvim.multicursor")
-- My custom set of operators - see https://github.com/llakala/cursor-control.nvim
local cursor_control = require("cursor-control")

-- q will be the new leader for everything multicursor-related
-- Move existing q functionality elsewhere
vim.keymap.set({ "n", "x" }, "q", "<Nop>")
cursor_control.make_plus_mappings()
vim.keymap.set({ "n", "x" }, "g/", "q/")
vim.keymap.set({ "n", "x" }, "g?", "q?")
vim.keymap.set({ "n", "x" }, "g:", "q:")

vim.keymap.set("n", "qc", cursor_control.cword.normal_operator)
vim.keymap.set("n", "qcc", cursor_control.cword.normal_line)
vim.keymap.set("x", "qc", cursor_control.cword.visual_operator)
vim.keymap.set("x", "qcc", cursor_control.cword.visual_line)

vim.keymap.set("n", "qn", cursor_control.rotate_forward.normal_operator)
vim.keymap.set("n", "qnn", cursor_control.rotate_forward.normal_line)
vim.keymap.set("x", "qn", cursor_control.rotate_forward.visual_operator)
vim.keymap.set("n", "qp", cursor_control.rotate_backward.normal_operator)
vim.keymap.set("n", "qpp", cursor_control.rotate_backward.normal_line)
vim.keymap.set("x", "qp", cursor_control.rotate_backward.visual_operator)

vim.keymap.set({ "n", "x" }, "qf", cursor_control.follow.toggle)
vim.keymap.set({ "n", "x" }, "qF", cursor_control.follow.toggle_once)

vim.keymap.set("n", "qx", cursor_control.repeat_motion.normal_operator)
vim.keymap.set("n", "qxx", cursor_control.repeat_motion.normal_line)
vim.keymap.set("x", "qx", cursor_control.repeat_motion.visual_operator)
vim.keymap.set({ "n", "x" }, "zq", "<Nop>")

vim.api.nvim_set_hl(0, "MCursor", { bg = "#aaaaaa" })

-- move between cursors with qh / ql
-- in follow mode, place a cursor before leaving
do
  vim.keymap.set({ "n", "o" }, { "[C", "]C" }, "<Nop>")

  vim.keymap.set({ "n", "o" }, "qh", function()
    if vim.o.follow then
      vim.api.nvim_buf_set_extmark(0, ns, vim.pos.cursor(0):to_extmark())
    end
    return "[C"
  end, { expr = true })
  vim.keymap.set({ "n", "o" }, "ql", function()
    if vim.o.follow then
      vim.api.nvim_buf_set_extmark(0, ns, vim.pos.cursor(0):to_extmark())
    end
    return "]C"
  end, { expr = true })
end

-- Bring back all cursors after removing them
-- mnemonic: u for undo
do
  vim.keymap.set("n", "qd", function()
    vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
  end)

  local last_ns = vim.api.nvim_create_namespace("nvim.multicursor.last")
  vim.keymap.set({ "n", "x" }, "qu", function()
    -- don't move the primary cursor
    pcall(vim.api.nvim_buf_del_extmark, 0, last_ns, 1)
    return "gQ"
  end, { expr = true })

  vim.keymap.set({ "n", "x" }, "gQ", "<Nop>")
end

-- [cursor-count]qs[motion-count]{motion}
-- Mnemonic: "quick select"
--
-- Examples:
-- 1. qs2w places a cursor "two words away"
-- 2. 2qsw places two cursors, one on each word
-- 3. 2qs2w places two cursors, one "two words away", one "four words away"
--
-- NOTE:
-- This uses v:inclusive, which I patch into Neovim via wrappers/neovim/patches/inclusive.patch.
-- This lets me properly handle inclusive motions like `e` and `f`. I have an
-- older version that doesn't require this patch
-- [here](https://github.com/llakala/nixos/blob/0277f6434cfc26130f069654db21e0d49eb3f480/nvim/lua/multicursor.lua#L262-L298),
-- and I'll PR v:inclusive back to Neovim at some point
do
  vim.keymap.set("n", "qs", function()
    local operator_count = vim.v.count1
    vim.b.cursor_before_operator = vim.api.nvim_win_get_cursor(0)

    -- dummy operatorfunc, just used to setup a CmdAtom so we can repeat the
    -- call to the operator [count] times
    -- setting the position here prevents flashing
    vim.o.operatorfunc = function()
      vim.api.nvim_win_set_cursor(0, vim.b.cursor_before_operator)
    end

    vim.api.nvim_create_autocmd("CmdAtom", {
      once = true,
      callback = function(ev)
        -- place a multicursor on the other end of the motion
        vim.o.operatorfunc = function(optype)
          local mark = vim.api.nvim_buf_get_mark(0, "[")
          local cursor = vim.b.cursor_before_operator

          if cursor[1] == mark[1] and cursor[2] == mark[2] then
            mark = vim.api.nvim_buf_get_mark(0, "]")
            -- increment cursor column on exclusive selection
            if optype == "char" and not vim.v.inclusive then
              mark[2] = mark[2] + 1
            end
          else
            vim.api.nvim_win_set_cursor(0, vim.b.cursor_before_operator)
          end

          vim.api.nvim_buf_set_extmark(0, ns, mark[1] - 1, mark[2])
        end

        -- call the operatorfunc with the same motion typed by the user
        -- 3qs2w -> g@2w, 2g@2w, 3g@2w
        -- count multiplies with the motion count, so 2g@2w places a cursor four
        -- words ahead
        local keys = string.gsub(ev.data.lhs, "qs", "g@", 1)
        for count = 1, operator_count do
          vim.api.nvim_feedkeys(count .. keys, "mx", false)
        end
      end,
    })

    vim.o.follow = true
    return "g@"
  end, { expr = true })
end
