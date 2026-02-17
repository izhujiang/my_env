"pyright registration for yegappan/lsp
if executable('pyright-langserver')
  call extend(g:lspServers, [ #{ name: 'pyright',
  \ filetype: 'python',
  \ path: exepath('pyright-langserver'),
  \ args: ['--stdio'],
  \ workspaceConfig: #{
  \   python: #{
  \     pythonPath: exepath('python3'),
  \ }}
  \} ])
endif