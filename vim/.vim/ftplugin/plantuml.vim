vim9script

syntax sync fromstart

setlocal expandtab
setlocal shiftwidth=4
setlocal tabstop=4
setlocal autoindent
setlocal commentstring='\ %s

import "cmdmenu.vim"

def BufferIsEmpty(): bool
    return line('$') == 1 && len(getline(1)) == 0
enddef

def AddPlantUmlStartingSnippet(ifEmpty: bool): void
    if ifEmpty == v:true && BufferIsEmpty() == v:false
        return
    endif

    appendbufline(bufnr(), 0, "@startuml")
    appendbufline(bufnr(), 1, "@enduml")
enddef

command! -buffer AddPlantUmlStartingSnippet call AddPlantUmlStartingSnippet(v:true)

augroup PlantUmlCmds
    autocmd!
    autocmd BufReadPost *.plantuml AddStartingSnippet
augroup END
