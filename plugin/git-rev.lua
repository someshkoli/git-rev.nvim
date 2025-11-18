if vim.g.loaded_git_rev then
  return
end
vim.g.loaded_git_rev = 1

-- Create commands
vim.api.nvim_create_user_command("GitDiscard", function(opts)
  local git_rev = require("git-rev")

  if opts.range > 0 then
    -- If a range is provided, use it
    git_rev.git_discard(opts.line1, opts.line2)
  else
    -- Otherwise discard current line
    git_rev.discard_current_line()
  end
end, {
  range = true,
  desc = "Discard git changes on current line or range"
})

vim.api.nvim_create_user_command("GitDiscardFile", function()
  local git_rev = require("git-rev")
  git_rev.discard_file()
end, {
  desc = "Discard all git changes in current file"
})
