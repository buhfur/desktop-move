syntax on
set tabstop=2

" found from
" https://stackoverflow.com/questions/65076/how-do-i-set-up-vim-autoindentation-properly-for-editing-python-files
set showmatch
set ts=4
set sts=4
set sw=4
set autoindent
set smartindent
set smarttab
set expandtab
set autoread

if exists('+termguicolors')
    set termguicolors
endif
colorscheme sage
set breakindent
set breakindentopt=shift:2
"make completion more aware
set infercase
set wildmenu
set wildmode=full
set ai
set relativenumber
set number
set hlsearch
set ruler
"normal bindings
nnoremap ;w :w<CR>
"nnoremap ;q :q<CR>
nnoremap qq :wq<CR>
nnoremap vc :vs ~/.vimrc<CR>
nnoremap <return> :noh<return><esc>
nnoremap cp :call CompileRunGcc()<CR>
nnoremap <C-h> :tabprevious<CR>
nnoremap <C-l> :tabnext<CR>
nnoremap ZZ :q!<CR>
"nnoremap <C-h> :RandomColorScheme<CR>

"Disable Ranger default keybinding and rebind
let g:ranger_map_keys = 0
map tt :Ranger<CR>

func! CompileRunGcc()
        exec "w"
        exec "!clear"
        if &filetype == 'c'
        exec "!gcc -g % -o %<"
        exec "!time ./%<"
        elseif &filetype == 'cpp'
        exec "!g++ % -o %<"
        exec "!time ./%<"
        elseif &filetype == 'java'
        exec "!time java -cp %:p:h %:t:r"
        elseif &filetype == 'sh'
        exec "!time bash %"
        elseif &filetype == 'python'
        exec "!time python3 %"
        elseif &filetype == 'html'
        exec "!firefox % &"
        elseif &filetype == 'go'
        exec "!go build %<"
        exec "!time go run %"
        elseif &filetype == 'md'
        exec "!pandoc % -f markdown -t html > %.html"
        exec "!firefox %.html"
        exec "!rm %.html"
        elseif &filetype == 'lua'
        exec "!time lua %"
        endif
endfunc

let data_dir = has('nvim') ? stdpath('data') . '/site' : '~/.vim'
if !empty(glob(data_dir . '/autoload/plug.vim'))
call plug#begin()
        Plug 'https://github.com/ap/vim-css-color'
        Plug 'https://github.com/tpope/vim-commentary' " For Commenting gcc & gc
        Plug 'honza/vim-snippets'
        Plug 'tmsvg/pear-tree'
        " let Vundle manage Vundle, required
        Plug 'grvcoelho/vim-javascript-snippets'
        Plug 'xolox/vim-colorscheme-switcher'
        Plug 'xolox/vim-misc'
        Plug 'francoiscabrol/ranger.vim'
        " auto-closing paired chars
        Plug 'ZhiyuanLck/smart-pairs'

call plug#end()
endif

inoremap jj <ESC>


" TODO: uncomment this line if completion plugins are not working
"noremap {<CR> {<CR>}<C-o>O
