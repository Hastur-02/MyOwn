#import "/config.typ": template
#import "/tufted-lib/components.typ": *
#show: template.with(title: "汇编与接口", description: "指令速查、x86 寄存器、分段、分页与寻址方式")

#let print-align(position, body) = body
#let print-size(size, body) = body
#let flow-columns(..cells) = {
  for cell in cells.pos() { html.div(cell) }
}
#show table: it => html.div(style: "max-width:100%;overflow-x:auto", it)

= 汇编与接口

== 指令速查

#print-align(center,[#print-size(0pt,[
  #set table(
          fill: (x, y) =>
            if y == 0 {
              gray.lighten(40%)
            },
          align:horizon,
          stroke:none,
        )
  #table(
  columns:(1fr,)*7,
    table.header([指令],[OP1],[OP2],[OP3],[修改],[依赖],[注意]),
    table.cell(colspan:7,[#blue1([*Data Move Instructions*])]),
    [*MOV*],[],[],[],[],[],[],
    
    table.cell(colspan:7,[*Load Address*]),
    [*LEA*],[],[],[],[],[],[加载近指针],
    [LDS/LFS/LGS/LES/LSS],[],[],[],[],[],[加载远指针],

    table.cell(colspan:7,[*String Data*
    隐式使用DI/SI,使用CLD/STD指令可改变方向,
    ]),
    [LODS],[],[],[],[AL/AX/EAX],[],[加载字符串],
    [STOS],[],[],[],[ES:DI],[],[存储字符串],
    [MOVS],[],[],[],[],[],[移动字符串],
    [INS],[],[],[],[ES:DI],[DX],[输入字符串],
    [OUTS],[],[],[],[],[],[输出字符串],
    [SCAS],[],[],[],[],[],[比较字符串],
    [CMPS],[],[],[],[],[],[比较字符串],
    table.cell(colspan:7,[*Misellaneous*]),
    [*XCHG*],[],[],[],[不改变标志位],[],[交换寄存器],
    [*IN*],[],[],[],[不改变标志位],[],[输入],
    [*OUT*],[],[],[],[不改变标志位],[],[输出],
    [XLAT],[AL],[BX],[],[],[AL],[字符表寻址,AL = [BX+AL]],
    //comvcc .686
    table.cell(colspan:7,[#blue1([Arithmetic ans Logical Instructions])]),
    [*ADD*],[],[],[],[S,Z,C,A,P,O],[],[加法],
    [*SUB*],[],[],[],[S,Z,C,A,P,O],[],[减法],
    [*INC*],[],[],[],[不影响C],[],[加1],
    [*DEC*],[],[],[],[],[],[减1],
    [MUL],[AL/AX/EAX],[],[],[当积完全能被寄存器容纳时（结果没有被截断），MUL 指令清零 OF 和 CF 标志，否则 OF 和 CF 标志被置 1],[],[无符号乘法],
    [DIV],[],[],[],[],[],[除法],
    [IDIV],[],[],[],[],[],[整除],
    [*IMUL*],[AL/AX/EAX],[],[],[当中间乘积的符号整数值与符号扩展操作数大小的截断乘积不同时，CF 和 OF 标志被置一，否则 CF 和 OF 标志被清零],[],[有符号乘法],
    // 逻辑指令,C=0,O=0,修改S,Z,P(除了NOT),A不知道
    [*AND*],[],[],[],[],[],[逻辑与],
    [*OR*],[],[],[],[],[],[逻辑或],
    [*XOR*],[],[],[],[],[],[逻辑异或],
    [*NEG*],[],[],[],[],[],[取负],
    [NOT],[],[],[],[不影响标志位],[],[取反],
    [*SHL*],[],[CL/IMM],[],[],[],[左移],
    [*SHR*],[],[],[],[],[],[右移],
    [*SAR*],[],[],[],[],[],[算术右移],
    [ROL],[],[],[],[],[],[循环左移],
    [ROR],[],[],[],[],[],[循环右移],
    [*CMP*],[],[],[],[同SUB],[不改变目标],[比较],
    [*TEST*],[],[],[],[同AND],[不改变目标],[测试,TEST x,x用于测试x是否为0],

    table.cell(colspan:7,[#blue1([Control Transfer Instructions])]),
    [JMP],[],[],[],[],[],[无条件跳转],
    [JA],[],[],[],[C=0&Z=0],[],[大于等于跳转],
    [JAE],[],[],[],[C=0],[],[大于等于跳转],
    [JB],[],[],[],[C=1],[],[小于跳转],
    [JBE],[],[],[],[C=1/Z=1],[],[小于等于跳转],
    [JC],[],[],[],[],[],[低位非零跳转],
    [JE/JZ],[],[],[],[],[],[相等跳转],
    [JG],[],[],[],[Z=0&S=0],[],[大于跳转],
    [JGE],[],[],[],[S=0],[],[大于等于跳转],
    [JL],[],[],[],[S!=O],[],[小于跳转],
    [JLE],[],[],[],[S!=O/Z=1],[],[小于等于跳转],
    [JNC],[],[],[],[],[],[高位零跳转],
    [JNE/JNZ],[],[],[],[],[],[不相等跳转],
    [JNO],[],[],[],[],[],[无符号跳转],
    [JNS],[],[],[],[],[],[符号跳转],
    [JNP/JPO],[],[],[],[],[],[非偶数跳转],
    [JO],[],[],[],[],[],[有符号跳转],
    [JP/JPE],[],[],[],[],[],[偶数跳转],
    [JS],[],[],[],[],[],[符号跳转],
    [JCXZ],[],[CX为0跳转],[],[],[],[CX为0跳转],
    [JECXZ],[],[ECX为0跳转],[],[],[],[ECX为0跳转],
    [JRCXZ],[],[RCX为0跳转],[],[],[],[RCX为0跳转],
    [LOOP],[],[],[],[],[],[循环跳转],
    [LOOPZ/LOOPE],[],[CX为0时循环跳转],[],[],[],[],
    [LOOPNZ/LOOPNE],[],[CX不为0时循环跳转],[],[],[],[],
  )        
])])





== The microprocessor and its architecture (Chap. 1-2) 
  - 32位和64位架构的计算资源对比
    #figure(
      caption: "架构对比",
      image("img/1.png", alt: "传统模式与 64 位模式的寄存器对照")
    )
