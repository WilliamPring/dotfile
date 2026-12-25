" ============================================================
" Core
" ============================================================
set nocompatible
set encoding=utf-8
filetype indent plugin on
syntax on

" ============================================================
" Appearance
" ============================================================
set number
set relativenumber          " relative numbers for fast j/k jumps
set cursorline
set colorcolumn=100
set laststatus=2
set ruler
set showcmd
set wildmenu
set wildmode=longest:full,full
set scrolloff=8             " keep 8 lines above/below cursor
set sidescrolloff=5
set signcolumn=yes          " always show gutter (no layout jump)

" ============================================================
" Search
" ============================================================
set hlsearch
set incsearch
set ignorecase
set smartcase               " case-sensitive when capitals used
nnoremap <C-L> :nohlsearch<CR><C-L>

" ============================================================
" Editing
" ============================================================
set hidden
set backspace=indent,eol,start
set autoindent
set smartindent
set nostartofline
set confirm
set mouse=a
set clipboard=unnamedplus   " system clipboard
set visualbell
set t_vb=
set cmdheight=1
set updatetime=300
set notimeout ttimeout ttimeoutlen=200

" Undo persistence across sessions
set undofile
set undodir=~/.vim/undo//
set undolevels=1000

" No swap clutter
set noswapfile
set nobackup
set nowritebackup

" ============================================================
" Indentation — defaults (overridden per filetype below)
" ============================================================
set expandtab
set shiftwidth=4
set softtabstop=4
set shiftround

" ============================================================
" Filetype overrides
" ============================================================
augroup filetypes
  autocmd!
  " YAML / k8s manifests — always 2 spaces
  autocmd FileType yaml,yml setlocal shiftwidth=2 softtabstop=2 expandtab
  " Shell scripts
  autocmd FileType sh,bash setlocal shiftwidth=2 softtabstop=2 expandtab
  " Markdown — wrap at 80
  autocmd FileType markdown setlocal textwidth=80 wrap
  " TypeScript / JavaScript — 2 spaces, always
  autocmd FileType typescript,typescriptreact,javascript,javascriptreact
        \ setlocal shiftwidth=2 softtabstop=2 expandtab
  " JSON (tsconfig, package.json, etc.) — 2 spaces
  autocmd FileType json setlocal shiftwidth=2 softtabstop=2 expandtab
  " Go — real tabs
  autocmd FileType go setlocal noexpandtab shiftwidth=4 tabstop=4
  " Trim trailing whitespace on save (except markdown)
  autocmd BufWritePre * if &ft !=# 'markdown' | :%s/\s\+$//e | endif
augroup END

" ============================================================
" TypeScript / JavaScript file extensions
" ============================================================
augroup ts_js_filetypes
  autocmd!
  autocmd BufNewFile,BufRead *.ts   setlocal filetype=typescript
  autocmd BufNewFile,BufRead *.tsx  setlocal filetype=typescriptreact
  autocmd BufNewFile,BufRead *.js   setlocal filetype=javascript
  autocmd BufNewFile,BufRead *.jsx  setlocal filetype=javascriptreact
  autocmd BufNewFile,BufRead *.mjs  setlocal filetype=javascript
  autocmd BufNewFile,BufRead *.cjs  setlocal filetype=javascript
  " package.json, tsconfig, etc.
  autocmd BufNewFile,BufRead tsconfig*.json setlocal filetype=jsonc
  autocmd BufNewFile,BufRead .eslintrc*     setlocal filetype=json
  autocmd BufNewFile,BufRead .prettierrc*   setlocal filetype=json
augroup END

