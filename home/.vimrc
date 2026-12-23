" ~/.vimrc — shared between Arch and macOS.
" Plugins are managed by vim-plug, which installs itself on first launch.
" Leader is <Space>. Key reference at the bottom of this file.

set nocompatible
let mapleader = " "
let maplocalleader = " "

"------------------------------------------------------------
" Plugins {{{1

let s:plug = expand('~/.vim/autoload/plug.vim')
if empty(glob(s:plug)) && executable('curl')
  silent execute '!curl -fsLo ' . s:plug . ' --create-dirs '
        \ . 'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
  autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
endif

if filereadable(s:plug)
  call plug#begin('~/.vim/plugged')
  " Navigation
  Plug 'junegunn/fzf'                     " uses the fzf binary on PATH
  Plug 'junegunn/fzf.vim'                 " :Files :Rg :Buffers ...
  Plug 'christoomey/vim-tmux-navigator'   " C-h/j/k/l across vim splits + tmux panes
  " Editing
  Plug 'tpope/vim-surround'               " cs"' ds( ysiw]
  Plug 'tpope/vim-commentary'             " gcc / gc{motion}
  Plug 'tpope/vim-repeat'                 " . works with plugin maps
  Plug 'tpope/vim-sleuth'                 " detect indent per file
  " Git
  Plug 'tpope/vim-fugitive'
  Plug 'airblade/vim-gitgutter'
  " LSP + completion (:LspInstallServer in a buffer to add a language server)
  Plug 'prabirshrestha/vim-lsp'
  Plug 'mattn/vim-lsp-settings'
  Plug 'prabirshrestha/asyncomplete.vim'
  Plug 'prabirshrestha/asyncomplete-lsp.vim'
  " Look
  Plug 'catppuccin/vim', { 'as': 'catppuccin' }
  call plug#end()
else
  filetype plugin indent on
  syntax on
endif

"------------------------------------------------------------
" Options {{{1

set hidden confirm
set wildmenu wildmode=longest:full,full
set showcmd
set hlsearch incsearch ignorecase smartcase
set backspace=indent,eol,start
set autoindent nostartofline
set ruler laststatus=2
set visualbell t_vb=
set mouse=a
set number relativenumber
set cursorline
set scrolloff=8 sidescrolloff=8
set signcolumn=yes
set updatetime=300
set splitright splitbelow
set timeout timeoutlen=500 ttimeout ttimeoutlen=10
set shortmess+=c

" 4-space indent by default (vim-sleuth adjusts per file)
set shiftwidth=4 softtabstop=4 expandtab

" Yank/paste through the system clipboard
if has('clipboard')
  if has('unnamedplus')
    set clipboard=unnamed,unnamedplus
  else
    set clipboard=unnamed
  endif
endif

" Persistent undo; keep swap/backup files out of the working tree
let s:data = expand('~/.vim/data')
for s:d in ['undo', 'swap', 'backup']
  if !isdirectory(s:data . '/' . s:d)
    call mkdir(s:data . '/' . s:d, 'p', 0700)
  endif
endfor
let &undodir   = s:data . '/undo//'
let &directory = s:data . '/swap//'
let &backupdir = s:data . '/backup//'
set undofile

" Cursor: bar in insert, underline in replace, block in normal
let &t_SI = "\e[6 q"
let &t_SR = "\e[4 q"
let &t_EI = "\e[2 q"

" True colour only where the terminal supports it (kitty, iTerm; not urxvt)
if has('termguicolors') && $COLORTERM =~# 'truecolor\|24bit'
  if &term =~# 'tmux\|screen'
    let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
    let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
  endif
  set termguicolors
endif
silent! colorscheme catppuccin_mocha

set statusline=\ %f\ %m%r%h%w
set statusline+=%=%{exists('*FugitiveHead')&&FugitiveHead()!=''?'\ '.FugitiveHead().'\ ':''}
set statusline+=\ %y\ %l:%c\ %p%%\

let g:netrw_banner = 0
let g:netrw_liststyle = 3

"------------------------------------------------------------
" Mappings {{{1

nnoremap Y y$
nnoremap <leader>w :w<CR>
nnoremap <leader>q :q<CR>
nnoremap <silent> <leader>/ :nohlsearch<CR>
nnoremap <leader>e :Explore<CR>

" Keep cursor centred when jumping
nnoremap n nzzzv
nnoremap N Nzzzv
nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz

" Visual: move lines, keep selection on indent, paste without clobbering
xnoremap J :m '>+1<CR>gv=gv
xnoremap K :m '<-2<CR>gv=gv
xnoremap < <gv
xnoremap > >gv
xnoremap <leader>p "_dP

" Buffers / quickfix
nnoremap <silent> ]b :bnext<CR>
nnoremap <silent> [b :bprevious<CR>
nnoremap <silent> ]q :cnext<CR>
nnoremap <silent> [q :cprevious<CR>
nnoremap <silent> <leader>bd :bdelete<CR>

" fzf (respects $FZF_DEFAULT_COMMAND from .zshrc)
nnoremap <leader>ff :Files<CR>
nnoremap <leader>fg :Rg<CR>
nnoremap <leader>fb :Buffers<CR>
nnoremap <leader>fh :History<CR>
nnoremap <leader>fl :BLines<CR>
nnoremap <leader>fw :Rg <C-r><C-w><CR>

" Git
nnoremap <leader>gs :Git<CR>
nnoremap <leader>gb :Git blame<CR>
nnoremap <leader>gd :Gdiffsplit<CR>
nnoremap <leader>gl :Git log --oneline<CR>
" ]c / [c jump between hunks (gitgutter), <leader>hp previews, <leader>hu undoes

" LSP: buffer-local maps once a server attaches
function! s:on_lsp_buffer_enabled() abort
  setlocal omnifunc=lsp#complete
  nmap <buffer> gd <plug>(lsp-definition)
  nmap <buffer> gr <plug>(lsp-references)
  nmap <buffer> gi <plug>(lsp-implementation)
  nmap <buffer> gy <plug>(lsp-type-definition)
  nmap <buffer> K  <plug>(lsp-hover)
  nmap <buffer> [g <plug>(lsp-previous-diagnostic)
  nmap <buffer> ]g <plug>(lsp-next-diagnostic)
  nmap <buffer> <leader>rn <plug>(lsp-rename)
  nmap <buffer> <leader>ca <plug>(lsp-code-action-float)
  nmap <buffer> <leader>lf <plug>(lsp-document-format)
endfunction
augroup lsp_install
  autocmd!
  autocmd User lsp_buffer_enabled call s:on_lsp_buffer_enabled()
augroup END
let g:lsp_diagnostics_echo_cursor = 1

" Completion popup: Tab/S-Tab to cycle, Enter to accept
inoremap <expr> <Tab>   pumvisible() ? "\<C-n>" : "\<Tab>"
inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
inoremap <expr> <CR>    pumvisible() ? "\<C-y>" : "\<CR>"

"------------------------------------------------------------
" Key reference {{{1
"
"   <C-h/j/k/l>    move between splits AND tmux panes
"   <Space>ff/fg   find file / ripgrep project     <Space>fb  buffers
"   <Space>fw      ripgrep word under cursor       <Space>fh  recent files
"   <Space>gs      git status (fugitive)           ]c / [c    next/prev hunk
"   gd gr gi K     LSP definition/refs/impl/hover  <Space>rn  rename
"   gcc            comment line                    cs"'       change surround
"   <Space>/       clear search highlight          <Space>e   file explorer
"
" vim: foldmethod=marker