=== 运算资源:寄存器
  #figure(
    caption: "寄存器",
    image("img/2.png", alt: "通用寄存器名称与用途")
  )
  #print-align(center,[#print-size(0pt,
      [
        #set table(
          fill: (x, y) =>
            if y == 0 {
              gray.lighten(40%)
            },
          align:horizon,
          stroke:none,
        )
        #table(
          columns:(1fr,)*3,
          table.header([名称],[作用],[备注]),
          [RAX(64bit)],[累加寄存器],[有单独的ADD代码,代码密度更高],
          [RBX(64bit)],[基址寄存器],[无特殊功能],
          [RCX(64bit)],[计数寄存器],[用于loop等需要计数的指令中],
          [RDX(64bit)],[数据寄存器],[乘除法指令中使用],
          [RBP(64bit)],[基指针寄存器],[指向当前栈帧的基地址],
          [RSI(64bit)],[源变址寄存器],[字符串操作指令中使用],
          [RDI(64bit)],[目的变址寄存器],[字符串操作指令中使用],
          [R8 - R15],[扩展寄存器],[64bit架构下新增的8个通用寄存器]
        )
      ])]
    )
    #print-align(center,[#print-size(0pt,
      [
        #set table(
          fill: (x, y) =>
            if y == 0 {
              gray.lighten(40%)
            },
          align:horizon,
          stroke:none,
        )
    - 64bits下的可用寄存器资源
        #table(
          columns:(1fr,)*3,
          table.header([数量],[bits],[内容]),
          [16],[ 8-bit low-byte registers],[AL, BL, CL, DL, SIL, DIL, BPL, SPL, R8B-R15B ],
          [4 ],[8-bit high-byte registers],[AH, BH, CH, DH, addressable only when no REX prefix is used ],
          [16],[ 16-bit registers],[AX, BX, CX, DX, DI, SI, BP, SP, R8W-R15W ],
          [16],[ 32-bit registers],[EAX, EBX, ECX, EDX, EDI, ESI, EBP, ESP, R8D-R15D ],
          [16],[ 64-bit registers],[RAX, RBX, RCX, RDX, RDI, RSI, RBP, RSP, R8-R15 ],
        )
      ])]
    )
    #note(
      [
        x86架构下,只有64bit mode支持8bit的BP,SP,SI,DI寄存器(即BPL,SPL,SIL,DIL),而在32位下,它们是不开放的,最小就到16bits
      ]
    )
  ==== 嵌套寄存器的影响规则
    - 只有修改32位的寄存器会将高32位清零,修改16位或8位寄存器不会影响高位
    ```asm
    MOV RAX, 1111111111111111H     ; RAX = 1111111111111111H 
    MOV EAX, 22222222H             ; RAX = 0000000022222222H 
    MOV AX, 3333H                  ; RAX = 0000000022223333H 
    MOV AL, 44H                    ; RAX = 0000000022223344H
    ```
    - 这实际上会造成并行性上的问题:
      #eg(
        "并行",
        [
          #image("img/3.png", alt: "部分寄存器写入对流水线依赖的影响"),
        ]
      )
  ==== 特殊用途的寄存器
    #print-align(center,[#print-size(0pt,
      [
        #set table(
          fill: (x, y) =>
            if y == 0 {
              gray.lighten(40%)
            },
          align:horizon,
          stroke:none,
        )
        - 64bits下的可用寄存器资源
        #table(
          columns:(1fr,)*3,
          table.header([名称],[作用],[备注]),
          [RIP],[指令指针寄存器],[指向下一条将要执行的指令地址],
          [RFLAGS],[标志寄存器],[存储算术运算结果的状态标志位,以及控制位],
          [RSP],[栈指针寄存器],[指向当前栈顶地址],
        )
      ])]
    )
    #figure(
      caption: "FLAG寄存器",
      image("img/4.png", alt: "标志寄存器的位布局")
    )
    #print-align(center,[#print-size(0pt,
      [
        #set table(
          fill: (x, y) =>
            if y == 0 {
              gray.lighten(40%)
            },
          align:horizon,
          stroke:none,
        )
        - status flags
        #table(
          columns:(1fr,)*2,
          table.header([名称],[作用]),
          [C (bit 0):],[Carry flag holds the carry after addition or borrow after subtraction.],
          [Z (bit 6):],[Zero flag shows that the result of an arithmetic or logic operation is zero. ], 
          [S (bit 7):],[Sign flag holds the arithmetic sign of the result after an arithmetic or logic instruction executes.], 
          [O (bit 11):],[Overflow  flag occurs when signed numbers are added or subtracted.  
          – an overflow indicates the result has exceeded the capacity of the machine],
          [P (bit 2)校验位],[Parity flag is set if the least-significant byte of the result contains an even number of 1 bits; cleared otherwise ,用于串行通讯],
          [A (bit 4)辅助进位标志],[Auxiliary carry holds the carry (half-carry) after addition or the borrow after BCD operations between bit positions 3 and 4 of the result.在进行BCD加法时,检查结果是否大于9(方法:34位的carry),大于9的话需要进行修正 ],
        )
        - DF flags
        #table(
          columns:(1fr,)*2,
          table.header([名称],[作用]),
          [D],[selects increment or decrement mode for the DI and/or SI registers.],
        )
        - system flags:控制作用
        #table(
          columns:(1fr,)*2,
          table.header([名称],[作用]),
          [T],[enables trapping through an on-chip debugging feature],
          [I],[],
          [VM],[],
          [IOPL],[],
          [NT],[],
          [RF],[],
          [AC],[],
          [VIF],[],
          [VIP],[],
          [ID],[allows the use of the CPUID instruction to identify processor features,除此之外,如果不支持CPUID,可以通过试图修改保留位来确定机器类型],
        )
        - Segment registers
        #table(
          columns:(1fr,)*2,
          table.header([名称],[作用]),
          [CS(code)],[code segment selector],
          [DS(data)],[data segment selector],
          [SS(stack)],[stack segment selector],
          [ES(extra)],[extra segment selector],
          [FS(general purpose)],[general purpose segment selector],
          [GS(general purpose)],[general purpose segment selector],
        )
          #note(
            [在64位中,不实用segment管理,但是为了兼容,仍然保留了段寄存器,但是DS,ES等都为0;CS保留了部分功能,FS,GS在基地址中仍然有用]
          )
        ])]
    )
    - System registers
          - 用于控制处理器,偏底层
        - Debug registers
          - 用于调试,用于硬件断点,不用于内存中运行的程序,而是直接跑在硬件上的程序
        - MSR(Model Specific Registers)
          - 跟特定的CPU型号相关,用于控制CPU的某些特性
      
  ==== 不同运行模式与寄存器 
    #image("img/5.png", alt: "各操作模式的地址宽度与操作数宽度")
    - Long Mode
      + 兼容模式,可以运行32和16位的程序
      + 64位模式,可以运行64位的程序
    - Legacy Mode
    
    - System Management Mode
      + 用于处理系统管理中断,如电源管理,温度监控等
    - 启动过程:
      + 启动进入实模式
      + 进入保护模式
        + 进入虚拟模式,运行实模式代码
        + 回到实模式
        + 进入长模式(兼容模式),此时*必须要启用分页机制*
          + 进入64位模式

