/* ============================================================
 * 作业题目9：重写溢出中断服务程序（C 语言 + 内联汇编）
 *
 * 环境：DOSBox + Turbo C++ 3.0
 * 编译：TC 里 F9（Compile/Make），Model 选 Large
 *       （命令行 tcc -ml ISR.c 也行，但注意别让 VSCode 的
 *         格式化把 asm 语句合并成一行）
 * 运行：Ctrl+F9
 *
 * 思路：
 *   1. getvect(4) 保存原 INT 4 向量，setvect(4, ...) 装入新 ISR；
 *   2. 内联汇编里 add 之后执行 into：OF=1 时硬件自动调用 INT 4；
 *   3. 新 ISR 置标志 + 直接写显存提示（ISR 里不能调用 printf）；
 *   4. 退出前恢复原向量。
 * ============================================================ */

#include <stdio.h>
#include <dos.h>

/* 供内联汇编访问的全局变量：比在 asm 里引用局部变量更稳妥 */
int g_a, g_b, g_r;

/* ISR 与主程序通信的标志 */
volatile int overflow_flag = 0;

/* 保存原 INT 4 向量 */
void interrupt (*old_int4)(void);

/* ---------------- 新的 INT 4 中断服务程序 ---------------- */
void interrupt new_int4(void) {
  static char msg[] = "OVERFLOW!";
  char far* v = (char far*)0xB8000000L; /* 文本模式显存 B800:0000 */
  int i;

  overflow_flag = 1;

  /* 直接写显存。这里故意不用 printf：ISR 里调用 DOS/stdio
   * 是不可重入的，可能死锁或破坏主程序的栈。 */
  for (i = 0; msg[i] != '\0'; i++) {
    v[(24 * 80 + 60 + i) * 2] = msg[i];
    v[(24 * 80 + 60 + i) * 2 + 1] = 0x4F; /* 红底白字 */
  }
}

/* ---------------- 内联汇编：加法 + INTO ---------------- */
int safe_add(int a, int b) {
  g_a = a;
  g_b = b;
  overflow_flag = 0;

  /* 用 asm { } 块写，避免被格式化工具拆行/并行 */
  asm {
        mov ax, g_a
        add ax, g_b /* 硬件按结果置 OF */
        into /* OF=1 就进入 INT 4（我们自己的 ISR） */
        mov g_r, ax /* into 不改标志也不改 AX */
  }

  return g_r;
}

/* ---------------- 主程序 ---------------- */
int main(void) {
  int r;

  printf("=== INT 4 / INTO demo (Turbo C) ===\n\n");

  old_int4 = getvect(4);
  setvect(4, new_int4);
  printf("new INT 4 handler installed\n\n");

  r = safe_add(0x7FFF, 1);
  printf("case1: 7FFFh + 1     -> %d, flag = %d\n", r, overflow_flag);

  r = safe_add(1, 1);
  printf("case2: 1 + 1         -> %d, flag = %d\n", r, overflow_flag);

  r = safe_add((int)0x8000, (int)0xFFFF);
  printf("case3: 8000h + FFFFh -> %d, flag = %d\n", r, overflow_flag);

  setvect(4, old_int4);
  printf("\nvector restored, done.\n");

  return 0;
}
