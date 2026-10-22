-- Paste an image from the clipboard (e.g. a screenshot) into markdown/LaTeX:
-- saves it under assets/ next to the current file and inserts a link to it.
-- Reads the clipboard with pngpaste (brew install pngpaste).
return {
  'HakonHarnes/img-clip.nvim',
  keys = {
    { '<leader>mi', '<cmd>PasteImage<cr>', desc = 'Paste image from clipboard' },
  },
  opts = {
    default = {
      dir_path = 'assets',
      -- assets/ sits beside the note, and the link is relative to it
      relative_to_current_file = true,
      -- name files by timestamp instead of asking each time
      prompt_for_file_name = false,
    },
  },
}