=== 运算资源:内存
  ==== 基本要求
    + 重定位(Relocation):相对位置和绝对位置,代码编写的地址和实际运行的地址可能不同,使用segment/paging机制
    + 保护:防止非法访问
    + 共享:多个程序可以共享同一段内存 
    #flow-columns(
      columns: 2,
      [#image("img/6.png", alt: "传统模式内存管理流程")],
      [#image("img/7.png", alt: "64 位模式与兼容模式的地址转换")]
    )       
  ==== 实模式
    - code segment register defines the start of the code segment
    - The instruction pointer locates the next instruction within the code segment
    - 回滚地址:
      + 物理地址 = (段寄存器值 << 4) + 偏移地址
      + 段寄存器值 \* 16 + 偏移地址
    - 早期的DOS系统中,不同的segment可能会重叠
  ==== 保护模式
    - Allows access to data and programs located within & above the first 1M byte of memory. 
    - Protected mode is where Windows operates. 
    - In place of a segment address, the segment register contains a selector that selects a descriptor from a descriptor table.  
    -  The descriptor describes the memory segment’s location, length, and access rights.
    #image("img/8.png", alt: "段选择子与段描述符寻址")
      #note([
        The selector is located in the segment register and is used to locate the descriptor in the descriptor table, which describes the base address, limit, and access rights of the memory segment.  
        – it selects one of 8192 descriptors from one of two tables of descriptors(2^14 = 16384
        - 一个segment大小最大为64KB,一个descriptor大小为8B,因此一个table最多存储8K个descriptor,而每一个program最少需要2个segment(code和data),因此一个table最多支持4K个program
      ])
  ==== 描述符(descriptors)
    - 记录信息:segment的location/size/privilege level
    - 理论上讲,有多少种segments,就有多少种描述符,一种特殊的描述符,gate,用于存储中断处理程序的入口地址
      + The global/system-descriptor table (GDT) holds descriptors available to all programs （required）. 
        #note([
          - The first entry in the global descriptor table (GDT) is called the null descriptor, which must contain all zeros and may not be used for accessing memory.
          - Null descriptor is used to invalidate unused segment registers. By initializing unused segment registers with null selectors software can trap references to unused segments,可以防止异常访问,在64位中还能发现程序是否嵌套(SS指向空描述符)
        ])
      + The local/application-descriptor table (LDT)  holds descriptors used by a single program (optional). 
      + The interrupt-descriptor table holds only gate descriptors （required）.
    - 描述符的结构:
      #image("img/9.png", alt: "不同架构的段描述符布局")
      #note([

      ])
      - Base address:描述段的起始地址
      - limit:描述该段最后一个有效字节的地址,根据G位的不同,有不同的含义
        + G=0: limit表示字节数,最大为1MB
        + G=1: limit表示4KB块数,最大为4GB
      + 早期80286是16bits空间,32bits足以描述Base和limit
      + 80386-P4,16位不足以描述32bits的空间,需要将其扩展
      #def(
        "描述符的G位(期末必考题)",
        [
          - The *G*, or granularity bit
            - Determines the *scaling* of the segment limit field. 
            - When the granularity flag is clear, the segment limit is interpreted in byte units; when flag is set, the segment limit is interpreted in 4-KByte units. 
              + If G = 0, segment size = (limit+1) bytes. The limit ranges from 0 to 0FFFFFH ($2^20$ - 1 or 1 MB - 1). 
              + If G = 1, segment size = (limit+1)×4K bytes. The limit ranges from 0FFFH ($2^12$ - 1 or 4 KB - 1) to 0FFFFFFFFH ($2^32$ - 1 or 4 GB - 1). 4K刚好是12位,加上原来的20位,正好32位
          #eg(
            "Problem 1",
            [
              For a descriptor with a base address of 10000000H, a limit of 001FFH, and G=0, what is the starting and ending locations?  
                - starting location: 10000000H 
                - ending  location: 10000000H+001FFH=100001FFH 
            ]
          )
          #eg(
            "Problem 2",
            [
              For a descriptor with a base address of 10000000H, a limit of 001FFH, and G=1, what is the starting and ending locations?  
                - starting location: 10000000H 
                - segment size = (limit+1)×4K bytes = (001FFH + 1) × 4096 bytes = 00200H × 1000H = 00200000H
                - ending location:  10000000H + 001FFFFFH=  101FFFFFH 
            ]
          )
        ]
      )
    - 权限位
      - 结构:
        #image("img/10.png", alt: "段描述符访问权限字段")
      - S/Type field:The S and Type fields, together, specify the descriptor type and its access characteristics
      - Descriptor Privilege-Level (DPL) Field:The DPL field indicates the descriptor-privilege level of the segment，with 0 specifying the most privilege and 3 the least privilege. 
      - A bit:是否被访问过
    - 选择子(selector)
      - 结构:
        #image("img/11.png", alt: "段选择子的索引、表指示位与权限位")
      - 选择子一共16位,描述符index占用13bits,对应8K个描述符
    - 权限的管理:
      #image("img/12.png", alt: "三种特权级 DPL、RPL 和 CPL")
      + 描述符的权限:描述多高级的代码可以访问对应的段(访问客体)
      + 选择子的权限:描述发出访问请求的代码的权限(访问主体)
      + CS寄存器的权限:CPL段记录当前CPU的权限,也相当于当前代码的权限(访问主体)
      #stick([
        比较权限时,总是在两个访问主体中取权限最低(值最大)的一个与客体比较
      ])
      #eg(
        "访问数据段和访问栈",
        [
          + 访问数据段:需要主体权限高于或等于客体权限
            #image("img/13.png", alt: "访问数据段的权限检查")
          + 访问栈:为了保护私有数据,需要两个主体权限都等于客体权限
            #image("img/14.png", alt: "访问栈段的权限检查")
      ])
    - 描述符表的位置:
      - 全局描述符表(GDT)和中断描述符表(IDT)的位置由专用寄存器GDTR和IDTR保存,x86有专门的指令来加载和存储这些寄存器的值
      - 由于程序需要不断地进行切换,需要有不同的描述符表,因此需要有一个任务状态段(TSS)来保存当前任务的状态,包括寄存器值,堆栈指针,描述符表指针等(LDTR and TR: refer to special system descriptors in the GDT (LDTR保存的并不是基地址,而是对应table的段基地址在GDT中的索引).)
      #eg(
        "保护模式下内存访问的过程",
        [
          #image("img/15.png", alt: "段选择子到线性地址的转换")
        ]
      )
    - 如何寻找局部描述符(DS的TI位为1时)
      + 使用GDTR找到GDT
      + LDTR作为索引在GDT找到LDT的位置
      + DS中的selector作为索引在LDT找到DS的描述符
    - LDTR的更新机制:
      + 任务切换时,LDTR会更新,因此一个重要的方法就是将其存到任务的上下文中,LDT是跟任务绑定的
    - 内存模式:
      + The multi-segmented model divides memory into different segments: code, data, and stack. Each segment can be accessed independently.
      + The flat-memory model refers to a linear addressing paradigm. Code, data, and stacks are all contained in a single contiguous address space, such that the CPU can directly address all of the   available memory locations. 
      #image("img/16.png", alt: "多段内存模型与平坦内存模型")

