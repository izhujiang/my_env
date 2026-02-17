" clangd registration for yegappan/lsp
if executable('clangd')
  call extend(g:lspServers, [ #{ name: 'clangd',
    \ filetype: ['c', 'cpp', 'h', 'hpp'],
    \ path: exepath('clangd'),
    \ args: ['--background-index'],
    \ rootSearch: [ '.clangd', '.clang-tidy', '.clang-format', 'compile_commands.json', 'compile_flags.txt', 'configure.ac', 'compile_commands.json', 'compile_flags.txt', '.git' ],
    \ }, ])
endif