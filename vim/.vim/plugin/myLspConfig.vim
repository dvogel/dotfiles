function! ToggleLspOption(optName) abort
    let l:opts = LspOptionsGet()
    if has_key(l:opts, a:optName)
        if l:opts[a:optName]
            let l:opts[a:optName] = v:false
        else
            let l:opts[a:optName] = v:true
        endif
        call LspOptionsSet(l:opts)
    endif
endfunction

" Wraps our options to make them easier to update.
function! SetLspOptionsAgain() abort
    call LspOptionsSet(#{
                \   aleSupport: v:false,
                \   autoComplete: v:false,
                \   autoHighlight: v:false,
                \   autoHighlightDiags: v:true,
                \   autoPopulateDiags: v:true,
                \   completionMatcher: 'case',
                \   completionTextEdit: v:true,
                \   completionKinds: {},
                \   customCompletionKinds: v:false,
                \   diagSignErrorText: 'E>',
                \   diagSignInfoText: 'I>',
                \   diagSignHintText: 'H>',
                \   diagSignWarningText: 'W>',
                \   diagVirtualTextAlign: 'above',
                \   echoSignature: v:true,
                \   hideDisabledCodeActions: v:false,
                \   highlightDiagInline: v:false,
                \   hoverInPreview: v:true,
                \   ignoreMissingServer: v:false,
                \   incrementalSync: v:false,
                \   keepFocusInReferences: v:false,
                \   noNewlineInCompletion: v:true,
                \   omniComplete: v:true,
                \   outlineOnRight: v:true,
                \   outlineWinSize: 40,
                \   showDiagInBalloon: v:true,
                \   showDiagInPopup: v:true,
                \   showDiagOnStatusLine: v:true,
                \   showDiagWithSign: v:true,
                \   showDiagWithVirtualText: v:false,
                \   showInlayHints: v:true,
                \   showSignature: v:true,
                \   snippetSupport: v:false,
                \   ultisnipsSupport: v:false,
                \   usePopupInCodeAction: v:true,
                \   useQuickfixForLocations: v:true,
                \   useBufferCompletion: v:true,
                \   bufferCompletionTimeout: 200,
                \ })
endfunction
augroup LspInit
    " autocmd VimEnter * call SetLspOptionsAgain()
    " autocmd BufReadPre *.go,*.rs,*.js,*.ts call SetLspOptionsAgain()
augroup END
nmap <silent> <C-S-i> :call ToggleLspOption("highlightDiagInline") \| :echo "Inline type hints will change after the next save."<CR>

call SetLspOptionsAgain()
if executable('gopls')
    call LspAddServer([#{
                \    name: 'go',
                \    filetype: ['go'],
                \    path: exepath('gopls'),
                \    args: [],
                \    syncInit: v:true
                \  }])
endif

if executable('rust-analyzer')
    let rustAnalyzerExePath = exepath('rust-analyzer')
    let initializationOptions = {
                \        "rust-analyzer.completion.autoimport.enable": v:true,
                \        "rust-analyzer.check.ignore": ["unused_imports", "unused_variables"],
                \        "rust-analyzer.check.targets": ["aarch64-apple-darwin", "aarch64-unknown-linux-musl"],
                \        "rust-analyzer.references.excludeImports": v:true,
                \        "rust-analyzer.references.excludeTests": v:true,
                \    }

    if executable('rust-analyzer-wrapper.sh')
        let rustAnalyzerExePath = exepath('rust-analyzer-wrapper.sh')
        let initializationOptions = json_decode(system(rustAnalyzerExePath . " --initialization-options"))
        echomsg
    endif

    let cmdlineArgs = ['-v', '-v', '-v', '--log-file', getenv('HOME') . "/tmp/rust-analyzer.log"]
    " let configPath = getenv('HOME') . "/rust-analyzer.cargo.config.toml"
    " if filereadable(configPath)
    "     call extend(cmdlineArgs, ['--config-path', shellescape(configPath)])
    " endif
    call LspAddServer([#{
                \    name: 'rustlang',
                \    filetype: ['rust'],
                \    path: rustAnalyzerExePath,
                \    args: cmdlineArgs,
                \    syncInit: v:true,
                \    initializationOptions: initializationOptions,
                \  }])
endif

if executable('start-typescript-language-server')
    call LspAddServer([#{
                \    name: 'typescript-language-server',
                \    filetype: ['typescript'],
                \    path: exepath('start-typescript-language-server'),
                \    args: [],
                \    syncInit: v:true,
                \    initializationOptions: {
                \    }
                \  }])
endif

function OmniSharpCommand(cmd)
  for editAct in a:cmd.arguments
      echomsg string(editAct)
  endfor
endfunction

if executable('omnisharp-lsp')
    call LspAddServer([#{
                \    name: 'omnisharp',
                \    filetype: ['cs'],
                \    path: exepath('omnisharp-lsp'),
                \    args: [],
                \    syncInit: v:true
                \  }])
endif


nmap <M-c> :LspCodeAction<CR>
nmap <M-d> :LspDiagCurrent<CR>
nmap <M-h> :LspHover<CR>
nmap <M-r> :LspRename<CR>
nmap <M-s> :LspShowSignature<CR>
nmap <C-\> :LspGotoDefinition<CR>
nmap <C-g> :LspHover<CR>

if has("mac")
    nmap <D-d> :LspDiagCurrent<CR>
    nmap <D-c> :LspCodeAction<CR>
    nmap <D-D> :LspGotoDefinition<CR>
    nmap <D-r> :LspShowReferences<CR>
endif