=== 分页机制
  - 程序看到的是逻辑地址,逻辑地址(使用segment)变成线性地址 ,如果使用了分页,那么它就是一个虚拟地址,需要再次转换成物理地址
    #image("img/17.png", alt: "实模式与保护模式的地址转换")
  ==== 地址
    + 有效地址(Effective Address, EA):由指令中的偏移量和寄存器计算得到的地址
      #image("img/18.png", alt: "有效地址的基址、索引和位移")
    + 逻辑地址(Logical Address):由段寄存器和有效地址组成的地址
      #image("img/19.png", alt: "由选择子和偏移组成的逻辑地址")
    + 线性地址(Linear Address):经过段转换后的地址
      #image("img/20.png", alt: "段基址与有效地址相加得到线性地址")
    + 物理地址(Physical Address):实际存在的内存地址
      #image("img/21.png", alt: "物理地址与物理内存")
  ==== page
    - 页的大小
      + long mode:4KB/2MB/1GB
      + Legacy mode:4KB/2MB/4MB
    - 多层映射
      - Page translation uses a hierarchical data structure called a page-translation table to translate virtual pages into physical-pages. The number of levels range from 1 to 4
      #image("img/22.png", alt: "逐级查询页表")
  ==== 多级分页
    - 下面的讨论摘自OS笔记:
      - 我们将使用以下的参数进行讨论：
        + *_address space size_*：$2^{32}$ bytes
        + *_page size_*
        + _*entry size*_
        + _*page table size*_
      + 首先，我们使用如下的Paging配置：
        #print-align(center,print-size(0pt)[
          #set table(
            fill: (x, y) =>
              if x == 0 {gray.lighten(40%)},
            align: center,
          )
          #show table.cell.where(x: 0): strong
          #table(
            columns: 2,
            [virtual address space size],[64 bits],
            [entry size],[4 Bytes],
            [page size],[4 KB],
            [Physical memory],[4 GB],
          )
        ])
        - 如此一来，64bit的空间一共有$(2^64 "bits")/(4"KB") = 2^52$个page需要映射
        - 每个entry size为4 Bytes，因此需要大小为$2^52 times 4 = 2^54"B"$的Page table
        - 考虑到Page table必须是一个连续的空间，而且不同的process都拥有各自的page table，page table占用的空间将极其可观！
      + 接着使用以上的配置考虑一个极端情况：
        - 一个进程只被分配了两个page，逻辑地址分别为0x00000000和0xffffffff，那么它的page table只有两个有效的entry，其他的4MB-8B的空间都被浪费了!
        #flow-columns(columns: (1fr,)*2, inset: 5pt, 
          [
            #print-align(center,print-size(0pt)[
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
            #print-align(center,print-size(0pt)[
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
    - 使用Page存储Page table
      + 之前讲到了，不合理的Page Table会极大浪费内存空间，如果使用Page来存储Page table，就可以避免这种浪费吗？
      + 同样使用之前的配置：
        - 原本的Page entry size为4 Bytes，数量为$(2^32 "bits")/(4"KB") = 2^20$个
        - 使用大小为4KB的Page，一个Page可以存储$2^{12}/4 = 2^10$个entry，因此Page table的大小为$2^20 / 2^10 = 2^10 = 1024$ 个Page
        - 实际上，只有第一个和最后一个两个Page被使用，剩余的1022个Page都是因为需要*维护Page table的连续性*而用于充数空闲Page！
        - 于是想方设法利用这些空闲的Page，这样我们引出了Hierarchical Paging的概念
    - Hierarchical Paging
      + 基本思想：将Page table做多层映射，以两层为例，第一层Page table存储第二层Page table的*帧号*!!!;第二层Page table存储逻辑地址对应的*帧号*
      // + 第四次定义逻辑地址：*_logical address = PGD number + PTE number + page offset_*
      //   - page directory number PDG:用于在第一级page table中找到第二级page table的帧号
      //   - page table entry number PTE:用于在第二级page table中找到逻辑地址对应的帧号
      //   - page offset:用于在帧中找到对应的字节
      + 还是以之前的配置为例：
        - 一共64位的地址,其中12bits作为page offset,剩下的52bits中,一个4KB的page可以存储$2^{12}/4 = 2^{10}$个entry,因此需要10bits来表示一个page table entry number,每一层使用10bits,因此一共需要52/10 = 6层page table
        // #print-align(center,text(10pt)[
        //   #set table(
        //     align: center,
        //   )
        //   #table(
        //     columns: 3,
        //     table.cell(stroke: none, colspan:1,[page directory number]),table.vline(start:0, end:1),table.cell(stroke: none, colspan:1,[page table entry number]),table.vline(start:0, end:1),table.cell(stroke: none, colspan:1,[page offset]),
        //     table.cell(colspan:1,[PGD]),table.cell( colspan:1,[PTE]),table.cell( colspan:1,[d]),
        //     table.cell(stroke: none, colspan:1,[10 bits]),table.cell(stroke: none, colspan:1,[10 bits]),table.cell(stroke: none, colspan:1,[12 bits]),
        //   )])
      + 优点：省内存，需要Page的时候才会申请，
      #stick([这次又要多访存一次了，使用不同大小的TLB能够减少访存次数])
      - 在有大量无效PTE的情况下,Hierarchical Paging能够节省大量内存空间
        #image("img/23.png", alt: "稀疏虚拟地址空间中的多级页表")
      #eg(
        "经典题目",
        [
          - Problem: consider a system using multi-level paging scheme. The page size is 4 KB. The physical memory is 16 TB (2^44 bytes) and virtual address is 32 bits long. The page table entry size is 4 bytes
          - Find
            + How many levels of page table will be required? 
            + Give the divided physical address and virtual address. 
          - Solution:
            + 16TB的空间有$2^{44}/2^{12} = 2^{32}$个page,一个Page含有$2^{12}/2^2 = 2^{10}$个entry,因此需要10bits作为索引,page offset为12bits,32-12=20bits,因此需要20/10=2层page table
            + 每一个页表都是4KB对齐,说明后12位都是0,只需要32位就可以找到页表对应的物理地址
            #image("img/24.png", alt: "32 位虚拟地址到 44 位物理地址的例题")
        ]
      )
  ==== 页表项
    #image("img/25.png", alt: "页目录项中的保护位")
    + Bit 0: P (Present) - Present Bit 
      -  Meaning: This bit indicates whether the page table pointed to by this PDE is valid and exists in physical memory. 
      - P = 1: Valid. The PDE contains a valid physical address that can be used to locate the next-level page table. 
      - P = 0: Invalid. The PDE is not used for address translation. When a program accesses a page with P=0, a Page Fault exception (\#PF) is triggered. 
      - Function: 
        + Implements Virtual Memory: This is the foundation for "demand paging" and "page swapping". 
        + Access Control: Any attempt to access a non-present page is immediately captured by the CPU.

    + Bit 1: R/W (Read/Write) - Read/Write Bit 
      - Meaning: This bit controls the write permission for the entire page table (i.e., 1024 pages) managed by this PDE. 
      - R/W = 1: Readable and Writable. Allows programs to perform write operations on the associated pages. 
      - R/W = 0: Read-Only. Allows programs to read the pages,but any write attempt will trigger a Page Fault exception. 
      - Function: 
        + Protects Code and Read-Only Data 
        + Copy-on-Write (CoW)


    + Bit 2: U/S (User/Supervisor) - User/Supervisor Bit 
      - Meaning:  This bit defines the privilege level required to access the entire page table managed by this PDE. 
      - U/S = 0: Supervisor Mode. Access is permitted only when the CPU is running at privilege rings 0, 1, or 2. 
      - U/S = 1: User Mode. Access is allowed when the CPU is running at any privilege level (including ring 3). 
      - Function: 
        + Protects the Operating System Kernel: This is key to implementing the isolation between kernel space and user space. 

    - 多级页表中的权限保护
      $ "Page attribute" = "PDE attribute" & "PTE attribute" $
      #stick([
        PDE (Page-Directory Entry), PTE (Page-Table Entry) 
      ])
  ==== 相关寄存器
    - Paging registers
    - The paging unit is controlled by the contents of the microprocessor’s control registers. 
    - Beginning with Pentium, an additional control register labeled CR4 controls extensions to the basic architecture.
      #image("img/35.png", alt: "分页控制寄存器字段")
    - 其中当缺页异常发生时,发生异常的线性地址会被存储在CR2中
  ==== 缺页异常
    - A \#PF exception can occur during a memory access in any of the following situations: 
    - A page-translation-table entry or physical page involved in translating the memory access is not present in physical memory (present/absent). 
    - The memory access fails the paging-protection checks (user/supervisor, read/write, or both). 
    - If a second page fault occurs while an earlier page fault is being delivered, the faulting linear address of the second fault will overwrite the contents of CR2 (replacing the previous address).
  ==== 分页模型 
    + 10-10-12 model (two-level paging)
      #image("img/26.png", alt: "32 位地址的两级分页")
    + 2-9-9-12 model (three-level paging)
  ==== 分页模型的扩展
    + Page Size Extensions (PSE) to map linear address to physical address in 4-MBytes pages 
      #image("img/27.png", alt: "PSE 与页大小标志")
      - 可以设置部分应用开启大页,一些仍然使用小页
      #eg(
        "例子",
        [
        #image("img/28.png", alt: "4 MB 大页的寻址")
        #image("img/29.png", alt: "4 KB 和 4 MB 页混用")
      ])
      #note([
        PSE only applies to data,原因在于
        #image("img/36.png", alt: "大页映射与页表自身的粒度")
      ])

    + Physical Address Extensions (PAE) to address physical address space greater than 4 Gbytes (2-9-9-12 model)
      - 一旦开启,全局生效
        #image("img/30.png", alt: "物理地址扩展与控制寄存器")
      - 需要对页表转换项进行扩展
        #image("img/31.png", alt: "PAE 页帧号与偏移量")
        - 由于需要支持36bit的物理地址,page number达到了36-12 = 24bits,于是entry的大小扩展到了8bytes
      - 寻址过程
        #image("img/32.png", alt: "PAE 模式下的分级地址转换")
      - PAE模式下的PSE(2MB)
        #image("img/33.png", alt: "PAE 下的 2 MB 大页")
    + 优先级:PAE打开,自动启用PSE
  ==== TLB 
    - TLB和CPU cache的区别
      #image("img/34.png", alt: "TLB 与 CPU 缓存的职责")
      + TLB缓存的是虚拟地址-物理地址的映射
  ==== Self-Referencing Entry Trick 
    - 目的:CPU如果要修改页表(PTE,PDE)内容,访问的是虚拟地址,而页表中保存的是物理地址,在多级页表访问中,我们如何获得页表的虚拟地址?(给定一个地址的虚拟地址,找到对应的PTE/PDE的虚拟地址)
    - 原理:对虚拟地址进行改造,让寻址过程中多转1/2圈,最后停在了想要的entry位置
    - 每一级页表中都有一个特殊的PTE,可以向OS返回指向所在页表的虚拟地址
      #eg(
        "例子",
        [
          #image("img/37.png", alt: "自引用页目录的地址关系")
          #image("img/38.png", alt: "自引用映射中的页表项寻址")
          - 首先,我们想要让第一次寻址回到一级页表,不会跳到二级页表,那么就需要让VA的前10bits变成300
          - 第二次寻址我们想让它找到二级页表,那么就让原来的前10bits变成中间10bits
          - 第三次我们想找到想要的PTE,那么就让原来的中间10bits变成最后12bits的前10bits,后2bits变成0,原因是:此时后12位作为页内偏移,假设之前的index是a,一个PTE的大小是4bytes,那么它在PT中的便宜就是4 #sym.times a
          - 总结一下操作:先整体右移12位,然后左移2位 
          #image("img/39.png", alt: "自引用映射中的页目录项寻址")
        ]
      )
    - bug:CVE-2018-1038:最高级PTE可修改
  ==== 结合Segmentation和Paging 
    - 结合segmentation的可解释性和paging的细粒度管理
    #image("img/40.png", alt: "分段与分页结合的地址转换")
