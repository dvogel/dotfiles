vim9script

import "cmdmenu.vim"

var rcotBin = "/home/dvogel/devel/rcot/target/debug/rcot"

def BuildFzfColorSpec(): string
    # TODO: I should probably map to vim color scheme names through
    # v:colornames
    return "--color bg:#1b1b1b,fg:#a0a0a0,current-fg:#c6d80e:regular,gutter:#1b1b1b,pointer:#c6d80e:dim,hl:#cb3725,hl+:#cb3725:regular,prompt:#c6d80e"
enddef

def BuildFzfFdCommand(binName: string): string
    return binName .. " -t f -e rs --one-file-system"
enddef

def BuildFzfDefaultCommand(): string
    if executable("fd")
        return BuildFzfFdCommand("fd")
    elseif executable("fdfind")
        return BuildFzfFdCommand("fdfind")
    else
        throw "Cannot find fd"
    endif
enddef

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
            if has_key(path, "text") && path.text != v:null
                accum ..= "(" .. path.text .. ")"
            endif
            idx += 1
        endfor
        echo accum
    else
        echo "No path from rcot"
    endif
enddef

def MoveFunctionToDestinationFile(funcName: string, srcFile: string, selectedFile: string): void
    echo "Would run: rcot move-function " .. funcName .. " '" .. srcFile .. "' '" .. selectedFile .. "'"
enddef

def SelectDestinationFile(Callback: func, options: dict<any>): void
    var bufId: number
    bufId = term_start("fzf " .. BuildFzfColorSpec(), {
        "term_name": "rcot: select destination file",
        "term_finish": "open",
        "env": {
            "FZF_DEFAULT_COMMAND": BuildFzfDefaultCommand()
        },
        "exit_cb": (job: job, exitCode: number) => {
            while job_status(job) == "run"
                term_wait(bufId, 50)
                sleep 50m
            endwhile
            term_wait(bufId, 50)
            var selectedFile = getbufoneline(bufId, 1)
            close
            if len(selectedFile) == 0
                echo "No file selected"
                return
            elseif filereadable(selectedFile) == 0
                echo "Selected file could not be found: " .. string(selectedFile)
            else
                echo "Selected file: " .. string(selectedFile)
            endif
            Callback(selectedFile)
        }
    })
enddef

def SelectSpan(bufnr: number, pathSeg: dict<any>, options: dict<any>): void
    var start = [bufnr(), pathSeg.start.line, pathSeg.start.column, 0]
    var end = [bufnr(), pathSeg.end.line, pathSeg.end.column, 0]
    call setpos('.', start)
    normal! v
    call setpos('.', end)
enddef

def ShowRcotSelectMenu(path: list<dict<any>>, options: dict<any>): void
    var rcotSelectMenu = []

    for pathSeg in path
        extend(rcotSelectMenu, [
            [
                pathSeg.label,
                function("SelectSpan", [
                    bufnr(),
                    pathSeg
                ])
            ]
        ])
    endfor

    if len(rcotSelectMenu) > 0
        cmdmenu.ShowCmdMenu("RCOT: Select", rcotSelectMenu, {})
    endif
enddef

def ShowRcotMenu(msg: dict<any>): void
    var rcotMenu = []

    if len(msg.path) > 0
        extend(rcotMenu, [
            [
                "Select",
                function("ShowRcotSelectMenu", [
                    msg.path
                ])
            ]
        ])
    endif

    for pathSeg in msg.path
        if pathSeg.label == "ItemFn" && pathSeg.text != v:null
            extend(rcotMenu, [
                [
                    "Move function",
                    function("SelectDestinationFile", [
                            function(MoveFunctionToDestinationFile, [
                                pathSeg.text,
                                expand("%")
                            ])
                    ])
                ]
            ])
        endif
    endfor

    if len(rcotMenu) > 0
        cmdmenu.ShowCmdMenu("RCOT", rcotMenu, {})
    endif
enddef

command! RcotCursorPath RunRcotCursorPath(PrintRcotCursorPath)
command! RcotMenu RunRcotCursorPath(ShowRcotMenu)
