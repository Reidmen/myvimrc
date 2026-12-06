" Vim 9.1 configuration. Installed as ~/.vimrc by install.sh (symlink).
" Plugin manager: vim-plug. Needs git and curl.
" Uses when present: fzf, rg (search), fd (file list), bat (previews),
" and the language servers listed in the LSP section.
"
" Leader is Space. Leader groups:
"   f  find      c  code (LSP)   g  git       h  git hunk
"   n  tree      t  terminal     <leader>fk lists every mapping.

" ---------------------------------------------------------------------------
" Vim defaults
" ---------------------------------------------------------------------------
" Apple's system vimrc sets skip_defaults_vim. Load defaults.vim explicitly
" for reopen-at-last-position, ttimeout, showcmd and the other sane defaults.
unlet! skip_defaults_vim
source $VIMRUNTIME/defaults.vim

let mapleader = ' '
let maplocalleader = ' '

" ---------------------------------------------------------------------------
" Plugins (vim-plug)
" ---------------------------------------------------------------------------
let s:vimrc = expand('<sfile>:p')
let s:plug_file = expand('~/.vim/autoload/plug.vim')
if empty(glob(s:plug_file)) && executable('curl')
  silent execute '!curl -fsLo ' . shellescape(s:plug_file) . ' --create-dirs '
        \ . 'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
endif

if filereadable(s:plug_file)
  call plug#begin('~/.vim/plugged')
  " Fuzzy finding: reuse Homebrew's fzf when present.
  if isdirectory('/opt/homebrew/opt/fzf')
    Plug '/opt/homebrew/opt/fzf'
  else
    Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
  endif
  Plug 'junegunn/fzf.vim'
  " LSP: completion, diagnostics, navigation, formatting.
  Plug 'yegappan/lsp'
  " Git
  Plug 'tpope/vim-fugitive'
  Plug 'airblade/vim-gitgutter'
  " UI
  Plug 'joshdick/onedark.vim'
  Plug 'itchyny/lightline.vim'
  Plug 'preservim/nerdtree', { 'on': ['NERDTreeToggle', 'NERDTreeFind'] }
  " Vim ships no Elixir syntax or indent file.
  Plug 'elixir-editors/vim-elixir'
  call plug#end()

  " Install any missing plugin on startup.
  augroup vimrc_plug
    autocmd!
    autocmd VimEnter * if len(filter(values(g:plugs), '!isdirectory(v:val.dir)'))
          \ | PlugInstall --sync | execute 'source' fnameescape(s:vimrc) | endif
  augroup END
endif

" Optional packages shipped with Vim. silent! keeps older 9.1 builds working.
silent! packadd! comment        " gc{motion}, gcc: toggle comments
silent! packadd! matchit        " % across if/else/end and tags
silent! packadd! editorconfig   " honour .editorconfig
silent! packadd! hlyank         " flash yanked text
silent! packadd! cfilter        " :Cfilter to narrow the quickfix list

" ---------------------------------------------------------------------------
" Options
" ---------------------------------------------------------------------------
set encoding=utf-8
set hidden                     " switch buffers without saving first
set autoread                   " reload files changed outside Vim
set mouse=a
set ttymouse=sgr
set clipboard=unnamed          " y/d/p use the macOS clipboard
set timeoutlen=500             " wait for the rest of a mapping
set ttimeoutlen=50             " fast Esc
set updatetime=300
set signcolumn=yes
set number
set relativenumber
set cursorline
set laststatus=2
set noshowmode                 " lightline shows the mode
set title
set nowrap
set splitright
set splitbelow

set tabstop=4
set shiftwidth=4
set expandtab
set autoindent

set ignorecase
set smartcase
set hlsearch
set showmatch
set grepprg=rg\ --vimgrep\ --smart-case
set grepformat=%f:%l:%c:%m

set foldmethod=indent
set foldnestmax=10
set foldlevelstart=99          " open files unfolded

set nobackup
set nowritebackup
set undofile
set undodir=~/.vim/undo
set directory=~/.vim/swap//
for s:dir in [&undodir, substitute(&directory, '//$', '', '')]
  if !isdirectory(expand(s:dir))
    silent! call mkdir(expand(s:dir), 'p', 0700)
  endif
endfor