== Addressing modes (Chap. 3) 
=== 地址模式
  ==== Operation Mode
    - 运行模式是重要的变量,There are three operation modes with following default address size and operand size: 
      - 16-bit modes (real, vm86, protected): 
        - default address and operand-size are 16-bit 
      - 32-bit protected mode (protected): default 
        - address and operand-size are 32-bit 
      - 64-bit mode: default address size is 64-bit, 
        - default operand-size is 32-bit 
    #image("img/41.png", alt: "MOV 指令中的地址宽度与操作数宽度")
  ==== Addressing modes 
    - 分类:
      + Data-Addressing Modes 
        - This mode is related to data transfer operation. Data is transferred either from the memory to registers or from one register to another register, 
        - e.g., MOV AX, DX. 
      + Stack Memory-Addressing Modes 
        - This mode involves stack registry operations, e.g., PUSH AX. 
      + Program Memory-Addressing Modes 
        -  These types of addressing modes are used in branch instructions like JMP or CALL. 
=== DATA ADDRESSING MODES
  ==== MOV 
    #image("img/42.png", alt: "MOV 指令源操作数与目的操作数")
    #def(
      "x86指令格式",
      [
        Each statement in an assembly language 
        program consists of four parts or fields. 
        • The leftmost field is called the label. 
        – used to store a symbolic name for the memory 
        location it represents  
        • All labels must begin with a letter or one of the 
        following special characters: \@, \$, -, or ?. 
        – e.g., begin, data\$, here@, etc. 
        – a label may any length from 1 to 35 characters  
        • The label appears in a program to identify the 
        name of a memory location for storing data 
        and for other purposes. 
        The next field to the right is the opcode field. 
        – designed to hold the instruction, or opcode  
        – the MOV part of the move data instruction is an 
        example of an opcode  
        • Right of the opcode field is the operand field. 
        – contains information used by the opcode 
        – the MOV AL,BL instruction has the opcode MOV 
        and operands AL and BL  
        • The comment field, the final field, contains a 
        comment about the instruction(s).  
        – comments always begin with a semicolon (;) 

      ]
    ) 
    - 三种操作数:immediate, register, and memory
== Data movement instructions (Chap. 4) 
== Arithmetic and logic instructions (Chap. 5) 
== Program control instructions (Chap. 6) 
== Using assembly language with c/c++ (Chap. 7) 
== Basic I/O interface (Chap. 11)
