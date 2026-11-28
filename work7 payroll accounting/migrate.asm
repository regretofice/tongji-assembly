public migrate
migration segment
    assume cs:migration
    migrate proc far
        ;====================================================
        ;把 data 段的数据搬到 table 段，并计算人均收入
        ;进入时:ds = data 段，es = table 段
        ;====================================================
        push ax
        push bx
        push cx
        push dx
        push di
        push si
        push bp

        xor  si,si          ;si:年份/收入数组的下标，每年+4
        xor  di,di          ;di:table 段中一行的起始地址，每年+16
        mov  bp,168         ;bp:雇员人数数组的起始偏移 = 4*21 + 4*21
        mov  cx,21          ;共21年

year_loop:
        ;迁移年份:4个字节，直接照搬
        mov  ax,ds:[si]
        mov  es:[di],ax
        mov  ax,ds:[si+2]
        mov  es:[di+2],ax

        ;迁移总收入:dword，低 16 位在前，高 16 位在后
        mov  ax,ds:[si+84]      ;84 = 4*21，跳过前面 21 个年份字符串
        mov  es:[di+5],ax       ;低 16 位
        mov  dx,ds:[si+84+2]
        mov  es:[di+7],dx       ;高 16 位

        ;迁移雇员人数:word
        ;人数数组每个元素 2 字节，而 si 每年 +4，所以不能直接用 si 当下标，
        ;必须单独用 bp 指向人数数组，每年 +2
        mov  bx,ds:[bp]
        mov  es:[di+10],bx

        ;计算人均收入:dx:ax / bx
        ;执行到这里时 dx:ax 正好是本年的总收入，bx 是本年人数
        div  bx
        mov  es:[di+13],ax      ; 商(取整)存入人均收入

        add  si,4
        add  bp,2
        add  di,16
        loop year_loop

        pop  bp
        pop  si
        pop  di
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        ret  
    migrate endp
migration ends

end