set wildoptions=pum,fuzzy
" LSP buffers override this with menuone,popup,noinsert,noselect.
set completeopt=menuone,popup,noinsert,noselect

if exists('+termguicolors')
  let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
  let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
  set termguicolors
endif

augroup vimrc_files
  autocmd!
  " Pick up changes made by git, formatters or agents while Vim is open.
  autocmd FocusGained,BufEnter,CursorHold * silent! checktime
augroup END

" ---------------------------------------------------------------------------
" Colors
" ---------------------------------------------------------------------------
let g:onedark_color_overrides = {
\ 'purple':         { 'gui': '#e387ff', 'cterm': '170', 'cterm16': '5' },
\ 'green':          { 'gui': '#8bcd5b', 'cterm': '114', 'cterm16': '2' },
\ 'blue':           { 'gui': '#6ebeff', 'cterm': '39',  'cterm16': '4' },
\ 'red':            { 'gui': '#ef596f', 'cterm': '204', 'cterm16': '1' },
\ 'dark_red':       { 'gui': '#BE5046', 'cterm': '196', 'cterm16': '9' },
\ 'yellow':         { 'gui': '#ffd587', 'cterm': '180', 'cterm16': '3' },
\ 'dark_yellow':    { 'gui': '#D19A66', 'cterm': '173', 'cterm16': '11' },
\ 'cyan':           { 'gui': '#66deed', 'cterm': '38',  'cterm16': '6' },
\ 'comment_grey':   { 'gui': '#5C6370', 'cterm': '59',  'cterm16': '15' },
\ 'gutter_fg_grey': { 'gui': '#4B5263', 'cterm': '238', 'cterm16': '15' },
\ 'cursor_grey':    { 'gui': '#2C323C', 'cterm': '236', 'cterm16': '8' },
\ 'visual_grey':    { 'gui': '#3E4452', 'cterm': '237', 'cterm16': '15' },
\ 'menu_grey':      { 'gui': '#3E4452', 'cterm': '237', 'cterm16': '8' },
\ 'special_grey':   { 'gui': '#3B4048', 'cterm': '238', 'cterm16': '15' },
\ 'vertsplit':      { 'gui': '#181A1F', 'cterm': '59',  'cterm16': '15' },
\ 'background':     { 'gui': '#26282e', 'cterm': '235', 'cterm16': 'NONE' },
\ }
silent! colorscheme onedark

" ---------------------------------------------------------------------------
" Statusline
" ---------------------------------------------------------------------------
let g:lightline = {
\ 'colorscheme': 'onedark',
\ 'active': {
\   'left':  [ ['mode', 'paste'], ['gitbranch', 'filename', 'readonly', 'modified'] ],
\   'right': [ ['lineinfo'], ['percent'], ['diagnostics', 'filetype'] ],
\ },
\ 'component_function': {
\   'gitbranch': 'FugitiveHead',
\   'diagnostics': 'LspStatus',
\ },
\ }

" Error and warning counts for the current buffer, e.g. "E2 W1".
function! LspStatus() abort
  if !exists('*lsp#lsp#ErrorCount')
    return ''
  endif
  let l:c = lsp#lsp#ErrorCount()
  let l:parts = []
  if l:c.Error > 0 | call add(l:parts, 'E' . l:c.Error) | endif
  if l:c.Warn > 0  | call add(l:parts, 'W' . l:c.Warn)  | endif
  return join(l:parts, ' ')
endfunction

" ---------------------------------------------------------------------------
" LSP (yegappan/lsp)
" ---------------------------------------------------------------------------
" A server is registered only if its binary is on PATH.
let s:root_markers = ['.git', 'pyproject.toml', 'Cargo.toml', 'go.mod',
      \ 'build.zig', 'mix.exs', 'compile_commands.json', '.clangd']

