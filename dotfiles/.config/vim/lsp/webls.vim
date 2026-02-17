" vscode-html-language-server registration for yegappan/lsp
" TODO: have no idea, why html_ls has no completion feature, :LspServer show capabilities
let web_lspServers = [ #{
  \   name: 'html-ls',
  \   filetype: ['html'],
  \   path: exepath('vscode-html-language-server'),
  \   args: ['--stdio'],
  \   initializationOptions: #{
  \     provideFormatter: v:true,
  \     embeddedLanguages: #{
  \       css: v:true,
  \       javascript: v:true
  \     },
  \     configurationSection: ['html', 'css', 'javascript']
  \   },
  \   workspaceConfig: #{
  \     html: #{
  \       suggest: #{
  \         html5: v:true
  \       },
  \       validate: #{
  \         scripts: v:true,
  \         styles: v:true
  \       },
  \       format: #{
  \         enable: v:true
  \       },
  \       completion: #{ attributeDefaultValue: 'doublequotes' },
  \       autoClosingTags: v:true,
  \     }
  \   }
  \ },  #{ 
  \   name: 'cssls',
  \   filetype: 'css',
  \   path: exepath('vscode-css-language-server'),
  \   args: ['--stdio'],
  \   syncInit: v:false,
  \ }, #{ 
  \   name: 'vscode-json-server',
  \   filetype: ['json'],
  \   path: exepath('vscode-json-language-server'), 
  \   args: ['--stdio'],
  \ } ]

call extend(g:lspServers, web_lspServers)

" if executable('vscode-html-language-server')
"   call extend(g:lspServers, [ #{
"   \ name: 'html',
"   \ filetype: ['html'],
"   \ path: exepath('vscode-html-language-server'),
"   \ args: ['--stdio'],
"   \ syncInit: v:true,
"   \ initializationOptions: {
"   \   'provideFormatter': v:true,
"   \   'embeddedLanguages': #{ css: v:true, javascript: v:true },
"   \   'configurationSection': ['html', 'css', 'javascript'],
"   \ },
"   \ workspaceConfig: {
"   \   'html': {
"   \     'suggest': { 'html5': v:true },
"   \     'format': { 'enable': v:true },
"   \     'hover': { 'documentation': v:true, 'references': v:true },
"   \     'validate': {
"   \       'scripts': v:false,
"   \       'styles': v:true
"   \     },
"   \   },
"   \   'javascript': { 'validate': v:false },
"   \   'typescript': { 'validate': v:false },
"   \   'css': { 'validate': v:true }
"   \ }
"   \} ])
" endif
"

" if executable('superhtml')
"   call extend(g:lspServers, [ #{
"   \ name: 'html_ls',
"   \ filetype: ['html'],
"   \ path: exepath('superhtml'),
"   \ args: ['lsp']
"   \ } ])
"
"   echom g:lspServers
" endif
