" ~/.vimrc - minimal classic Vim 9.1 (macOS /usr/bin/vim + Ubuntu apt vim on the devbox)

set encoding=utf-8                  " even when LANG is unset (cron, SSH without locale)
scriptencoding utf-8

" --- Base -------------------------------------------------------------------
" Vim's own recommended defaults: syntax, filetype plugin indent, incsearch,
" scrolloff, restore cursor position. macOS's system vimrc skips them.
unlet! skip_defaults_vim
source $VIMRUNTIME/defaults.vim

let mapleader = ' '

" --- Options ----------------------------------------------------------------
set hidden                          " switch buffers without saving first
set ignorecase smartcase hlsearch   " case-insensitive unless capitals; highlight matches
set shortmess-=S                    " show [n/N] search count
set number relativenumber           " absolute current line, relative elsewhere
set splitright splitbelow           " new splits open right / below
set mouse=a                         " defaults.vim only enables it for xterm*
set ttimeoutlen=50                  " snappy Esc, still safe over SSH
set belloff=all                     " never beep
set wildoptions=pum,fuzzy           " popup, fuzzy :command completion
set list listchars=tab:»\ ,trail:·,nbsp:␣   " show tabs and trailing whitespace
set linebreak breakindent           " soft-wrap at word boundaries, keep indent
set expandtab shiftwidth=4 softtabstop=-1   " fallbacks; vim-sleuth adapts per file
set nojoinspaces formatoptions+=j   " J: one space after '.', drop comment leaders
set autoread                        " pick up external edits (Claude Code, git)
set noswapfile                      " no .swp prompts (unsaved edits are lost on a crash)
set undofile undodir=~/.vim/undo//
if !isdirectory(expand('~/.vim/undo')) | call mkdir(expand('~/.vim/undo'), 'p', 0700) | endif

augroup vimrc
  autocmd!
  autocmd FocusGained,BufEnter * silent! checktime
  autocmd FileType gitcommit,markdown setlocal spell spelllang=en_gb
  " don't persist undo history for temp files (commit messages, Claude prompts, sudoedit)
  autocmd BufWritePre /tmp/*,/var/tmp/*,/var/folders/*,/private/*,COMMIT_EDITMSG setlocal noundofile
augroup END

" --- Terminal: Ghostty -> tmux (:h tmux-integration) ------------------------
if !has('gui_running') && &term =~# '^\%(screen\|tmux\)'
  set ttymouse=sgr
  let &t_BE = "\e[?2004h" | let &t_BD = "\e[?2004l"   " bracketed paste
  let &t_PS = "\e[200~"   | let &t_PE = "\e[201~"
  let &t_fe = "\e[?1004h" | let &t_fd = "\e[?1004l"   " focus events
  execute "set <FocusGained>=\e[I"
  execute "set <FocusLost>=\e[O"
endif
let &t_SI = "\e[6 q"   " bar cursor in insert
let &t_SR = "\e[4 q"   " underline in replace
let &t_EI = "\e[2 q"   " block otherwise
if has('termguicolors') | set termguicolors | endif

" --- Clipboard --------------------------------------------------------------
if has('mac') && has('clipboard')
  set clipboard=unnamed             " Mac: yank/put use the system clipboard
else
  " Devbox (no +clipboard): send plain yanks to the local clipboard via OSC 52;
  " tmux (set-clipboard on) forwards it to Ghostty.
  function! s:Osc52() abort
    if v:event.operator !=# 'y' || v:event.regname !=# '' | return | endif
    let text = join(v:event.regcontents, "\n") . (v:event.regtype ==# 'V' ? "\n" : '')
    call echoraw("\e]52;c;" . system('base64 | tr -d "\n"', text) . "\x07")
  endfunction
  autocmd vimrc TextYankPost * call s:Osc52()
endif

" --- Built-in packages (silent! where newer than the devbox's Vim) ----------
packadd! matchit                    " % jumps across if/else/endif, HTML tags
silent! packadd hlyank              " briefly highlight yanked text
silent! packadd comment             " gc / gcc to comment

" --- Plugins (vim-plug; installed by dot_files.sh / remote/bootstrap.sh) -----
" Plain vim still works if vim-plug isn't installed yet.
if filereadable(expand('~/.vim/autoload/plug.vim'))
  call plug#begin('~/.vim/plugged')
  Plug 'joshdick/onedark.vim'         " theme closest to VS Code's One Dark Pro
  Plug 'junegunn/fzf'                 " Vim glue only; binary from brew / release tarball
  Plug 'junegunn/fzf.vim'             " :Files :Rg :Buffers :History
  Plug 'tpope/vim-surround'           " cs / ds / ys
  Plug 'tpope/vim-repeat'             " . repeats surround
  Plug 'tpope/vim-sleuth'             " detect indentation (also reads .editorconfig)
  if !isdirectory($VIMRUNTIME . '/pack/dist/opt/comment')
    Plug 'tpope/vim-commentary'       " gc where the built-in is missing
  endif
  call plug#end()
endif

" --- Theme ------------------------------------------------------------------
let g:onedark_terminal_italics = 1  " italic comments, as in One Dark Pro
let g:onedark_hide_endofbuffer = 1  " no '~' past end of file
let g:onedark_color_overrides = {
\ 'comment_grey': { 'gui': '#7F848E', 'cterm': '102', 'cterm16': '7' }
\}                                  " One Dark Pro's comment colour
try
  colorscheme onedark
catch /^Vim\%((\a\+)\)\=:E185/
  colorscheme habamax               " bundled fallback until plugins are installed
endtry

set laststatus=2
let &statusline = ' %f %m%r%h%w%=%y  %l:%c  %p%% '

" --- Keymaps ----------------------------------------------------------------
nnoremap <leader>f <Cmd>Files<CR>
nnoremap <leader>g <Cmd>Rg<CR>
nnoremap <leader>b <Cmd>Buffers<CR>
nnoremap <leader>h <Cmd>History<CR>
nnoremap <silent> <C-L> :nohlsearch<CR><C-L>
