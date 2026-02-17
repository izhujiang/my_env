" lsp-loader.vim — load all ~/.vim/lsp/*.vim server configs early
"
augroup LspCustom_event
  autocmd!
  autocmd User LspSetup call s:load_lsp_configs()

  autocmd FileType * call s:setup_fallback_completion()

  autocmd FileType html setlocal omnifunc=g:LspOmniFunc
augroup END

function! s:load_lsp_configs() abort
  let lspOpts = #{
  \ autoComplete: v:true,
  \ completionTextEdit: v:false,
  \ completionMatcher: 'icase',
  \ definitionFallback: v:true,
  \ diagSignErrorText: ' ',
  \ diagSignHintText: ' ',
  \ diagSignInfoText: ' ',
  \ diagSignWarningText: ' ',
  \ diagVirtualTextAlign: 'after',
  \ filterCompletionDuplicates: v:true,
  \ hideDisabledCodeActions: v:true,
  \ highlightDiagInline: v:true,
  \ hoverFallback: v:true,
  \ outlineOnRight: v:true,
  \ omniComplete: v:true,
  \ popupBorder: v:true,
  \ popupBorderSignatureHelp: v:true,
  \ semanticHighlight: v:true,
  \ showDiagInBalloon: v:false,
  \ showInlayHints: v:false,
  \ ultisnipsSupport	: v:true,
  \ useBufferCompletion: v:false,
  \ usePopupInCodeAction: v:true,
  \ useQuickfixForLocations: v:true,
  \ }

  " \ autoComplete: v:false,  " -- true, automatically complete the current symbol. false, use omni-completion.
  " \ completionMatcher, " case, fuzzy, icase
  " \ TODO: how to do with completionTextEdit ?
  " \ completionTextEdit	" -- true, apply the LSP server supplied text edits after a completion.
  " If a snippet plugin is going to apply the text edits, then set this to false to avoid applying the text edits twice. By default this is set to true.
  "
  " \ ignoreMissingServer,
  " \ showInlayHints:v:false, use :LspInlayHints toggle to enable it

  call LspOptionsSet(lspOpts)

  if exists('*LspAddServer')
    let g:lspServers = []

    " load custom lsp configs from ${VIM-CONFIG}/lsp/*.vim
    let l:dir = expand(g:vim_home . '/lsp')
    if isdirectory(l:dir)
      for l:f in split(globpath(l:dir, '*.vim'), "\n")
        execute 'source' fnameescape(l:f)
      endfor
    endif

    let g:lspServers = filter(copy(g:lspServers), 's:is_valid_server(v:key, v:val)')
    " TODO: filter out duplicatd lsp by name

    call LspAddServer(g:lspServers)
  endif
endfunction

function! s:is_valid_server(idx, server) abort
  " Keep only servers whose path is not empty and actually exists
  return !empty(a:server['path']) && filereadable(a:server['path'])
endfunction

" Enhanced completion setup for yegappan/lsp with fallback
" LSP completion for attached buffers, native completion for others

" Enables LSP-based completion for buffers attached to an LSP server,
" yegappan/lsp will provide completions from the language server
" used by the yegappan/lsp plugin internally, not custom fallback function.
" They're necessary to ensure LSP completion works properly for LSP-attached buffers.
" let g:lsp_completion_enable = v:true
" let g:lsp_completion_trigger_kind = 'auto'

" For non-LSP buffers, configure native completion sources
function! s:setup_fallback_completion()
    if s:has_lspserver(&filetype, g:lspServers)
      return
    endif

    " Check if LSP is attached to this buffer
    " yegappan/lsp sets 'omnifunc' to 'g:LspOmniFunc' for LSP buffers on LspAttached event fired
    " omnifunc not ready yet. if &omnifunc != 'g:LspOmniFunc'

    " Not an LSP buffer, configure fallback completion

    " Add dictionary completion for common file types
    " if &filetype == 'text' || &filetype == 'markdown'
  "     " Set dictionary file if you have one
  "     " set dictionary+=/usr/share/dict/words
  "     setlocal complete+=k  " Add dictionary scanning
    " endif

    " Configure completion function for non-LSP buffers, for <C-X><C-u>
    setlocal completefunc=s:non_lsp_complete
    "
    " Set completion options
    setlocal completeopt=menu,menuone,noselect
    setlocal complete=.,w,b,u,t,i  " Current buffer, other windows, other buffers, unloaded buffers, tags, includes
    setlocal shortmess+=c

    " idle time to wait for firing CursorHoldI event
    setlocal updatetime=300

    " Setup auto-trigger for this buffer
    augroup FallbackCompletionBuffer
      autocmd! * <buffer>

      " When the user doesn't press a key for the time specified with 'updatetime'.
      " Not triggered until the user has pressed a key (i.e. doesn't fire every 'updatetime' ms)
      "
      " press a key -> updatetime elapse -> CursorHoldI fire
      autocmd CursorHoldI <buffer> call s:trigger_fallback_completion()
    augroup END

    " Map Ctrl-Space to trigger manual completion
    inoremap <silent><expr> <C-Space> <SID>trigger_manual_completion_expr()
endfunction

function! s:has_lspserver(filetype, lspServers) abort
  for server in a:lspServers
    if (type(server.filetype) == v:t_string && a:filetype ==? server.filetype)
      \ || (type(server.filetype) == v:t_list && index(server.filetype, a:filetype) >=0)
      return 1
    endif
  endfor
  return 0
endfunction

