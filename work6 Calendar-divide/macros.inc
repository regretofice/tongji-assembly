print_str macro str_addr    ;打印以$结尾的字符串
    lea  dx, str_addr
    mov  ah, 9
    int  21h
endm

print_crlf macro   ; 打印换行符
    lea  dx, crlf
    mov  ah, 9
    int  21h
endm