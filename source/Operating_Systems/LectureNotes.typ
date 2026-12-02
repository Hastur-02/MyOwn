//页脚
#set page(footer: [
  操作系统
  #h(1fr)
  #context([#counter(page).display(
    "1/1",
    both: true,
  )])
])
//代码块设置
  #import "@preview/codly:1.0.0": *
  #show: codly-init.with()
  #codly(languages: (
    Verilog: (name: "Verilog",  color: rgb("#CE412B")),
  ))
//注释块设置
  #import "@preview/showybox:2.0.4": showybox
  #import "@preview/colorful-boxes:1.4.3": *
  #let note(content) = showybox(
    title-style: (
      weight: 900,
      color: red.darken(40%),
      sep-thickness: 0pt,
      align: center
    ),
    frame: (
      title-color: red.lighten(80%),
      border-color: red.darken(40%),
      thickness: (left: 1pt),
      radius: 0pt
    ),
    title: "注意", 
    content
  )
  #let eg(title, content) = showybox(
                              frame: (
                                border-color: red.darken(30%),
                                title-color: red.darken(30%),
                                radius: 0pt,
                                thickness: 2pt,
                                body-inset: 2em,
                                dash: "densely-dash-dotted"
                              ),
                              title: title,
                              content
                            ) 
  #let stick(content) = stickybox(
                          rotation: 3deg,
                          width: 17cm,
                          content
                        )
//标题
  #import "@preview/numbly:0.1.0": numbly
  #set heading(numbering: numbly(
    "第{1}章",
    "{1}.{2}",
    "{1}.{2}.{3}",
  ))
//字体设置
  #import "@preview/cuti:0.2.1": show-cn-fakebold
  #show: show-cn-fakebold
  #set text(10pt,font: ("Consolas", "STKaiti"))
  // #set text(top-edge: 0.7em, bottom-edge: -0.3em)
//缩进设置
  #set par(first-line-indent: 2em)
  #import "@preview/indenta:0.0.3": fix-indent
  #show: fix-indent()
//页边距设置
  #set par(
    justify: true,
    leading: 1em,
    first-line-indent: 2em
  )
//甘特图设置
  #import "@preview/timeliney:0.4.0"



#align(center, text(30pt)[
  操作系统原理与实践笔记
])
#align(center, text(15pt)[
  Hmmmm
])
#outline(indent: auto, depth: 2)



#pagebreak()

= Intro
  == 什么是操作系统OS？
    + 第一个答案：是夹在应用和硬件之间的层级，由于用户难以直接使用硬件，所以需要OS来提供接口，屏蔽底层硬件的复杂性。
    + 第二个答案：资源的抽象与定位（abstractor and allocator）：操作系统定义了一系列与硬件资源（比如CPU/Disk/RAM）相对应的逻辑资源（process/files/arrays），以及逻辑资源对应的操作；决定了资源的分配
      #stickybox(
        rotation: 3deg,
        width: 17cm,
        "Popular yet very wrong definition: It’s the one program (in fact, its “kernel” component) that runs at all times"
      ) 
    + 实际上，回答什么属于操作系统，什么不是操作系统的一部分也很重要
  == 操作系统的工作
    === 操作系统的启动
      - 当计算机启动时，它需要运行第一个程序：引导程序（bootstrap program）
        - 该程序存储在ROM中
        - 又称为firmware（固件）/bootloader
        - 我们在Lab中使用OpenSBI来模拟引导程序的行为
      - 初始化计算机：设置内存、处理器、设备等
      - 定位并加载OS内核
      - 内核开始工作，等待*事件*发生,在这之前什么都不干
    === 多程序
      - 现在的操作系统允许多个程序（进程，processes）同时运行
      - 由操作系统决定并执行程序在内存中的运行，决定运行顺序的策略也有很多种，最常用的为Time-sharing（分时共享）：多个程序轮流占用CPU时间，每个程序运行一段时间，再切换到另一个程序、
    === OS的运行
      + 操作系统的代码被存储在内存的一块专门空间中，由Bootloader加载
      + 这一部分代码有时会被进程调用
        - 跳转至OS代码片段，并在稍后返回
      + 每个进程（代码+数据）都被加载进memory
      + OS负责存储器的安全
        #figure(
          caption: "Memory layout of a typical OS",
          image("./img/kernel.png",width:50%)
        )
    === 系统内核
      + 内核并不是一个运行的程序，而是一段时时刻刻都准备执行的代码，在被需要时，可以代替一个进程完成危险的工作（有关硬件的操作）
      + 在上面这张图中，内核占据了memory的一部分空间，但是好的设计并不能占据过多的空间
        - 必须权衡必要的功能
        - 两个原则：mean&lead
        - 更进一步，内核没有内存保护（它是用来监督segmentation fault的），没有人来监督它
      + 所以设计内核时应该非常小心
    === OS功能的实现
      + 之前我们说过，OS的作用是资源的抽象和定位，负责资源的分配，这些功能应该如何实现？
      + 在CPU中有一系列限制的指令：只有OS有权限执行它们，而CPU根据当前的权限等级决定能否执行它们：
        - 直接访问IO设备
        - 内存访问控制
        - 控制用寄存器
        - 关闭处理器的指令
    === 操作系统的权限/模式
      + 所有的现代处理器都支持至少两种执行模式：
        - Unprivileged mode（非特权模式）：用户程序运行在这个模式下，只能访问受限的内存空间，不能访问特权指令
        - Privileged mode（特权模式）：操作系统运行在这个模式下，可以访问所有内存空间，可以执行特权指令
      + 计算机当前的模式由一个受保护的控制寄存器来存储，在执行指令前，CPU会检查这个寄存器，以确定当前的模式，用户的代码在user模式下运行，OS代码在kernel模式下运行
      + 具体实现（这一部分更加贴近计组的内容）：
        - Decode
        - 检查指令的权限
        - 如果指令为特权指令，并且当前模式不是特权模式，则中止执行
      + 当前的许多指令集架构都支持2种及以上的模式，每个模式都有单独的权限描述
    === OS事件(events)
      + 事件Event是控制流（control flow，即程序/表达式执行的顺序）的一些不寻常的改变，与之相对的是类似跳转指令的变化
      + 一个事件能够停止程序执行/改变Mode/改变context
      + 系统内核为每一种事件类型都定义了一个处理程序Handler
      + 当OS被启动时，所有访问内核的行为都可以视为一个事件发生的结果，也就是说，OS可以视为一个巨大的事件处理器，它可以处理各种事件，并根据需要调用相应的处理程序,，用C语言描述，也就是
        ```c
          void process_event(event) {
            switch(event.type) {
              case NETWORK_COMMUNICATION:
                NetworkManager.handle_event(event);
                break;

              case SEGMENTATION_FAULT:
              case INVALID_MODE:
                ProcessManager.handle_event(event);
                break;
              
              ...
            }
            return;
          }
        ```
      + 在我们这里，事件可以分为两类：  
        + interrupt（中断）：由外部设备产生的事件，比如键盘、鼠标等，
        + exception/trap（异常）：由指令执行引起的事件，比如除0错误、段错误等
      + 此时CPU暂停当前程序，转而执行OS的处理程序，导致内核的一些工作/进程的中止
      + 如果内核的程序又出现了错误，比如引用空指针，零除等严重错误，这就可能导致系统崩溃，OS会终止系统，保存现有状态，锁定机器，并向用户显示错误信息
      + 系统调用（system call）：*可以视为一种特殊的TRAP*，是操作系统提供给用户程序的接口，用户程序可以通过系统调用请求OS提供的服务，比如创建进程/写入磁盘/读取网卡，所有的ISA都会提供以下的系统调用：
        - 造成一个trap，映射到一个内核的处理程序
        - 传递一个参数用于指示系统调用的类型
        - 保存Caller的信息（PC/regs/mode），以便之后恢复Caller的执行
        #figure(
          caption: "一个典型的System call过程",
          image("./img/syscall.png")
        )
    === Timers
      + 需求：OS必须控制CPU，有一个时间观念，以免程序不合理地占用时间
      + 解决方案：引入定时器Timer，定时器每隔一段时间（比如1ms-1s）就向发出一个事件，内核可以根据定时器的到来，决定是否切换到另一个进程
      + 使用权限指令才能修改timer
      ```c
          void process_event(event) {
            Timer.set(1000);//Generate an event in 1000 time units
            switch(event.type) {
              case NETWORK_COMMUNICATION:
                NetworkManager.handle_event(event);
                break;

              case SEGMENTATION_FAULT:
              case INVALID_MODE:
                ProcessManager.handle_event(event);
                break;
              case TIMER:
                Timer.handleEvent(event);
                break;
              ...
            }
            return;
          }
        ```

  == 操作系统的服务总览
    === 进程管理 Process Management
      + 一个Process就是一个正在运行的程序
        - Program：被动的实体
        - Process：活跃的实体
      + OS负责：
        - 进程的创建与删除
        - 进程的暂停与恢复
        - 进程的同步
        - 进程的通信
        - 死锁的处理
    === 内存管理 Memory Management
      + Kernel一直在memory中
      + OS负责：
        - 追踪哪一部分的内存正在被什么进程使用
        - 决定把哪些进程/数据存储/取出内存
        - 内存的分配与回收
      + 并不负责缓存

    === 存储管理 Storage Management
      + OS将所有的存储都抽象为逻辑储存单元（file）
      + OS对File进行管理，包括：
        - 创建/删除FIle
        - 修改File
        - 将File映射到内存/磁盘
        - 将File备份到磁盘
        - 空间释放
        - 磁盘规划

    === IO管理 I/O Management  
      + OS会将硬件的特殊性向用户隐藏
      + OS负责：  
        - 驱动程序
        - 一般的device-driver交互

    === 安全 Protection and Security
      + Protection：OS提供的用于控制进程访问资源的机制
      + Security：OS提供的用于保护系统不被恶意攻击的机制
      + OS提供的保护机制：
        - Momory/Device Protection：防止恶意程序访问内存/设备
        - 与进程/file相关联的用户ID
        - Group ID
        - 特权等级的定义，比如Set value of system timer/clear memory/turn off interrupts/modify entries in device-status table/Access I/O device

= OS的结构
  == 总览
    - 操作系统是resource allocator&abstractor/control program 
    - 总的来说，一个操作系统的典型结构如下：
    #figure(
      caption:"OS Structure", 
      image("./img/OSoverview.png")
    )
    - 接下来一个一个介绍
  == User/Operating System Interface
    === CLI
      + command intepreter：允许直接的命令进行控制，从用户获取指令并执行
      + 实现方式：kernel/system program，有时是内置的指令，有时是程序的名称
    === GUI
      + Graphical User Interface：图形化的用户界面，用户通过鼠标点击来控制操作系统
      + 实现方式：图形化的桌面环境，比如Windows，Linux桌面，Mac OS X
      + 图形化的用户接口可以提供更丰富的交互方式，比如拖拽、滚动、拖放、拖动窗口、拖动文件、拖动文件夹等
  == System call
    === 概念
      + 系统调用是操作系统提供给用户程序的接口，用户程序可以通过系统调用请求OS提供的服务
      + 实现语言：一般使用高级语言，如C，C++
      + 使用场景：大多是用户程序API进行访问，而不是直接使用系统调用
      + 3种常见的API：
        - Win32 API：Windows系统的系统调用接口
        - POSIX API：UNIX/Linux系统的系统调用接口
        - Java API：Java vitural machine的系统调用接口
    === 以Write()调用为例
      + 在C语言中，以下两段代码的作用是一样的：
        ```c
          #include <stdio.h>
          int main() {
            printf("Hello world!\n");
            return 0;
          }

          #include <unistd.h>
          int main() {
            write(1, "Hello world!\n", 12);
            return 0;
          }
        ```
        - printf是write调用的wrapper
        - C 程序触发了printf的library调用，这个library会调用write系统调用
      + x86_64的系统调用表存储在arch/x86/entry/syscalls/syscall_64.tbl，记录了各种系统调用以及名称，其中write 的SysCall为1号，entry为sys_write，实现在fs/read_write.c中
        ```c
          # SPDX-License-Identifier: GPL-2.0 WITH Linux-syscall-note
          #
          # 64-bit system call numbers and entry vectors
          #
          # The format is:
          # <number> <abi> <name> <entry point> [<compat entry point> [noreturn]]
          #
          # The __x64_sys_*() stubs are created on-the-fly for sys_*() system calls
          #
          # The abi is "common", "64" or "x32" for this file.
          #
          0	common	read			sys_read
          1	common	write			sys_write
          2	common	open			sys_open
          3	common	close			sys_close
          4	common	stat			sys_newstat
          5	common	fstat			sys_newfstat
          6	common	lstat			sys_newlstat
          7	common	poll			sys_poll
          8	common	lseek			sys_lseek
        ```
      + write的SysCall的调用过程
        - x86_64使用*_syscall_*指令进行系统调用
        - x86_32没有单独设置系统调用指令，而是*_int 0x80_*指令
        - arm64使用*_svc_*指令进行系统调用
        - riscv使用*_ecall_*
        - syscall指令将控制流从user转移到kernel中
        - 调用kernel_entry 代码，与此同时保存所有的user寄存器信息
        - 内核从syscall_table（本质上是一张table）找到并调用write Handler
          ```c  
            SYSCALL_DEFINE3(write, unsigned int, fd, const char __user *, buf,
                size_t, count)
            {
              return ksys_write(fd, buf, count);
            }
          ```
        - 完成工作后，调用ret_to_user，将控制流返回到user空间，恢复user寄存器信息
        #figure(
          caption: "write() system call",
          image("./img/SysCall1.png")
        )
    === 实现
      + 维护了一个表*_syscall table_*，按照*_syscall index_*来组织
      + 系统调用层触发OS kernel中的调用，返回需要的返回值，调用者并不需要知道具体的实现细节，大部分的OS细节都被API隐藏了
      + 另外一个例子：复制文件的系统调用
        #figure(
          caption: "Copying a file using system call",
          image("./img/Copy.png")
        )
      + LINUX提供strace来跟踪系统调用，以cp为例，可以看到：
        ```sh
          student@linux:~/test$ strace -xf cp 1.txt bogus
          execve("/usr/bin/cp", ["cp", "1.txt", "bogus"], 0x7fffe7c07d18 /* 31 vars */) = 0
          brk(NULL)                               = 0x55d058568000 #用于扩展栈
          mmap(NULL, 8192, PROT_READ|PROT_WRITE, MAP_PRIVATE|MAP_ANONYMOUS, -1, 0) = 0x7fe9db85d000 # 用于映射内存
          access("/etc/ld.so.preload", R_OK)      = -1 ENOENT (No such file or directory)
          openat(AT_FDCWD, "/home/student/OperatingSystem/Packages/gmp-6.2.1/glibc-hwcaps/x86-64-v4/libselinux.so.1", O_RDONLY|O_CLOEXEC) = -1 ENOENT (No such file or directory)
          newfstatat(AT_FDCWD, "/home/student/OperatingSystem/Packages/gmp-6.2.1/glibc-hwcaps/x86-64-v4/", 0x7ffcfd9ca4e0, 0) = -1 ENOENT (No such file or directory)
          openat(AT_FDCWD, "/home/student/OperatingSystem/Packages/gmp-6.2.1/glibc-hwcaps/x86-64-v3/libselinux.so.1", O_RDONLY|O_CLOEXEC) = -1 ENOENT (No such file or directory)
          newfstatat(AT_FDCWD, "/home/student/OperatingSystem/Packages/gmp-6.2.1/glibc-hwcaps/x86-64-v3/", 0x7ffcfd9ca4e0, 0) = -1 ENOENT (No such file or directory)
          openat(AT_FDCWD, "/home/student/OperatingSystem/Packages/gmp-6.2.1/glibc-hwcaps/x86-64-v2/libselinux.so.1", O_RDONLY|O_CLOEXEC) = -1 ENOENT (No such file or directory)
          newfstatat(AT_FDCWD, "/home/student/OperatingSystem/Packages/gmp-6.2.1/glibc-hwcaps/x86-64-v2/", 0x7ffcfd9ca4e0, 0) = -1 ENOENT (No such file or directory)
          openat(AT_
        ```
      + 可以看出，cp指令的执行需要大量的系统调用！
    === 标准API
      + 在Linux中使用man指令可以查看各种系统调用的信息，比如有关read的信息打印在了./read.txt文件中
    === SysCall的耗时
      + 使用time指令可以获取程序的耗时，但是只能进行粗略的估计
      + time可以返回3个事件：
        - real time：wall clock time，包括系统调用的时间
        - user time：用户态运行的时间
        - system time：内核态运行的时间，也就是kernel mode，在SysCall中消耗的时间
    === 系统调用中的参数传递
      + 在一般的系统调用中，我们不仅仅需要告知需要的系统调用，还要传递一些额外信息
      + 通常有3种方法用于参数传递：
        - 最简单的方法：使用寄存器传递，然而在某些情况下参数数量要比寄存器的数量多
        - 将参数存储在内存的block/table中，然后将其地址作为一个指针存储在寄存器中
        - 由程序将参数直接存储在栈上，操作系统将参数从栈上取出
        - 第2，3种方法对参数的数量/大小没有限制
    === 在OS中不同service对应的系统调用
      - 一共有数百个系统调用
      #align(center,text(10pt)[
        #set table(
          fill: (x, y) =>
            if x == 0 or y == 0 {
              gray.lighten(40%)
            },
          align: center,
        )
        #show table.cell.where(x: 0): strong
        #show table.cell.where(y: 0): strong
        #table(
          columns: 3,
          [服务类型], [Windows], [Unix],
          table.cell(
            rowspan:3,
              align: horizon,
              [Process Control],
            ),
            [CreateProcess()],[fork()],
            [ExitProcess()],[exit()],
            [WaitForSingleObject()],[wait()],
          table.cell(
            rowspan:4,
              align: horizon,
              [File Management],
            ),
            [CreateFile()],[open()],
            [ReadFile()],[read()],
            [WriteFile()],[write()],
            [CloseHandle()],[close()],
          table.cell(
            rowspan:3,
              align: horizon,
              [Device Management],
            ),
            [SetConsoleMode()],[ioctl()],
            [ReadConsole()],[read()],
            [WriteConsole()],[write()],
          table.cell(
            rowspan:3,
              align: horizon,
              [Information maintenance],
            ),
            [GetCurrentProcessId()], [getpid()],
            [SetTimer()], [alarm()],
            [Sleep()],[sleep()],
          table.cell(
            rowspan:3,
              align: horizon,
              [Communication],
            ),
            [CreatePipe()],[pipe()],
            [CreateFileMapping()],[shm_open()],
            [MapViewOfFile()], [mmap()],
          table.cell(
            rowspan:3,
              align: horizon,
              [Protection],
            ),
            [SetFileSecurity()],[chmod()],
            [InitializeSecurityDescriptor()],[umask()],
            [SetSecurityDescriptorGroup()],[chown()]
          )
        ])
  == Linkers and Loaders 链接器和加载器
    === 概念：从一个C源代码出发
      + 源代码编译为可以加载入任何存储器的目标文件：relocatable object file
      + 链接器将多个目标文件链接成单个二进制可执行文件，同时加入Library的链接
      + 程序reside on sencondary storage device，需要加载器将其加载到内存中运行，Relocation将最终的地址分配到程序的各个部分，然后根据地址调节程序中的代码和数据
      + 现在的系统并不会将Library和object file一起链接入可执行文件，而是使用动态链接库（Dynamic Link Library，DLL）来实现，DLL在运行时才被加载到内存中，因此可以实现更灵活的更新和共享
        #figure(
          caption: "Linker and Loader",
          image("./img/LinkerLoader.png")
        )
    === ELF格式
      + 在刚刚的例子中，main是个什么东西？- 是ELF文件
      + ELF（Executable and Linkable Format）格式是Linux系统上可执行文件和链接库的标准格式，包含以下信息：
        - Program Header: 程序头部，描述了程序的各个部分，比如代码段、数据段、bss段等
        - Section Header table: For Linker and Loader
        - .text：代码段，包含了程序的指令
        - .rodata：只读数据段，包含了程序的只读数据
        - .data：数据段，包含了程序的初始化数据
        - .bss：未初始化数据段，包含了程序的未初始化变量
      - 使用readelf命令可以查看ELF文件信息
        ```sh
          student@linux:~/test$ readelf -S main
          There are 29 section headers, starting at offset 0x3658:

          Section Headers:
            [Nr] Name              Type             Address           Offset
                Size              EntSize          Flags  Link  Info  Align
            [ 0]                   NULL             0000000000000000  00000000
                0000000000000000  0000000000000000           0     0     0
            [ 1] .interp           PROGBITS         0000000000000318  00000318
                000000000000001c  0000000000000000   A       0     0     1
            [ 2] .note.gnu.pr[...] NOTE             0000000000000338  00000338
                0000000000000030  0000000000000000   A       0     0     8
            [14] .text             PROGBITS         0000000000001040  00001040
                00000000000000f8  0000000000000000  AX       0     0     16
            [15] .fini             PROGBITS         0000000000001138  00001138
                000000000000000d  0000000000000000  AX       0     0     4
            [16] .rodata           PROGBITS         0000000000002000  00002000
                0000000000000004  0000000000000004  AM       0     0     4
            [23] .data             PROGBITS         0000000000004000  00003000
                0000000000000010  0000000000000000  WA       0     0     8
            [24] .bss              NOBITS           0000000000004010  00003010
                0000000000000008  0000000000000000  WA       0     0     1
      ```
      + header
        - magic number：比如用于标明elf格式，在Unix/Xlinux阵营没有后缀，都是用magic number来区分文件类型
      + 一个C程序的memory layout
        // #figure(
        //   caption: "Memory Layout of a C Program",
        //   image("./img/MemoryLayout.png")
        // )

    === Linking 链接
      + 静态链接 Static Linking：将所有的object file和library链接成一个可执行文件,在静态链接情况下,操作系统可以把控制权转交给可执行文件的入口地址,然后程序开始执行
      + 动态链接 Dynamic Linking：将object file和library链接成一个可执行文件，同时将library加载到内存中运行，实现更灵活的更新和共享
        - 通过重复使用已加载的library（动态链接库一般以.so为后缀），可以减少ELF文件大小，提高加载速度，gcc默认使用动态链接
        - 问题：如何解决library的调用问题？- 由Loader解决
      + 静态链接的ELF中没有.interp（interpreter）段，而动态链接的ELF中有.interp段,这一个片段描述了动态连接器的路径，在Loader装载可执行文件时，会根据这个路径找到动态连接器，然后将library（.so文件）加载到内存中运行
        ```sh
          student@linux:~/test$ objdump -s main

          main:     file format elf64-x86-64

          Contents of section .interp:
          0318 2f6c6962 36342f6c 642d6c69 6e75782d  /lib64/ld-linux-
          0328 7838362d 36342e73 6f2e3200           x86-64.so.2.
        ```
      + 静态VS动态：
    === 运行可执行文件
      + 运行可执行文件，Loader面对的是ELF文件，它需要做以下工作：
        - 将ELF中的信息映射到内存中，包括代码段、数据段、bss段等
        - 将动态链接库加载到内存中
      + ELF文件中的Section header table记录了各个段的位置，Loader根据这个信息将ELF文件映射到内存中
      + Who sets ELF file mapping? - kenel (exec syscall)
      + Who set stack and heap? - kenel (exec syscall)
      + Who setups libraries? - loader(ld-xxx) 
      + 程序执行过程：再次使用strace()
        ```sh
          student@linux:~/test$ strace ./hello.static
          execve("./hello.static", ["./hello.static"], 0x7ffea88c4dd0 /* 30 vars */) = 0
          brk(NULL)                               = 0x1735000
          brk(0x1735d00)                          = 0x1735d00
          arch_prctl(ARCH_SET_FS, 0x1735380)      = 0
          set_tid_address(0x1735650)              = 41558
          set_robust_list(0x1735660, 24)          = 0
          rseq(0x1735ca0, 0x20, 0, 0x53053053)    = 0
          prlimit64(0, RLIMIT_STACK, NULL, {rlim_cur=8192*1024, rlim_max=RLIM64_INFINITY}) = 0
          readlinkat(AT_FDCWD, "/proc/self/exe", "/home/student/test/hello.static", 4096) = 29
          getrandom("\xb8\x5e\x47\x9b\x53\xaf\xae\xf6", 8, GRND_NONBLOCK) = 8
          brk(NULL)                               = 0x1735d00
          brk(0x1756d00)                          = 0x1756d00
          brk(0x1757000)                          = 0x1757000
          mprotect(0x4a5000, 20480, PROT_READ)    = 0
          fstat(1, {st_mode=S_IFCHR|0620, st_rdev=makedev(0x88, 0), ...}) = 0
          write(1, "Hello World", 11Hello World)             = 11
          exit_group(0)                           = ?
          +++ exited with 0 +++
        ```
      + 问题：运行main的时候从哪里开始？
        - 对于静态链接，所有的代码都储存在单个二进制文件中，并不需要动态Loader，\_start就是程序入口，执行的时候kernel会运行load_thread_common，入口写入user PDA的regs
        ```sh
          student@linux:~/test$ readelf -h hello.static
          ELF Header:
            Magic:   7f 45 4c 46 02 01 01 03 00 00 00 00 00 00 00 00
            Class:                             ELF64
            Data:                              2's complement, little endian
            Version:                           1 (current)
            OS/ABI:                            UNIX - GNU
            ABI Version:                       0
            Type:                              EXEC (Executable file)
            Machine:                           Advanced Micro Devices X86-64
            Version:                           0x1
            Entry point address:               0x401720 #程序入口
            Start of program headers:          64 (bytes into file)
            Start of section headers:          783504 (bytes into file)
            Flags:                             0x0
            Size of this header:               64 (bytes)
            Size of program headers:           56 (bytes)
            Number of program headers:         10
            Size of section headers:           64 (bytes)
            Number of section headers:         28
            Section header string table index: 27
        ```
      + 随后查看汇编代码，发现确实是\_start的地址：
        ```asm
          0000000000401720 <_start>:
          401720:       f3 0f 1e fa             endbr64
          401724:       31 ed                   xor    %ebp,%ebp
          401726:       49 89 d1                mov    %rdx,%r9
          401729:       5e                      pop    %rsi
          40172a:       48 89 e2                mov    %rsp,%rdx
          40172d:       48 83 e4 f0             and    $0xfffffffffffffff0,%rsp
          401731:       50                      push   %rax
          401732:       54                      push   %rsp
          401733:       45 31 c0                xor    %r8d,%r8d
          401736:       31 c9                   xor    %ecx,%ecx
          401738:       48 c7 c7 45 18 40 00    mov    $0x401845,%rdi
          40173f:       67 e8 ab 25 00 00       addr32 call 403cf0 <__libc_start_main>
          401745:       f4                      hlt
          401746:       66 2e 0f 1f 84 00 00    cs nopw 0x0(%rax,%rax,1)
          40174d:       00 00 00
        ```
      #figure(
        caption: "Running a binary file",
        image("./img/ELF.png")
      )
      + 对于动态链接，使用strace
        ```sh
        student@linux:~/test$ strace ./hello.dynamic
        execve("./hello.dynamic", ["./hello.dynamic"], 0x7fffd5d80c30 /* 30 vars */) = 0
        brk(NULL)                               = 0x564e7f1b8000
        mmap(NULL, 8192, PROT_READ|PROT_WRITE, MAP_PRIVATE|MAP_ANONYMOUS, -1, 0) = 0x7f93e5333000
        access("/etc/ld.so.preload", R_OK)      = -1 ENOENT (No such file or directory)
        openat(AT_FDCWD, "/home/student/OperatingSystem/Packages/gmp-6.2.1/glibc-hwcaps/x86-64-v4/libc.so.6", O_RDONLY|O_CLOEXEC) = -1 ENOENT (No such file or directory)
        newfstatat(AT_FDCWD, "/home/student/OperatingSystem/Packages/gmp-6.2.1/glibc-hwcaps/x86-64-v4/", 0x7ffe2d9fb3f0, 0) = -1 ENOENT (No such file or directory)
        openat(AT_FDCWD, "/home/student/OperatingSystem/Packages/gmp-6.2.1/glibc-hwcaps/x86-64-v3/libc.so.6", O_RDONLY|O_CLOEXEC) = -1 ENOENT (No such file or directory)
        newfstatat(AT_FDCWD, "/home/student/OperatingSystem/Packages/gmp-6.2.1/glibc-hwcaps/x86-64-v3/", 0x7ffe2d9fb3f0, 0) = -1 ENOENT (No such file or directory)
        openat(AT_FDCWD, "/home/student/OperatingSystem/Packages/gmp-6.2.1/glibc-hwcaps/x86-64-v2/libc.so.6", O_RDONLY|O_CLOEXEC) = -1 ENOENT (No such file or directory)
        newfstatat(AT_FDCWD, "/home/student/OperatingSystem/Packages/gmp-6.2.1/glibc-hwcaps/x86-64-v2/", 0x7ffe2d9fb3f0, 0) = -1 ENOENT (No such file or directory)
        openat(AT_FDCWD, "/home/student/OperatingSystem/Packages/gmp-6.2.1/libc.so.6", O_RDONLY|O_CLOEXEC) = -1 ENOENT (No such file or directory)
        newfstatat(AT_FDCWD, "/home/student/OperatingSystem/Packages/gmp-6.2.1/", {st_mode=S_IFDIR|0755, st_size=4096, ...}, 0) = 0
        openat(AT_FDCWD, "glibc-hwcaps/x86-64-v4/libc.so.6", O_RDONLY|O_CLOEXEC) = -1 ENOENT (No such file or directory)
        openat(AT_FDCWD, "glibc-hwcaps/x86-64-v3/libc.so.6", O_RDONLY|O_CLOEXEC) = -1 ENOENT (No such file or directory)
        openat(AT_FDCWD, "glibc-hwcaps/x86-64-v2/libc.so.6", O_RDONLY|O_CLOEXEC) = -1 ENOENT (No such file or directory)
        openat(AT_FDCWD, "libc.so.6", O_RDONLY|O_CLOEXEC) = -1 ENOENT (No such file or directory)
        openat(AT_FDCWD, "/etc/ld.so.cache", O_RDONLY|O_CLOEXEC) = 3
        fstat(3, {st_mode=S_IFREG|0644, st_size=27739, ...}) = 0
        mmap(NULL, 27739, PROT_READ, MAP_PRIVATE, 3, 0) = 0x7f93e532c000
        close(3)                                = 0
        openat(AT_FDCWD, "/lib/x86_64-linux-gnu/libc.so.6", O_RDONLY|O_CLOEXEC) = 3
        read(3, "\177ELF\2\1\1\3\0\0\0\0\0\0\0\0\3\0>\0\1\0\0\0\220\243\2\0\0\0\0\0"..., 832) = 832
        pread64(3, "\6\0\0\0\4\0\0\0@\0\0\0\0\0\0\0@\0\0\0\0\0\0\0@\0\0\0\0\0\0\0"..., 784, 64) = 784
        fstat(3, {st_mode=S_IFREG|0755, st_size=2125328, ...}) = 0
        pread64(3, "\6\0\0\0\4\0\0\0@\0\0\0\0\0\0\0@\0\0\0\0\0\0\0@\0\0\0\0\0\0\0"..., 784, 64) = 784
        mmap(NULL, 2170256, PROT_READ, MAP_PRIVATE|MAP_DENYWRITE, 3, 0) = 0x7f93e511a000
        mmap(0x7f93e5142000, 1605632, PROT_READ|PROT_EXEC, MAP_PRIVATE|MAP_FIXED|MAP_DENYWRITE, 3, 0x28000) = 0x7f93e5142000
        mmap(0x7f93e52ca000, 323584, PROT_READ, MAP_PRIVATE|MAP_FIXED|MAP_DENYWRITE, 3, 0x1b0000) = 0x7f93e52ca000
        mmap(0x7f93e5319000, 24576, PROT_READ|PROT_WRITE, MAP_PRIVATE|MAP_FIXED|MAP_DENYWRITE, 3, 0x1fe000) = 0x7f93e5319000
        mmap(0x7f93e531f000, 52624, PROT_READ|PROT_WRITE, MAP_PRIVATE|MAP_FIXED|MAP_ANONYMOUS, -1, 0) = 0x7f93e531f000
        close(3)                                = 0
        mmap(NULL, 12288, PROT_READ|PROT_WRITE, MAP_PRIVATE|MAP_ANONYMOUS, -1, 0) = 0x7f93e5117000
        arch_prctl(ARCH_SET_FS, 0x7f93e5117740) = 0
        set_tid_address(0x7f93e5117a10)         = 44173
        set_robust_list(0x7f93e5117a20, 24)     = 0
        rseq(0x7f93e5118060, 0x20, 0, 0x53053053) = 0
        mprotect(0x7f93e5319000, 16384, PROT_READ) = 0
        mprotect(0x564e7d54a000, 4096, PROT_READ) = 0
        mprotect(0x7f93e536b000, 8192, PROT_READ) = 0
        prlimit64(0, RLIMIT_STACK, NULL, {rlim_cur=8192*1024, rlim_max=RLIM64_INFINITY}) = 0
        munmap(0x7f93e532c000, 27739)           = 0
        fstat(1, {st_mode=S_IFCHR|0620, st_rdev=makedev(0x88, 0), ...}) = 0
        getrandom("\x3b\xa2\xf3\x8b\x2a\x95\x1c\x41", 8, GRND_NONBLOCK) = 8
        brk(NULL)                               = 0x564e7f1b8000
        brk(0x564e7f1d9000)                     = 0x564e7f1d9000
        write(1, "Hello World", 11Hello World)             = 11
        exit_group(0)                           = ?
        +++ exited with 0 +++
      ```
      + 可以看到execve后的许多代码进行了动态加载
        - 在load_elf_entry函数中，静态链接的程序直接跳转到\_start函数；动态链接的entry指向了loader

