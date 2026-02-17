" vim-language-server registration for yegappan/lsp
if executable('vim-language-server')
  call extend(g:lspServers, [ #{ name: 'vimls',
  \ filetype: ['vim'],
  \ path: exepath('vim-language-server'),
  \ args: ['--stdio'],
  \ } ])
endif
