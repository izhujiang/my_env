" rust-analyzer registration for yegappan/lsp
if executable('rust-analyzer')
  call extend(g:lspServers, [#{ name: 'rust-analyzer',
  \ filetype: ['rust'],
  \ path: exepath('rust-analyzer'),
  \ args: [],
  \ syncInit: v:true,
  \ rootSearch: [ 'Cargo.toml', '.git' ],
  \ initializationOptions: #{
  \   cargo: #{allFeatures: 'all'},
  \   check: #{command: 'clippy'},
  \   completion: #{fullFunctionSignatures: #{enable: v:true}},
  \   diagnostics: #{styleLints: #{ enable: v:true }},
  \   hover: #{actions: #{references: #{enable: v:true}}},
  \   lens: #{
  \     references:#{
  \       adt: #{enable:v:true},
  \       method: #{enable:v:true},
  \       trait: #{enable:v:true},
  \     },
  \   },
  \   semanticHighlighting:#{
  \     punctuation: #{
  \       enable: v:true,
  \       separate: #{
  \         macro: #{
  \           bang: v:true,
  \         },
  \       },
  \     },
  \   },
  \ },
  \} ])
endif