= Process 进程
  == 定义Process
    - 进程与CPU等硬件不同，是一个抽象的概念，它可以被视为一个任务
    - 进程是一个正在被执行的程序
      - Program 是Passive的，它是存储在disk中的可执行文件，在被加载到内存中时，它就成为Process
    - 一个Process包含以下的要素:
      - data：ELF的映射，包含全局变量（.bss,.data）
      - code：也被称为text，是ELF的映射
      - program counter：动态信息，存储下一个要执行的指令的地址
      - register
      - Stack
      - heap
        #figure(
          caption: "Process 在内存中的分布",
          image("./img/ProcessLayout.png")
        )
        #figure(
          caption: "一个C程序在内存中的分布",
          image("./img/ProcessLayout1.png")
        )
        #stickybox(
          rotation: 3deg,
          width: 17cm, 
          text(
            "两个特殊寄存器：SP（stack pointer）和FP（frame pointer）:指向栈顶和栈底，而且通常stack被存储在cache中，因此通常说Stack比Heap更快。")
        )
        #stickybox(
          rotation: 3deg,
          width: 17cm, 
          text("线程和进程的区别：进程是resource组织与保护的单元，而线程是执行单元")
        )
  == stack
    === runtime stack
      - stack中的内容称为activation records（stack frames），当进行函数调用时，会在栈上存储参数/局部变量/返回地址/返回值等等，存入后栈向下增长：
        #grid(
          columns: (110pt,110pt,110pt,110pt),
          rows: (auto, 60pt),
          gutter: 3pt,
          table(
            columns: 1,
            [frame for main()],
            [frame for func()],
            [frame for print()],
            [main() calls func(), \ which calls print()],
          ),
          table(
            columns: 1,
            [frame for main()],
            [frame for func()],
            [main() calls func(), \ which calls print() print() returns],
          ),
          table(
            columns: 1,
            [frame for main()],
            [frame for func()],
            [frame for add()],
            [frame for g()],
            [main() calls func(),\  which calls print() print() returns func() calls add(), which calls g()],
          ),
          table(
            columns: 1,
            [frame for main()],
            [frame for func()],
            [frame for add()],
            [frame for g()],
            [frame for h()],
            [main() calls func(),\ which calls print() print() returns func() calls add(), which calls g() g() calls h()],
          ),
        )
      - 可以想象到，随着调用的函数越来越多，stack的大小也会向下增长，与此同时Heap 向上增长，因此 Stack 的容量是有限的，当 Stack 被用完时，会发生runtime stack overflow
        - 通常产生一个Trap，引导内核终止程序
        - 经常是因为无限递归
      - memory corruption：使用Stack解决函数嵌套调用的问题
    === 压栈
      使用objdump查看asm，其中函数开头：
        ```asm
        000000000040173f <__libc_start_main>:
          40173f:       48 83 ec 08             sub    $0x8,%rsp
          401743:       48 89 7c 24 10          mov    %rdi,0x10(%rsp)
        ```
      + x29：FP 栈帧，用于组织栈
      + x30：LR （return addr）
      + sp = sp - 64：栈顶指针减64，给FP和LR新分配64字节的空间
    === 同一个Program的不同Process
      + 不同运行时刻的内存布局可能不一样，其中static大小一样，但是内容Layout可能不一样
        - ELF文件的映 射不变
        #figure(
          caption: "不同Process的内存分布",
          image("./img/diff.png")
        )
  == 多进程
    === 关于多进程
      - 早期的计算机都是单进程，而现代的操作系统支持多任务，在Unix系统中，可以使用fork()系统调用创建新的进程
        #figure(
          caption: "多进程的内存分布",
          image("./img/MultiTask.png")
        )
    === Process Control Block PCB
      + PCB （linux中叫task_struct）是进程控制块，包含了进程的所有信息，包括进程的状态、资源、地址空间、调度信息等(*相当于进程的Metadata*)，大概八百多行，每个进程都有对应的唯一PCB，当进程创建时被Allocate，当进程结束时被free，包含以下信息：
        - Process state
        - PC：下一个执行的地址
        - CPU registers
        - CPU 调度状态：优先级/调度队列指针
        - 内存管理：分配给进程的内存
        - 统计信息：CPU使用率/运行时间
        - IO状态：和进程相关的IO设备，打开的文件等等
      + 是内存中的一个数据结构，c语言定义为task_struct，结构如下：
        ```c
          pidt_pid; /* process identifier */ 
          long state; /* state of the process */ 
          unsigned int time_slice/* scheduling information */ 
          struct task_struct*parent;/* this process’s parent */ 
          struct list_headchildren; /* this process’s children */ 
          struct files_struct*files;/* list of open files */ 
          struct mm_struct*mm; /* address space of this process */
        ```
      + 早期Linux中记录了进程在内存中的分布，后期将其并入mm_struct中，
    === 进程的状态
      - 当一个进程执行时，其状态会发生改变：
        + new
        + Running
        + waiting
        + Ready
        + terminated
      #figure(
        caption: "Process 状态",
        image("./img/state.png")
      )
      - 接下来一个一个介绍

  == New 新建进程
    === 进程的树
      + 一个进程可以创建新的进程，自己成为新进程的父节点，形成一个树状结构，（Process Tree）,将这种新建进程的行为称为fork
      + 子进程和父进程可以继承/共享一些资源，或者是全新的，父进程也可以向子进程转递一些参数
      + 创建后，父进程既可以继续执行，也可以等待子进程执行完毕
      + 打印进程PID和PPID（parent PID）
        ```sh
          student@linux:~/os$ ps xao pid,ppid,comm
          PID    PPID COMMAND
            1       0 systemd
            2       1 init-systemd(Ub
            2       1 init-systemd(Ub
            9       2 init
          37       1 systemd-journal
          75       1 systemd-udevd
          97       1 snapfuse
          99       1 snapfuse
          100       1 snapfuse
          102       1 snapfuse
          103       1 snapfuse
          115       1 snapfuse
          119       1 snapfuse
          122       1 snapfuse
          223       1 systemd-resolve
          224       1 systemd-timesyn
          233       1 cron
          234       1 dbus-daemon
          236       1 subiquity-serve
          238       1 snapd
          239       1 systemd-logind
          264       1 agetty
          265       1 agetty
          284       1 unattended-upgr
          308     236 python3.10
          343       2 SessionLeader
          344     343 Relay(345)
          345     344 bash
          346       2 login
          386       1 systemd
          387     386 (sd-pam)
          398     346 bash
          416     308 python3
        12241     345 ps
        ```
        - 0号 进程来自start——kernel的idle
        - 上电后，根据CPU数其中相应数量的init进程，然后启动systemd，随后退化成idle进程，为了省电最后被shutdown
        - systemd进程是初始化完成后的第一个进程user space
        - 后缀d意为demon，守护进程，并不会和user space有交互
    === fork() syscall
      + 作用：创建一个child，和parent一模一样（clone），除了pid
      + 返回值：向parent返回child 的 PID，向child返回0
      + 接收参数：无
      + 两个进程都会继续执行
      + 现在有一个c程序：
        ```c
          int a=12;
          if(pid=fork()) {// PARENT
            // ask the OS to put me in waiting
            sleep(10);
            fprintf(stdout,”a =%d\n”,a);
            while(1);
          } else{// CHILD
            a +=3;
            while(1);
          }
        ```
          - 当fork()被调用后，首先会生成两个一模一样的进程
          - 目前为止只有一个初始化的a，由于pid不同，父进程不会自增
          - 子进程从fork()函数返回后，会从父进程的PCB中拷贝一份，然后执行fork()函数的下一条指令（汇编指令），即执行子进程的main函数
      + 另外一个例子：
        ```c
          int main(intargc, char*arg[]){
            fork();
            if(fork()) {
              fork();
            }
            fork(); 
          }
        ```
        - 问题：一共有多少的进程？
          - 这个问题可以用画图的方法解决：
          #figure(
            caption: "树状图",
            image("img/forkEG.png")
          )
      + 代码实现
        - 相关代码在各各arch目录中，例如arch/x86/kernel/process.c
      + fork()的返回值
        - fork()调用成功时，会向父进程返回子进程的PID，向子进程会返回0,这是如何实现的?
        - 对于父程序而言,fork()可以视为普通的syscall,子进程的pid会作为syscall的返回值储存在pt_regs中,
        ```asm
          /*
          * This is the fast syscall return path.  We do as little as possible here,
          * and this includes saving x0 back into the kernel stack.
          */
          ret_fast_syscall:
            disable_irq				// disable interrupts
            str	x0, [sp, #S_X0]			// returned x0
            ldr	x1, [tsk, #TI_FLAGS]		// re-check for syscall tracing
            and	x2, x1, #_TIF_SYSCALL_WORK
            cbnz	x2, ret_fast_syscall_trace
            and	x2, x1, #_TIF_WORK_MASK
            cbnz	x2, work_pending
            enable_step_tsk x1, x2
            kernel_exit 0
        ```
        - 上面的asm代码在从内核返回时将0作为返回值,其余的时候调用一个函数来设置返回值
          ```c
          static inline void syscall_set_return_value(struct task_struct *task,
					    struct pt_regs *regs,
					    int error, long val)
              {
                regs->regs[0] = (long) error ? error : val;
              }
        ```
        - 对于子程序而言,同样通过pt_regs来设置返回值为0(pt_regs[0]=0),之后我们会知道,当fork时,child的PCB存入内存,然后存入ready队列,随机切换到CPU中
        - switch之后,运行ret_to_fork->ret_to_user->kernel_exit,此时可以恢复pt_regs,
        - 本质是fork()运行时两个进程的context设置不同:
          ```c
            int copy_thread(struct task_struct *p, const struct kernel_clone_args *args)
            {
              unsigned long clone_flags = args->flags;
              unsigned long stack_start = args->stack;
              unsigned long tls = args->tls;
              struct thread_info *thread = task_thread_info(p);
              struct pt_regs *childregs = task_pt_regs(p);

              memset(&thread->cpu_context, 0, sizeof(struct cpu_context_save));

            #ifdef CONFIG_CPU_USE_DOMAINS
              /*
              * Copy the initial value of the domain access control register
              * from the current thread: thread->addr_limit will have been
              * copied from the current thread via setup_thread_stack() in
              * kernel/fork.c
              */
              thread->cpu_domain = get_domain();
            #endif

              if (likely(!args->fn)) {
                *childregs = *current_pt_regs();
                childregs->ARM_r0 = 0;// 设置子进程的返回值为0
                if (stack_start)
                  childregs->ARM_sp = stack_start;
              } else {
                memset(childregs, 0, sizeof(struct pt_regs));
                thread->cpu_context.r4 = (unsigned long)args->fn_arg;
                thread->cpu_context.r5 = (unsigned long)args->fn;
                childregs->ARM_cpsr = SVC_MODE;
              }
              thread->cpu_context.pc = (unsigned long)ret_from_fork;//设置子进程的PC
              thread->cpu_context.sp = (unsigned long)childregs;//设置子进程的SP,最高点放置pt_regs,详情见后面的PCD  

              clear_ptrace_hw_breakpoint(p);

              if (clone_flags & CLONE_SETTLS)
                thread->tp_value[0] = tls;
              thread->tp_value[1] = get_tpuser();

              thread_notify(THREAD_NOTIFY_COPY, thread);

              return 0;
            }
          ```
          ```asm
            /*
            * This is how we return from a fork.
            */
            ENTRY(ret_from_fork)
              bl	schedule_tail
              cmp	r5, #0
              movne	r0, r4
              badrne	lr, 1f
              retne	r5
            1:	get_thread_info tsk
              b	ret_slow_syscall
            ENDPROC(ret_from_fork)
          ```
        - 问题:谁调用了copy_thread？ -copy_process(kernel/fork.c)

    === exec\*() syscall 家族
      + exec调用
        + 在UNIX系统中，fork()调用只会新建与父进程完全相同的子进程，必要时随后会调用execve()等调用来覆盖这一个进程，用新的program来装载对应的memory space，而父进程会call wait()等待子进程terminate
        + 作用：使用一个新的指定Program替换当前的进程image
        + 主要指定的内容：
          - 可执行文件的路径，会重新load binary文件
          - 传递给可执行文件的命令行参数
          - （可能）一系列环境变量
        + 返回值：只有出错时才会返回
        + 十分复杂，有许多版本/变种，C语言中有execl,execle,execlp,execv,execve, and execvp，而Linux内核中有对应的execve
        + Windows中的CreateProcess()等于fork+exec
      + 举例：
        - 
        ```c
          int main() {
            pid_t pid;
            pid = fork();
            if(pid <0){
              printf("fork failed\n");
            }
            else if(pid == 0){
              printf("child process\n");
              char *argv[] = {"ls", "-l", NULL};
              execv("./callee", argv);
              printf("execv failed\n");
            }
            else{
              printf("parent process\n");
              wait(NULL);
            }
            return 0;
          }
        ```
    === 小总结
      + 优缺点：
        - 简洁：Windows CreateProcess需提供10个参数
        - 分工：fork搭起骨架，exec赋予灵魂
        - 联系：保持进程与进程之间的关系
        - 复杂：关系到两个系统的调用
        - 性能差
        - 安全问题：无法用一个进程控制整个系统，之前提到kthread和systemd的ppid都是0，之所以要分开，是因为fork创建的是整个拷贝，因此内核和user space的memory layout相同，user space可以通过fork获取kernel的信息，攻击kernel，将systemd和kthread单独fork可以避免这个问题
      + 问题：为什么strace不显示fork()？

  == Terminate 终止进程
    === exit() syscall
      + 作用：终止当前进程，释放所有的资源，包括物理/虚拟内存，打开的文件，IO缓存
      + 接收参数：一个整数，作为exit/return/error code
    === kill
      - 每个进程都会接收默认终止信号，但是都可以选择自己的Handler
  == Wait 
    === wait() syscall
      + 作用：暂停进程直到子进程terminate
      + 返回值：子进程的PID和exit code
    === waitpid() syscall
      + 作用：waitpid()可以指定等待哪个子进程
      + 返回值：子进程的PID和exit code
      + 可以使用WNOHANG选项来不等待
  == 其他的一些知识
    === 进程重启
      - systemd进程关闭，会物理重启
      - 之前为init（init.rc），config有oneshot/restart等选项，在相应服务停止后，会进行操作
    === 进程和信号
      + 信号
        - 信号是一种非同步的事件，比如软件中断
        - 作用：进程通信...
        - 信号产生的原因：
          - ctrl-C 发送SIGINT
          - SEGMENTATIOIN violation 发送SIGBUS
          - 一个进程发送SIGKILL给另一个进程
      + 信号的使用
        - 每个信号都会对进程造成一个默认的影响（比如SIGINT信号会终止进程），但是大多数的信号可以被忽略，或者由用户定义Handler
        - 因为安全原因，SIGKILL/SIGSTOP信号不能被忽略，也不能由用户定义
        - 使用signal()系统调用可以让一个进程决定如何处理某个信号：
          ```c
            signal(SIGINT, SIG_IGN);// ignore signal
            signal(SIGINT, SIG_DFL);// set behavior to default
            signal(SIGINT, my_handler);// customize behavior
            //handler is as:  void my_handler(int sig) { ... }
          ```
      + 一个例子：
        ```c
          #include <stdio.h>
          #include <stdlib.h>
          #include <signal.h>
          void my_handler(int sig) {
            fprintf(stdout,"I don't want to die!\n");");
            return;
          }
          int main() {
            signal(SIGINT, my_handler);
            while(1);
          }
        ```
    === 由信号控制而来：Zombie
      - 一个子进程终止，但是父进程还在等待，这时子进程的PCB会变成僵尸进程，称为Zombie
      - 问题：子进程无法回收何种资源？
        - 子进程的PCB仍然存在
      + 处理：
        - 操作系统开始会保留僵尸进程，因为它们并不会占用CPU资源
        - 会占用内存中的一个slot
        - 当子进程退出时，会向parent发出SIGCHLD信号，父进程可以调用wait()来回收僵尸进程
      - 僵尸进程会被init进程回收，并释放资源

    === 孤儿 Orphans
      + 父进程die，但是子进程还在运行，这时子进程会变成孤儿进程，称为Orphans
      + 处理：  
        - 由pid = 1的进程来回收（adopt）孤儿进程（Linux中为init进程）
        - pid1进程会调用一个处理SIGCHILD信号的handler，这个handler会调用wait()来回收孤儿进程
      + 结论：孤儿进程不会变成僵尸
        #stickybox(
          rotation: 3deg,
          width: 7cm,
          text(
            "衍生的一个奇技淫巧：创建一个和parent完全分离的进程：fork一个子进程，然后Kill parent，让grandparent adopt")
        )      

  == Process Scheduling
    === 关于进程调度
      + 让一个进程独占CPU，可能造成CPU资源浪费，这时可以让进程等待其他进程，让出CPU，这就叫Context Switching
      + 进程调度器会从ready状态的进程中选择一个作为CPU执行的下一个进程
      + 进程调度的核心是维护调度队列：
        - Ready queue：存储在main memory中的进程，等待被调度，共一个
        - wait queue：等待事件的进程（IO等），有几个被wait的对象就有几个wait queue
      + 使用List head链接task_struct，包含两个指针，一个指向下一个task_struct，一个指向上一个task_struct，这样链接了所有的PCD
        ```c
          struct list_head {
            struct list_head *next, *prev;
          };
        ```
        - 只是一个表头，不存储实际的进程信息
        - 除了task_struct以外，还有mm_struct，等等数百种数据结构，而这些数据结构中有表头可以将其相连，使用映射函数可将struct指向的地址映射为各种的struct，只是安全无法保证
        #figure(
          caption: "调度队列",
          image("./img/queue.png")
        )
      + 将一个节点从Ready queue移到wait queue，操作方法和在ADS学的一样
    === 总览
      #figure(
        caption: "进程调度的总览",
        image("./img/Schedule.png")
      )
      - 解释：从数个wait queue中选择一个进程移到ready queue,再到CPU,再从CPU回来,这一个完整的环有什么意义?
        + 第一行，程序等待IO事件
        + 第二行，进程用尽时间片，回到ready queue
        + 第三行：进程调用fork()创建子进程，然后parent call wait,等待child执行完毕
        + 第四行：等待一个interruption
    === 问题
      + 新fork出的进程什么时候被run？ - fork出来的child会进入ready queue，第一次选中的时候run
      + parent和child哪个先run？ - 取决于scheduling
  == context switching
    === 关于上下文切换
      + context：代表了一个进程的状态，由PCB承载(一种解释就是寄存器,既包含了用户的寄存器,也包含了system的寄存器)
      + 当CPU从一个进程切换到另一个进程时，就会发生上下文切换
        - 首先P0执行，发生切换，将其状态(寄存器)存入PCB0(task_struct)，然后从PCB1中加载P1状态(寄存器)进入CPU
        - P1执行后，重复上述步骤即可
        - 在此期间，idle进程替代了被替换的进程
        #figure(
          caption: "上下文切换",
          image("./img/switch.png")
        )
      + 切换的原因：
        - 寄存器只有一副,切换进程的时候会将其值抹除
      + 切换耗时：
        - Pure overhead
        - 在切换时CPU不做任何事情，OS/PCB越复杂，切换越慢
        - 时间还依赖于硬件支持，有些硬件提供多组CPU，这样就可以同时切换多个上下文
    === 实现
      + 在entry.S文件中：
        ```asm
          /*
          * Register switch for AArch64. The callee-saved registers need to be saved
          * and restored. On entry:
          *   x0 = previous task_struct (must be preserved across the switch)
          *   x1 = next task_struct
          * Previous and next are guaranteed not to be the same.
          *
          */
          SYM_FUNC_START(cpu_switch_to)
            mov	x10, #THREAD_CPU_CONTEXT
            add	x8, x0, x10 //让x8指向cpu_context的起始地址
            mov	x9, sp //x9存sp
            stp	x19, x20, [x8], #16		// store callee-saved registers
            stp	x21, x22, [x8], #16   // x21和x22存入x8地址,x8加16
            stp	x23, x24, [x8], #16
            stp	x25, x26, [x8], #16
            stp	x27, x28, [x8], #16
            stp	x29, x9, [x8], #16 // 保存FP和SP
            str	lr, [x8] // 保存PC
            add	x8, x1, x10
            ldp	x19, x20, [x8], #16		// restore callee-saved registers
            ldp	x21, x22, [x8], #16
            ldp	x23, x24, [x8], #16
            ldp	x25, x26, [x8], #16
            ldp	x27, x28, [x8], #16
            ldp	x29, x9, [x8], #16
            ldr	lr, [x8]
            mov	sp, x9
            msr	sp_el0, x1 //cred(包含pid/uid；root 的 pid/uid = 0，可以通过修改提升权限，使用task_struct时单独保存栈指针，避免栈指针泄露)
            ptrauth_keys_install_kernel x1, x8, x9, x10
            scs_save x0
            scs_load x1
            ret
          SYM_FUNC_END(cpu_switch_to)
          NOKPROBE(cpu_switch_to)
        ```
      + 解释:
        - task_struct中有一个成员叫thread,thread中有一个成员叫cpu_context,cpu_context中存储了寄存器x19-x30,PC的值
        - x29：FP
        - x30：LR，规定了调用的返回地址
      + 返回地址：
        ```c
          P0(){
            A
            cpu_switch_to();
            B
          }
          P1(){

          }
        ```
        - P0切换到P1,下一次回到CPU时回到A还是B? -B
        - cpu_switch_to()返回至它的caller，最终回到schedule()函数
        #figure(
          caption: "switch",
          image("./img/switch1.png")
        )
          - user 和 kernel栈的不同：前者空间无限，后者空间有限，前者没有pt_regs，后者有pt_regs
          - 两个pc：上面的存储kernel space的pc，下面的存储user space的pc
    === 说明  
      + 内核为每一个执行单元都分配了一个栈,内核的栈大多只有4page=16kb
    === 两个user threads之间的切换pt_regs
      + 首先,context switch必须是privileged指令,发生在kernel中,而context switch只保存kernel寄存器,用户寄存器存在kernel stack(pt_regs)
      + 因此user process先调用kernel_entry(),进入kernel,switch后,kernel_exit()返回user process
      + kernel_entry()
        ```asm
          .macro	kernel_entry, el, regsize = 64
          .if	\el == 0
          alternative_insn nop, SET_PSTATE_DIT(1), ARM64_HAS_DIT
          .endif
          .if	\regsize == 32
          mov	w0, w0				// zero upper 32 bits of x0
          .endif
          stp	x0, x1, [sp, #16 * 0]
          stp	x2, x3, [sp, #16 * 1]
          stp	x4, x5, [sp, #16 * 2]
          stp	x6, x7, [sp, #16 * 3]
          stp	x8, x9, [sp, #16 * 4]
          stp	x10, x11, [sp, #16 * 5]
          stp	x12, x13, [sp, #16 * 6]
          stp	x14, x15, [sp, #16 * 7]
          stp	x16, x17, [sp, #16 * 8]
          stp	x18, x19, [sp, #16 * 9]
          stp	x20, x21, [sp, #16 * 10]
          stp	x22, x23, [sp, #16 * 11]
          stp	x24, x25, [sp, #16 * 12]
          stp	x26, x27, [sp, #16 * 13]
          stp	x28, x29, [sp, #16 * 14]
        ```
  

  == 功能发展
    + 1991年的Linux 0.11,没有List,使用了固定的PCB表;没有ready queue,整个扫描来选择下一个进程;没有wait queue,直接使用array，通过遍历64个数组来选择进程
      ```c
        /*
          *  'schedule()' is the scheduler function. This is GOOD CODE! There
          * probably won't be any reason to change this, as it should work well
          * in all circumstances (ie gives IO-bound processes good response etc).
          * The one thing you might take a look at is the signal-handler code here.
          *
          *   NOTE!!  Task 0 is the 'idle' task, which gets called when no other
          * tasks can run. It can not be killed, and it cannot sleep. The 'state'
          * information in task[0] is never used.
          */
          void schedule(void)
          {
            int i,next,c;
            struct task_struct ** p;

          /* check alarm, wake up any interruptible tasks that have got a signal */

            for(p = &LAST_TASK ; p > &FIRST_TASK ; --p)
              if (*p) {
                if ((*p)->alarm && (*p)->alarm < jiffies) {
                    (*p)->signal |= (1<<(SIGALRM-1));
                    (*p)->alarm = 0;
                  }
                if (((*p)->signal & ~(_BLOCKABLE & (*p)->blocked)) &&
                (*p)->state==TASK_INTERRUPTIBLE)
                  (*p)->state=TASK_RUNNING;
              }

          /* this is the scheduler proper: */

            while (1) {
              c = -1;
              next = 0;
              i = NR_TASKS;
              p = &task[NR_TASKS];
              while (--i) {
                if (!*--p)
                  continue;
                if ((*p)->state == TASK_RUNNING && (*p)->counter > c)
                  c = (*p)->counter, next = i;
              }
              if (c) break;
              for(p = &LAST_TASK ; p > &FIRST_TASK ; --p)
                if (*p)
                  (*p)->counter = ((*p)->counter >> 1) +
                      (*p)->priority;
            }
            switch_to(next);
          }
      ```
    + 1999 年的2.3.0版本
      + include/linux/sched.h
        - task_structdefinition
        - Introduced list, has the unnamed ready queue4
          - Implemented by list
          - task_struct-> prev_run, task_struct-> next_run
      + kernel/sched.c
        - Fixed PCB table, max 512
          - struct task_struct\* task[NR_TASKS] = {&init_task, };
        - schedule（）
          - Go through list to pick the next
      + include/asm-i386/system.h
        - switch_to() definition
      + Has named wait queue
        - Such as motor_waitfor flop disk
        - Sleep_on adds current to wait queue of motor_wait
    + 2001年的2.3.0版本
      + task_structnumber can be dynamic
        - No NR_TASKS definition
      + Has the namedready queue
        - Called runqueue_head, implemented by list
        - Links task_structtogether, using task_struct->run_list
        - Go through list to pick the next
      + Has named wait queue
        - Such as motor_waitfor flop disk
        - Sleep_onadds current to wait queue of motor_wait
    + 2003年的2.6.0版本
      + task_struct number can be dynamic
        - NoNR_TASKS definition
      + Has the namedready queue
        - Called runqueue_head, implemented by struct runqueue
        - Links task_structtogether, using task_struct->run_list
        - Go through priority array to pick the nextHas named wait queue4Such as motor_waitfor flop disk4Sleep_onadds current to wait queue of motor_wait
    + 最新的6.12版本:
        + Too complex, complicated
        + Each schedule policy
          - Has dedicate data structures, such as rt_sched_class, cfs_sched_class
          - Using different runqueue
        + runqueue
          - Can be list based
          - Can be (list + array) based
          - Can be tree based
