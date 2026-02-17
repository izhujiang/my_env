" Gopls registration for yegappan/lsp
if executable('gopls')
  call extend(g:lspServers, [ #{
  \ name: 'gopls',
  \ filetype: ['go', 'gomod'],
  \ path: exepath('gopls'),
  \ args: ['serve'],
  \ rootSearch: [ 'go.work', 'go.mod', '.git' ],
  \ syncInit: v:true,
  \ workspaceConfig: #{
  \   gopls: #{
  \     directoryFilters: ['-**/node_modules', '-**/.git', '-**/vendor', '-**/tmp', '-**/build' ],
  \     gofumpt: v:true,
  \     codelenses: #{
  \       gc_details: v:true,
  \       generate: v:true,
  \       regenerate_cgo:v:true,
  \       run_govulncheck: v:true,
  \       test: v:true,
  \       tidy: v:true,
  \       upgrade_dependency: v:true,
  \       vendor: v:true,
  \     },
  \     usePlaceholders: v:false,
  \     staticcheck: v:true,
  \     analyses: #{
  \       shadow: v:true,
  \     },
  \     diagnosticsTrigger: 'Save',
  \     hints: #{
  \       assignVariableTypes: v:true,
  \       compositeLiteralFields: v:true,
  \       compositeLiteralTypes: v:true,
  \       constantValues: v:true,
  \       functionTypeParameters: v:true,
  \       parameterNames: v:true,
  \       rangeVariableTypes: v:true
  \     }
  \   }
  \ }
  \} ])
endif