assume cs:code, ds:data, ss:stack

stack segment stack 'stack'      ; 让 LINK 识别并写入 EXE 头
    dw 64 dup(0)
stack ends

data segment
    msg     db 'Press any key, Shift to quit', 0Dh, 0Ah
    db 'Left/right Shift quits. No int 21h used.', 0Dh, 0Ah, 0Dh, 0Ah
    msg_len equ $-msg
    psp     dw 0
data ends

code segment
start:
    mov   ax, ds                   ; 入口时 DS = PSP 段
    mov   bx, ax                   ; 先存到 BX，因为 DS 马上要改
    mov   ax, data
    mov   ds, ax
    mov   psp, bx                  ; PSP 段存进数据段变量

    ; ---- 输出提示:int 10h AH=0Eh 电传，从当前光标位置开始 ----
    lea   si, msg
    mov   cx, msg_len
print_msg:
    ;循环输出msg中的所有字符    
    lodsb                          ;把DS:SI指向的存储单元中的数据装入AL或AX，然后根据DF标志增减SI
    mov   ah, 0Eh
    mov   bx, 0007h
    int   10h
    loop  print_msg

; ---- 主循环:轮询(Shift 单独按下不会进缓冲区，阻塞读会一直等)----
wait_key:
    mov   ah, 01h                  ; 查缓冲区:是否有键
    int   16h
    jnz   got_key                  ; ZF=0 表示有键，去取走

    mov   ah, 02h                  ; 没键:读换档标志
    int   16h                      ; AL: bit0=右Shift, bit1=左Shift
    test  al, 03h
    jnz   done                     ; 按了任一 Shift，退出

    jmp   wait_key                 ; 都没有，继续轮询

got_key:
    mov   ah, 00h                  ; 取走这个键
    int   16h                      ; AH=扫描码，AL=ASCII


    test  al, al
    jz    wait_key                 ; 扩展键(方向键等)没有 ASCII，跳过

    cmp   al, 0Dh                  ; 回车:电传不补 LF，自己补
    jne   not_cr
    mov   ah, 0Eh
    mov   al, 0Dh
    int   10h
    mov   al, 0Ah
    int   10h
    jmp   wait_key

not_cr:
    cmp   al, 08h                  ; 退格:先左移、空格覆盖、再左移
    jne   show
    mov   ah, 0Eh
    mov   al, 08h                  ; 光标左移一格，压到要删的字符上
    int   10h
    mov   al, ' '                  ; 空格覆盖原字符
    int   10h
    mov   al, 08h                  ; 光标再左移，停在被删字符的位置
    int   10h
    jmp   wait_key

show:
    mov   ah, 0Eh                  ; 电传输出 AL，自动换行/滚屏
    mov   bx, 0007h
    int   10h
    jmp   wait_key

done:
    mov   ah, 0Eh                  ; 退出前换一行
    mov   al, 0Dh
    int   10h
    mov   al, 0Ah
    int   10h

    push  psp                     ; 远返回到 PSP:0000(先压 CS)
    xor   ax, ax                  ; 8086 没有 push 立即数
    push  ax                      ; 再压 IP = 0
    retf  ; CS = PSP，执行那里的 int 20h

code ends
    end start