= CPU Scheduling 调度
  #showybox(
    frame: (
      border-color: red.darken(30%),
      title-color: red.darken(30%),
      radius: 0pt,
      thickness: 2pt,
      body-inset: 2em,
      dash: "densely-dash-dotted"
    ),
    title: "关于调度"
  )[
    用于从ready queue中选择一个进程，将其放到CPU上运行，并决定能够运行的时间
  ]
  #showybox(
      frame: (
        border-color: red.darken(30%),
        title-color: red.darken(30%),
        radius: 0pt,
        thickness: 2pt,
        body-inset: 2em,
        dash: "densely-dash-dotted"
      ),
      title: "线程调度"
    )[
      现在不再以进程为单位进行调度，而是以线程为单位进行调度
    ]
  == 关于CPU调度
    === IO-bound process
      - 简单来说，就是IO用的比较多，性能受制于IO
      - 大多数进程是IO-bound，大多在等待IO，比如磁盘IO，网络IO等
    === CPU-bound
      - 同理，这种进程主要依赖CPU性能，包括图像渲染
    === CPU burst
      - 大多为short burst，少部分为长时间的CPU burst
  == CPU scheduler 调度器
    === Non-preemptive (重音在em)非抢占式
      - 用到不想用为止
    === Preemptive (重音在em)抢占式
      - 给多少CPU时间就给多少，不管什么时候都可以被打断
      - 好处：OS in control，大多数操作系统采用
      - 缺点：实现较为复杂，假设一个进程访问shared resource，如果被抢占，可能会导致数据不一致
    === 以下的情境中会发生调度决定
      +  A process goes from RUNNING to WAITING
        - e.g., waiting for I/O to complete
      + A process goes from RUNNING to READY
        - e.g., when an interrupt occurs (such as a timer going off)
        - 只有它是Non-Preemptive scheduling
      + A process goes from WAITING to READY  
        - e.g., an I/O operation has completed
      + A process goes from RUNNING to TERMINATED
      + A process goes from NEW to READY
    === 物理上的实现：Dispatcher
      - dispatcher用于将CPU控制权从一个进程转移给调度器选择的另一个进程，包括
        + 切换至kernel mode
        + 切换上下文
        + 切换至user mode
        + 跳转至程序的正确位置
      - 相应的延迟：Dispatch latency：从停止一个进程到开始执行另一个进程的时间，这个时间越小越好
  == 调度算法
    #showybox(
      frame: (
        border-color: red.darken(30%),
        title-color: red.darken(30%),
        radius: 0pt,
        thickness: 2pt,
        body-inset: 2em,
        dash: "densely-dash-dotted"
      ),
      title: "调度算法对系统的影响"
    )[
      除了CPU以外，调度算法同样影响系统性能，将手机跑分的进程设为高优先级就能够获得更高跑分，安卓手机用起来卡卡的，这是因为Linux内核的调度算法的调用频率较低，导致无法及时响应
    ]
    === 调度Criteria：优化目标
      + CPU utilization (CPU利用率)
        - 即CPU不在运行idle进程的比例
      + Throughput (吞吐量)
        - 即单位时间内完成的任务数量
      + Response time (响应时间)
        - 即从创建到接收到第一个响应的时间
      + Waiting time (等待时间)
        - 即进程在ready queue的等待时间
      + Turnaround time (周转时间)
        - 即从创建到完成的时间
        #stickybox(
          rotation: 3deg,
          width: 17cm,
          text(
            "以上的优化目标有些是互相冲突的，比如要最大化CPU利用率，就要让CPU运行多个进程，此时waiting time就不可能太小，调度算法就是在它们中间找到一个平衡")
        )
    
    === 使用甘特图表示调度情况
      + 甘特图：
        #timeliney.timeline(
          show-grid: true,
          {
            import timeliney: *
            headerline(group(([*运行时间*], 30)))

            taskgroup({
              task("P2", (0, 3), style: (stroke: 2pt + gray))
              task("P3", (3, 6), style: (stroke: 2pt + gray))
              task("P1", (6, 30), style: (stroke: 2pt + gray))
            })

            milestone(
              at: 0,
              style: (stroke: (dash: "dashed")),
              align(center, [*0*])
            )
            milestone(
              at: 3,
              style: (stroke: (dash: "dashed")),
              align(center, [*3*])
            )
            milestone(
              at: 6,
              style: (stroke: (dash: "dashed")),
              align(center, [*6*])
            )
            milestone(
              at: 30,
              style: (stroke: (dash: "dashed")),
              align(center, [*30*])
            )
          }
        )
      + Waiting time = start time - arrival time
      + Turnaround time = finish time - arrival time
        #align(center,text(10pt)[
          #set table(
            fill: (x, y) =>
              if x == 0 or y == 0 {
                gray.lighten(40%)
              },
            align: center,
            stroke: none,
          )
          #show table.cell.where(y: 0): strong
          #table(
            columns: 5,
            [process], [arrival time], [burst time],[waiting time], [turnaround time],
            [P1],[0],[24],[6],[30],
            [P2],[0],[3],[0],[3],
            [P3],[0],[3],[3],[6],
            [AVG],[],[],[3],[13]
            )
          ])
    === 调度算法一：First-come, first-served (FCFS)
      - 先来先服务
      - 但是如果先来的进程take too long，后面的进程就得等，导致所有的进程都在等，效率低
      - convoy effect：多个进程在等待一个占用时间长的进程，导致总体效率低
      #timeliney.timeline(
          show-grid: true,
          {
            import timeliney: *
            headerline(group(([*运行时间*], 30)))

            taskgroup({
              task("P1", (0, 24), style: (stroke: 2pt + gray))
              task("P2", (24,27), style: (stroke: 2pt + gray))
              task("P3", (27,30), style: (stroke: 2pt + gray))
            })

            milestone(
              at: 0,
              style: (stroke: (dash: "dashed")),
              align(center, [*0*])
            )
            milestone(
              at: 24,
              style: (stroke: (dash: "dashed")),
              align(center, [*3*])
            )
            milestone(
              at: 27,
              style: (stroke: (dash: "dashed")),
              align(center, [*6*])
            )
            milestone(
              at: 30,
              style: (stroke: (dash: "dashed")),
              align(center, [*30*])
            )
          }
        )
        #align(center,text(10pt)[
          #set table(
            fill: (x, y) =>
              if x == 0 or y == 0 {
                gray.lighten(40%)
              },
            align: center,
            stroke: none,
          )
          #show table.cell.where(y: 0): strong
          #table(
            columns: 5,
            [process], [arrival time], [burst time],[waiting time], [turnaround time],
            [P1],[0],[24],[0],[24],
            [P2],[0],[3],[24],[27],
            [P3],[0],[3],[27],[30],
            [AVG],[],[],[17],[27]
            )
          ])
    === 调度算法二：Shortest job first (SJF)
      - 非抢占式的SJF，来了就执行完
        #timeliney.timeline(
          show-grid: true,
          {
            import timeliney: *
            headerline(group(([*运行时间*], 25)))

            taskgroup({
              task("P1", (0, 10), style: (stroke: 2pt + gray))
              task("P2", (12, 18), style: (stroke: 2pt + gray))
              task("P3", (18, 25), style: (stroke: 2pt + gray))
              task("P4", (10, 12), style: (stroke: 2pt + gray))
            })

            milestone(
              at: 0,
              align(center, [*0*])
            )
            milestone(
              at: 10,
              align(center, [*10*])
            )
            milestone(
              at: 12,
              align(center, [*12*])
            )
            milestone(
              at: 18,
              align(center, [*18*])
            )
            milestone(
              at: 25,
              align(center, [*25*])
            )
          }
        )
        #align(center,text(10pt)[
          #set table(
            fill: (x, y) =>
              if x == 0 or y == 0 {
                gray.lighten(40%)
              },
            align: center,
            stroke: none,
          )
          #show table.cell.where(y: 0): strong
          #table(
            columns: 5,
            [process], [arrival time], [burst time],[waiting time], [turnaround time],
            [P1],[0],[10],[0],[10],
            [P2],[2],[6],[10],[16],
            [P3],[4],[7],[14],[21],
            [P4],[5],[2],[5],[7],
            [AVG],[],[],[7.25],[13.5]
            )
          ])
      - 抢占式的SJF，shorstest remaining time，短任务优先，每个时间点检查当前剩余时间最短的进程，选择该进程运行：
        #timeliney.timeline(
          show-grid: true,
          {
            import timeliney: *
            headerline(group(([*运行时间*], 25)))

            taskgroup({
              task("P1", (0, 2),(17,25), style: (stroke: 2pt + gray))
              task("P2", (2, 5),(7,10), style: (stroke: 2pt + gray))
              task("P3", (10, 17), style: (stroke: 2pt + gray))
              task("P4", (5, 7), style: (stroke: 2pt + gray))
            })

            milestone(at: 0,align(center, [*0*]))
            milestone(at: 2,align(center, [*2*]))
            milestone(at: 5,align(center, [*5*]))
            milestone(at: 7,align(center, [*7*]))
            milestone(at: 10,align(center, [*10*]))
            milestone(at: 17,align(center, [*17*]))
            milestone(at: 25,align(center, [*25*]))
          }
        )
        #align(center,text(10pt)[
          #set table(
            fill: (x, y) =>
              if x == 0 or y == 0 {
                gray.lighten(40%)
              },
            align: center,
            stroke: none,
          )
          #show table.cell.where(y: 0): strong
          #table(
            columns: 5,
            [process], [arrival time], [burst time],[waiting time], [turnaround time],
            [P1],[0],[10],[15],[25],
            [P2],[2],[6],[2],[8],
            [P3],[4],[7],[6],[13],
            [P4],[5],[2],[0],[2],
            [AVG],[],[],[5.75],[12]
            )
          ])
      - 被证明为Optimal，但是问题是不可以预先知道任务的长度（上帝视角），因此实际上没什么用
      - 使用预测算法拟合运行时间

    === 调度算法三：Round-robin (RR)
      - RR是一种抢占式的调度算法，使用轮询调度，定义一个interval，通常在10-100ms，当线程在运行时，如果运行时间超过了自己的interval，就把它放回至ready queue，切换到下一个进程，放回线程的方法为FIFO原则
      - 时间片可以是固定的，也可以是可变的
        #timeliney.timeline(
          show-grid: true,
          {import timeliney: *
            headerline(group(([*运行时间*], 30)))
            taskgroup({
              task("P1", (0, 4),(10,14),(14,18),(18,22),(22,26),(26,30), style: (stroke: 2pt + gray))
              task("P2", (4, 7), style: (stroke: 2pt + gray))
              task("P3", (7, 10), style: (stroke: 2pt + gray))
            })
            milestone(at: 0,align(center, [*0*]))
            milestone(at: 4,align(center, [*4*]))
            milestone(at: 7,align(center, [*7*]))
            milestone(at: 10,align(center, [*10*]))
            milestone(at: 14,align(center, [*14*]))
            milestone(at: 18,align(center, [*18*]))
            milestone(at: 22,align(center, [*22*]))
            milestone(at: 26,align(center, [*26*]))
            milestone(at: 30,align(center, [*30*]))
          }
        )
        #align(center,text(10pt)[
          #set table(
            fill: (x, y) =>
              if x == 0 or y == 0 {gray.lighten(40%)},
            align: center,stroke: none,
          )
          #show table.cell.where(y: 0): strong
          #table(
            columns: 5,
            [process], [arrival time], [burst time],[waiting time], [turnaround time],
            [P1],[0],[24],[6],[30],
            [P2],[0],[3],[4],[7],
            [P3],[0],[3],[7],[10],
            [AVG],[],[],[17/3],[47/3]
            )
          ])
      - 选择合适的quantum：时间片太小，切换次数太多，浪费CPU资源，太大又会导致poor Response
    === 调度算法四：Priority scheduling (PS)
      - 优先级调度，优先级高的进程先运行，优先级可以根据线程本身确定，比如拟合运行时间/打开的文件数量等；也可以由用户自行决定
      - 可将Ready queue实现为一个priority queue
      - 问题：低等级的进程可能永远得不到运行，称为starvation，比如网页卡顿
      - 一个解决方法：Priority aging：随着一个进程的等待时间增加，其优先级逐渐升高
    === 调度算法五：Multilevel Queue (MLQ)  
      - 对于有相同优先级的线程，一个朴素的想法是为每一个优先级创建一个队列，在队列内再进行划分
      - 更加general的idea：维护多个队列，在每个队列里面进行scheduling，在队列之间也进行scheduling，队内和队间的策略可以不一样
    === 调度算法六：Multilevel Feedback Queue (MLFQ)
      - 在MLQ的基础上，引入feedback机制，当一个线程没用完时间片，就保持在队列中，因为很可能是IO bound，占用的时间较少
      - 如果这个线程用完了时间片，将其降级 depromote至下一个队列，比如一个有更长时间片的RR队列；最后到降级到一个FCFS队列，因为这里的线程大概率占用CPU时间长
      - 看似是一种反直觉的方法：让占用CPU时间少的先执行
      - 这种Queue使用比较广，因为高度可定制；然而实现和调试较为复杂，每一种system的最优策略可能都不一样
        #figure(
          caption: "Multilevel Feedback Queue",
          image("./img/MLFQ.png")
        )
      #stickybox(
        rotation: 3deg,
        width: 17cm,
        text(
          "评价一个调度算法的好坏，有以下几个标准：
            - 理论分析：极少情况下可以证明最优
            - 模拟实验：验证算法的正确性
            - 实际实现：在kernel中实现算法进行测试")
      )
  == 多线程多核系统
    === 调度方法
      + 多个core，一个queue
      + 多个core，多个queue，每个core都有自己的queue
    === 逻辑线程和物理线程
      - 对于一个线程而言，CPU一部分时间在执行，一部分时间在等待，为了利用memory stall cycles,CPU此时可以运行其他的线程
        #timeliney.timeline(
          show-grid: true,
          {import timeliney: *
            headerline(group(([*线程运行情况*], 10)))
            taskgroup({
              task("thread0", (0,1),(2,3),(4,5),(6,7),(8,9), style: (stroke: 2pt + gray))
              task("thread1", (1,2),(3,4),(5,6),(7,8),(9,10), style: (stroke: 2pt + gray))
            })
          }
        )
      - HART：Hardware Thread
  == Win XP调度
    + 当一个线程wakeup的时候会提升优先级，因为很可能是一个io bound
    #stickybox(
      rotation: 3deg,
      width: 17cm, 
      text(
        "手机上的内核跑idle进程，会被shutdown，因为要省电，手机芯片会采用4大4小的内核，用来省电")
    )
  == Linux调度
    === 查看优先级
      + nice值越小优先级越高，nice的反义词为mean
      ```sh   
        student@linux:~$ ps -e -o uid,pid,ppid,pri,ni,cmd
        UID     PID    PPID PRI  NI CMD
          0       1       0  19   0 /sbin/init
          0       2       1  19   0 /init
          0       9       2  19   0 plan9 --control-socket 6 --log-level 4 --server-fd 7 --pipe-fd 9 --log-truncate
          0      37       1  20  -1 /usr/lib/systemd/systemd-journald
          0      73       1  19   0 /usr/lib/systemd/systemd-udevd
          0      96       1  19   0 snapfuse /var/lib/snapd/snaps/bare_5.snap /snap/bare/5 -o ro,nodev,allow_other,suid
          0      99       1  19   0 snapfuse /var/lib/snapd/snaps/snapd_21465.snap /snap/snapd/21465 -o ro,nodev,allow_other,s
          0     100       1  19   0 snapfuse /var/lib/snapd/snaps/core22_1612.snap /snap/core22/1612 -o ro,nodev,allow_other,s
          0     102       1  19   0 snapfuse /var/lib/snapd/snaps/core22_1621.snap /snap/core22/1621 -o ro,nodev,allow_other,s
          0     103       1  19   0 snapfuse /var/lib/snapd/snaps/snapd_21759.snap /snap/snapd/21759 -o ro,nodev,allow_other,s
          0     105       1  19   0 snapfuse /var/lib/snapd/snaps/gtk-common-themes_1535.snap /snap/gtk-common-themes/1535 -o
          0     117       1  19   0 snapfuse /var/lib/snapd/snaps/ubuntu-desktop-installer_1284.snap /snap/ubuntu-desktop-inst
          0     122       1  19   0 snapfuse /var/lib/snapd/snaps/ubuntu-desktop-installer_1286.snap /snap/ubuntu-desktop-inst
        101     217       1  19   0 /usr/lib/systemd/systemd-resolved
        103     218       1  19   0 /usr/lib/systemd/systemd-timesyncd
          0     224       1  19   0 /usr/sbin/cron -f -P
        102     225       1  19   0 @dbus-daemon --system --address=systemd: --nofork --nopidfile --systemd-activation --syslo
          0     229       1  19   0 /bin/bash /snap/ubuntu-desktop-installer/1286/bin/subiquity-server
          0     232       1  19   0 /usr/lib/snapd/snapd
          0     236       1  19   0 /usr/lib/systemd/systemd-logind
          0     261       1  19   0 /sbin/agetty -o -p -- \u --noclear --keep-baud - 115200,38400,9600 vt220
          0     264       1  19   0 /sbin/agetty -o -p -- \u --noclear - linux
          0     276       1  19   0 /usr/bin/python3 /usr/share/unattended-upgrades/unattended-upgrade-shutdown --wait-for-sig
          0     316     229  19   0 /snap/ubuntu-desktop-installer/1286/usr/bin/python3.10 -m subiquity.cmd.server --use-os-pr
          0     346       2  19   0 /init
          0     347     346  19   0 /init
      1000     348     347  19   0 -bash
          0     349       2  19   0 /bin/login -f
      1000     414       1  19   0 /usr/lib/systemd/systemd --user
      1000     415     414  19   0 (sd-pam)
      1000     428     349  19   0 -bash
          0     446     316  19   0 python3 /snap/ubuntu-desktop-installer/1286/usr/bin/cloud-init status --wait
      1000     639     348  19   0 ps -e -o uid,pid,ppid,pri,ni,cmd
      ```
      - kernel thread 的nice值甚至是负的
    === 调度实现
      + Linux 0.11
        - 使用priority scheduling和round-robin调度算法，表现并不是很好
        ```c
          /*
          *  'schedule()' is the scheduler function. This is GOOD CODE! There
          * probably won't be any reason to change this, as it should work well
          * in all circumstances (ie gives IO-bound processes good response etc).
          * The one thing you might take a look at is the signal-handler code here.
          *
          *   NOTE!!  Task 0 is the 'idle' task, which gets called when no other
          * tasks can run. It can not be killed, and it cannot sleep. The 'state'
          * information in task[0] is never used.
          */
          void schedule(void)
          {
            int i,next,c;
            struct task_struct ** p;

          /* check alarm, wake up any interruptible tasks that have got a signal */

            for(p = &LAST_TASK ; p > &FIRST_TASK ; --p)
              if (*p) {
                if ((*p)->alarm && (*p)->alarm < jiffies) {
                    (*p)->signal |= (1<<(SIGALRM-1));
                    (*p)->alarm = 0;
                  }
                if (((*p)->signal & ~(_BLOCKABLE & (*p)->blocked)) &&
                (*p)->state==TASK_INTERRUPTIBLE)
                  (*p)->state=TASK_RUNNING;
              }

          /* this is the scheduler proper: */

            while (1) {
              c = -1;
              next = 0;
              i = NR_TASKS;
              p = &task[NR_TASKS];
              //Round-robin scheduler
              while (--i) {
                if (!*--p)
                  continue;
                if ((*p)->state == TASK_RUNNING && (*p)->counter > c)
                  c = (*p)->counter, next = i;
              }
              if (c) break;
              //Priority scheduling
              for(p = &LAST_TASK ; p > &FIRST_TASK ; --p)
                if (*p)
                  (*p)->counter = ((*p)->counter >> 1) +
                      (*p)->priority;
            }
            switch_to(next);
          }   
        ```   
      + Linux 1.2
        - 并没有什么变化
        ```c
          asmlinkage void schedule(void)
          {
            int c;
            struct task_struct * p;
            struct task_struct * next;
            unsigned long ticks;

          /* check alarm, wake up any interruptible tasks that have got a signal */

            if (intr_count) {
              printk("Aiee: scheduling in interrupt\n");
              intr_count = 0;
            }
            cli();
            ticks = itimer_ticks;
            itimer_ticks = 0;
            itimer_next = ~0;
            sti();
            need_resched = 0;
            p = &init_task;
            for (;;) {
              if ((p = p->next_task) == &init_task)
                goto confuse_gcc1;
              if (ticks && p->it_real_value) {
                if (p->it_real_value <= ticks) {
                  send_sig(SIGALRM, p, 1);
                  if (!p->it_real_incr) {
                    p->it_real_value = 0;
                    goto end_itimer;
                  }
                  do {
                    p->it_real_value += p->it_real_incr;
                  } while (p->it_real_value <= ticks);
                }
                p->it_real_value -= ticks;
                if (p->it_real_value < itimer_next)
                  itimer_next = p->it_real_value;
              }
          end_itimer:
              if (p->state != TASK_INTERRUPTIBLE)
                continue;
              if (p->signal & ~p->blocked) {
                p->state = TASK_RUNNING;
                continue;
              }
              if (p->timeout && p->timeout <= jiffies) {
                p->timeout = 0;
                p->state = TASK_RUNNING;
              }
            }
          confuse_gcc1:

          /* this is the scheduler proper: */
          #if 0
            /* give processes that go to sleep a bit higher priority.. */
            /* This depends on the values for TASK_XXX */
            /* This gives smoother scheduling for some things, but */
            /* can be very unfair under some circumstances, so.. */
            if (TASK_UNINTERRUPTIBLE >= (unsigned) current->state &&
                current->counter < current->priority*2) {
              ++current->counter;
            }
          #endif
            c = -1000;
            next = p = &init_task;
            for (;;) {
              if ((p = p->next_task) == &init_task)
                goto confuse_gcc2;
              if (p->state == TASK_RUNNING && p->counter > c)
                c = p->counter, next = p;
            }
          confuse_gcc2:
            if (!c) {
              for_each_task(p)
                p->counter = (p->counter >> 1) + p->priority;
            }
            if (current == next)
              return;
            kstat.context_swtch++;
            switch_to(next);
          }
        ```
      + Linux：Linux time slice
        - 使用两个array表示哪个优先级里面还有进程
        - 从右向左scan，扫描bitmap，找到1，拿出ready queue，从这个queue中取出一个task
        - 获得O(1)的调度时间
