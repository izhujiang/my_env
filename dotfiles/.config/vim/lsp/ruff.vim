"ruff registration for yegappan/lsp
if executable('ruff')
  call extend(g:lspServers, [ #{ name: 'ruff',
  \ filetype: 'python',
  \ path: exepath('ruff'),
  \ args: ['server'],
  \ allowlist: [ 'python' ],
  \ workspaceConfig: #{ } 
  \ } 
  \ ])
endif