let s:lsp_servers = [
\ #{ name: 'clangd',        filetype: ['c', 'cpp', 'objc', 'objcpp'],
\    path: 'clangd',
\    args: ['--background-index', '--clang-tidy', '--fallback-style=google'] },
\ #{ name: 'ruff',          filetype: ['python'],
\    path: 'ruff',          args: ['server'],
\    features: #{ hover: v:false },
\    initializationOptions: #{ settings: #{ lineLength: 79,
\      configurationPreference: 'filesystemFirst' } } },
\ #{ name: 'rust-analyzer', filetype: ['rust'],
\    path: 'rust-analyzer', args: [], syncInit: v:true },
\ #{ name: 'gopls',         filetype: ['go', 'gomod'],
\    path: 'gopls',         args: ['serve'] },
\ #{ name: 'zls',           filetype: ['zig'],
\    path: 'zls',           args: [] },
\ #{ name: 'elixir-ls',     filetype: ['elixir', 'eelixir', 'heex'],
\    path: 'elixir-ls',     args: [] },
\ ]

function! s:LspSetup() abort
  call LspOptionsSet(#{
  \ completionMatcher: 'fuzzy',
  \ showDiagWithVirtualText: v:true,
  \ diagVirtualTextAlign: 'after',
  \ usePopupInCodeAction: v:true,
  \ hoverFallback: v:true,
  \ })
  let l:servers = []
  for l:s in s:lsp_servers
    if executable(l:s.path)
      let l:s.path = exepath(l:s.path)
      let l:s.rootSearch = s:root_markers
      call add(l:servers, l:s)
    endif
  endfor
  call LspAddServer(l:servers)
endfunction

" Python uses ruff, which only lints and formats: skip the navigation keys.
function! s:LspCanNavigate() abort
  return &filetype !=# 'python'
endfunction