= IPCs 进程之间的通信
  #showybox(
    frame: (
      border-color: red.darken(30%),
      title-color: red.darken(30%),
      radius: 0pt,
      thickness: 2pt,
      body-inset: 2em,
      dash: "densely-dash-dotted"
    ),
    title: "关于IPC：Inter-Process Communication"
  )[
    进程是资源的allocator和protector，进程保护得太好，不利于资源共享，比如chrome浏览器，最早使用process，发现吃CPU，然后用thread，最后又用回了process
  ]
  == 关于IPC
    - 多个进程见的关系，可能是相互独立，也可能是合作关系，合作的原因有以下几种：
      + 共享信息，比如共享文件
      + 加速计算，同一个task上的多进程
      + 模块化，便利性等等
    - 以chrome浏览器为例，运行着3种进程
      + Broswer进程：处理用户输入，网络请求等
      + Renderer进程：渲染页面，JavaScript，CSS等
      + 插件进程：处理插件，Flash等
      - 一个页面tab就是一个单独的进程
  == IPC模型
    === 两种基本模型  
      #figure(
        caption: "两种基本模型，大多数OS都支持这两种模型",
        image("./img/IPCMd.png")
      )
      + 共享内存模型Shared memory  
        - low-overhead
        - 难以实现
      + 消息传递模型Message passing
        - 适合传输少量数据
        - 容易实现
    === 共享内存模型
      + 进程创建共享的内存区域，一个进程创建内存片段，其他进程将这个片段与自身的address space进行映射，就可以访问这个内存
        #stickybox(
          rotation: 3deg,
          width: 7cm,
          text("这种方法与保护的核心思想相违背了！")
        )
        - 然后，不同的进程借助这一片共享内存进行通信，不准干涉其他进程的执行，而且OS并不介入这一过程
      + 实现案例：使用Bounded buffer  
        ```c
          item next_produced;
          while (true) {
          /* produce an item in next produced */
            while (((in + 1) % BUFFER_SIZE) == out)
              ; /* do nothing */
            buffer[in] = next_produced;
            in = (in + 1) % BUFFER_SIZE;
          }

          item next_consumed;
          while (true) {
            while (in == out)
              ; /* do nothing */
            next_consumed = buffer[out];
            /* consume the item in next consumed */
            out = (out + 1) % BUFFER_SIZE;
          }

          #define BUFFER_SIZE 10
          typedef struct {
          . . .
          } item;

          item buffer[BUFFER_SIZE];
          int in = 0;
          int out = 0;
        ```
      + POSIX标准
        - 进程首先创建共享内存空间： id = shmget(IPC_PRIVATE, size, IPC_R | IPC_W);
        - 其他的进程通过id找到对应的共享内存：shared_memory = (char \*) shmat(id, NULL, 0);
        - 其他进程向共享空间写入数据：sprintf(shared_memory, “hello”);
        - 解除关联：shmdt(shared_memory);
        - 移除共享内存：shmctl(id, IPC_RMID, NULL);
      + 问题：两个进程如何得知对方的ID ?
        - 如果不是父子关系，没有一个特定的方法
        - 如果是父子关系，在调用fork()前，id就已经创建出来了，可以传递给子进程
      + 使用ipcs -a可以查看系统中所有的共享内存
        ```sh
          student@linux:~$ sudo ipcs -a
          [sudo] password for student:

          ------ Message Queues --------
          key        msqid      owner      perms      used-bytes   messages

          ------ Shared Memory Segments --------
          key        shmid      owner      perms      bytes      nattch     status

          ------ Semaphore Arrays --------
          key        semid      owner      perms      nsems
        ```
      + 共享内存的模型打破了保护的核心思想，现代使用*线程*串联多context
    === 消息传递模型  
      + 两个基础操作：send和recv
      + 实现
        - 物理上，可以使用shared memory/hardware bus/Network等等 
        - 逻辑上，分为直接或者间接；原子或者信箱；同步或异步
      + Direct communication
        - 进程之间需要明确直到对方的名称
          ```c
            send (P, message) – send a message to process P
            receive (Q, message) – receive a message from process Q
          ```
        - link
          + 自动生成
          + 一个link关联一对进程，一对进程通过一个link进行通信
          + 单向或者双向
      + Indirect communication  
        - 信息通过邮箱mailbox进行传递，每个邮箱有唯一的id，当不同的进程共享邮箱时，可以进行通信
          ```c
            send(A, message) – send a message to mailbox A
            receive(A, message) – receive a message from mailbox A
          ```
        - link 
          + 当共享邮箱时生成
          + 一个link关联共享它的进程，一对进程可通过多个link进行通信
          + 单向或者双向
        - 问题：当有多个process时，一个发送剩下所有的都会收到，如何保证信息安全？
          + 方法一：让一个link最多关联两个process
          + 方法二：每次最多一个process接收
          + 方法三：让发送者指定接收者
      + synchronization
        - 同步
          + Blocking send：发送者阻塞，直到接收者接收到消息
          + Blocking receive：接收者阻塞，直到发送者发送消息
          + 首先发送信息，阻塞sender，接收者收到信息，停止阻塞，返回信息，sender停止阻塞，继续执行
        - 异步
          + Non-blocking send：发送者不阻塞，不管有没有接收都继续发送
          + Non-blocking receive：接收者不阻塞，不管有没有发送都继续接收，所以要么接收有效信息要么接收空信息
      + buffering
        - buffer是link的缓冲区，有时候sender发送信息过快，receiver接收不及时，buffer就起作用，将消息暂时存放在buffer中，等到receiver空闲的时候再发送
        - 3种实现方法
          + 0容量：没有缓冲，sender必须等待receiver接收完毕
          + 固定容量：有固定大小的buffer，满了就阻塞sender
          + 无限容量：buffer无限大，sender不管接收不接收，从不等待
  == signal 
    - signal是UNIX形式的IPC，用于告知进程发生了某种事件，具体的例子之前举过了
  == 管道Pipe
    === 作用 
      - 两个进程的通信渠道
      - 问题
        + 单向还是双向？
        + 两个进程之间的关系？
    === Ordinary pipes
      - 不能超越创建它的进程，比如一个父进程通过pipe与它创建的子进程进行通信  
        #figure(
          caption: "Ordinary pipes,fd[0] is the read end; fd[1] is the write end",
          image("./img/pipe1.png")
        )
      - 单向
      - Windows中被称为anonimous pipe
    === named pipes
      - 允许两个进程之间没有父子关系，进行双向通信
  == Client-server model
    - 在网络浏览器和网络服务器之间通信
    - 在同一个机器上进行通信
