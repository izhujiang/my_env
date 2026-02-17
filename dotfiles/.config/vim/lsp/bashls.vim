" bash-language-server registration for yegappan/lsp
if executable('bash-language-server')
  call extend(g:lspServers, [  #{ name: 'bashls',
  \ filetype: ['sh', 'bash', 'zsh'],
  \ path: exepath('bash-language-server'),
  \ args: ['start'],
  \ } ])
endif
