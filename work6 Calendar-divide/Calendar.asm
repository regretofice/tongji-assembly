    extrn  shift: BYTE
; 声明主模块中的变量

public Sakamoto
; 导出过程

calendar segment
    assume  cs:calendar

    ;==========================
    ;使用Sakamoto算法进行快速计算，通过ax(年),bx(月)进行参数的传递，最后通过ax返回计算出的日期(0是周日)
    ;======================
    Sakamoto proc far
        push bx
        push cx
        push dx
        push di


        cmp  bx,2
        ja   greater_3        ;若月份<3，则年份减1，以避免闰日提前计入
        dec  di
greater_3:
        ;(y + y/4 - y/100 + y/400 + t[m-1] + d) % 7,如果是1号则d=1
        dec  bx 
        mov  cl,ds:[shift+bx]   ;ans=t[m-1]
        xor  ch,ch
        inc  cx                 ;ans+=d

        add  cx,di       ;ans+=y

        xor  dx,dx
        mov  ax,di
        mov  bx,4           
        div  bx
        add  cx,ax      ;ans+=y/4

        xor  dx,dx
        mov  ax,di
        mov  bx,100           
        div  bx
        sub  cx,ax      ;ans-=y/100

        xor  dx,dx
        mov  ax,di
        mov  bx,400           
        div  bx
        add  cx,ax      ;ans+=y/400

        mov  ax,cx    
        xor  dx,dx
        mov  bx,7           
        div  bx         ;ans/=7，余数在dx
        mov  ax,dx      ;结果存储到ax中

        pop  di
        pop  dx
        pop  cx
        pop  bx      
        ret  
    Sakamoto endp

calendar ends
end