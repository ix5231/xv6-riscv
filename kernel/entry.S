        # qemu -kernel loads the kernel at 0x80000000
        # and causes each hart (i.e. CPU) to jump there.
        # kernel.ld causes the following code to
        # be placed at 0x80000000.
.section .text
.global _entry
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)

        # start.cに定義されるstack0にスタック領域が確保されている
        # > // entry.S needs one stack per CPU.
        # > __attribute__ ((aligned (16))) char stack0[4096 * NCPU];
        # sp <- stack0のアドレス
        la sp, stack0
        # a0 <- 1024 * 4 = 4096
        li a0, 1024*4
        # CSRよりa1へmhartid(hartsのID)を入れる
        # mhartidは0始動
        csrr a1, mhartid
        # a1++;
        addi a1, a1, 1
        # a0 <- a0 * a1
        # a1はmhartid+1なので、コア番号（1始まり）
        mul a0, a0, a1
        # sp <- sp + a0
        # stack0の大きさ（スタックサイズ）は4096 * NCPU
        # なので、上に書いてある通り4096バイトのスタックを
        # 各コアごとに入れるということか

        # この_entryは各コアで実行されるので、それぞれのコアで
        # 4096バイトのスタックを確保することになる。
        add sp, sp, a0
        # jump to start() in start.c
        call start
spin:
        j spin
