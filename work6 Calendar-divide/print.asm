include macros.inc  ;需要输出换行，需要宏定义
    ; 声明主模块中的变量
    extrn   n_year: WORD, n_month: WORD, crlf: BYTE, top_bar: BYTE
    extrn   month_table: WORD, day_table: WORD
    extrn   Sakamoto: far

public print_bar,print_calendar
; 导出过程
code segment
    assume cs:code
    print_num proc
        push ax
        push bx
        push cx
        push dx
        ;==========================
        ;从ax传入参数，并输出这个十进制数字，会使用到栈进行中转
        ;======================

        cmp  ax,10
        jae  divide      ;如果是两位数，就不输出空格了
        push ax
        mov  dl,' '
        mov  ah, 02h
        int  21h         ;输出一个空格
        pop  ax
divide:
        mov  bx,10
        xor  cx,cx          ;清空当前的cx,将要用来记录当前数字共有多少位
divide_loop:
        xor  dx,dx          ;清空dx,防止前一轮除法的结果影响运算
        div  bx             
        push dx
        inc  cx
        test ax,ax          ;相当于cmp ax,0但是字节开销更小
        jnz  divide_loop

print:
        pop  dx
        add  dl,'0'
        mov  ah, 02h
        int  21h         ;输出字符
        loop print

        mov  dl,' '
        mov  ah, 02h
        int  21h         ;输出数字完成后再一个空格用于对齐
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        ret  
    print_num endp

    print_bar proc far
        push ax
        push bx
        push cx
        push dx

        lea  dx, crlf       ;输出一次换行,便于观察
        mov  ah, 9
        int  21h

        mov  ax,ds:[n_year]
        call print_num

        mov  ax, ds:[n_month]
        dec  ax
        shl  ax, 1           ;乘以 2,因为month_table是dw
        mov  bx, ax
        mov  dx, [month_table + bx] ;从表里取地址
        mov  ah, 09h
        int  21h

        lea  dx, crlf       ;输出一次换行,便于观察
        mov  ah, 9
        int  21h

        lea  dx, top_bar       
        mov  ah, 9
        int  21h

        pop  dx
        pop  cx
        pop  bx
        pop  ax

        ret  
    print_bar endp

    print_blank proc
        ;=====================
        ;输出三个空格，便于对齐
        ;==========================
        push cx
        mov  cx,3
blank_loop:
        mov  dl,' '
        mov  ah, 02h
        int  21h         ;输出一个空格
        loop blank_loop

        pop  cx
        ret  
    print_blank endp

    print_calendar proc far

        ;==================
        ;对齐输出完整日历
        ;=======================
        push ax
        push bx
        push cx
        push dx
        push si
        push di

        mov  di,ds:[n_year]
        mov  bx,ds:[n_month]
        ;先算这个月有多少天
        dec  bx
        shl  bx,1
        mov  si,ds:[day_table+bx]   ;si存储当前月份的天数

        mov  bx,ds:[n_month]    ;计算当前是不是闰月
        cmp  bx,2 
        jnz  not_leap_year      ;不是2月就不考虑闰年

        mov  ax,di
        mov  cx,4
        xor  dx,dx
        div  cx
        test dx,dx              ;dx存储的是余数
        jnz  not_leap_year       ;被4除，余数不为0，不是闰年

        mov  ax,di
        mov  cx,400
        xor  dx,dx
        div  cx
        test dx,dx              ;dx存储的是余数
        jz   leap_year       ;能被400整除，是闰年

        ;剩下的是能被4整除，并且不是400倍数的年份
        mov  ax,di
        mov  cx,100
        xor  dx,dx
        div  cx
        test dx,dx              ;dx存储的是余数
        jz   not_leap_year       ;能被100整除，不是闰年
;剩下的都是闰年，直接顺着行动
leap_year:
        ;闰年的二月加一天
        inc  si
not_leap_year:
        mov  ax,di
        mov  bx,ds:[n_month]
        call far ptr Sakamoto
        mov  cx,ax              ;cx=ax的值说明需要输出多少次空格进行占位(第一天的日期)
        ;下面这句不能放在pre_blank下方，由于print_blank会清空ax
        mov  di,ax               ;现在开始，di变为存储已经输出的次数，每逢7换一次行
        test cx,cx
        jz   no_blank              ;有可能不需要输出空格
pre_blank:
        call print_blank
        loop pre_blank

no_blank:
        mov  bx,1

        inc  si                  ;由于break的方式，导致需要将输循环上界调整为日期+1
print_exec:
        mov  ax,bx
        call print_num
        inc  bx
        inc  di
        cmp  bx,si
        jz   complete             ;输出结束
        cmp  di,7
        jz   endl                 ;检查是否需要换行
        jmp  print_exec            ;都不需要则继续输出

endl:
        xor  di,di
        lea  dx, crlf       ;输出一次换行
        mov  ah, 9          ;这里会清空ax，所以得用bx进行存储当前的日期
        int  21h
        jmp  print_exec
complete:
        lea  dx, crlf       ;输出一次换行
        mov  ah, 9
        int  21h

        pop  di
        pop  si
        pop  dx
        pop  cx
        pop  bx
        pop  ax

        ret  
    print_calendar endp

code ends 

end 