" Keys follow VS Code where the terminal can send them (F-keys need Fn).
function! s:LspBufferMaps() abort
  if s:LspCanNavigate()
    nnoremap <buffer> gd         <Cmd>LspGotoDefinition<CR>
    nnoremap <buffer> <F12>      <Cmd>LspGotoDefinition<CR>
    nnoremap <buffer> gD         <Cmd>LspGotoDeclaration<CR>
    nnoremap <buffer> gI         <Cmd>LspGotoImpl<CR>
    nnoremap <buffer> gy         <Cmd>LspGotoTypeDef<CR>
    nnoremap <buffer> gr         <Cmd>LspShowReferences<CR>
    nnoremap <buffer> <S-F12>    <Cmd>LspShowReferences<CR>
    nnoremap <buffer> K          <Cmd>LspHover<CR>
    nnoremap <buffer> <leader>cp <Cmd>LspPeekDefinition<CR>
    nnoremap <buffer> <leader>fs <Cmd>LspDocumentSymbol<CR>
    nnoremap <buffer> <leader>fS <Cmd>LspSymbolSearch<CR>
    nnoremap <buffer> <leader>co <Cmd>LspOutline<CR>
    nnoremap <buffer> <leader>rn <Cmd>LspRename<CR>
    nnoremap <buffer> <F2>       <Cmd>LspRename<CR>
    inoremap <buffer> <C-Space>  <Cmd>call lsp#completion#LspComplete(v:true)<CR>
  endif
  nnoremap <buffer> <leader>ca <Cmd>LspCodeAction<CR>
  xnoremap <buffer> <leader>ca :LspCodeAction<CR>
  nnoremap <buffer> <leader>cf <Cmd>LspFormat<CR>
  xnoremap <buffer> <leader>cf :LspFormat<CR>
  nnoremap <buffer> <leader>cd <Cmd>LspDiag current<CR>
  nnoremap <buffer> <leader>cl <Cmd>LspDiag show<CR>
  nnoremap <buffer> ]d         <Cmd>execute v:count1 .. 'LspDiag nextWrap'<CR>
  nnoremap <buffer> [d         <Cmd>execute v:count1 .. 'LspDiag prevWrap'<CR>
  nnoremap <buffer> <F8>       <Cmd>LspDiag nextWrap<CR>
  nnoremap <buffer> <S-F8>     <Cmd>LspDiag prevWrap<CR>
endfunction

" Format on save. Languages with one canonical style always format.
" C, C++ and Python format only inside a project that configures the
" formatter, so editing a foreign file never rewrites all of it.
" :FormatOnSaveToggle switches it off and on.
let g:format_on_save = 1
let s:format_always = ['rust', 'go', 'zig', 'elixir']
let s:format_config = {
\ 'c':      ['.clang-format', '_clang-format'],
\ 'cpp':    ['.clang-format', '_clang-format'],
\ 'python': ['pyproject.toml', 'ruff.toml', '.ruff.toml'],
\ }

function! s:ShouldFormat() abort
  if !g:format_on_save || &buftype !=# '' || !exists('*lsp#lsp#ErrorCount')
    return 0
  endif
  if index(s:format_always, &filetype) >= 0
    return 1
  endif
  for l:name in get(s:format_config, &filetype, [])
    if !empty(findfile(l:name, expand('%:p:h') . ';'))
      return 1
    endif
  endfor
  return 0
endfunction

command! FormatOnSaveToggle let g:format_on_save = !g:format_on_save
      \ | echo 'format on save: ' . (g:format_on_save ? 'on' : 'off')

augroup vimrc_lsp
  autocmd!
  autocmd User LspSetup call s:LspSetup()
  autocmd User LspAttached call s:LspBufferMaps()
  autocmd User LspDiagsUpdated if exists('*lightline#update') | call lightline#update() | endif
  autocmd BufWritePre * if s:ShouldFormat() | silent! LspFormat | endif
augroup END

" Completion: Tab accepts the suggestion (first one if none is selected).
inoremap <expr> <Tab> pumvisible()
      \ ? (complete_info(['selected']).selected < 0 ? "\<C-n>\<C-y>" : "\<C-y>")
      \ : "\<Tab>"
inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"

" ---------------------------------------------------------------------------
" Find (fzf)
" ---------------------------------------------------------------------------
if executable('fd')
  " Respect .gitignore when listing files.
  let $FZF_DEFAULT_COMMAND = 'fd --type f --hidden --exclude .git'
endif
let g:fzf_vim = {}
let g:fzf_vim.preview_window = ['right,60%', 'ctrl-/']
let g:fzf_layout = { 'window': { 'width': 0.9, 'height': 0.7 } }
" ctrl-a selects all results, then Enter sends them to the quickfix list.
let g:fzf_vim.options = '--bind=ctrl-a:select-all'
" ctrl-h replaces fzf's default ctrl-x for a horizontal split.
let g:fzf_action = {
\ 'ctrl-t': 'tab split',
\ 'ctrl-h': 'split',
\ 'ctrl-v': 'vsplit',
\ }
let g:fzf_colors = {
\ 'fg':      ['fg', 'Normal'],
\ 'bg':      ['bg', 'Normal'],
\ 'hl':      ['fg', 'Comment'],
\ 'fg+':     ['fg', 'CursorLine', 'CursorColumn', 'Normal'],
\ 'bg+':     ['bg', 'CursorLine', 'CursorColumn'],
\ 'hl+':     ['fg', 'Statement'],
\ 'info':    ['fg', 'PreProc'],
\ 'border':  ['fg', 'Ignore'],
\ 'prompt':  ['fg', 'Conditional'],
\ 'pointer': ['fg', 'Exception'],
\ 'marker':  ['fg', 'Keyword'],
\ 'spinner': ['fg', 'Label'],
\ 'header':  ['fg', 'Comment'],
\ }

nnoremap <C-p>      <Cmd>Files<CR>
nnoremap <leader>ff <Cmd>Files<CR>
nnoremap <leader>fg <Cmd>GFiles<CR>
nnoremap <leader>fb <Cmd>Buffers<CR>
nnoremap <leader>fh <Cmd>History<CR>
nnoremap <leader>fr <Cmd>RG<CR>
nnoremap <leader>fw <Cmd>execute 'Rg' expand('<cword>')<CR>
nnoremap <leader>fl <Cmd>BLines<CR>
nnoremap <leader>fc <Cmd>Commands<CR>
nnoremap <leader>fk <Cmd>Maps<CR>
nnoremap <leader>ft <Cmd>Filetypes<CR>
nnoremap <leader>/  <Cmd>nohlsearch<CR>

" Replace across files:
"   :grep foo   (or <leader>fr, ctrl-a, Enter)   fills the quickfix list
"   :cdo s/foo/bar/gc | update                   replaces in each match
nnoremap ]q <Cmd>cnext<CR>
nnoremap [q <Cmd>cprevious<CR>

" ---------------------------------------------------------------------------
" Git (fugitive, gitgutter)
" ---------------------------------------------------------------------------
let g:gitgutter_map_keys = 0
let g:gitgutter_sign_priority = 5   " LSP error signs win on the same line
nnoremap <leader>gs <Cmd>Git<CR>
nnoremap <leader>gb <Cmd>Git blame<CR>
nnoremap <leader>gd <Cmd>Gvdiffsplit<CR>
nnoremap <leader>gl <Cmd>Commits<CR>
nnoremap <leader>gf <Cmd>BCommits<CR>
nmap ]h <Plug>(GitGutterNextHunk)
nmap [h <Plug>(GitGutterPrevHunk)
nmap <leader>hp <Plug>(GitGutterPreviewHunk)
nmap <leader>hs <Plug>(GitGutterStageHunk)
xmap <leader>hs <Plug>(GitGutterStageHunk)
nmap <leader>hu <Plug>(GitGutterUndoHunk)

" ---------------------------------------------------------------------------
" Explorer (NERDTree)
" ---------------------------------------------------------------------------
let g:NERDTreeShowHidden = 1
let g:NERDTreeMinimalUI = 1
nnoremap <leader>nt <Cmd>NERDTreeToggle<CR>
nnoremap <leader>nf <Cmd>NERDTreeFind<CR>

" ---------------------------------------------------------------------------
" Windows, buffers, terminal
" ---------------------------------------------------------------------------
" Splits: <C-w>v and <C-w>s. Tabs: gt, gT, :tabnew, :tabclose.
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
nnoremap ]b <Cmd>bnext<CR>
nnoremap [b <Cmd>bprevious<CR>
" Ctrl+- goes back like VS Code (Ghostty sends it as <C-_>). Forward is <C-i>.
nnoremap <C-_> <C-o>

" Toggle one terminal at the bottom, keeping the same shell.
function! s:TermToggle() abort
  let l:bufs = filter(term_list(), {_, b -> term_getstatus(b) =~# 'running'})
  if empty(l:bufs)
    botright terminal ++rows=12
  elseif bufwinnr(l:bufs[0]) > 0
    execute bufwinnr(l:bufs[0]) . 'hide'
  else
    execute 'botright sbuffer' l:bufs[0]
    resize 12
  endif
endfunction
nnoremap <C-`>      <Cmd>call <SID>TermToggle()<CR>
tnoremap <C-`>      <Cmd>call <SID>TermToggle()<CR>
nnoremap <leader>tt <Cmd>call <SID>TermToggle()<CR>

" ---------------------------------------------------------------------------
" Editing
" ---------------------------------------------------------------------------
" Ctrl+/ toggles comments (gcc / gc from the comment package).
nmap <C-/> gcc
xmap <C-/> gc

" Move lines: Option+Up/Down (needs Ghostty), or ]e / [e anywhere.
nnoremap <M-Down> <Cmd>execute 'move +' . v:count1<CR>
nnoremap <M-Up>   <Cmd>execute 'move -' . (v:count1 + 1)<CR>
xnoremap <M-Down> :<C-u>execute "'<,'>move '>+" . v:count1<CR>gv
xnoremap <M-Up>   :<C-u>execute "'<,'>move '<-" . (v:count1 + 1)<CR>gv
nnoremap ]e <Cmd>execute 'move +' . v:count1<CR>
nnoremap [e <Cmd>execute 'move -' . (v:count1 + 1)<CR>
xnoremap ]e :<C-u>execute "'<,'>move '>+" . v:count1<CR>gv
xnoremap [e :<C-u>execute "'<,'>move '<-" . (v:count1 + 1)<CR>gv

" Pasting over a selection keeps the clipboard unchanged.
xnoremap p P

" Bracket pairs. <C-G>U keeps undo and . repeat intact; typing the closing
" character steps over one that is already there.
inoremap ( ()<C-G>U<Left>
inoremap [ []<C-G>U<Left>
inoremap { {}<C-G>U<Left>
inoremap <expr> ) getline('.')[col('.') - 1] ==# ')' ? "\<C-G>U\<Right>" : ')'
inoremap <expr> ] getline('.')[col('.') - 1] ==# ']' ? "\<C-G>U\<Right>" : ']'
inoremap <expr> } getline('.')[col('.') - 1] ==# '}' ? "\<C-G>U\<Right>" : '}'
