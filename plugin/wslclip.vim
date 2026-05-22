" wslclip.vim - tiny WSL/Wayland clipboard bridge
"
" Maps "+y / "+yy / "+p / "+P (and "*) to wl-copy/wl-paste, only when
" running on WSL2 with WAYLAND_DISPLAY and wl-clipboard installed.

if exists('g:loaded_wslclip') | finish | endif
if !filereadable('/proc/sys/kernel/osrelease')
      \ || readfile('/proc/sys/kernel/osrelease')[0] !~? 'microsoft'
      \ || $WAYLAND_DISPLAY ==# ''
      \ || !executable('wl-copy') || !executable('wl-paste')
  finish
endif
let g:loaded_wslclip = 1

function! s:copy(type) abort
  let save_reg = [getreg('"'), getregtype('"')]
  let save_pos = getpos('.')
  try
    if a:type ==# 'v' || a:type ==# 'V' || a:type ==# "\<C-v>"
      silent normal! gvy
    elseif a:type ==# 'line'
      silent normal! `[V`]y
    elseif a:type ==# 'block'
      silent execute "normal! `[\<C-v>`]y"
    else
      silent normal! `[v`]y
    endif
    call system('wl-copy', @")
  finally
    call setreg('"', save_reg[0], save_reg[1])
    call setpos('.', save_pos)
  endtry
endfunction

function! s:paste(cmd) abort
  let save = [getreg('"'), getregtype('"')]
  try
    let @" = substitute(system('wl-paste --no-newline'), "\r", '', 'g')
    silent execute 'normal! ' . a:cmd
  finally
    call setreg('"', save[0], save[1])
  endtry
endfunction

nnoremap <silent> <Plug>(WSLClipY) :set operatorfunc=<SID>copy<CR>g@
xnoremap <silent> <Plug>(WSLClipY) :<C-u>call <SID>copy(visualmode())<CR>
nnoremap <silent> <Plug>(WSLClipp) :<C-u>call <SID>paste('p')<CR>
nnoremap <silent> <Plug>(WSLClipP) :<C-u>call <SID>paste('P')<CR>
xnoremap <silent> <Plug>(WSLClipp) :<C-u>call <SID>paste('p')<CR>
xnoremap <silent> <Plug>(WSLClipP) :<C-u>call <SID>paste('P')<CR>

for s:r in ['+', '*']
  execute 'nmap "' . s:r . 'y  <Plug>(WSLClipY)'
  execute 'nmap "' . s:r . 'yy <Plug>(WSLClipY)_'
  execute 'xmap "' . s:r . 'y  <Plug>(WSLClipY)'
  execute 'nmap "' . s:r . 'p  <Plug>(WSLClipp)'
  execute 'nmap "' . s:r . 'P  <Plug>(WSLClipP)'
  execute 'xmap "' . s:r . 'p  <Plug>(WSLClipp)'
  execute 'xmap "' . s:r . 'P  <Plug>(WSLClipP)'
endfor
unlet s:r