" ============================================================
" File finding (no fzf needed)
" ============================================================
set path+=**
set wildignore+=*/.git/*,*/node_modules/*,*/__pycache__/*,*.pyc

" ============================================================
" Leader
" ============================================================
let mapleader = " "

" ============================================================
" Buffer / window navigation
" ============================================================
nnoremap <Leader>b :ls<CR>:b<Space>
nnoremap <Tab>     :bnext<CR>
nnoremap <S-Tab>   :bprevious<CR>
nnoremap <Leader>d :bd<CR>

" Splits — open and jump
nnoremap <Leader>v :vsplit<CR>
nnoremap <Leader>s :split<CR>
nnoremap <C-h>     <C-w>h
nnoremap <C-j>     <C-w>j
nnoremap <C-k>     <C-w>k
nnoremap <C-l>     <C-w>l
nnoremap <C-Left>  <C-w>h
nnoremap <C-Right> <C-w>l

" Resize splits with arrow keys
nnoremap <Leader><Up>    :resize +5<CR>
nnoremap <Leader><Down>  :resize -5<CR>
nnoremap <Leader><Left>  :vertical resize -5<CR>
nnoremap <Leader><Right> :vertical resize +5<CR>

" ============================================================
" File navigation
" ============================================================
nnoremap <Leader>e :Explore<CR>
nnoremap <Leader>f :find<Space>

" ============================================================
" Quick editing
" ============================================================
" Stay in visual mode after indent
vnoremap < <gv
vnoremap > >gv

" Move lines up/down
nnoremap <A-j> :m .+1<CR>==
nnoremap <A-k> :m .-2<CR>==
vnoremap <A-j> :m '>+1<CR>gv=gv
vnoremap <A-k> :m '<-2<CR>gv=gv

" Y yanks to end of line (consistent with D, C)
nnoremap Y y$

" Paste without overwriting register
xnoremap <Leader>p "_dP

" Delete without yanking
nnoremap <Leader>x "_d
vnoremap <Leader>x "_d

" ============================================================
" Quick save / quit
" ============================================================
nnoremap <Leader>w :w<CR>
nnoremap <Leader>q :q<CR>
nnoremap <Leader>Q :qa!<CR>

" ============================================================
" Search / replace word under cursor
" ============================================================
nnoremap <Leader>r :%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>

" ============================================================
" Netrw (built-in file browser)
" ============================================================
let g:netrw_banner    = 0
let g:netrw_liststyle = 3   " tree view
let g:netrw_winsize   = 25


" ============================================================
" ALE — linting + formatting
" ============================================================
let g:ale_fix_on_save = 1
let g:ale_lint_on_save = 1
let g:ale_lint_on_text_changed = 'never'
let g:ale_lint_on_insert_leave = 0

let g:ale_fixers = {
\  '*':               ['remove_trailing_lines', 'trim_whitespace'],
\  'typescript':      ['prettier', 'eslint'],
\  'typescriptreact': ['prettier', 'eslint'],
\  'javascript':      ['prettier', 'eslint'],
\  'javascriptreact': ['prettier', 'eslint'],
\  'json':            ['prettier'],
\  'go':              ['gofmt', 'goimports'],
\  'python':          ['black', 'isort'],
\  'yaml':            ['prettier'],
\}

let g:ale_use_global_executables = 0
let g:ale_sign_error             = 'x'
let g:ale_sign_warning           = '!'
let g:ale_echo_msg_format        = '[%linter%] %s [%severity%]'
let g:ale_virtualtext_cursor     = 'disabled'

nnoremap <Leader>an :ALENextWrap<CR>
nnoremap <Leader>ap :ALEPreviousWrap<CR>
nnoremap <Leader>af :ALEFix<CR>
nnoremap <Leader>ai :ALEInfo<CR>
nnoremap <Leader>ad :ALEDetail<CR>

" ============================================================
" coc.nvim — autocomplete + IntelliSense
" ============================================================
let g:coc_config_home = expand('~/.config/vim')
" Tell ALE not to use tsserver since coc handles it
let g:ale_linters = {
\  'typescript':      ['eslint'],
\  'typescriptreact': ['eslint'],
\  'javascript':      ['eslint'],
\  'javascriptreact': ['eslint'],
\  'go':              ['golangci-lint', 'govet'],
\  'python':          ['flake8', 'mypy'],
\}

" Tab to select autocomplete, CR to confirm
inoremap <silent><expr> <Tab>
      \ pumvisible() ? "\<C-n>" :
      \ "\<Tab>"
inoremap <silent><expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
inoremap <silent><expr> <CR> pumvisible() ? coc#_select_confirm() : "\<CR>"

" Navigate diagnostics
nmap <silent> [g <Plug>(coc-diagnostic-prev)
nmap <silent> ]g <Plug>(coc-diagnostic-next)

" Go to
nmap <silent> gd <Plug>(coc-definition)
nmap <silent> gy <Plug>(coc-type-definition)
nmap <silent> gi <Plug>(coc-implementation)
nmap <silent> gr <Plug>(coc-references)

" Hover docs (K like man pages)
nnoremap <silent> K :call CocActionAsync('doHover')<CR>

" Rename symbol
nmap <Leader>rn <Plug>(coc-rename)

" Code actions (fix suggestions)
nmap <Leader>ca <Plug>(coc-codeaction-cursor)
vmap <Leader>ca <Plug>(coc-codeaction-selected)

" Show all diagnostics
nnoremap <silent> <Leader>cd :<C-u>CocList diagnostics<CR>

" Highlight symbol under cursor on hold
autocmd CursorHold * silent call CocActionAsync('highlight')

" coc status in statusline
set statusline=
set statusline+=\ %f
set statusline+=\ %m%r%h%w
set statusline+=\ %{coc#status()}
set statusline+=%=
set statusline+=\ %y
set statusline+=\ %{&fileencoding}
set statusline+=\ %l:%c
set statusline+=\ %p%%\

" ============================================================
" TypeScript / JavaScript shortcuts
" ============================================================
" console.log word under cursor
nnoremap <Leader>cl yiwoConsole.log('<C-r>":', <C-r>");<Esc>
" console.log visual selection
vnoremap <Leader>cl yoconsole.log('<C-r>":', <C-r>");<Esc>

" Jump to matching bracket/brace (useful in nested TS generics)
nnoremap <Leader>% %

" Fold by indent (great for deeply nested TS/JSX)
nnoremap <Leader>zi :setlocal foldmethod=indent<CR>zR
nnoremap <Leader>zs :setlocal foldmethod=syntax<CR>zR
set foldlevelstart=99       " open all folds by default

" ============================================================
" Autocomplete popup colors
" ============================================================
augroup popup_colors
  autocmd!
  autocmd ColorScheme,VimEnter * call s:SetPopupColors()
augroup END

function! s:SetPopupColors()
  " Popup menu background + text
  highlight Pmenu      ctermbg=235 ctermfg=252 guibg=#1e1e2e guifg=#cdd6f4
  " Selected item — bright so it stands out
  highlight PmenuSel   ctermbg=33  ctermfg=0   guibg=#89b4fa guifg=#1e1e2e cterm=bold gui=bold
  " Scrollbar
  highlight PmenuSbar  ctermbg=238             guibg=#313244
  highlight PmenuThumb ctermbg=245             guibg=#585b70
  " coc float + selected
  highlight CocFloating ctermbg=235            guibg=#1e1e2e
  highlight CocMenuSel  ctermbg=33  ctermfg=0  guibg=#89b4fa guifg=#1e1e2e cterm=bold gui=bold
endfunction

call s:SetPopupColors()

" ============================================================
" Misc
" ============================================================
" Open vimrc quickly
nnoremap <Leader>, :e $MYVIMRC<CR>

" Source vimrc without restart
nnoremap <Leader>. :source $MYVIMRC<CR>

" Show current file path
nnoremap <Leader>P :echo expand('%:p')<CR>

" Create undo dir if missing
if !isdirectory(expand('~/.vim/undo'))
  call mkdir(expand('~/.vim/undo'), 'p')
endif
