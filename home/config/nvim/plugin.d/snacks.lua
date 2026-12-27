-- Adroit's terminal draws kitty graphics but names itself felis, which snacks
-- does not know and would treat as unsupported.
if vim.env.TERM_PROGRAM == "felis" then
  vim.env.SNACKS_KITTY = "true"
end

-- Only the image viewer: opening an image file draws it in the buffer. Images
-- referenced from Markdown and other documents are left as text.
require("snacks").setup({
  image = { enabled = true, doc = { enabled = false } },
})
