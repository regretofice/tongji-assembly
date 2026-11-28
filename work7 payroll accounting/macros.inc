print_ch macro char    ;打印以$结尾的字符串
    mov  dl, char
    mov  ah, 02h
    int  21h
endm

print_crlf macro   ; 打印换行符
    mov  dl, 0dh
    mov  ah, 02h
    int  21h
    mov  dl, 0ah
    mov  ah, 02h
    int  21h
endm