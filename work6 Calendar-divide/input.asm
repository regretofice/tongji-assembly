include macros.inc  ;需要输出换行，需要宏定义

        extrn     n_year: WORD, n_month: WORD, input_buf: BYTE
        extrn     year_msg: BYTE, month_msg: BYTE, crlf: BYTE 
; 声明主模块中的变量

public get_input
; 导出过程

code segment 
        assume cs:code
        get_num proc
                ;==========================
                ;允许用户输入一个4位十进制数字，并将结果存储到ax寄存器，输入非数字字符则返回-1
                ;======================
                lea  dx,input_buf
                mov  ah,0ah
                int  21h

;输出一次换行，防止原本的输出被新输出覆盖(调用宏定义)
print_crlf

                xor  ax,ax      ;后续用不到符号位，所以可以使用xor进行清空
                xor  bx,bx
                lea  si,input_buf+2
                mov  bp, 10      ; 乘数放BP,防止dx被mul破坏
                mov  cl,ds:[input_buf+1]
                xor  ch,ch      

                cmp  cx,0
                jz   read_end    ;防止不输入任何数字
read_loop:
                mov  bl,ds:[si]
                cmp  bl,'0'
                jb   read_error ;检查输入错误
                cmp  bl,'9'
                ja   read_error
                sub  bl,'0'

                inc  si
                mul  bp
                add  ax,bx
                loop read_loop

read_end:
                ret  
read_error:
                mov  ax,-1
                ret  

        get_num endp

        get_input proc far  ;由于变成跨模块调用，所以需要far
;==========================
;输出提示词，并读取合法输入，不合法则一直询问，年月存入对应的内存中
;======================
get_year:

                print_str year_msg  ;使用宏定义进行提示词输出

                call      get_num
                cmp       ax,1900
                jb        get_year
                cmp       ax,2099
                ja        get_year     ;不合法则一直询问
                mov       ds:[n_year],ax  ;存储到内存中
get_month:
                print_str month_msg  ;使用宏定义进行提示词输出

                call      get_num
                cmp       ax,1
                jb        get_month
                cmp       ax,12
                ja        get_month     ;不合法则一直询问,如果是-1，则会在这里才跳转，因为用的是无符号比较
                mov       ds:[n_month],ax  ;存储到内存中

                ret       
        get_input endp 

code ends

end