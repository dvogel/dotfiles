vim9script

import "cmdmenu.vim"

var rcotBin = "/home/dvogel/devel/rcot/target/debug/rcot"

def RunRcotCursorPath(Callback: func): void
    job_start(
        [rcotBin, "cursor-path", "--json", expand("%"), line("."), col(".")],
        {
            "stoponexit": "term",
            "out_mode": "nl",
            "err_mode": "nl",
            "in_io": "null",
            "out_io": "pipe",
            "err_io": "pipe",
            "out_cb": (chan: channel, ln: any) => {
                var msg = json_decode(ln)
                Callback(msg)
            },
            "err_cb": (chan: channel, msg: any) => {
                echomsg "rcot err_cb: " .. string(msg)
            }
        })
enddef

def PrintRcotCursorPath(msg: dict<any>): void
    if len(msg.path) > 0
        var accum = ""
        var idx = 0
        for path in msg.path
            if idx > 0
                accum ..= " -> "
            endif
            accum ..= path.label
            idx += 1
        endfor
        echo accum
    else
        echo "No path from rcot"
    endif
enddef

def ShowRcotMenu(msg: dict<any>): void
    var rcotMenu = []

    for pathSeg in msg.path
        if pathSeg.label == "ItemFn"
            extend(rcotMenu, [["Move function", "RcotMoveFunction"]])
        endif
    endfor

    if len(rcotMenu) > 0
        cmdmenu.ShowCmdMenu("RCOT", rcotMenu, {})
    endif
enddef

command! RcotCursorPath RunRcotCursorPath(PrintRcotCursorPath)
command! RcotMenu RunRcotCursorPath(ShowRcotMenu)
