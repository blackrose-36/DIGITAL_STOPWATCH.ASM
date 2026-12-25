org 100h

jmp start

; =============== DATA ===============

title_msg   db 'DIGITAL STOPWATCH$'
line_msg    db '================================$'
time_msg    db 'STOPWATCH TIME$'
control1    db '[P] PAUSE    [R] RESUME$'
control2    db '[C] RESET    [Q] STOP$'

; Status messages ki length barabar hai, taake purana text baqi na rahe
running_msg db 'STATUS: RUNNING  $'
paused_msg  db 'STATUS: PAUSED   $'
stopped_msg db 'STOPWATCH STOPPED$'
exit_msg    db 'PRESS ANY KEY TO EXIT$'

hours    db 0
minutes  db 0
seconds  db 0
last_sec db 0
paused   db 0           ; 0 = running, 1 = paused

; =============== START ===============

start:
    mov ax,0013h        ; graphics mode 13h (40 x 25 text)
    int 10h

    mov dx,030Bh        ; DH = row, DL = column
    mov si,offset title_msg
    mov bl,11
    call print_at

    mov dx,0504h
    mov si,offset line_msg
    mov bl,14
    call print_at

    mov dx,070Dh
    mov si,offset time_msg                                                                            
    mov bl,15                                                                                      
    call print_at

    mov dx,0D08h
    mov si,offset control1
    mov bl,10
    call print_at

    mov dx,0F08h
    mov si,offset control2
    mov bl,10
    call print_at

    call display_time
    call show_running
    call save_second

; =============== MAIN LOOP ===============

main_loop:
    call update_time

    mov ah,01h          ; koi key dabi hai?
    int 16h
    jz main_loop

    mov ah,00h          ; key read karo
    int 16h
    and al,0DFh         ; small letter ko capital banao

    cmp al,'P'
    je do_pause
    cmp al,'R'
    je do_resume
    cmp al,'C'
    je do_reset
    cmp al,'Q'
    je do_stop
    jmp main_loop

do_pause:
    mov paused,1
    mov dx,120Ch
    mov si,offset paused_msg
    mov bl,12
    call print_at
    jmp main_loop

do_resume:
    cmp paused,0        ; pehle se chal raha ho to ignore
    je main_loop
    mov paused,0
    call save_second
    call show_running
    jmp main_loop

do_reset:
    mov hours,0
    mov minutes,0
    mov seconds,0
    call save_second
    call display_time
    jmp main_loop

do_stop:
    mov dx,120Ch
    mov si,offset stopped_msg
    mov bl,12
    call print_at

    mov dx,140Ah
    mov si,offset exit_msg
    mov bl,15
    call print_at

    mov ah,00h
    int 16h

    mov ax,0003h        ; wapas text mode
    int 10h

    mov ax,4C00h
    int 21h

; =============== PROCEDURES ===============

; System ka current second yaad rakho
save_second:
    mov ah,2Ch
    int 21h
    mov last_sec,dh
    ret

; Second badalne par stopwatch ko aage barhao
update_time:
    cmp paused,1
    je update_done

    mov ah,2Ch
    int 21h
    cmp dh,last_sec
    je update_done
    mov last_sec,dh

    inc seconds
    cmp seconds,60
    jne show_new_time
    mov seconds,0

    inc minutes
    cmp minutes,60
    jne show_new_time
    mov minutes,0

    inc hours
    cmp hours,100
    jne show_new_time
    mov hours,0

show_new_time:
    call display_time

update_done:
    ret

; HH:MM:SS dikhao
display_time:
    mov dx,0A10h
    call set_cursor

    mov al,hours
    call print_two
    mov al,':'
    call put_char

    mov al,minutes
    call print_two
    mov al,':'
    call put_char

    mov al,seconds
    call print_two
    ret

; AL (0-99) ko do digits mein print karo
print_two:
    mov ah,0
    mov bl,10
    div bl              ; AL = tens, AH = ones
    add ax,3030h        ; dono ko ASCII banao
    push ax
    call put_char
    pop ax
    mov al,ah
    call put_char
    ret

; AL wala character yellow color mein
put_char:
    mov ah,0Eh
    mov bh,0
    mov bl,14
    int 10h
    ret

; DH = row, DL = column
set_cursor:
    mov ah,02h
    mov bh,0
    int 10h
    ret

; DX = position, SI = string, BL = color
print_at:
    call set_cursor

print_next:
    lodsb
    cmp al,'$'
    je print_done
    mov ah,0Eh
    int 10h
    jmp print_next

print_done:
    ret

show_running:
    mov dx,120Ch
    mov si,offset running_msg
    mov bl,10
    call print_at
    ret