= Thread 线程
  == 关于线程
    === 回顾进程
      - Process = 
        - *code*（text）：开始存储在磁盘中的ELF
        - *data section* （x86的.data/.bss）：存放全局变量
        - *PC*(program counter)：指向下一条指令
        - *registers*：存放CPU的寄存器
        - *runtime stack*：储存临时数据，有专门的register存储stack frame pointer，速度较快
        - *heap*：存放动态分配的内存（malloc，需要使用指针指向，速度较慢）
      #figure(
        caption: "Process",
        image("./img/ProcessLayout1.png")
      )
    === 为什么使用线程？什么是线程？
      + 线程是一个进程中的执行单元，进程中的线程共享资源，包括code/data section/heap/file/signal；线程能够加快进程的执行速度
      + 一个进程中可以有多个线程，至少包含一个线程，这带来了并发优势*concurrency：一个多线程的程序可以同时运行多个任务*
        #grid(columns: (1fr,)*2, inset: 5pt, 
          align(center,text(10pt)[
            #set table(
              fill: (x, y) =>
                if  y < 2 {
                  gray.lighten(40%)
                },
              align: center,
              stroke: none
            )
            #show table.cell.where(y: 1): strong
            #show table.cell.where(y :0): strong
            #table(
              columns: 3,
              [Code],[Data],[Files],
              table.cell(stroke:none,[Registers]),table.cell(stroke:none,[]),table.cell(stroke:none,[Stack]),
              table.cell(colspan:3,[Thread])
            )
          ]),
          align(center,text(10pt)[
            #set table(
              fill: (x, y) =>
                if  y < 2 {
                  gray.lighten(40%)
                },
              align: center,
            )
            #show table.cell.where(y: 1): strong
            #show table.cell.where(y :0): strong
            #table(
              columns: 3,
              table.cell(stroke:none,[Code]),table.cell(stroke:none,[Data]),table.cell(stroke:none,[Files]),
              [Registers],[Registers],[Registers], 
              [Stack],[Stack],[Stack],
              [Thread1],[Thread2],[Thread3],
            )
          ])
        )
      + 一个线程包含自己的id/reg set/一个栈和一个PC，因此可以很小，节省内存
        #figure(
          caption: "Thread",
          image("./img/Thread.png")
        )
    === 优势
      + 较为经济，开销较小，与创建进程相比，只用建立栈，有现成的资源可共享
      + 线程之间的切换较为容易，不同的进程切换时switchmm会切换内存，但是线程切换时只需要切换寄存器自然而然share memory，不需要IPC
      + 响应速度较快，一个线程被阻塞，可以让另一个线程运行，比如用户向服务器请求数据，服务器中线程被阻塞，可以创建另一个线程来响应用户请求
    === 劣势
      + 线程之间没有隔离，一个线程挂了进程就挂了
      + 使用同一个address space，如果一个线程修改了数据，其他线程也会受影响
  == User thread 和 Kernel thread 
    #showybox(
      frame: (
        border-color: red.darken(30%),
        title-color: red.darken(30%),
        radius: 0pt,
        thickness: 2pt,
        body-inset: 2em,
        dash: "densely-dash-dotted"
      ),
      title: "Kernel thread and User thread"
    )[
      + 在User space中，我们可以使用自己喜欢的thread library，比如pthreads，win32 threads，OpenMP等等，来在自己的程序中创建线程；而当我们的线程需要调用内核资源时，对应的工作就需要使用kernel thread，大部分的OS都提供了kernel thread
      + 前者使用user space的栈，而后者的使用kernel space的栈
    ]
    
    === user线程和kernel线程的映射
      + Many-to-one模型，一个kernel线程对应多个user线程，一个user线程对应一个kernel线程
        - 优点：在没有syscall的情况下，可以节省kernel stack，提高效率
        - 缺点：无法充分发挥多核架构的优势，如果一个thread block，占用了kernel thread，其他的线程就无法运行
      + one-to-one模型，一个kernel线程对应一个user线程，一个user线程对应一个kernel线程
        - 缺点：开销过大，kernel 线程要分配额外的栈，overhead过大
        - 优点：实现较为简单，目前硬件资源足够用，因此被linux/win/solaries 9及以后的系统采用
      + many-to-many模型，一个kernel线程对应多个user线程，一个user线程对应多个kernel线程
        - 优点：充分发挥多核架构的优势，可以高效解决并发；如果一个user thread block，可以创造新的kernel thread，继续运行，而不调用syscall时也不用创建额外的kernel thread
      + 2-level 模型，混合2和3
      #stickybox(
        rotation: 3deg,
        width: 17cm,
        text("当user thread需要调用kernel资源时，需要使用kernel thread，kernel thread可以视为user thread的小号，在kenel space中的复制品")
      )
    === Thread Libraries 
      + POSIX threads (pthreads)
        - 由POSIX标准定义，提供线程接口API
        ```c
          #include <pthread.h>
          #include <stdio.h>
          #include <stdlib.h>
          int sum; /* this data is shared by the thread(s) */
          /* The thread will execute in this function */
          void *runner(void *param) {
          int i, upper = atoi(param);
          sum = 0;
          for (i = 1; i <= upper; i++)
            sum += 1;
            pthread_exit(0);
          }

          int main(int arge, char *argv[]) {
            pthread_t tid; /* the thread identifier */
            pthread_attr_t attr; /* set of thread attributes */
            /* set the default attributes of the thread */
            pthread_attr_init(&attr);
            /* create the thread */
            pthread_create(&tid, &attr, runner, argv[1]);
            /* wait for the thread to exit */
            pthread_join(tid, NULL);
            printf("sum = %d\n", sum);
          }

          #define NUM THREADS 10
          /* an array of threads to be joined upon */
          pthread_t workers[NUM_THREADS];
          for (int i = 0; 1 < NUM_THREADS; i++)
            pthread_join(workers[i], NULL);
        ```
      + Windows threads 
        - 与pthreads类似
        ```c
          #include <windows.h>
          #include <stdio.h>
          DWORD Sum; /* data is shared by the thread(s) */

          /* The thread will execute in this function */
          DWORD WINAPI Summation(LPVOID Param){
          DWORD Upper = *(DWORD *)Param;
          for (DWORD i = 1; i ≤ Upper; i++)
            Sum += i;
            return 0;
          }
          int main(int argc, char *argv[])
          {
            DWORD ThreadId;
            HANDLE ThreadHandle;
            int Param;
            Param = atoi(argv[1]);
            /* create the thread */
            ThreadHandle = CreateThread(NULL, 0,
                Summation, /* thread function */
                &Param, /* parameter to thread function */
                0, &ThreadId); /* returns the thread identifier */

            /* now wait for the thread to finish */
            WaitForSingleObject(ThreadHandle, INFINITE);

            /* close the thread handle */ CloseHandle(ThreadHandle);
            printf("sum = %d\n", Sum);
          }
        ```
      + OpenMP
        - 有多少个core就有多少个线程，可以指定可以同时运行的代码
        ```c
          #include <omp.h>
          #include <stdio.h>
          int main(int argc, char *argv[])
          {
            /* sequential code */
            #pragma omp parallel
            {
            printf("I am a parallel
            region.");
            }
            /* sequential code */
            return 0;
          }
          #pragma omp parallel for
          for (i = 0; i < N; i++)
          {
            c[i] = a[i] + b[i];
          }
        ```
      + Java threads
        - 没有内存管理的困难，实现较为简单，JVM最早使用many-to-one模型，只有一个kernel thread，后面使用创建线程的syscall，来在kernel中创建线程
        ```java
          class MyThread extends Thread {
              public void run() {
                . . .
              }
          }
          MyThread t = new MyThread();

          public interface Runnable {
              public abstract void run();
          }
        ```
    === 调用时的行为
      + 调用fork()时，会创建新的进程，但是至于线程，一种可能是复制了调用了fork()的线程，另一种可能是复制了所有的线程
      + 反正执行exec()时，会清空所有的线程
      + 之前说过一个进程是一个线程加上address space  
      + user thread 进行switch，首先进入kernel space，对应的kernel thread进行schedule选择一个context 进行switch，下一个kernel thread存储在kernel中的ready queue中，新的kernel thread 继续运行，可能切换回user space，如果没有sret就继续在kernel中运行
      + one-to-one mapping的时候，user thread syscall，由对应的kernel线程（小号）进行cantext saving至kernel stack，执行syscall代码，两边栈的大小相同（？） 
      + many-to-one mapping的时候，user thread syscall，此时要求kernel stack必须是clean的
  == 线程接受信号
    + 之前我们已经提到过进程处理signal，要么使用默认，要么由用户自行决定处理方式
      - signal()和kill()都是syscall
    + 在多线程的情况下，也同样有多种情况，linux提供各种API，让开发者决定由哪个线程处理信号
      - 将信号传给信号适用的线程
      - 传给所有线程
      - 传给特定的几个线程
      - 使用一个线程专门处理信号
    + UNIX系统中，一个线程指定能够接收哪些信号；在LINUX中，请自行查阅：man pthread_sigmask/man sigemptyset/man sigaction

  == 线程的取消
    + 一个线程想要取消另外一个线程，大致有两种方法
      + asynchroneous cancellation 异步：立即终止
        - 如果在重要进程中被取消，会出现许多许多bug
      + deferred cancellation 推迟：阶段性检测
        - 使用testcancel函数，当thread到达一个称为cancellation point的状态即可结束（触发cleanup handler），默认使用该方法
  == Linux Thread
    + Linux中线程也被称为light-weight process，简称LWP
    + 使用clone()系统调用，可以创建新的线程
      - 与父亲共享execution content 
      - pthread也使用了clone()
      - 编译时加入vm参数
    + 克隆时的flags (部分)
      #align(center,text(10pt)[
            #set table(
              fill: (x, y) =>
                if  y < 2 {
                  gray.lighten(40%)
                },
              align: center,
            )
            #show table.cell.where(y :0): strong
            #table(
              columns: 2,
              [flag],[description],
              [CLONE_FS],[share file system namespace],
              [CLONE_VM],[share memory space],
              [CLONE_SIGHAND],[share signal handlers],
              [CLONE_FILES],[share open files],
            )
          ])
    + thread与task_struct
      - task_struct中的thread Group成员将线程串在一起
        ```c
          struct task_struct {
          ...

          #ifdef CONFIG_CGROUP_SCHED
            struct task_group		*sched_task_group;
          #endif
          ...
          struct sched_info		sched_info;

          struct list_head		tasks;
          ...
          struct mm_struct		*mm;
          struct mm_struct		*active_mm;

          ...
            /*
            * Pointers to the (original) parent process, youngest child, younger sibling,
            * older sibling, respectively.  (p->father can be replaced with
            * p->real_parent->pid)
            */

            /* Real parent process: */
            struct task_struct __rcu	*real_parent;

            /* Recipient of SIGCHLD, wait4() reports: */
            struct task_struct __rcu	*parent;

            /*
            * Children/sibling form the list of natural children:
            */
            struct list_head		children;
            struct list_head		sibling;
            struct task_struct		*group_leader;

            /*
            * 'ptraced' is the list of tasks this task is using ptrace() on.
            *
            * This includes both natural children and PTRACE_ATTACH targets.
            * 'ptrace_entry' is this task's link on the p->parent->ptraced list.
            */
            struct list_head		ptraced;
            struct list_head		ptrace_entry;

            /* PID/PID hash table linkage. */
            struct pid			*thread_pid;
            struct hlist_node		pid_links[PIDTYPE_MAX];
            struct list_head		thread_group;//链接线程
            struct list_head		thread_node;

            /*
            * executable name, excluding path.
            *
            * - normally initialized setup_new_exec()
            * - access it with [gs]et_task_comm()
            * - lock it with task_lock()
            */
            char				comm[TASK_COMM_LEN];

            struct nameidata		*nameidata;

            /* Filesystem information: */
            struct fs_struct		*fs;

            /* Open file information: */
            struct files_struct		*files;

            /* Namespaces: */
            struct nsproxy			*nsproxy;

            /* Signal handlers: */
            struct signal_struct		*signal;
            struct sighand_struct __rcu		*sighand;
            sigset_t			blocked;
            sigset_t			real_blocked;
          };
          ```
      - 线程的共享内容：mm/active_mm/COMM（是一个数组，表示进程的名字）
      - 之前我们说一个进程的信息都保存在task_struct（PCB）中，但是实际上Linux并不严格区分PCB和TCB，使用task_struct来表示线程，因此：
        - 对于一个单线程的进程，task_struct就是进程的PCB=a single thread + an address space，PID就是thread id
        - 对于一个多线程的进程，Process = multiple threads + an address space，PID就是为首的thread id
      - 总结一下，Linux中的一个task
        + PCB一样，代表线程相同，多线程有多个task_struct
        + 可以在user（user code）/kernel（syscall） space中运行，前者使用user space的栈，而后者的使用kernel space的栈，线程一一映射，本质上是同一个线程

= synchronization 同步
  #showybox(
    frame: (
      border-color: red.darken(30%),
      title-color: red.darken(30%),
      radius: 0pt,
      thickness: 2pt,
      body-inset: 2em,
      dash: "densely-dash-dotted"
    ),
    title: "关于同步"
  )[
    进程/线程可以并行执行，而且可以在任何时候被interrupt，而对共享内存的并发访问可以导致数据不一致，这就需要规定运行顺序来保证一致性
  ]
  == 不一致性
    + 以下的程序将变量自增1，但是两个线程一共只自增了1
      ```c
        #include<stdio.h>
        #include<stdlib.h>
        #include <pthread.h>

        int counter=0;
        static int loops = 1e6;/*pthread mutext pmutex= PTHREAD MUTEX INITIALIZER;*/
        void *worker(void *arg){
          int i;
          printf("%s:begin\n",(char*)arg);
          for(i=0;i< loops; i++){
            /*pthread mutex lock(&pmutex);*/
            counter++;/*pthread mutex unlock(&pmutex);*/
          }
          printf("ss: done\n",(char *)arg);
          return NULL;
        }
        int main(){
          pthread_t p1,p2;
          printf("main:begin(counter= %d)\n"，counter);
          pthread_create(&p1,NULL,worker,"A");
          pthread_create(&p2,NULL,worker,"B");
          pthread_join(p1,NULL);
          pthread_join(p2,NULL);
          printf("main: done with both(counter : %d)\n",counter);
          return 0;
        }
      ```
      - 原因如下：
      #align(center,text(10pt)[
          #set table(
            align: center,stroke: none,
          )
          #show table.cell.where(y: 0): strong
          #table(
            columns: 6,
            [OS],[Thread1],[Thread2],[PC],[%eax],[counter],
            table.hline(),
            [],[before critical section],[],[100],[0],[50],
            [],[mov 0x8049a1c, %eax],[],[105],[50],[50],
            [],[add \$0x1, %eax],[],[108],[51],[50],
            [interrupt],[],[],[],[],[],
            [save T1],[],[],[],[],[],
            [restore T2],[],[],[100],[0],[50],
            [],[],[mov 0x8049a1c, %eax],[105],[50],[50],
            [],[],[add \$0x1, %eax],[108],[51],[50],
            [],[],[mov %eax,0x8049a1c],[113],[51],[51],
            [interrupt],[],[],[],[],[],
            [save T2],[],[],[],[],[],
            [restore T1],[],[],[108],[51],[51],
            [],[mov %eax,0x8049a1c],[],[113],[51],[51],
            )
          ])
    + 竞态问题*race-condition*
      - 多个线程修改同一个地址的数据，导致数据决定于执行的顺序，不一致
      - 单个core同样会出现这种问题
      - 内核中的pid是global变量，多个线程同时call fork()也会出现这种问题
  == Critical section
    === 一个进程的典型构成
      - 考虑进程{p\_0, p\_1,..., p\_n-1}通常来说，一个进程的结构为：
        ```c 
          while(true){
            entry section;
                critical section;
            exit section;
                remainder section;
          }
        ```
      - 其中的critical section就是需要保证原子性的部分，也就是说，在这个部分的代码中，不能有其他线程的操作，否则会导致数据不一致，这个片段要么改变变量值，更新table，写入文件...对critical section执行的要求如下：
        + 只有一个进程能够处于critical section
        + 每个进程都必须在entry section中获得允许以进入critical section
        + 在exit section中释放准许，其他进程才能进入critical section
        + 多个线程要访问共享资源，必须要保证互斥，也就是说，同一时刻只有一个线程可以访问共享资源
        + 临界区的访问时间不能太长，否则会造成饥饿，导致其他线程饿死
        + 临界区的代码不能太复杂，否则会造成死锁，导致整个系统崩溃
    === 处理critical section
      + 抢占式Preemptive：kernel mode中允许程序抢占
      + 非抢占式Non-preemptive：退出kernel mode前，禁止抢占
      + 3个要求
        - mutual exclusion：互斥，即同一时刻只有一个线程可以访问临界区
        - progress：当没有程序在临界区时，其他线程可以进入，这些等待选择的线程不能在执行remainder section
        - bounded waiting：当⼀个进程申请进⼊临界区后，必须在有限的时间内获得许可并进⼊临界区，不能⽆限等待

  == Peterson's solution
    === 关于Peterson's solution
      + 解决问题：2个线程/进程的一致性
      + 前提：Load/Store操作是原子操作，无法被中断
      + 共享的变量
        - boolean flag[2]:表示某个线程是否准备进入临界区
        - int turn：表示当前应当进入临界区的线程
    === 实现 
      + 两个线程如下：
        ```c
          flag[0] = FALSE;
          flag[1] = FALSE;

          do {
            flag[0] = TRUE;
            turn = 1;
            while (flag[1] && turn == 1);
            critical section
            flag[0] = FALSE;
            remainder section
          } while (TRUE);
          do {
            flag[1] = TRUE;
            turn = 0;
            while (flag[0] && turn == 0);
            critical section
            flag[1] = FALSE;
            remainder section
          } while (TRUE);
        ```
      + 可以证明，这种机制实现了互斥：
        - P0 enters CS:
          - Either flag[1]=false or turn=0
          - Now prove P1 will not be able to enter CS
        - Case 1: flag[1]=false -> P1 is out CS
        - Case 2: flag[1]=true, turn=1 -> P0 is looping, contradicts with P0 is in CS
        - Case 3: flag[1]=true, turn=0 -> P1 is looping
      + 使用一张图概括，那就是
        #figure(
          caption: "Peterson's solution",
          image("img/peter.png")
        )
    === 缺点 
      + 在现代架构上不一定有效
      + 为了提升性能，现代的架构可能会重新排布执行顺序：
        - 线程1：
        ```c
          while(!flag);
          print x;
        ```
        - 线程2：
        ```c
          x = 100;
          flag = true;
        ```
        - 一开始将x设置为0，理想情况下输出应该为100，但是实际上可能输出为0，因为线程2的执行顺序被打乱了！flag先变为了true，然后线程1打印x，此时x的值为0，导致输出为0
  == ARM64实现 Compare-and-swap
    + 失败的情况：
      - 有corresponding
  == Mutex latch
    === 基本概念
      + 互斥锁通过首先acquire一个lock，然后在critical section中执行，最后release lock，来保证临界区的互斥访问，这两个操作必须是原子性的
      + 由于获得/释放锁的操作要求busy waiting，因此也被称为spinlock
        ```c
          while(true){
            caquire lock;
          critical section
          release lock;
          remainder section
          }

          bool locked = false;
          acquire() {
            while (compare_and_swap(&locked, false, true))
              ; //busy waiting
          }
          release() {
            locked = false;
          }

        ```
      
    === Mutex busy waiting time
      - 当一个锁持有时间过长（比如因为critical section过长），会导致其他正在等待的线程一直在spinning，CPU资源浪费
      - 解决方法：yield，让出CPU，使用semaphore
        - 新添加一个queue
        - 当lock上锁，将该线程的状态设置为sleeping，添加到这个queue，然后调用schedule
        - 将线程从running移动至sleeping
        ```c
          void init() {
          flag = 0;
          }
          void lock() {
            while (test_set(&flag, 1) == 1)
              yield(); // give up the CPU
          }
          void unlock() {
            flag = 0;
          }
        ```
  == semaphore 
    === 关于semaphore
      -  semaphore工具提供了一种更加成熟的同步方案，使用一个int S，只能通过两个原子性的操作wait()和signal()(开始被称为P()和V())访问
        + wait():
          ```c
            wait(S) {
              while (S <= 0) ; // busy wait
              S--;
            }
          ```
        + signal():
          ```c
            signal(S) {
              S++;
            }
          ```
        + P1 
          ```c
            S1;
            signal(sem);
          ```
        + P2
          ```c
            wait(sem);
            S2;
          ```
    - semaphore根据S的取值分为两种：
      + counting semaphore：S可以在任意区间变化
      + binary semaphore：S只能取0或1，这就是一个互斥锁
    === 使用waiting queue实现：
      + 每一个semaphore都有一个waiting queue，其entry有两个成员
        - int value:
        - list_head \*queue:
        以及两个操作
        - block：将线程加入waiting queue
        - wakeup：从waiting queue中唤醒一个线程，加入ready queue
      + 调用wait的时候将value减1，如果value为0，则调用block，将线程加入waiting queue
      + 调用signal的时候将value加1，如果waiting queue不为空，则唤醒一个线程，加入ready queue
      #showybox(
        frame: (
          border-color: red.darken(30%),
          title-color: red.darken(30%),
          radius: 0pt,
          thickness: 2pt,
          body-inset: 2em,
          dash: "densely-dash-dotted"
        ),
        title: "原理"
      )[
        - 一个线程在调用wait后，有以下几种情况：
        #align(center,text(10pt)[
          #set table(
            fill: (x, y) =>
              if y == 0 {gray.lighten(40%)},
            align: center,
          )
          #show table.cell.where(y: 0): strong
          #table(
            columns: 3,
            [Queue], [Value], [CPU],
            [empty],[0],[在执行其他线程，加入queue],
            [not empty],[0],[在执行其他线程，加入queue],
            [empty],[>0],[可以继续执行],
            [not empty],[>0],[可以继续执行]
          )
        ])
        - 一个线程马上判定是否能够继续执行，或者sleep，不会有spin
        - 一个线程调用signal后，有以下几种情况：
        #align(center,text(10pt)[
          #set table(
            fill: (x, y) =>
              if y == 0 {gray.lighten(40%)},
            align: center,
          )
          #show table.cell.where(y: 0): strong
          #table(
            columns: 3,
            [Queue], [Value], [CPU],
            [empty],[<=0],[???],
            [not empty],[<=0],[???],
            [empty],[>0],[直接退出],
            [not empty],[>0],[直接退出]
          )
        ])
        - 因此虽然在wait和signal上有busy waiting，但是时间较短，而且critical section中没有busy waiting，while循环不会一直占用CPU资源
      ]
    === 代码
      ```c
        wait(semaphore *S) {
          S->value--;
          if (S->value < 0) {
            add this process to S->list;
            block();
          }
        }
        
        signal(semaphore *S) {
          S->value++;
          if (S->value <= 0) {
            remove a proc.P from S->list;
            wakeup(P);
          }
        }

        Semaphore sem; // initialized to 1
        do {
          wait (sem);
          critical section
          signal (sem);
          remainder section
        } while (TRUE); //while loop but not busy waiting
      ```
    === 选择
      + 短用mutex，长用semaphore，长短需要和context switch（semaphore的wait和signal操作种出现）比较，
      +  注意：一定不能拿着lock去sleep
  == 死锁与饿死
    === 死锁
      - 多个进程无限期的等待只有一个在waiting queue中的进程才能触发的事件
      - S和Q是两个semaphores，P1和P2是两个进程，P1持有S，P2持有Q，P1等待Q，P2等待S，P1永远不会释放S，P2永远不会释放Q，两个进程永远处于等待状态，称为死锁  
      #align(center,text(15pt)[
            #set table(
              fill: (x, y) =>
                if y == 0 {gray.lighten(40%)},
              align: center,stroke: none,
            )
            #show table.cell.where(y: 0): strong
            #table(
              columns: 2,
              [P0],[P1],
              [wait(S)],[wait(Q)],
              [wait(Q)],[wait(S)],
              table.hline(),
              [...],[...],
              table.hline(),
              [signal(S)],[signal(Q)],
              [signal(Q)],[signal(S)],
            )
          ])
    === 饿死
      - 一个进程永远在waiting queue中，得不到执行，称为饿死
    === Priority Inversion
      + 低优先级的Pl先来，找到一个锁，高优先级的线程Ph就等着，一个中等等级的线程Pm抢占了Pl的CPU，导致低优先级的线程一直得不到执行，锁无法释放，高优先级的得不到锁，导致死锁
      + 解决方法：优先级继承，将waiting queue中的最高优先级赋给拥有lock的线程，这样保证拥有lock的线程优先级高于waiting queue中的线程，不会发生优先级反转
  == linux的同步
    - Linux提供了包括互斥锁、信号量、条件变量等在内的多种同步机制
    - sleep when holding spinlock？
      - no，在sleep之前就释放了
  == POSIX synchronization
    - API提供
      - mutex锁
      - semaphore信号量
      - condition variable条件变量：Dijkstra提出的条件变量，将其称为private semaphore，当一个条件满足了，对应的所有线程都被唤醒
  == 几个例子
    === bounded buffer problem
      + 问题：两个进程公用n个buffer，一个进程写，另一个进程读，需要保证producer不向满的buffer中写，consumer不从空的buffer中读
      + 解决方法：
        - n个buffer，每个能够装1个item
        - semaphore mutex：初始化为1
        - semaphore full-slots：初始化为0
        - semaphore empty-slots：初始化为n
      + producer process 
        ```c
          do {
          //produce an item
          …
          wait(empty-slots);
          wait(mutex);
          //add the item to the buffer
          …
          signal(mutex);
          signal(full-slots);
          } while (TRUE)
        ```
      + consumer process
        ```c
          do {
          wait(full-slots);
          wait(mutex);
          //remove an item from buffer
          …
          signal(mutex);
          signal(empty-slots);
          //consume the item
          …
          } while (TRUE);
        ```
      + mutex不能挪到外面，因为可能导致持有锁的进程sleep
    === Readers-writers problem
      + 问题：writer只能有一个，reader可以同时读
      + 解决方法：
        - semaphore mutex：初始化为1
        - semaphore write：初始化为1
        - int readcount：初始化为0
      + The writer process
        ```c
          do {
          wait(write);
          //write the shared data
          …
          signal(write);
          } while (TRUE);
        ```
      + The structure of a reader process 
        ```c
          do {
            wait(mutex);
            readcount++;
            if (readcount == 1)
              wait(write);
            signal(mutex)
            //reading data
            …
            wait(mutex);
            readcount--;
            if (readcount == 0)
              signal(write);
            signal(mutex);
          } while(TRUE);
        ```
      + 第一个reader要把writer屏蔽，最后一个reader释放锁时要允许write
      + 假设有一个writer，此时来一个readerA，会sleep在write
      + 假设有一个reader，此时来一个writer，会sleep在read- 来了新的reader会sleep在mutex上
      + write释放write，readerA会先唤醒，进入ready queue，然后A会释放Mutex，唤醒B/C等等，大家可以一起读
      + writer first 和 reader first:前面实现的是reader first
    === Dining philosophers problem
      + 问题：5个哲学家围坐在圆桌上，相邻的哲学家中间有1根筷子，哲学家们需要2根筷子吃饭，不吃饭的时候在thinking
        - 这个问题代表了多资源的同步问题
        - 可能出现饿死：所有人都拿左边的筷子
      + 解决方法：
        + 方案一：
          - Philosopher i (out of 5):
            ```c
              do {
              wait(chopstick[i]);
              wait(chopstick[(i+1)%5]);
              eat
              signal(chopstick[i]);
              signal(chopstick[(i+1)%5]);
              think
              } while (TRUE);
            ```  
          - 可能导致死锁
        + 方案二：什么都不做
        + 方案三：给每个筷子加上锁，可能导致死锁
        + 方案四：更加复杂
