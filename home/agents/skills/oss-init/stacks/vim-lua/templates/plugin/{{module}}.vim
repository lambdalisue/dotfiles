if exists('g:loaded_{{module}}')
  finish
endif
let g:loaded_{{module}} = 1

" Vim runs the Lua side only when it was built with it.
if !has('nvim') && !has('lua')
  echohl WarningMsg
  echomsg '[{{module}}] Vim must be built with +lua'
  echohl None
  finish
endif
