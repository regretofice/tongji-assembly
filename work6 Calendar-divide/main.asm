include macros.inc  ;需要输出换行，需要宏定义

    extrn   get_input: far
    extrn   print_bar: far
    extrn   print_calendar: far


assume ss:stack,ds:data
data segment 
    year_msg db 'PLEASE INPUT YEAR (1900-2099): $'
    month_msg db 'PLEASE INPUT MONTH (1-12): $'
    crlf db 0dh, 0ah, '$'   ;回车换行符
    input_buf db 5, 0, 6 dup('$')   ;DOS 输入缓冲区结构
    n_year dw 0
    n_month dw 0
    top_bar db 'Su Mo Tu We Th Fr Sa',0dh, 0ah, '$'
    ;可以用类似指针方式进行调用
    m1  db 'January$'
    m2  db 'February$'
    m3  db 'March$'
    m4  db 'April$'
    m5  db 'May$'
    m6  db 'June$'
    m7  db 'July$'
    m8  db 'August$'
    m9  db 'September$'
    m10 db 'October$'
    m11 db 'November$'
    m12 db 'December$'
    month_table dw m1, m2, m3, m4, m5, m6, m7, m8, m9, m10, m11, m12
    day_table dw 31,28,31,30,31,30,31,31,30,31,30,31
    shift db 0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4

    ; 注意：其他文件要访问这些变量，必须在主模块中用 PUBLIC 导出！
    public n_year, n_month, crlf, input_buf, year_msg, month_msg, top_bar
    public month_table, day_table, shift
data ends

stack segment stack 'stack'  ; 让 LINK 识别并写入 EXE 头
    dw 100 dup(0)
stack ends

code segment 
    assume cs:code
begin:
    mov    ax,data
    mov    ds,ax
    mov    ax,stack
    mov    ss,ax
    mov    sp,200

    call   get_input

    call   print_bar

    call   print_calendar

    mov    ax,4c00h
    int    21h

code ends
    end begin 