= Deadlock 死锁 
  == 死锁问题
    + 定义： set of blocked processes each holding a resource and waiting to acquire a resource held by another process in the set
    + 以下的程序会导致死锁：
      #grid(columns: (1fr,)*2, inset: 5pt, 
          [
            P1
            ```c
              wait(A);
              wait(B);
            ```
          ],
          [
            P2
            ```c
              wait(B);
              wait(A);
            ```
          ]
          
        )
    + 以堵车为例，大多数会选择倒车，但是大部分OS中不会这么做，它们并不会预防/处理死锁
  == 死锁模型
    === 死锁条件
      - 死锁模型中，资源R_1, R_2,..., R_n，代表不同的资源类型（比如CPU周期/内存空间/IO设备等等）；每个资源都有多个实例，每个资源R_i都有W_i个实例
      - 进程对资源有3种操作：
        + request
        + use
        + release
      - 死锁条件：只要打破一个条件就能够解开死锁
        + Mutual exclusion：资源互斥，每个资源只能被一个进程使用，共享资源不会这样
        + Hold and wait：进程在申请资源时，对已获得的资源保持不放，而是继续等待新的资源
        + No preemption：进程不能抢占资源
        + Circular wait：存在一个环形等待链，链中每个进程都在等待下一个进程的资源
          - 环形等待链：P1 -> P2 -> P3 -> P1，P1持有R1，P2持有R2，P3持有R3，P1等待R2，P2等待R3，P3等待R1，形成环形等待链
    === Resource allocation graph
      - 资源分配图有两种节点
        - P = {P1, P2,..., Pn}：进程集合
        - R = {R1, R2,..., Rm}：资源类型集合
      - 两种边：
        - request edge：Pi -> Rj，Pi请求Rj ；指向一个type
        - assignment edge：Rj -> Pi，Rj分配给Pi；从一个instance出发
      #figure(
        caption: "Resource allocation graph",
        image("./img/resourceGraph.png")
      )
      - 分析死锁存在的条件：
        + 有一个环包含了所有的process，存在死锁
  == 处理死锁 
    - 大致有3种方法
      + 保证不可能进入死锁状态：prevention&avoidance
      + 加入recover：数据库
      + 忽略死锁：假装没发生
    === Deadlock prevention
      - 检查死锁的4个条件，使得任意一条不满足，死锁就不会发生
      + Mutual exclusion：
        - 不请求共享资源
        - 只占用非共享资源
      + Hold and wait：
        - 每当进程申请资源时，没有占用其他资源，这要求进程一下子把所有要用到的资源一口气全部申请完；并且没有占有资源的时候才允许
        - 这可能导致资源利用率低下，导致饿死
      + No preemption：
        - 当进程申请到正在被占用的资源时，释放所有资源，创建一张表，记录该进程所有的资源请求，当所有的资源都被释放时，重启进程
      + Circular wait：
        - 将所有的资源进行排序
        - 让进程以升序申请资源
        - 许多OS都采用这种方法
    === Deadlock avoidance
      + 系统预测死锁，并在检测到死锁时采取措施，这需要有关进程利用资源数量的额外信息，每一个进程事先声明自己所需的最大资源数量
      + 死锁预测算法：消除circular wait条件
      + 单实例与多实例的算法
      + banker's algorithm
        - 使用矩阵表示资源实例数 #sym.times 进程需要
        - 操作系统中不常用，因为无法准确知道进程所需要的进程数量
    === Deadlock detection 
    === Deadlock recovery

#note([至此我们已经学习了操作系统的一些基础知识，以上的内容几乎全部是为了填Process的大坑；在之前的学习中，我们了解了内存的分布，但是对于具体的内存管理，我们还没有深入了解])
  
