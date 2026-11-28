include macros.inc

public print
print_progress segment
    assume cs:print_progress
    print proc far
        push     ax
        push     bx
        push     cx
        push     dx
        push     di
        push     si
        push     bp

        xor      bp,bp      ;使用bp存储当前的行起始位置
        mov      cx,21


print_loop:
        call     print_year

        print_ch ' '
        ;输出总收入
        mov      ax,es:[bp+5]
        mov      dx,es:[bp+7]
        mov      bx,9
        call     print_num
        print_ch ' '
        ;输出人数
        xor      dx,dx
        mov      ax,es:[bp+10]
        mov      bx,7
        call     print_num
        print_ch ' '
        ;输出人均收益
        xor      dx,dx
        mov      ax,es:[bp+13]
        mov      bx,5
        call     print_num
        print_ch ' '

print_crlf      ;输出换行
        ;更新指针
        add      bp,16
        loop     print_loop

        pop      bp
        pop      si
        pop      di
        pop      dx
        pop      cx
        pop      bx
        pop      ax
        ret      
    print endp

    print_year proc
        ;================================
        ;输出当前bp所在行的年份
        ;==============================
        push     cx
        push     si

        xor      si,si
        mov      cx,4
print_year_loop:
        print_ch es:[bp+si]
        inc      si
        loop     print_year_loop

        pop      si
        pop      cx
        ret      
    print_year endp

    print_num proc
        ;====================
        ;左对齐打印dx:ax对应的32位数字，输出长度为bx(左对齐)
        ;========================
        push     ax
        push     bx
        push     cx
        push     dx
        push     di
        push     si

        mov      di,bx      ;存入输出长度
        xor      cx,cx

divide:
        mov      bx,10      ;除数 = 10
        call     dwdiv
        push     bx         ;将余数倒序不断入栈
        inc      cx         ;记录除法次数
        test     dx,dx
        jnz      divide
        test     ax,ax
        jnz      divide      ;直到被除数为0

        mov      si,cx      ;暂存需要输出的字符个数

print_num_loop:
        pop      bx
        add      bl,'0'
        print_ch bl
        loop     print_num_loop

        cmp      si,di
        jae      print_num_over     ;如果需要输出的大于预定的长度，则直接退出
        ;否则输出空格
        mov      cx,di
        sub      cx,si
blank_loop:
        print_ch ' '
        loop     blank_loop
print_num_over:
        pop      si
        pop      di
        pop      dx
        pop      cx
        pop      bx
        pop      ax
        ret      
    print_num endp

    dwdiv proc
        ;====================
        ;32位不溢出除法
        ;输入:   dx:ax作为被除数，bx为除数
        ;输出:   dx:ax作为商，bx为余数
        ;=========================
        push cx
        mov  cx,ax      ;暂存ax
        mov  ax,dx
        xor  dx,dx      

        div  bx         
        push ax         ;商的高16位qh存储起来
        ;余数还在dx中，正好作为下一轮的高16位
        mov  ax,cx      ;取出原本的ax
        div  bx
        ;ax正好是原本的计算结果的低16位
        mov  bx,dx       ;放回真正的余数
        pop  dx         ;取出qh
        pop  cx
        ret  
    dwdiv endp

print_progress ends

end