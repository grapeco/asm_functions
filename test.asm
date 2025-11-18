section .data
    msg: db "Hello, world!", 10
    arr: dd 10, 4, 8, 5, 3, 4
    len_arr equ ($-arr)/4

section .text
    global _start

_start:
    mov rax, arr
    mov rbx, len_arr
    call bubble_sort
    call print_arr

    call exit

; input:
; rax = arr
; rbx = len
bubble_sort:
    push rcx
    push rdx
    push rsi
    push rdi
    push r8
    push r9

    mov rcx, 0        ; counter for i loop
    lea rdx, [rbx-1]  ; len-1
    .sort_i:  
        mov rsi, 0    ; counter for j loop
        ; len-i-1
        mov rdi, rbx
        sub rdi, rcx
        dec rdi
        .sort_j:
            mov r8d, [rax+rsi*4]    ; arr[j]
            mov r9d, [rax+rsi*4+4]  ; arr[j+1]
            cmp r8d, r9d
            jle .no_swap

            mov [rax+rsi*4], r9d   
            mov [rax+rsi*4+4], r8d      
        .no_swap:
            inc rsi
            cmp rsi, rdi
            jl .sort_j
        inc rcx
        cmp rcx, rdx 
        jl .sort_i
    .close:
        pop r9
        pop r8
        pop rdi
        pop rsi
        pop rdx
        pop rcx
        ret

; input:
; rax = arr
; rbx = len
print_arr:
    push rax
    push rsi
    push rcx
    push rbx

    mov rsi, rax
    mov rcx, 0
    .print:
        cmp rcx, rbx
        je .close
        mov eax, dword [rsi+rcx*4]  
        call print_num  
        mov rax, ' '
        call print_char
        inc rcx

        jmp .print
    .close:
        pop rbx
        pop rcx
        pop rsi
        pop rax
        ret

; input: 
; rax = num
;            rax | rdx
; 571 / 10 = 57 | 1 + '0' = '1'
; 57 / 10 = 5 | 7 + '0' = '7'
; 5 / 10 = 0 | 5 + '0' = '5'
print_num:
    push rax
    push rbx
    push rcx
    push rdx

    mov rcx, 0
    mov rbx, 10
    .extract:
        mov rdx, 0
        div rbx
        add rdx, '0'
        push rdx 
        inc rcx

        cmp rax, 0
        je .print

        jmp .extract
    .print:
        cmp rcx, 0
        je .close

        pop rax
        call print_char
        dec rcx
        jmp .print   
    .close:
        pop rdx
        pop rcx
        pop rbx
        pop rax
        ret

; input: 
; rax = char
print_char:
    push rcx
    push r11
    push rdi
    push rsi
    push rdx
    push rax

    mov rax, 1
    mov rdi, 1
    mov rsi, rsp
    mov rdx, 1
    syscall

    pop rax
    pop rdx
    pop rsi
    pop rdi
    pop r11
    pop rcx
    ret

new_line:
    push rax
    mov rax, 10
    call print_char
    pop rax
    ret

; input: 
; rax = string
print_str:
    push rcx
    push r11
    push rax
    push rdi
    push rsi
    push rdx

    mov rsi, rax
    call len_str
    mov rdx, rax
    mov rax, 1
    mov rdi, 1
    syscall

    pop rdx
    pop rsi
    pop rdi
    pop rax
    pop r11
    pop rcx 

    ret

; input: 
; rax = string
; output: 
; rax = len
len_str:
    push rcx
    mov rcx, 0
    .count:
        cmp [rax+rcx], byte 0
        je .close       
        inc rcx
        jmp .count
    .close:
        mov rax, rcx
        pop rcx
        ret

exit:
    mov rax, 60          ; sys_exit
    mov rdi, 0           ; return 0
    syscall