= Main memory 主存
  == 关于存储
    === 背景
      + 一个存储在磁盘中的程序想要被执行，就必须先被加载到内存中，这是因为CPU（在我们现有的学习中）只能直接访问内存和寄存器组的内容
      + 其中，访问寄存器只需要一个CPU周期，而访问内存可能需要多个周期，造成stall，为了减少访存周期，引入了cache.
        #stick([存储在memory中的二进制并没有意义，取决于我们如何解释这一串二进制字符串])
    === 开始的访存
      + 在Batch 系统中，内存只支持一个program，内存中的程序一直运行到结束
      + 这引出了一个问题：内存大小没有要执行的job大，该怎么办？
        - 一种很自然的方法，就是把这个job分割成很多部分，分批加载进内存，每一跑一部分，保存结果，然后再加载下一部分，直到全部完成。
      + 随着内存空间的增大，我们想让内存支持多进程，又该如何分配内存空间呢？这就引出了下一个部分：_*Partition*_
  == Partition 
    === 切块的要求
      + Protection：不同的进程，不能够重叠
      + 快速执行：访存过程不能因为这个保护机制而变慢
      + 快速context switch：切换进程时，不能被内存映射拖延
    === 加载进程
      - 假设我们有以下的内存结构：
      #align(center,text(15pt)[
        #set table(
          fill: (x, y) =>
            if y == 0 {gray.lighten(40%)},
          align: center,
        )
        #show table.cell.where(y: 0): strong
        #table(
          columns: 2,
          table.cell(stroke: none, fill:white,[]),[Empty],
          table.cell(stroke:none,[0x0000FFFF]),table.cell(rowspan:2,[Process 3]),
          table.cell(stroke:none,[#sym.arrow.t]),
          table.cell(stroke:none,[Physical address Space]),[Process 2],
          table.cell(stroke:none,[#sym.arrow.b]),
          table.cell(rowspan:1,[Process 1]),
          table.cell(stroke:none,[0x00000000]),table.cell(rowspan:1,[OS kernel]),
        )
      ])
      - 在上面的内存中，我们将其分为了几块，分别存储不同的内容
      - 当我们想要往内存中加载一个进程时，我们需要根据每个部分的起始地址将所程序内所有的地址重定向，而且，一旦开始执行，这些切块就不能移动了，为什么？
        - 在程序中使用到的地址，都是实际的物理地址，在一开始就确定下来了，如果对进程进行了移动，将全部发生错位！
      - 接下来，假设Process 2 执行完毕，要加载Process 4，但是问题来了：Process 4 大小比最大的Empty block还要大，如何处理？
      #align(center,text(13pt)[
        #set table(
          fill: (x, y) =>
            if y == 0 {gray.lighten(40%)},
          align: center,
        )
        #show table.cell.where(y: 0): strong
        #table(
          columns: 2,
          table.cell(stroke: none, fill:white,[]),[*Empty*],
          table.cell(stroke:none,[0x0000FFFF]),table.cell(rowspan:2,[Process 3]),
          table.cell(stroke:none,[#sym.arrow.t]),
          table.cell(stroke:none,[Physical\ address\ Space]),table.cell(rowspan:1,fill:gray.lighten(40%),[*Empty*]),
          table.cell(stroke:none,[#sym.arrow.b]),
          table.cell(rowspan:1,[Process 1]),
          table.cell(stroke:none,[0x00000000]),table.cell(rowspan:1,[OS kernel]),
        )
      ])
      - 如果一直等待有足够大的整块空间，很可能导致饿死；而如果想要把Process 3 挪下来，腾出空间，又很难移动（原因之前说过了）
    === Partition 的基本思想
      #note([现在我们将第一次定义Logical Address，Logical Address 用于将各种进程隔离，之后还会有多次定义，请留意])
      + 接下来，在进程中，我们不再直接使用物理地址，而是使用一个相对位置：Define logical address as the *_offset within the partition_*，在运行时，由硬件将其转换为物理地址，本质上是把绝对地址改成相对地址，只要改一个基准就能够改变所有的地址
      + 这种地址的好处在于，我们可以更加方便地移动进程了：
        - 对于每个进程，我们添加两个寄存器：Base register和Limit register，分别记录了该进程的起始地址和大小
        - 对于进程中的地址，在进行任何访存行为时，将其加上一个base，这就是物理地址，然后CPU把它与base + limit比较，检查是否出现越界
        - 由于这两个寄存器也是Process的一部分，OS会在context switch时将其加载
        #figure(
          caption: "逻辑地址1的转换",
          image("./img/Logic.png")
        )
        - 这样，我们只需要将Process 3 复制粘贴到empty slot中，然后Load Process 4 就能有效利用空闲空间了：
        #grid(columns: (1fr,)*2, inset: 5pt, 
          [
            #align(center,text(13pt)[
              #set table(
                fill: (x, y) =>
                  if y == 0 {gray.lighten(40%)},
                align: center,
              )
              #show table.cell.where(y: 0): strong
              #table(
                columns: 2,
                table.cell(stroke: none, fill:white,[]),[*Empty*],
                table.cell(stroke:none,[0x0000FFFF]),table.cell(rowspan:2,[Process 3]),
                table.cell(stroke:none,[#sym.arrow.t]),
                table.cell(stroke:none,[Physical\ address\ Space]),table.cell(rowspan:1,fill:gray.lighten(40%),[*Empty*]),
                table.cell(stroke:none,[#sym.arrow.b]),
                table.cell(rowspan:1,[Process 1]),
                table.cell(stroke:none,[0x00000000]),table.cell(rowspan:1,[OS kernel]),
              )
            ])
          ],
          [
            #align(center,text(13pt)[
              #set table(
                align: center,
              )
              #show table.cell.where(y: 0): strong
              #table(
                columns: 2,
                table.cell(stroke: none, fill:white,[]),table.cell(rowspan:2,fill:yellow,[*Process 4*]),
                table.cell(stroke:none,[0x0000FFFF]),
                table.cell(stroke:none,[#sym.arrow.t]),table.cell(rowspan:2,[Process 3]),
                table.cell(stroke:none,[Physical\ address\ Space]),
                table.cell(stroke:none,[#sym.arrow.b]),
                table.cell(rowspan:1,[Process 1]),
                table.cell(stroke:none,[0x00000000]),table.cell(rowspan:1,[OS kernel]),
              )
            ])]
          )
      + 优缺点：
        + 使用Limit寄存器进行保护，更加方便
        + 可以使用硬件进行地址计算和越界检查，提高效率
        + 进行context switch时，只需要更新base和limit
        + 第一次进行load的时候没有重定向，相当于所有的地址都等价于0 
        + 这些切块可以在任何时候进行移动，不会影响到程序执行，但是对于大进程而言开销过大
    === Partition 的两种策略
      #note([
        为了评估这些策略在空间上造成的损失，我们引入两个指标：
          + *Internal fragmentation* 内部碎片：在一个Partition中，没有被process使用的，而且别的process也不能使用的memory
          + *External fragmentation* 外部碎片：在整个内存中，没有被process使用的memory
      ])
      + Fixed Partition 固定分区：
        - 将内存切成固定大小相同的几块（除了OS外）
        - 切成了几块，就能够支持多少进程同时运行
        #align(center,text(13pt)[
          #set table(
            align: center,
          )
          #table(
            columns: 1,
            [Partition 3],
            [Partition 2],
            table.cell(stroke:none,fill:red,[Internal fragmentation]),
            table.cell(stroke:none,fill:yellow,[Process 1]),
            [OS kernel]
          )
        ])
        - 优点：实现简单（所有进程大小必须能够加载，Partition空闲即可加载）
        - 缺点：进程得到的空间比自身大，Internal fragmentation 每个程序都会出现，无法避免，极大浪费了内存空间，降低Internal fragmentation需要选择合适的partition size，而对于大于Partition size的程序，则需要进行分割
      + Variable Partition 可变分区：
        - 根据进程的大小，动态分配内存空间：当进程释放时，如果相邻的为空闲空间，就将相邻的空闲空间合并
        - 空间分配策略（注意考试会考到）：现在有多个空闲的memory block，给定一个新的大小为n的进程，如何将其放置？
          + first fit : 从第一个空闲的block开始，找到第一个大小大于等于n的block，将其分配给进程
          + best fit : 先扫描一遍所有空闲的block，找到大小最接近n的block，将其分配给进程，这一行为会留下所有选择中最小的hole
          + worst fit : 先扫描一遍所有空闲的block，找到最大的block，将其分配给进程，这一行为会留下所有选择中最大的hole
          + 实践证明：前两者的碎片化Fragmentation问题与第三种方法比较较小
        - 优点：可以将Internel fragmentation压缩至接近0
        - 问题：管理更加复杂，需要有额外的数据结构跟踪被使用的和空闲的内存空间，Partition中的Externel fragmentation太小，无法被任何进程利用，当面临*当前的进程大小比所有空闲的block都大*的问题时，可以尝试通过移动进程将所有空闲空间合并为一个大的free block，然后再尝试进行分配
  == Segmentation   
    #eg(
      "回顾程序分布",
      [
        #figure(caption: "程序分布", image("./img/ProcessLayout1.png"))
        在之前的Partition中，我们一直试图拆分Memory，现在来试试拆分Program吧！
      ])
    === 关于Segmentation
      #note([在这里我们将第二次定义Logical Address])
      + 在一开始，我们就提到使用base+offset的方式来表示地址，后面的Partition中只有每一个process只有一对base+limit，那么在一个processs中添加多组\<base,limit>，就可以实现一个process使用多个不相邻的memory空间，从而高效利用内存
      + 定义新的Logical address = *\<segment-number, offset>*,其中offset是在segment中的偏移量
      + 实际应用中，我们会使用*_segment table_*来记录每一个segment对应的物理地址，table中的每个entry包含一对\<Base，Limit> ，Base是该segment的起始物理地址，Limit是该segment的大小，除此之外，我们还能够为每个segment记录额外信息，比如权限等等（一个segment只能有一套权限）
        #figure(
          caption: "逻辑地址到物理地址的转换",
          image("./img/Logic2.png")
        )
        #stick([x86现在可以支持16K个segmentation])
      + 这种方法现在还在被使用
    === 地址绑定
      - 一个物理地址在一个program的生命周期中有不同形式的表示方式：
        + source code阶段：symbolic（比如一个变量名称）
        + 编译阶段：将symbol与可重定向的地址绑定（相对位置）（比如：x module开始后的第24个字节）
        + 链接阶段：将可重定向的地址与绝对的物理地址绑定（绝对位置）（比如：0x0e74014）
      - 将指令和数据绑定至内存
        + Compile time: If memory location known a priori, absolute code can be generated; must recompile code if starting location changes
        + Load time: Must generate relocatable code if memory location is not known at compile time
        + Execution time: Binding delayed until run time if the process can be moved during its execution from one memory segment to another
        + Need hardware support for address maps (e.g., base and limit registers)

    #eg("Logical address vs Physical address", [
      - logical address，又称virtual address，人为定义，CPU中计算产生，与物理属性无关，第一次定义为offset within partition，第二次定义为segment number + offset；对应了logical address space
      - physical address，内存单元看到的转化后的地址，对应了physical address space
      - 在已有的地址上引入新的地址，来方便地址管理
      - 逻辑地址空间没有真正的存储
    ])
    - *硬件实现*：使用segment时，我们需要查看segment table，实现从逻辑地址到物理地址的转换，为了做到和CPU直接访存一样快，使用软件实现未免过慢，因此引入了MMU（Memory Management Unit）
      
  == MMU
    === 关于MMU
      - MMU是一个*统称*，从总体上看，MMU可以抽象成一个translator，CPU使用Logical Address；Memory使用Physical Address，MMU进行翻译，使得双方不可见
      #align(center,text(10pt)[
        #set table(
          align: center,
        )
        #table(
          columns: 5,
          table.cell(stroke: none, colspan:1,[]),table.cell(stroke: none, colspan:1,[logical address]),table.cell(stroke:none,colspan:1,[]),table.cell(stroke: none, colspan:1,[physical address]),table.cell(stroke: none, colspan:1,[]),
          table.cell(fill:gray.lighten(40%),[CPU]),table.cell(stroke:none,colspan:1,[---------------------#sym.arrow.long]),table.cell(fill:blue.lighten(40%),[MMU\ #box(fill:gray.lighten(40%),text(10pt,[relocation\ register:\ 14000]))]),table.cell(stroke:none,colspan:1,[---------------------#sym.arrow.long]),table.cell(fill:gray.lighten(40%),[Physical Memory]),
          table.cell(stroke: none, colspan:1,[]),table.cell(stroke: none, colspan:1,[346]),table.cell(stroke:none,colspan:1,[]),table.cell(stroke: none, colspan:1,[14346]),table.cell(stroke: none, colspan:1,[]),
        )])
    === 抽象出的转换过程
      + Base register：现在称为relocation register，用于记录该进程的起始地址
      + 对于每个此时由user space生成的、传向memory的地址，将其加上relocation register，得到物理地址
  == （Hierarchical）Paging
    #eg("Paging由何而来",[
      #align(center,text(13pt)[
        #set table(
          fill: (x, y) =>
            if y == 0 {gray.lighten(40%)},
          align: center,
        )
        #show table.cell.where(y: 0): strong
        #table(
          columns: 2,
          table.cell(stroke: none, fill:white,[]),[*Empty*],
          table.cell(stroke:none,[0x0000FFFF]),table.cell(rowspan:2,[Process 3]),
          table.cell(stroke:none,[#sym.arrow.t]),
          table.cell(stroke:none,[Physical\ address\ Space]),table.cell(rowspan:1,fill:gray.lighten(40%),[*Empty*]),
          table.cell(stroke:none,[#sym.arrow.b]),
          table.cell(rowspan:1,[Process 1]),
          table.cell(stroke:none,[0x00000000]),table.cell(rowspan:1,[OS kernel]),
        )
        - 再次提问：是否可以通过拆分P4加载进内存？
      ])
    ])
    === 基本思想与实现方法
      + 基本思想：之前无论是Pratition还是Segmentation，进程都是连续分布的，而分页机制将使得进程在内存中的分布变得不连续
      + 实现方法：将物理地址分为固定大小的block（通常为2的幂），称为帧frame，将逻辑地址分为相同大小的block，称为页page，将页映射到帧上，比如对于一个需要N个Page大小的程序，就找到N个空闲的frame，然后将连续的进程映射到非连续的地址上
      + 优点：
        - 这样可以消除externel fragmentation
        - internal fragmentation也降低到了可以接受的范围（最坏为1 frame-1 byte；平均为1/2 frame），因为一般只有最后一个page才会有fragmentation
      + 难点：keep track of Page 到 frame 的映射
        #eg("关于Page大小的选择", [page过小，需要追踪的过多，Page过大，会承受更多的Internal fragmentation，但是随着内存技术的进步，现在许多的新架构都支持了64kB的page,以及不同大小的page，以加快分配速度])
    === 翻译过程与硬件实现
      #note([这里我们将第三次定义Logical Address])
      + 引入Page table和frame table
        - Page table：存储了页号和帧号的映射关系
        - Frame table：帧的entry；帧的分配情况：哪些未被分配，哪些已经被分配，分配给了哪些进程...
      + 定义新的逻辑地址
        - 第三次定义逻辑地址：logical address = *page number + page offset*
        - Page number：页号，在page table中作为index寻找对应的帧号
        - Page offset：页内偏移，在帧/页中寻找对应的字节，与帧号一起组成了物理地址
        #figure(
          caption: "使用Paging的分配",
          image("./img/Page1.png")
        )
      + 翻译过程 
        + 首先拆分一个逻辑地址：
          - p：page number
          - d：page offset
        #align(center,text(10pt)[
          #set table(
            align: center,
          )
          #table(
            columns: 2,
            table.cell(stroke: none, colspan:1,[page number]),table.vline(start:0, end:1),table.cell(stroke: none, colspan:1,[page offset]),
            table.cell(colspan:1,[p]),table.cell( colspan:1,[d]),
            table.cell(stroke: none, colspan:1,[m-n bits]),table.cell(stroke: none, colspan:1,[n bits]),
          )])
        2. 随后，根据p在page table中找到对应的帧号，与page offset一起组成物理地址
      + Page table的硬件实现
        + 实现一：使用专门的寄存器存放帧号
          - 优点：快速
          - 缺点：有限的映射对数，能够支持的table大小受限，并且进行context switch时需要更新
        + 实现二：在内存中使用专门的空间记录Page table
        #eg("Page table的硬件实现", [
          + 首先使用两个寄存器用于记录Page table的信息：PTBR（Page Table Base Register）用于记录page table 的物理地址；PTLR（Page Table Length Register）用于记录page table 的大小
          + 在RISCV中，这个PTBR称为SATP（Supervisor Address Translation and Protection）
          + 在x86中，这个PTBR称为CR3
          + 在arm中，称为TTBR0和TTBR1
          + 本质上又是一个数组，要进行访存时，首先根据PTBR和page number取出对应的frame number，然后再加上page offset，进行第二次访存
        ])
    === TLB（translation lookaside buffer）
      + 问题：使用page table要访存两次，一次是访问Page table，一次是访问memory，为了解决这个问题，引入TLB（Translation Lookaside Buffer），作为帧号的缓存
      + TLB是一组小的cache，用于存储最近访问的页表项，减少访存次数
        - 大小通常为64-1024 entries
        - 如果命中，直接返回帧号，否则，需要访问Page table，并更新TLB
        - 不同的process有不同的映射，因此在context switch时，TLB需要flush，或者，不进行flush，而是在每个entry中添加一个*_address-space identifier_*（ASID），用于区分不同的进程
        #stick([
          更多关于TLB匹配的内容：
          - A TLB entry match occurs when the following conditions are met:
            + Its VA, moderated by the page size such as the VA bits[47:12],matches that of the requested address
            + The memory space matches the memory space state of therequests
            + The ASID matches the current ASID held in the CONTEXTIDR,TTBR0, or TTBR1 register or the entry is marked global
            + The VMID matches the current VMID held in the VTTBR register
        ])
      + 两种主要的TLB参数：
        #grid(columns: (245pt,)*2, inset: 5pt, 
          [
            #align(center,text(13pt)[
              #set table(
                fill: (x, y) =>
                  if x == 0 {gray.lighten(40%)},
                align: center,
              )
              #show table.cell.where(x: 0): strong
              #table(
                columns: 2,
                [way],[4],
                table.cell(colspan:2,[set-associative]),
                [entry number],[1024],
                [page size],[4/16/64KB],
              )
            ])
          ],
          [
            #align(center,text(13pt)[
              #set table(
                fill: (x, y) =>
                  if x == 0 {gray.lighten(40%)},
                align: center,
              )
              #show table.cell.where(x: 0): strong
              #table(
                columns: 2,
                [way],[2],
                table.cell(colspan:2,[set-associative]),
                [entry number],[128],
                [page size],[1/2/16/32/512/MB\ 1GB],
              )
            ])
          ]
        )
      + 加入TLB后，访存过程如下图：
        #figure(
          caption: "TLB的访存过程",
          image("./img/TLB.png")
        )
    === 衡量性能：
      + Hit ratio：命中率，一个Page number在TLB中被找到的次数与总次数的比值，假设是0.8
        #note([
          - 在一个进程开始的时候大部分的tlb都是miss
          - 实际上在进程运行时大部分的TLB命中率都在99%以上
          - Page越大，Miss Rate越低
        ])
      + 假设命中耗时100ns，未命中耗时200ns(加上了page table的访问时间)
      + Effective access time（EAT）：
        - EAT = Hit ratio \* 100 + (1 - Hit ratio) \* 200 = 120
        - 代表访问时间增加了20%
      
    === 在page table中添加保护措施
      + Valid bits：该page number是否有效
      + 权限的protection bits：
        - R/W/X：read/write/execute
        - U/S/P：user/supervisor/privileged
      + 违规的操作都会在kernel中触发trap
    === Page sharing
      + 共享的内容
        - 代码，比如text editors, compilers, browser...
        - IPC使用的共享内存
        - 共享的库文件
      + 下面是一个简单的示意图：
        #figure(
          caption: "Page sharing",
          image("./img/Page2.png")
        )
      + Segmentation 能不能share？
      + Segmentation和Paging几乎同时发明。但是Paging更加复杂，硬件要求很高，因为需要处理TLB，因此Page在很晚才被大规模使用

    === 有关页表大小的讨论
      - 我们将使用以下的参数进行讨论：
        + *_address space size_*：$2^{32}$ bytes
        + *_page size_*
        + _*entry size*_
        + _*page table size*_
      + 首先，我们使用如下的Paging配置：
        #align(center,text(13pt)[
          #set table(
            fill: (x, y) =>
              if x == 0 {gray.lighten(40%)},
            align: center,
          )
          #show table.cell.where(x: 0): strong
          #table(
            columns: 2,
            [logical address space size],[32 bits],
            [entry size],[4 bytes],
            [page size],[4 KB],
          )
        ])
        - 如此一来，32bit的空间一共有$(2^32 "bits")/(4"KB") = 2^20$个page需要映射
        - 每个entry size为4 Bytes，因此需要大小为$2^20 times 4 = 4"MB"$的Page table
        - 考虑到Page table必须是一个连续的空间，而且不同的process都拥有各自的page table，page table占用的空间将极其可观！
          #stick([至于为什么page table需要连续空间，因为它是作为数组被访问的，PTBR寄存器只存储了index = 0的地址，需要加上index来访问目标])
      + 接着使用以上的配置考虑一个极端情况：
        - 一个进程只被分配了两个page，逻辑地址分别为0x00000000和0xffffffff，那么它的page table只有两个有效的entry，其他的4MB-8B的空间都被浪费了!
        #grid(columns: (1fr,)*2, inset: 5pt, 
          [
            #align(center,text(13pt)[
              #set table(
                fill: (x, y) =>
                  if x == 1 {gray.lighten(40%)},
                align: center,
              )
              #table(
                columns: 2,
                table.cell(stroke: none, [0x00000000]),[Page 0],
                table.cell(stroke:none,[...]),[*Empty*],
                table.cell(stroke:none,[...]),[*Empty*],
                table.cell(stroke:none,[...]),[*Empty*],
                table.cell(stroke: none, [0xffffffff]),[Page 0xffffffff],
              )
              *Process*
            ])
          ],
          [
            #align(center,text(13pt)[
              #set table(
                fill: (x, y) =>
                  if x == 1 {gray.lighten(40%)},
                align: center,
              )
              #table(
                columns: 2,
                table.cell(stroke: none, [0x00000]),[xx],
                table.cell(stroke:none,[1]),[~~~...~~~],
                table.cell(stroke:none,[...]),[~~~...~~~],
                table.cell(stroke:none,[0xffffe]),[~~~...~~~],
                table.cell(stroke: none, [0xfffff]),[xx],
              )
              *Page table*
            ])
          ]
        )
    === 使用Page存储Page table
      + 之前讲到了，不合理的Page Table会极大浪费内存空间，如果使用Page来存储Page table，就可以避免这种浪费吗？
      + 同样使用之前的配置：
        - 原本的Page entry size为4 Bytes，数量为$(2^32 "bits")/(4"KB") = 2^20$个
        - 使用大小为4KB的Page，一个Page可以存储$2^{12}/4 = 2^10$个entry，因此Page table的大小为$2^20 / 2^10 = 2^10 = 1024$ 个Page
        - 实际上，只有第一个和最后一个两个Page被使用，剩余的1022个Page都是因为需要*维护Page table的连续性*而用于充数空闲Page！
        - 于是想方设法利用这些空闲的Page，这样我们引出了Hierarchical Paging的概念
    === Hierarchical Paging
      #note([这里我们将第四次定义Logical Address])
      + 基本思想：将Page table做多层映射，以两层为例，第一层Page table存储第二层Page table的*帧号*!!!;第二层Page table存储逻辑地址对应的*帧号*
      + 第四次定义逻辑地址：*_logical address = PGD number + PTE number + page offset_*
        - page directory number PDG:用于在第一级page table中找到第二级page table的帧号
        - page table entry number PTE:用于在第二级page table中找到逻辑地址对应的帧号
        - page offset:用于在帧中找到对应的字节
      + 还是以之前的配置为例：
        - 一共1024个Page，需要10bit来编码，也就是一级page table的大小为$2^10 = 1024$个entry,每个entry的大小为4 Bytes,那么一级page table的大小为$1024 times 4 = 4"KB"$，恰好一个Page就能够装下，十分的完美
        #align(center,text(10pt)[
          #set table(
            align: center,
          )
          #table(
            columns: 3,
            table.cell(stroke: none, colspan:1,[page directory number]),table.vline(start:0, end:1),table.cell(stroke: none, colspan:1,[page table entry number]),table.vline(start:0, end:1),table.cell(stroke: none, colspan:1,[page offset]),
            table.cell(colspan:1,[PGD]),table.cell( colspan:1,[PTE]),table.cell( colspan:1,[d]),
            table.cell(stroke: none, colspan:1,[10 bits]),table.cell(stroke: none, colspan:1,[10 bits]),table.cell(stroke: none, colspan:1,[12 bits]),
          )])
        - 对应的寻址过程如下：
          #figure(
            caption: "Hierarchical Paging",
            image("./img/Page3.png")
          )
      + 优点：省内存，需要Page的时候才会申请，
      #stick([这次又要多访存一次了，使用不同大小的TLB能够减少访存次数])
    === 其他配置的多级页表
      + 64bit的逻辑地址空间
        - 很显然，两层的页表已经不够用了，因为一共需要$2^(64-12) = 2^52$个entry 
        - 最底层的table需要$2^52/2^10 = 2^42$个Page 
        - 倒数第二层的Table需要$2^42/2^10 = 2^32$个Page
        - 倒数第三层的Table需要$2^32/2^10 = 2^22$个Page
        - 倒数第四层的Table需要$2^22/2^10 = 2^12$个Page
        - ...
        - 再这样下去，访存带来的开销将是灾难性的！所以通常最多就3层，通过加大第一层table的大小来减少层数,3层的页表结构可以从2层的类推
      + 通常的OS并不支持64bit的地址空间，我们实验实现的RISCV操作系统支持39 = 9 + 9 + 9 + 12 bits的逻辑地址空间
    #eg("Sv39分页模式",
      [
        + Sv39规定了对物理地址和虚拟地址的分割规则，具体如下：  
          #align(center, text(9pt)[
            #show table.cell: it => {
              if it.body == [] {
                // Replace empty cells with 'Non'
                pad(0.5em, "Non")
              } else {
                it
              }
            }
            #set table(
              fill: (x, y) =>
                if x == 0 {
                  gray.lighten(40%)
                },
              align: center,stroke: none
            )
            #show table.cell.where(x: 0): strong
            #table(
                columns: 6,
                table.hline(),
                table.cell(colspan:6, "虚拟地址"),
                table.hline(),
                [长度],[25],[9],[9],[9],[12], 
                [名称],[无效],[VPN[2]],[VPN[1]],[VPN[0]],[Page offset],
                [描述],[全为0时代表 user space address，为1时代表 kernel space address，全部等于bit 38，否则会出现page-fault异常],[2级虚拟页号],[1级虚拟页号],[0级虚拟页号],[页内偏移],
                table.hline(),
                table.cell(colspan:6, "物理地址"),
                table.hline(),
                [长度],[8],[26],[9],[9],[12], 
                [名称],[无效],[PPN[2]],[PPN[1]],[PPN[0]],[Page offset],
                [描述],[无意义],[2级物理页号],[1级物理页号],[0级物理页号],[页内偏移],
            )
          ])
        + 从虚拟地址看，一共有3个虚拟页号，satp寄存器中存储了根页（之后会介绍结构）的物理页号，使用2级虚拟页号在根页中寻找可以找到下一级page table对应的物理页号，以此类推最后得到物理地址；然后看Sv39的page table的结构：
      #align(center, text(9pt)[
        #show table.cell: it => {
          if it.body == [] {
            // Replace empty cells with 'Non'
            pad(0.5em, "Non")
          } else {
            it
          }
        }
        #set table(
          fill: (x, y) =>
            if y == 0 {
              gray.lighten(40%)
            },
          align: center,stroke: none
        )
        #show table.cell.where(x: 0): strong
        #table(
            columns: 16,
            table.hline(),
            table.cell(colspan:16, "Page Table Entry"),
            table.hline(),
            [长度],[1],[2],[7],[26],[9],[9],[2],[1],[1],[1],[1],[1],[1],[1],[1],
            table.hline(start:1), 
            [名称],[N],[PBMT],[保留],[PPN[2]],[PPN[1]],[PPN[0]],[RSW],[D],[A],[G],[U],[X],[W],[R],[V],
            table.hline(start:1),
            [描述],table.cell(colspan:3,[保留]),[2级物理页号],[1级物理页号],[0级物理页号],[保留],table.cell(colspan:4,[本次实验中置零]),[可执行],[可写],[可读],[有效],
        )
      ])
          - 首先，因为每一级的VPN有9bits，这代表每一个page table都存储了$2^9$个entry，每个entry大小为8Byte，因此每一个page table大小正好为4KB，即Page Size ；当entry存储的物理地址指向了一个page table时，它的XWR都为0
    ])

  == Hash Page Table
    + 根据哈希值选择slot
  == Inverted Page Table
    + 发明Inverted Page Table的初衷
      #stick(
        [
          手机的内存大多为4-16GB，而使用了39bit的虚拟地址，对应512GB，这意味着逻辑空间大小远远大于物理地址的大小，此时将所有物理地址Index是可以实现的
          但是当物理地址空间大于虚拟地址空间时（内核发展跟不上硬件发展）？
        ]
      )
    + 为每一个物理帧建立虚拟映射，每一个物理帧都有独一无二的entry，这个映射是固定的
    + 一个逻辑地址包含pid，这个pid用于在自己的page table中搜索，搜到page number，根据它查找对应的物理地址即可
      #figure(
        caption: "Inverted Page Table",
        image("./img/Inverted.png")
      )
    + 问题：搜索过慢
  == Swapping 
    === 什么是Swapping
      + 当内存不够用，使用disk作为临时的内存
      + overhead会特别大，因为涉及到磁盘的写入和读出，如果进行context switch是以秒作为单位的，
      + 于是转而Load/Store部分的进程，比如以Page为单位
    #stick(
      [
        移动设备一般不支持swapping
        U盘不支持Swapping，因为U盘的寿命较短，无法作为Swapping分区
      ]
    )
  == Intel 32/64架构
    === IA-32
      + 最先支持segmentation，后来支持Paging
        - Each segment can be 4 GB
        - Up to 16 K segments per process，远远超过了实际需要
        - Divided into two partitions
        - First partition of up to 8 K segments are private to process (kept in local descriptor table (LDT))
        - Second partition of up to 8K segments shared among all processes (kept in global descriptor table (GDT))
      + 逻辑地址：
        - 13bit用来支持8K的Index，1bit+2bit，共16bit
      + Paging
        - 为了向老兼容，Segmentation和Paging同时出现
        - Logical Address会先翻译为10+10+12bit的linear address
      + 2010-2013年间，出现了以下现象：8G内存的手机配32bit的架构，虚拟地址只能映射4G内存，不够用，因此诞生了PAE(Physical Address Extension)
        - 基本原理就是使用64bit表示地址，但是只取36bit，这样能够映射64GB的内存
    === Linux的支持
      - Linux uses only 6 segments
        - kernel code, kernel data, user code, user data
        - task-state segment (TSS), default LDT segment
      - Linux only uses two of four possible modes
        - kernel: ring 0, user space: ring 3
      - Uses a generic four-level paging for 32-bit and 64-bit systems
        - Two-level paging, middle and upper directories are omitted
        - Three-level page, upper directories are omitted（）
        - 5层：pgd p4d pud pmd pte
    === Intel x86_64 
      + Page Size: 4KB/2MB/1GB 
      + 可使用PAE将48bit扩展成52bit
    === arm32
      + 可使用39/48bit的地址
  == quiz
    + In 32-bit architecture, for 1-level page table, how large is the whole page table? - 4M 
    + In 32-bit architecture, for 2-level page table, how large is the whole page table? 
      + How large for the 1st level PGT? - 4M
      + How large for the 2nd level PGT? - 4K
    + Why can 2-level PGT save memory? - 可按需分配
    + 2-level page table walk example
      + Page table base register holds 0x0061 9000
      + Virtual address is 0xf201 5202
      + Page table base register holds 0x1051 4000
      + Virtual address is 0x2190 7010
    - How about page size is 64KB 2^16 
      - What is the virtual address format for 32-bit?
        - 首先16bit的offset，说明剩下的16bit作为page index，一共有2^16个entry，32bit地址说明一个entry大小为32bit，所以一个Page能够存2^16/2^5 = 2^11个entry，一共要2^5个Page（答案PGD = 2bit PTE = 14bit）
      - What is the virtual address format for 64-bit?
        - PTE 13bit PMD 13bit 加上offset已经42bit了 PGD？ 
        - 39-bit VA 2级页表10+13+16
        - 48-bit VA 
      #stick(
        [
          walk：就是画这样的图：
          #figure(
            caption: "Page table walk example",
            image("./img/48-4KB.png")
          )
        ]
      )
= Virtual Memory 虚拟内存
  == 背景
    + 思想：一段代码想要被执行，就必须先从disk加载到内存中，然后才能执行，但是这一段代码并不是全程都用到，可不可以partially load到内存中，然后执行？这样可以不被物理内存大小限制（许多的游戏大小都比物理内存大）
    + 优点：虚拟内存大很多，可以同时跑更多的进程；context switch的时候只用switch一半，因为只加载了一半
    + 虚拟地址只是address，没有space，都是被物理存储所支持，可以自由划分，我们一般这样划分：
      - 上面是栈，下面是堆，中间是共享空间
    + ELF的开头是 \_start,一开始将其load是不是就能跑了？
    + 执行完\_start后，后面的代码没有映射该怎么办？
      - 最简单的办法：映射进来就行了，是由==只有需要的时候才映射，这种方法称为demand paging 
    - 执行一个partially load的程序，可以不再受物理内存大小的限制
  == Demand Paging
    #note(
      [
        Lazy Allocation，一种资源分配策略，只有当写的时候触发page fault才分配
      ]
    )
    === 概念 
      + 基本思想：只有需要Page的时候才将Page Load进内存
      + 访问一个page的时候，如果Page Valid但是不在内存中，这个事件称为page fault（exception），此时
      - malloc 1M的内存，操作系统并不会真正给你1M内存，操作系统会记录给进程分配的内存，但是物理内存没有分配，只有当访问这个malloc出的内存时，才会分配
      + Page fault是demand paging的实现方法
      + 
    === Page Fault的触发
      - 用户程序访问地址，MMU发现页表项为invalid，触发page fault
      - brk() syscall
        + 调用的时候，Heap的VMA扩增，但是并不将VMA映射到物理内存
        + 程序试图访问新的空间，触发page fault
        + kernel将对应的frame分配给进程，并更新页表项
        + 再次访问（访存代码重新执行一遍）会发生TLB miss
        + user并不会知晓这一过程
      - MMU 
        + 检查到Invalid的页表项，触发page fault
        + 注意是user space的访存
        + 对于Kernel而言，有kalloc和vmalloc，kmalloc和vmalloc，前者物理和虚拟都连续，后者虚拟连续物理不连续，都会立即映射到物理内存
    === Page Fault的处理
      + kernel处理Page Fault
        - 数据结构 vm_area会存储虚拟地址，相当于一个"账本"，存储开头，结尾，权限
        - 访问的地址在vm_area中，
        - 访问的地址不在vm_area中，error，直接kill掉
        #figure(
          caption: "Page Fault handling in kernel",
          image("./img/PageFault.png")
        )
      + 如何判断给定地址是否在vm_area中？
        - linux使用平衡树
      + 最费时间的步骤：从disk读取
        - 因此会被sleep掉
      + 与之结合的文件 
      + page fault可以分为两大类
        + file-backed：不能省去34两步，需要将文件从disk加载到内存中（major）
        + heap/stack 发生fault，可以省去34两步，直接分配帧（minor fault ），可以省去很多时间
    === 获取free Frame  
      + 一般OS会维护一个free frame list 
    === 优点 
      + 时间换空间的方法，空间利用率极高
      + 可以实现partially load 
    === 缺点 
      + 时间多
      + extreme case：pure demand paging
      + 一个更坏的case
        + Trap to the operating system
        + Save the user registers and process state
        + Determine that the interrupt was a page fault
          + Check that the page reference was legal
        + Find a free frame
        + Determine the location of the page on the disk, issue a read from the disk
        to the free frame:
          + Wait in a queue for this device until the read request is serviced
          + Wait for the device seek and/or latency time
          + Begin the transfer of the page to a free frame
        + While waiting, allocate the CPU to other process
        + Receive an interrupt from the disk I/O subsystem (I/O completed)
          + Determine that the interrupt was from the disk
          + Mark page fault process ready
        + Wait for the CPU to be allocated to this process again
          + Save registers and process state for other process
          + Context switch to page fault process
        + Correct the page table, mapping new frame
        + Return to user: restore the user registers, process state, and new page
        table, and then resume the interrupted instruction
        #figure(
          caption: "Page fault handling in kernel",
          image("./img/PageFaultProc.png")
        )
    === 定量分析 
    === demand paging的优化
      + 如果是code page就丢掉，省空间，下一次还可以从磁盘中，load进来否则
  == copy on write
    + linux的COW漏洞，
  == Page replacement algorithm
    === Page替换算法和进程调度算法
  == Allocation of frames 
  == Thrashing
    + Page被频繁换进换出导致CPU使用率过低
  == linux
    + 一个Process对应一个Page Table
    + 同一个Process的thread共享一个Page Table
    + mm_struct中的Page Table是user page table
    + context switch的时候kernel page table不切换但是user page table切换
  == 虚拟地址空间
    === 虚拟地址空间的划分
      + 32bit，每个进程都会认为自己有3GB的地址空间
    === 切换虚拟地址空间
      + switch_mm()
    === 64bit 
      + 这么多的地址无法全部映射，因此中间会有未映射的部分
    === 物理内存大于虚拟地址空间
      + 低于896MB的物理内存直接映射到虚拟地址
      + 多于896MB的，比如预留128MB，这些空间可以复用，
      + 释放出来再去map
    === 连续情况
      + user process virtual address：虚拟连续，物理不连续
      + kernel virtual address：虚拟连续，物理不连续
      + kernel logical address：虚拟连续，物理连续，因为有线性映射
        #note(
          [编程的时候要注意地址是否线性映射，kernel只是管理内存而不是使用内存]
        )
= Mass Storaging Structure 
  == 背景
    === 磁盘
      + 碟片
      + 最早的磁盘容量为5M（7bits）
      + 磁盘结构
  == Disk Scheduling 
    === 磁盘调度算法
      - 调度算法用于规划磁头的移动顺序
    假设有以下的cylinder访问顺序：
    === FCFS 
    === SCAN 
      - 并非
      - 简单优化
    === Look 
  == Nonvolative Memory 
    === 特点 
      + 擦写次数有限，达到上限会损坏
      + 为防止反复读写同一块区域，会有controller平衡
  == 磁带 
    + 适合用于备份（便宜，数据量大，比如银行）
= IO：外部与CPU的交互
  == Overview 
= File System
  == 文件 
    === 概念 
      - 文件是一段连续的逻辑空间,用于存储数据
      - 文件可以有很多种类型,比如文本文件,数据文件,程序文件,图像文件等
        + 数据:包括字符/二进制/应用专用数据
        + 程序 
        + 特殊文件:proc file System
    === 文件的属性 
      - 一般的文件有以下属性:
        + Name名称:只有这个是人类阅读的
        + Identifier标识符:唯一标识符,用于系统内部识别
        + Type类型:文件类型,比如文本文件,数据文件,程序文件,图像文件等
        + Location位置:一个指向文件在设备中位置的指针
        + Size大小:文件占用的空间大小
        + Protection保护:文件访问权限,比如只读,读写,执行等
        + Time/Date/User:文件创建时间,修改时间,最后访问时间,创建者
        + 其他信息:包括扩展名等等
      - 这些文件的元数据都存储在一个Directory(目录)数据结构中,存储在磁盘Disk上
    === 对文件的操作
      - OS需要提供以下的文件操作:
        + 创建文件:创建文件时,OS需要分配一个空闲的磁盘块,并将文件元数据写入到目录中
        + 打开文件:许多操作都需要打开文件才能进行,打开文件时,OS需要从目录中读取文件元数据,并返回一个Handler
        + 读写:需要维护一个指针,这需要一个Seek操作
        + 关闭文件:关闭文件时,OS需要将文件元数据写入到目录中,并释放对应的磁盘块
        + 删除文件:删除文件时,并释放对应的磁盘块(区分Hardlink)
        + truncate
      - 其他的操作,比如复制,都可通过以上的这些操作执行
    === 打开文件
      - 打开文件时, 我们需要以下信息
        + Open file table:追踪已经打开的文件
        + File Pointer:指向最后读写的位置,每个Process都有自己的File Pointer
        + File-open count:记录打开文件的数量,用于关闭文件时,判断是否可以将其从Open file table中删除
        + Disk location of file:文件在磁盘上的位置,用于读写操作
        + access rights:文件访问权限,比如只读,读写,执行等
    === 文件锁 
    === 文件的结构
      - 文件结构有很多,这由OS或者程序决定,比如:
        + No structure:只是一串Byte/Word 
        + Simple record structure:Lines of records, fixed length or variable length
        + Complex structures:Word document, relocatable program file
  == 文件的访问
      - Sequential access
        + 所有的文件按照顺序排列,比如Tape 
      - Random access
        + 也被称为Direct access,可以访问指定的任意位置
      #figure(
        caption: "Sequential access vs. Random access",
        image("./img/access_method.png")
      )
  == 磁盘与文件系统 
    === 磁盘的分区 
      - 磁盘空间可以被分为多个Partitions(分区)
        + Partition又被称为minidisks/slices
        + 不同的分区可以有不同的文件系统类型
      - 一个包含了文件系统的Partition被称为一个Volumn(卷)
        + 在一个卷的目录中,记录了文件系统的相关信息
        + 文件系统可以是通用的,也可以是专用的
      - 一个Partition也可以不依赖文件系统,比如数据库
      #figure(
        caption: "Disk and File System",
        image("./img/FSOrg.png")
      )
    === 目录结构 
      - 目录是所有记录了文件信息的节点的集合,通过这些节点能够访问文件
      - 通过对目录的操作,可以实现对文件的操作:
        + 创建文件,就是新建文件,并将其信息加入目录
        + 删除文件,就是并将其信息从目录中删除
        + 列举目录
        + 搜索文件:通过pattern matching搜索
        + 遍历文件系统:遍历目录以及文件
      - 目标:
        + Efficiency:快速定位文件
        + Naming:实现以下功能:
          - 两个用户可以有同名文件,但是内容不同
          - 同一文件可以有多个别名
    === 单层目录
      - 结构大致如下:
        #figure(
          caption: "Single-level directory structure",
          image("./img/SingleD.png")
        )
      - 存在的问题是,两个文件无法共享同一个名字
    === 双层目录
      - 结构大致如下:
        #figure(
          caption: "Double-level directory structure",
          image("./img/DoubleD.png")
        )
      - 为每一个用户都单独创建一个目录:(Master file Directory(FD)->User file Directory(UFD))
      - 可以看出,这时候每个目录项存储的并不是指向文件的指针,而是指向下一级目录的指针
    === 树状目录
      - 结构大致如下:
        #figure(
          caption: "Tree-like directory structure",
          image("./img/TreeD.png")
        )
      - 两种路径格式:
        + 绝对路径:从根目录开始
        + 相对路径:从当前目录开始
      - 删除目录时的选择
        + 当前是空目录:很容易,直接删除即可
        + 非空:第一种选择,无法删除;第二种选择,删除目录中所有的文件以及子目录
    === 环状目录
      - 结构大致如下:
        #figure(
          caption: "Ring-like directory structure",
          image("./img/RingD.png")
        )
      - 这种目录使用aliasing,让多个指针可以指向同一个目录/文件
      - 问题:Dangling pointer,指向不存在的目录
        + 如果删除一个文件,并且许多目录项指向这个文件,就会出现这种情况
        + 解决方案:back pointers/reference counte
          - Back Pointers指向所有指向这个文件的目录项,其大小是可变的,因为可能有多个指向这个文件的目录项
          - Reference Count:记录指向这个文件的目录项的数量,当引用计数为0时,可以删除文件
    === 一般图目录 
      - 结构大致如下:
        #figure(
          caption: "General graph directory structure",
          image("./img/GraphD.png")
        )
      - 会形成环:
        + 允许环,但是使用Garbage collection来回收
        + 每次加入link的时候使用环检测算法检测环
  == File System Mounting
    + 挂载文件系统
      - 挂载文件系统,就是将一个Partition挂载到一个目录下,这样就可以访问这个Partition中的文件了
  == 文件共享
    - 待完善
  == 文件保护
    === 目标
      - 文件的拥有/创建者应该有权控制
        + 能对文件做哪些
        + 谁可以做
      - 访问类型
        + read/write/append
        + execute 
        + delete
        + list 
    === ACL(Access Control List)
      - 每个文件/目录都有自己的ACL,用于控制访问权限
      - 优点是可以细粒度控制
      - 缺点是复杂度高,需要维护多个ACL
    === UNIX的文件保护
      - 3种access 
        + read
        + write
        + execute
      - 3种user
        + owner:RWX=7(111)
        + group:RWX=6(110)
        + other:RWX=1(001)

  == 实现
    === 文件系统的分层结构
      - 有许多的文件系统,而一个OS可能同时支持多种FS:
        + Linux:ext2/3/4,reiser FS/4,btrfs...
        + Windows:NTFS,FAT32,FAT...
        + 还有ZFS/FUSE/googleFS...
      - 文件系统处在二级存储(磁盘)上
        + 磁盘驱动程序提供了访问磁盘Block的交互接口
        + FS向用户提供了接口
      - 文件系统一般是分层结构:
        + Application Program 
        + logical file system:
          - 存储了除了文件内容以外的所有元数据
          - 存储目录结构
          - 存储一种包含了文件描述符(File Descriptor)的数据结构:File Control Block(FCB)
            + Name/ownership/permission
            + reference count/time stamps/pointer to other FCB
            + Pointer to disk block(s) containing file data
          - 接收上一层的输入:Open/Read/Write + filepath
          - 向下一层返回输出:Read/Write + logical block
        + file-organization module 
          - 将逻辑块映射到物理块
          - 维护空闲块的列表
          - 接收上一层的输入:Read/Write + logical block
          - 向下一层返回输出:Read/Write + physical block
        + basic file system 
          - 获取/维护多个buffer,包括文件系统/目录/数据块,用于作为cache,提高性能
          - 接收上一层的输入:Read/Write + physical block
          - 向下一层返回输出:Read/Write + physical block
        + I/O Control
          - Divice驱动以及中断控制
          - 接收上一层的输入:Read/Write + physical block
          - 向下一层返回输出:向控制器的内存中写入数据,用于磁盘读写,响应相关中断信号
    === 文件系统的数据结构
      - 文件系统的数据结构有很多,存储在磁盘/内存中:
        + On-disk structures:
          + (Optional)Boot control block
            - OS中存储的第一个Volumn
            - boot block in UFS, partition boot sector in NTFS
          + Volumn control block
            - 记录volumn中的block数量/大小/空闲block数量/空闲block指针/空闲FCB数量/空闲FCB指针
            - superblock in UFS, master file table in NTFS
          + Directory
            - 与ID相关联的文件名/FCB指针 
          + per-file FCB
        + In-memory structures:
          + mount table
            - 记录所有已挂载的Volumn
          + directory cache
            - 缓存目录信息
          + global open-file table
          + per-process open-file table
          + buffer cache
            - 缓存磁盘块,用于提高性能
    === File control block(FCB)
      - 包含以下信息
        + file permission 
        + file dates
        + file owner/group/ACL 
        + file size 
        + file data blocks/pointers to data block
      - 又称为inode 

    === 通过Virtual File System支持不同的文件系统
      - FAT32,NTFS,ext4,甚至是网络等不同的文件系统如何判定?
      - 使用虚拟文件系统Virtual File System(视为一套接口)，将文件的通用操作与实现细节分离,可以将不同文件系统的操作统一到一个接口上
        #stick(
          [面向对象的实现方式]
        )
      - 不同的文件系统对于同一个syscall,都有自己的实现,但是OS并不需要知道每一种文件系统的具体实现
      - 大部分是函数指针,指向具体的函数实现:数据结构file_operations，其中包含了指向具体的函数实现的函数指针
      - 当触发文件相关的系统调用时,会调用通用接口,接口的函数指针指向了初始化时赋值的具体实现的函数,由这个函数实现具体的操作
    === Directory 实现 
      #stick(
        [Unix的统一思想,就是将所有的FS结构视为文件]
      )
      + Directory本质上也是一个文件,其结构如下:
        #figure(
          caption: "Directory structure",
          image("./img/DirectoryImp.png")
        )

        - 一般4B对齐,目的是重复使用
        - 目录项长度是为了方便查找,如果当前的文件不是目标,马上加上目录项长度,就能够跳转至下一个目录项
      + 目录项的组织:
        - 线性存储:易于编程,可以使用B+树等数据结构
        - 如果Direcotry数量过多,就不能用线性存储了(打开文件目录很慢,就是因为这个)
        - 哈希表
      + Windows中的目录结构并不是文件
    === 操作:Create()
      + 为新的FCB(inode)分配空间
      + 更新相关的目录,链接文件名/FCB 
    === 操作:Open()
      + 首先搜索Global File Table，
        - 找到，则创建一个per-process open-file table entry,让它指向Global File Table中的对应位置
        - 如果没有找到，则搜索目录,找到FCB entry，并从disk中读取FCB,将entry加入Gloal File Table
      + 将entry加入per-process File Table，并返回文件描述符
      + 将Global File Table中的open counter number + 1
      + 之后所有的操作都通过这个指针进行
      + UNIX实现 :
        ```c
          int fd = open("foo",O_CREAT|)_WRONLY|O_TRUNC);
        ```
        - O_CREAT: create the file if not exists (not O_CREATE)
        - O_WRONLY: can only write to the file
        - O_TRUNC: if the file exists, truncate it to zero bytes

    === 操作:Close 
      + 关闭时，将entry从per-process File Table中删除
      + 将Global File Table中的open counter number - 1
      + 如果open counter number为0,则将entry从Global File Table中删除,将in-memory FCB拷贝到disk中
  == Disk Block Allocation
    === 磁盘中文件的存储方式
      - 为了存储数据,文件需要分配磁盘块
      - 存在许多种block分配方式:
        + 连续分配:
        + 链接分配:
        + 索引分配:
    === 连续分配
      - 每个文件都被分配了连续的block
      - 优点:利于连续访问,缩短了seek time,directory只用存储文件起始block的地址以及文件大小(block为单位)
      - 缺点:无法增长,造成较大的external fragmentation,文件碎片化
    === 链接分配
      - 由链表组成文件,每个block都包含指向下一个block的指针,直到读到nil指针表示文件结束
      - 优点:可以增长,不用考虑external fragmentation
      - 缺点:额外的空间存储指针造成浪费,block定位所需seek time较长,可靠性:一个断掉全部找不到
      - 将多个block组成一个集合进行访问,称为簇(cluster),可以一定程度上减少seek time,但是增加了internel fragmentation
      - FAT(File Allocation Table)使用linked allocation
    
    === 索引分配
      - 每一个文件都专门分配了一个或多个index Block,存储指向文件block的指针
      - 优点:随机访问文件块/没有external fragmentation,可增长
      - 缺点:对于小文件浪费磁盘空间
      - 当存在多个index block的时候,我们需要一种手段来找到所有的index block 
        + 使用链表
        + 使用多级索引的index block
      - UNIX的FCB使用了一种混合的实现,ext2_inode中前12个pointer直接指向数据块,后面3个指向index block
    === 性能衡量
      - 待完善
  == FS的实际实现 
    === 两个核心的抽象:
      + File文件:一串byte用于读写,以及对应的low-level name:inode number 
        - 与之相对的是External name:用户可以理解的名字
      + Directory目录:一串目录项,用于记录文件名以及对应的inode number,每个entry指向文件或者另一个目录,相当于存储了文件名到inode number的映射
    === 概念:
      + file descriptor
      + file 
      + inode
    === Hard Link和Soft Link
      #stick(
        [使用ls指令的时候,读取的是目录项,而不是inode]
      )
      + Link:为了让多个目录可以指向同一个文件,我们使用Link,这是一个抽象概念 
      + hard Link:硬链接,表现为一个指向文件的目录entry
        - The file name “.” in a directory is a hard link to the directory itself
        - The file name “..” is a hard link to the parent directory
      + soft Link:软链接,表现为一个包含另外一个文件路径的文件
        - 可以横跨文件系统
      - 使用hard link时,link()syscall接收两个参数:old pathname和new pathname,会新创建一个目录entry,没有新的inode创建,一个空的目录也有2个hard link,一个指向当前目录,一个指向父目录 
      - 删除文件的时候,使用unlink(),会删除从文件名到inode的映射,此时检查是否有其他的文件正在使用这个文件(reference count),如果没有使用那么删除inode 
      - 使用soft link不会改变

    === 举例
      - 磁盘配置:4KB block,64 blocks 
      - 数据区:56 blocks 
      - inode区:5 blocks,inode table包含inodes,inode 大小为0.25KB,一共有5\*4/0.25=80个可用的inode,因此可以追踪80个文件
      - data bitmap:1block,用于追踪数据区56个block的占用情况
      - inode bitmap:1block,用于追踪inode区5个block的占用情况
      - superblock:1block,记录volumn的相关信息,inode数量,数据block数量,inode table和数据区的起始位置等,以及一个magic number
      - 地址计算:想要获取第i个inode信息,从inode区开始,加上i\*inode size得到地址
      - ext2_inode的结构
= OS Security 
  == 
= 模板

#import "@preview/showybox:2.0.4": showybox
#import "@preview/colorful-boxes:1.4.3": *

#showybox(
  [Hello world!]
)
#timeliney.timeline(
  show-grid: true,
  {
    import timeliney: *
      
    headerline(group(([*2023*], 4)), group(([*2024*], 4)))
    headerline(
      group(..range(4).map(n => strong("Q" + str(n + 1)))),
      group(..range(4).map(n => strong("Q" + str(n + 1)))),
    )
  
    taskgroup(title: [*Research*], {
      task("Research the market", (0, 2), style: (stroke: 2pt + gray))
      task("Conduct user surveys", (1, 3), style: (stroke: 2pt + gray))
    })

    taskgroup(title: [*Development*], {
      task("Create mock-ups", (2, 3), style: (stroke: 2pt + gray))
      task("Develop application", (3, 5), style: (stroke: 2pt + gray))
      task("QA", (3.5, 6), style: (stroke: 2pt + gray))
    })

    taskgroup(title: [*Marketing*], {
      task("Press demos", (3.5, 7), style: (stroke: 2pt + gray))
      task("Social media advertising", (6, 7.5), style: (stroke: 2pt + gray))
    })

    milestone(
      at: 3.75,
      style: (stroke: (dash: "dashed")),
      align(center, [
        *Conference demo*\
        Dec 2023
      ])
    )

    milestone(
      at: 6.5,
      style: (stroke: (dash: "dashed")),
      align(center, [
        *App store launch*\
        Aug 2024
      ])
    )
  }
)
// First showybox
#showybox(
  frame: (
    border-color: red.darken(50%),
    title-color: red.lighten(60%),
    body-color: red.lighten(80%)
  ),
  title-style: (
    color: black,
    weight: "regular",
    align: center
  ),
  shadow: (
    offset: 3pt,
  ),
  title: "Red-ish showybox with separated sections!",
  lorem(20),
  lorem(12)
)

// Second showybox
#showybox(
  frame: (
    dash: "dashed",
    border-color: red.darken(40%)
  ),
  body-style: (
    align: center
  ),
  sep: (
    dash: "dashed"
  ),
  shadow: (
	  offset: (x: 2pt, y: 3pt),
    color: yellow.lighten(70%)
  ),
  [This is an important message!],
  [Be careful outside. There are dangerous bananas!]
)

#showybox(
  title: "Stokes' theorem",
  frame: (
    border-color: blue,
    title-color: blue.lighten(30%),
    body-color: blue.lighten(95%),
    footer-color: blue.lighten(80%)
  ),
  footer: "Information extracted from a well-known public encyclopedia"
)[
  Let $Sigma$ be a smooth oriented surface in $RR^3$ with boundary $diff Sigma equiv Gamma$. If a vector field $bold(F)(x,y,z)=(F_x (x,y,z), F_y (x,y,z), F_z (x,y,z))$ is defined and has continuous first order partial derivatives in a region containing $Sigma$, then

  $ integral.double_Sigma (bold(nabla) times bold(F)) dot bold(Sigma) = integral.cont_(diff Sigma) bold(F) dot dif bold(Gamma) $
]

#showybox(
  title-style: (
    weight: 900,
    color: red.darken(40%),
    sep-thickness: 0pt,
    align: center
  ),
  frame: (
    title-color: red.lighten(80%),
    border-color: red.darken(40%),
    thickness: (left: 1pt),
    radius: 0pt
  ),
  title: "Carnot cycle's efficiency"
)[
  Inside a Carnot cycle, the efficiency $eta$ is defined to be:

  $ eta = W/Q_H = frac(Q_H + Q_C, Q_H) = 1 - T_C/T_H $
]

#showybox(
  footer-style: (
    sep-thickness: 0pt,
    align: right,
    color: black
  ),
  title: "Divergence theorem",
  footer: [
    In the case of $n=3$, $V$ represents a volume in three-dimensional space, and $diff V = S$ its surface
  ]
)[
  Suppose $V$ is a subset of $RR^n$ which is compact and has a piecewise smooth boundary $S$ (also indicated with $diff V = S$). If $bold(F)$ is a continuously differentiable vector field defined on a neighborhood of $V$, then:

  $ integral.triple_V (bold(nabla) dot bold(F)) dif V = integral.surf_S (bold(F) dot bold(hat(n))) dif S $
]

#showybox(
  frame: (
    border-color: red.darken(30%),
    title-color: red.darken(30%),
    radius: 0pt,
    thickness: 2pt,
    body-inset: 2em,
    dash: "densely-dash-dotted"
  ),
  title: "Gauss's Law"
)[
  The net electric flux through any hypothetical closed surface is equal to $1/epsilon_0$ times the net electric charge enclosed within that closed surface. The closed surface is also referred to as Gaussian surface. In its integral form:

  $ Phi_E = integral.surf_S bold(E) dot dif bold(A) = Q/epsilon_0 $
]

#colorbox(
  title: lorem(5),
  color: "blue",
  radius: 2pt,
  width: auto
)[
  #lorem(50)
]

#slanted-colorbox(
  title: lorem(5),
  color: "red",
  radius: 0pt,
  width: auto
)[
  #lorem(50)
]

#outline-colorbox(
  title: lorem(5),
  color: none,
  width: auto,
  radius: 2pt,
  centering: false
)[
  #lorem(50)
]

#outline-colorbox(
  title: lorem(5),
  color: "green",
  width: auto,
  radius: 2pt,
  centering: true
)[
  #lorem(50)
]

#stickybox(
  rotation: 3deg,
  width: 7cm
)[
  #lorem(20)
]