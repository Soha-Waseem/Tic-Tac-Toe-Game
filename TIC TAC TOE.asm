.model small
.stack 100h

.data
; 1D array for game board
board db '1','2','3','4','5','6','7','8','9'
crlf  db 13,10,'$'

; Messages
msg_title db 13,10,"TIC-TAC-TOE GAME$"
msg_prompt db "Choose position (1-9): $"
msg_invalid db "Invalid or occupied. Try again.",13,10,'$'
msg_win db "WINNER: $"
msg_draw db "Game is a DRAW.",13,10,'$'
msg_playerx   db "Player X",13,10,'$'
msg_playero   db "Player O",13,10,'$'
msg_playagain db "Play again? (Y/N): $"
msg_thanks    db 13,10,"Game ended...Thanks for playing :)$"

; Game control variables
flag_player db 0      ; 0 = X , 1 = O
win_flag    db 0
move_count  db 0

.code
main proc
    mov ax,@data
    mov ds,ax

; ===== RESTART GAME =====
replay_start:
    mov byte ptr [flag_player],0
    mov byte ptr [win_flag],0
    mov byte ptr [move_count],0

    ; Reset board values
    mov bl,0
reset_board:
    mov al,bl
    add al,'1'
    lea di,board
    add di,bx
    mov [di],al
    inc bl
    cmp bl,9
    jl reset_board

; ===== MAIN GAME LOOP =====
main_loop:
    call print_board

    ; Show current player
    mov al,[flag_player]
    cmp al,0
    je show_x
    lea dx,msg_playero
    jmp show_player
show_x:
    lea dx,msg_playerx
show_player:
    call print_string

    lea dx,msg_prompt
    call print_string
    call read_key

    ; Input validation
    cmp al,'1'
    jb bad_input
    cmp al,'9'
    ja bad_input

    sub al,'1'
    mov bl,al

    lea di,board
    add di,bx
    mov dl,[di]
    cmp dl,'X'
    je bad_input
    cmp dl,'O'
    je bad_input

    ; Place mark
    mov al,[flag_player]
    cmp al,0
    je place_x
    mov dl,'O'
    jmp place_mark
place_x:
    mov dl,'X'
place_mark:
    mov [di],dl
    inc byte ptr [move_count]

    call check_win
    cmp byte ptr [win_flag],1
    je game_over

    cmp byte ptr [move_count],9
    je draw_game

    ; Switch player
    mov al,[flag_player]
    xor al,1
    mov [flag_player],al
    jmp main_loop

bad_input:
    lea dx,crlf
    call print_string
    lea dx,msg_invalid
    call print_string
    jmp main_loop

; ===== DRAW =====
draw_game:
    call print_board
    lea dx,msg_draw
    call print_string
    jmp play_again

; ===== WIN =====
game_over:
    call print_board
    mov al,[flag_player]
    cmp al,0
    je win_x
    lea dx,msg_playero
    jmp announce
win_x:
    lea dx,msg_playerx
announce:
    push dx
    lea dx,msg_win
    call print_string
    pop dx
    call print_string

; ===== PLAY AGAIN =====
play_again:
    lea dx,msg_playagain
    call print_string
    call read_key
    cmp al,'Y'
    je replay_start
    cmp al,'y'
    je replay_start

    lea dx,msg_thanks
    call print_string
    mov ah,4Ch
    int 21h

main endp

; ===== PRINT BOARD =====
print_board proc
    mov ah,0
    mov al,3
    int 10h

    lea dx,msg_title
    call print_string
    lea dx,crlf
    call print_string
    lea dx,crlf
    call print_string

    mov bx,0
    call print_cell
    mov dl,'|'
    mov ah,2
    int 21h
    mov bx,1
    call print_cell
    mov dl,'|'
    int 21h
    mov bx,2
    call print_cell
    lea dx,crlf
    call print_string

    mov bx,3
    call print_cell
    mov dl,'|'
    int 21h
    mov bx,4
    call print_cell
    mov dl,'|'
    int 21h
    mov bx,5
    call print_cell
    lea dx,crlf
    call print_string

    mov bx,6
    call print_cell
    mov dl,'|'
    int 21h
    mov bx,7
    call print_cell
    mov dl,'|'
    int 21h
    mov bx,8
    call print_cell
    lea dx,crlf
    call print_string
    ret
print_board endp

print_cell proc
    lea di,board
    add di,bx
    mov dl,[di]
    mov ah,2
    int 21h
    mov dl,' '
    int 21h
    ret
print_cell endp

; ===== CHECK WIN CONDITIONS =====
check_win proc
    mov byte ptr [win_flag],0
    lea di,board

    mov al,[di]
    mov bl,[di+1]
    mov cl,[di+2]
    call cmp_three
    test al,al
    jnz win

    mov al,[di+3]
    mov bl,[di+4]
    mov cl,[di+5]
    call cmp_three
    test al,al
    jnz win

    mov al,[di+6]
    mov bl,[di+7]
    mov cl,[di+8]
    call cmp_three
    test al,al
    jnz win

    mov al,[di]
    mov bl,[di+3]
    mov cl,[di+6]
    call cmp_three
    test al,al
    jnz win

    mov al,[di+1]
    mov bl,[di+4]
    mov cl,[di+7]
    call cmp_three
    test al,al
    jnz win

    mov al,[di+2]
    mov bl,[di+5]
    mov cl,[di+8]
    call cmp_three
    test al,al
    jnz win

    mov al,[di]
    mov bl,[di+4]
    mov cl,[di+8]
    call cmp_three
    test al,al
    jnz win

    mov al,[di+2]
    mov bl,[di+4]
    mov cl,[di+6]
    call cmp_three
    test al,al
    jnz win
    ret
win:
    mov byte ptr [win_flag],1
    ret
check_win endp

cmp_three proc
    cmp al,bl
    jne no
    cmp al,cl
    jne no
    cmp al,'X'
    je yes
    cmp al,'O'
    je yes
no:
    xor al,al
    ret
yes:
    mov al,1
    ret
cmp_three endp

print_string proc
    mov ah,09h
    int 21h
    ret
print_string endp

read_key proc
    mov ah,01h
    int 21h
    ret
read_key endp

end main