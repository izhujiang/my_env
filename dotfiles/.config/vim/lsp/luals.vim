" luals registration for yegappan/lsp
if executable('luals')
  call extend(g:lspServers, [ #{ name: 'luals',
  \ filetype: 'lua',
  \ path: exepath('lua-language-server'),
  \ args: [],
  \ rootSearch: [ 'selene.toml', '.git' ],
  \ } ])
endif