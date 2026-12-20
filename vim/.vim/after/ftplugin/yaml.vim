vim9script

if exists("b:did_indent")
  finish
endif
b:did_indent = 1

setlocal expandtab
setlocal autoindent
setlocal tabstop=2
setlocal softtabstop=2
setlocal shiftwidth=2
setlocal indentexpr=<SID>GetYamlIndent()
setlocal indentkeys=o,O,*<Return>,!^F
setlocal nowrap

def GetYamlIndent()
  var lnum = v:lnum - 1
  if lnum == 0
    return 0
  endif
  var line = substitute(getline(lnum),'\s\+$','','')
  var indent = indent(lnum)
  var increase = indent + &sw
  if line =~ ':$'
    return increase
  else
    return indent
  endif
enddef

def EndsWith(str: string, suffix: string): bool
  return len(suffix) <= len(str) && str[len(str) - len(suffix) :] ==# suffix
enddef

if exists(':JsonSchemaForBuffer') == 2
  var path = expand('%:p')->tr('\', '/')
  if path->stridx('/.github/workflows/') >= 0
    JsonSchemaForBuffer github-workflow.json
  elseif path->stridx('/.github/actions/') >= 0
    JsonSchemaForBuffer github-action.json
  endif

  if EndsWith(expand('%:p'), "/.config/ironbar/config.yaml")
    var schemaPath = expand('%:p:h') .. "/schema.json"
    if filereadable(schemaPath)
      execute "JsonSchemaForBuffer " .. schemaPath
    endif
  endif
endif


# vim:set sw=2:
