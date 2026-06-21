

  #import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge

            #import fletcher.shapes: pill, parallelogram, diamond, hexagon, brace
#text(8pt)[
            #import fletcher.shapes: diamond
            #diagram(
              node-stroke: 1pt,
              
              node((2,1),[
                argument n\ 
                ...\
                argument 2\
                argument 1\
                static link
              ],shape:rect,width: 10em,fill: white),
              node(enclose: ((2,1),(2,1),(2,1)),fill:gray.lighten(60%)),
              node((3,1),shape:brace.with(dir:right, label: [previous frame],length:9em)),
              node((1,1),shape:brace.with(dir:left, label: [*_incoming arguments_*\ caller传入,使用frame pointer读取],length:9em)),

              node((2,2),[return address],width: 10em,fill: white),
              node((2,3),[local variables],width: 10em,fill: white),
              node((2,4),[temporaries],width: 10em,fill: white),
              node((2,5),[saved registers],width: 10em,fill: white),

              node((2,6),[
                argument n\ 
                ...\
                argument 2\
                argument 1\
                static link
              ],shape:rect,width: 10em,fill: white),
              node((1,6),shape:brace.with(dir:left, label: [*_outgoing arguments_*\ callee传出,可能调用其他函数],length:7em)),

              node(enclose: ((2,2),(2,3),(2,4),(2,5),(2,6)),shape:brace.with(dir:right, label: [current frame],sep:17pt)),

              node(enclose: ((2,2),(2,3),(2,4),(2,5),(2,6),(2,6)),fill: gray.lighten(60%) ),


              node((2,7),[
                .........
              ],shape:rect,width: 10em),
              node((3,7),shape:brace.with(dir:right, label: [next frame],length:4em)),
              // node((1,7),shape:brace.with(dir:left, label: [incoming arguments],length:7em)),


              edge((-2,2),(1,2),"o--|>",label: [frame pointer]),
              edge((-2,7),(1,7),"o--|>",label: [stack pointer]),
              edge((-2,3),(-2,5),"=>",label: [Address Grow Lower]),
            )]
