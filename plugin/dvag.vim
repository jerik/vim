" ============================
" Configuration file with DVAG specific logi
" ============================
" PMM Todos - Aggregierte Ansicht der todos aus den pmm files
" 2026-02-27
" ============================
function! PMM_Todos_Open() abort
  let l:cmd = 'python C:\Develop\bin\pmm-todos.py'
  let l:file = system(l:cmd)
  let l:file = substitute(l:file, '\r\?\n\+$', '', '')

  if empty(l:file) || !filereadable(l:file)
    echohl ErrorMsg | echom 'PMM Todos: keine Datei erzeugt' | echohl None
    return
  endif

  execute 'edit ' . fnameescape(l:file)
  set cul
  setlocal noswapfile
  setlocal bufhidden=wipe
endfunction

command! PmTodos call PMM_Todos_Open()
" Optional Mapping
nnoremap <leader>t :PmmTodos<CR>

" ============================
" PMM Header - Aggregierte Ansicht der frontmatter header aus den pmm files
" 2026-03-10
" ============================
function! Pmm_Header() abort
  let l:cmd = 'python C:\Develop\bin\pmm-header.py'
  let l:file = system(l:cmd)
  let l:file = substitute(l:file, '\r\?\n\+$', '', '')

  if empty(l:file) || !filereadable(l:file)
    echohl ErrorMsg | echom 'PMM Header: keine Datei erzeugt' | echohl None
    return
  endif

  execute 'edit ' . fnameescape(l:file)
  set cul
  setlocal noswapfile
  setlocal bufhidden=wipe
endfunction

command! PmHeader call Pmm_Header()

" =========================================================
" PMM File Finder
" pmm files in vim finden und öffnen
" basiert auf fzf.vim
" Windows / OneDrive / Unicode-safe
" =========================================================

" Zielverzeichnis (Windows: / statt \)
" let g:pmm_base_dir = 'C:/Users/u130429/OneDrive - Deutsche Vermögensberatung AG/Einführung Salesforce CRM und OKI-Ablöse - pm-management'
" 2026-05-06 die Lösung mit OneDrive hat nicht gut geklappt. Issues mit dem Pfad, daher wieder auf die alte lösung geswitched
let g:pmm_base_dir = 'C:/Users/u130429/Documents/pm-management'


" ---------------------------------------------------------
" Source: Dateien sammeln
" Anzeige: relativer Pfad
" Wert:     absoluter Pfad
" ---------------------------------------------------------
function! s:pmm_source() abort
  if !isdirectory(g:pmm_base_dir)
    echoerr 'PMM base dir not found: ' . g:pmm_base_dir
    return []
  endif

  let l:files = globpath(g:pmm_base_dir, '**/*', 0, 1)
        \ ->filter({_, v -> filereadable(v)})

  " Anzeige (relativ) <TAB> absoluter Pfad
  "     \ fnamemodify(v, ':.') . "\t" . v    # wird der komplette pfad angezeigt
  return map(l:files, {_, v ->
        \ fnamemodify(v, ':t') . "\t" . v
        \ })
endfunction


" ---------------------------------------------------------
" Datei öffnen (nimmt immer den absoluten Pfad)
" ---------------------------------------------------------
function! s:pmm_open(sel) abort
  if empty(a:sel) | return | endif
  let l:path = split(a:sel, "\t")[1]
  execute 'edit' fnameescape(l:path)
endfunction


" ---------------------------------------------------------
" User Command
" ---------------------------------------------------------
command! -nargs=* Pm call fzf#run(fzf#wrap({
      \ 'source':  s:pmm_source(),
      \ 'sink':    function('s:pmm_open'),
      \ 'options': [
      \   '--delimiter=\t',
      \   '--with-nth=1',
      \   '--query='.<q-args>,
      \   '--prompt', 'PMM> '
      \ ]
      \ }))

" ============================
" Jix - Jira Tickets in vim extrahieren und im Browser öffnen
" Baisert auf ~/bin/jsh.py
" 2026-03-11
" ============================
" jix.vim - delegates to ~/bin/jsh.py (reads clipboard and opens Jira/JQL)

" NOT WORKING, ERROR
" 		E117: Unbekannte Funktion: <SNR>85_Jix

" ========= Plugin Guard =========
if exists('g:loaded_jix')
  finish
endif
let g:loaded_jix = 1

" ========= Funktionen =========

function! s:JixCopyToClipboard(line1, line2) abort
  let l:txt = join(getline(a:line1, a:line2), "\n")

  if has('clipboard')
    call setreg('+', l:txt)
    call setreg('*', l:txt)
  else
    echohl ErrorMsg | echom 'Jix: Vim ohne Clipboard-Support.' | echohl None
    return 0
  endif
  return 1
endfunction


function! s:JixRunScript() abort
  let l:script = expand('~/bin/jsh.py')

  if !filereadable(l:script)
    echohl ErrorMsg | echom 'Jix: Script nicht gefunden: ' . l:script | echohl None
    return
  endif

  if executable('py')
    let l:py = 'py -3'
  elseif executable('python')
    let l:py = 'python'
  elseif executable('python3')
    let l:py = 'python3'
  else
    echohl ErrorMsg | echom 'Jix: Kein Python gefunden.' | echohl None
    return
  endif

  if has('win32') || has('win64')
    call system('cmd /c start "" ' . l:py . ' ' . shellescape(l:script, 1))
  else
    call system(l:py . ' ' . shellescape(l:script, 1) . ' >/dev/null 2>&1 &')
  endif
endfunction


function! s:Jix(line1, line2) abort
  if !s:JixCopyToClipboard(a:line1, a:line2)
    return
  endif
  call s:JixRunScript()
endfunction

" ========= Command GANZ AM ENDE =========
command! -range Jix call s:Jix(<line1>, <line2>)
