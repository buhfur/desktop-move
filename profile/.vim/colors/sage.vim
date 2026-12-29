" Sage — shared by Vim and Neovim. cterm colors are 256-color fallbacks.
set background=dark
highlight clear
if exists('syntax_on')
  syntax reset
endif
let g:colors_name = 'sage'

hi Normal       guifg=#dce5d6 guibg=#202821 ctermfg=188 ctermbg=235
hi Comment      guifg=#93a38f ctermfg=109 gui=italic cterm=italic
hi Constant     guifg=#d8c38e ctermfg=180
hi String       guifg=#b9cf9f ctermfg=151
hi Identifier   guifg=#c5d3bf ctermfg=151
hi Function     guifg=#95c3ad ctermfg=115
hi Statement    guifg=#afc99e ctermfg=150 gui=bold cterm=bold
hi Type         guifg=#9bbac4 ctermfg=109
hi PreProc      guifg=#c3abc3 ctermfg=181
hi Special      guifg=#d7b69c ctermfg=180
hi Delimiter    guifg=#b4c2b0 ctermfg=145
hi Underlined   guifg=#95c3ad ctermfg=115 gui=underline cterm=underline
hi Todo         guifg=#202821 guibg=#d8c38e ctermfg=235 ctermbg=180
hi Error        guifg=#202821 guibg=#df9990 ctermfg=235 ctermbg=174

hi CursorLine   guibg=#29332b ctermbg=236 cterm=NONE
hi LineNr       guifg=#849583 ctermfg=102
hi CursorLineNr guifg=#c7dfb5 ctermfg=151 gui=bold cterm=bold
hi Visual       guifg=#eef3e9 guibg=#455b46 ctermfg=255 ctermbg=65
hi Search       guifg=#202821 guibg=#d8c38e ctermfg=235 ctermbg=180
hi IncSearch    guifg=#202821 guibg=#c7dfb5 ctermfg=235 ctermbg=151
hi StatusLine   guifg=#202821 guibg=#afc99e ctermfg=235 ctermbg=150 gui=bold cterm=bold
hi StatusLineNC guifg=#b4c2b0 guibg=#303b32 ctermfg=145 ctermbg=237 gui=NONE cterm=NONE
hi VertSplit    guifg=#465348 guibg=#202821 ctermfg=239 ctermbg=235 gui=NONE cterm=NONE
hi Pmenu        guifg=#dce5d6 guibg=#303b32 ctermfg=188 ctermbg=237
hi NonText      guifg=#6c7c6e ctermfg=243
hi ErrorMsg     guifg=#df9990 ctermfg=174
hi WarningMsg   guifg=#d8c38e ctermfg=180
hi DiffAdd      guifg=#c7dfb5 guibg=#344938 ctermfg=151 ctermbg=22
hi DiffDelete   guifg=#df9990 guibg=#4a3534 ctermfg=174 ctermbg=52
hi DiffChange   guifg=#b5d3dd guibg=#34454a ctermfg=152 ctermbg=23
hi DiffText     guifg=#202821 guibg=#9bbac4 ctermfg=235 ctermbg=109
hi! link TabLine StatusLineNC
hi! link TabLineFill StatusLineNC
hi! link TabLineSel StatusLine
hi! link PmenuSel StatusLine
hi! link MatchParen IncSearch
hi! link Folded Pmenu
hi! link SignColumn Normal
hi! link WinSeparator VertSplit
hi! link NormalFloat Pmenu
hi! link FloatBorder Function
hi! link DiagnosticError ErrorMsg
hi! link DiagnosticWarn WarningMsg
hi! link DiagnosticInfo Type
hi! link DiagnosticHint Function