" Custom completion function for non-LSP buffers
function! s:non_lsp_complete(findstart, base)
  if a:findstart
    " Find the start of the word
    let line = getline('.')
    let start = col('.') - 1
    while start > 0 && line[start - 1] =~ '\w\|-\|/\|\.'
      let start -= 1
    endwhile
    return start
  else
    " Get completion items
    let completions = []

    " 1. Buffer keyword completion
    let buffer_words = s:get_buffer_words(a:base)
    call extend(completions, buffer_words)

    " 2. File path completion if base contains / or .
    if a:base =~ '[/\\.]'
      let file_completions = s:get_file_completions(a:base)
      call extend(completions, file_completions)
    endif

    " 3. Dictionary words (if available), bad idea
    " if !empty(&dictionary)
    "   let dict_words = s:get_dictionary_words(a:base)
    "   call extend(completions, dict_words)
    " endif

    return completions
  endif
endfunction

" Get words from all buffers matching the base
function! s:get_buffer_words(base)
  let words = {}
  let pattern = '\<' . escape(a:base, '\') . '\w\+'

  " Search in current buffer
  let current_buf = getline(1, '$')
  for line in current_buf
    for word in split(line, '\W\+')
      if word =~? '^' . a:base && len(word) > len(a:base)
         let words[word] = 1
      endif
    endfor
  endfor

  " Search in other loaded buffers
  for buf in getbufinfo({'buflisted': 1})
    if buf.bufnr != bufnr('%')
      for line in getbufline(buf.bufnr, 1, '$')
        for word in split(line, '\W\+')
          if word =~? '^' . a:base && len(word) > len(a:base)
            let words[word] = 1
          endif
        endfor
      endfor
    endif
  endfor

  return map(sort(keys(words)), '{"word": v:val, "kind": "[Buffer]"}')
endfunction

" Get file path completions
function! s:get_file_completions(base)
  let completions = []
  let glob_pattern = a:base . '*'

  try
    let files = glob(glob_pattern, 0, 1)
    for file in files[:50]  " Limit to 50 results
      let item = {
        \ 'word': file,
        \ 'kind': isdirectory(file) ? '[Dir]' : '[File]'
        \ }
      call add(completions, item)
    endfor
  catch
  " Ignore errors
  endtry

  return completions
endfunction

" Get dictionary words (if dictionary is set)
function! s:get_dictionary_words(base)
  if empty(&dictionary)
    return []
  endif

  let words = []
  let pattern = '^' . escape(a:base, '\')

  try
    for dict_file in split(&dictionary, ',')
      if filereadable(dict_file)
        let dict_words = readfile(dict_file, '', 100)
        for word in dict_words
          if word =~? pattern
            call add(words, {'word': word, 'kind': '[Dict]'})
          endif
          if len(words) >= 50
            break
          endif
        endfor
      endif
    endfor
  catch
  " Ignore errors
  endtry

  return words
endfunction

" Trigger automatic completion for non-LSP buffers
function! s:trigger_fallback_completion()
  " Don't trigger if completion menu is already visible
  if pumvisible()
    return
  endif

  " Get the current line and cursor position
  let line = getline('.')
  let col = col('.') - 1

  if col > 0
    let prev_char = line[col - 1]

    " Trigger on path characters immediately
    if prev_char =~ '[/\\.]'
      call feedkeys("\<C-X>\<C-u>", 'n')
      return
    endif

    " For word characters, need at least 2 consecutive characters
    if prev_char =~ '\w'
      " Count consecutive word characters before cursor
      let word_start = col - 1
      while word_start > 0 && line[word_start - 1] =~ '\w'
        let word_start -= 1
      endwhile

      let word_len = col - word_start

      " Trigger completion if we have at least 2 characters
      if word_len >= 2
        call feedkeys("\<C-X>\<C-u>", 'n')
      endif
    endif
  endif
endfunction

" inoremap <expr> expects the expression to return a string of keys to be executed. If the expression returns nothing (or v:null), Vim prints 0. Your s:trigger_manual_completion() performed feedkeys() but returned nothing — hence 0.
function! s:trigger_manual_completion_expr() abort
  if pumvisible()
    " If you want to confirm instead of no-op: return "\<C-y>"
    return ''
  endif

  if s:has_lspserver(&filetype, g:lspServers)
    " trigger lsp's omni-completion
    call feedkeys("\<C-x>\<C-o>", 'in')
  else
    " trigger non-LSP's completefunc method
    call feedkeys("\<C-x>\<C-u>", 'in')
  endif

  " Must return a string for <expr> mapping
  return ''
endfunction

" OR
" function! s:trigger_manual_completion() abort
"   " If popup menu is already visible, do nothing
"   if pumvisible()
"     return
"   endif
"
"   " Trigger Omni completion (<C-x><C-o>) if this filetype has an LSP server
"   if s:has_lspserver(&filetype, g:lspServers)
"     " trigger omni-completion (<C-x><C-u>)
"     call feedkeys("\<C-x>\<C-o>", 'in')
"   else
"     " trigger user-defined completion (<C-x><C-u>)
"     call feedkeys("\<C-x>\<C-u>", 'in')
"   endif
" endfunction

" Map Ctrl-Space to trigger manual completion
" Use <C-o> to run an Ex command from Insert mode (no <expr> needed)
" inoremap <silent> <C-Space> <C-o>:call s:trigger_manual_completion()<CR>

" use ervandew/supertab instead.
" " Use Tab for cycling through completion menu
"
" " Accept completion with Enter
" inoremap <expr> <CR> pumvisible() ? "\<C-y>" : "\<CR>"
"
" builtin completion
" <C-n/p>       Generic keywords
" <C-x><C-n/p>  Current buffer keywords
" <C-x><C-i>    Included file keywords
" <C-x><C-]>    tags file keywords
" <C-x><C-k>    Dictionary lookup
" <C-x><C-l>    Whole line completion
" <C-x><C-f>    Filename completion
" <C-x><C-o>    Omni-completion
" <C-x><C-u>    User defined completion with completefunc option
