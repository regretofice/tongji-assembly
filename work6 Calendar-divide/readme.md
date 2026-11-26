这次作业是将原本的进行多模块拆分，

需要在每一个变量/公用函数之前/后声明一次public，为了方便并查阅，可以统一放在文件最前端
但是本次实现在public之前定义了变量，在public之后声明了far函数

对于需要调用其他文件的变量/公用函数的情况，需要在文件头声明extern ，格式如下
```
    extrn   month_table: WORD, day_table: WORD      ;变量需要先写出名字，再写出类型
    extrn   Sakamoto: far                           ;函数需要写明 函数名: far
```


macro宏定义可以减少代码行数，便于书写，允许将简短的重复性语句提炼成inline函数，节约cs/ip移动的开销，但是由于内部实现是类似inline的展开，所以不利于调试，
```
; .inc文件中
print_str macro str_addr...    ;函数名 macro 传入的参数列表
    lea  dx, str_addr
    mov  ah, 9
    int  21h
endm

;其他文件
include macros.inc      ;其他文件调用之前需要在文件前端声明调用该宏定义所在的文件
print_str str_addr...      ;其他文件调用时直接写出宏定义名，传入的参数

```

以上公用变量/函数/宏定义均建议声明在对应的.asm文件开头，便于查看当前代码使用了哪些变量/函数

---
第一次尝试编译，报错Calendar.asm(64): warning A4085: End of file,no END directive

查询后发现需要在每一份代码末尾，都需要写上end ，用于界定当前代码已经完成。虽然当前代码不完整，但是该end标示当前文件已结束

编译print.asm时print.asm(9) error: A2062 : Missing or unreachable CS
查询后发现原因是没有在此文件中声明CS的地址，补上assume cs:code即可 


四个文件正常编译后，首次尝试链接，发现报错LINK : warning L4021: no stack segment
在查询资料后发现， 问题源自于我没有手动声明栈端，连接器无法自动识别出哪一个段用作栈，所以需要手动标识出来
栈端写为

``` 
stack segment stack 'stack'  ; 让 LINK 识别并写入 EXE 头
    dw 100 dup(0)
stack ends
```

调整结束后可以正常编译并运行

---

跨文件调用时，call 语句会写成 call 077D:0041，会先向栈内存入当前语句的下一句的 cs与ip，sp减少4
相当于执行push cs,  push ip
retf 执行时，会将栈顶的元素分别pop到ip与cs,sp增加4,只改变栈顶的位置，不更改栈中的元素， 相当于执行pop ip , pop cs 


使用work5 进行调试，用于查看cs/ip/sp的变化情况

在同一个段内的情况：

在执行call   print_bar时，执行的是call 00C2,sp从00C8变成00C6，即-2,cs不变，ip变为00C2,同时栈内存入0013
ret时，cs不发生变动，ip变为0013，并且sp从00C6变为00C8


不在同一个段内的情况：
在执行call far ptr Sakamoto(call 07A1:0000)后，sp从00BA变为00B6，减少了4，栈内存入了58 01 87 07 ,即下一条指令的地址0787：0158，并且cs变为07A1，ip变为0000.
ret时，sp变为00BA，cs:ip变为0787：0158


可以发现，在同一个段内，调用call只会改变ip，而跨文件/不在同一个段，会使得cs/ip都发生改变


除此之外，还发现当前的多文件实现中，我在函数调用时并没有写成call far ptr get_input,却能自动识别成far的调用方式，在查询资料之后得知了答案，原因是我在文件开头写明了extern的方式是extrn   get_input: far，所以在调用时编译器会自动将这条call语句识别为远调用


