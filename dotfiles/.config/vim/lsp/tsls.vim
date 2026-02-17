" typescript-language-server registration for yegappan/lsp
if executable('typescript-language-server')
  call extend(g:lspServers, [ #{ name: 'typescript-language-server',
  \ filetype: ['javascript', 'typescript'],
  \ path: exepath('typescript-language-server'),
  \ args: ['--stdio'],
  \ rootSearch: [ 'tsconfig.json', 'jsconfig.json', 'package.json', '.git' ],
  \ } ])
endif