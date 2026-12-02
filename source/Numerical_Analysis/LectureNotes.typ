//字体设置
  #import "@preview/cuti:0.2.1": show-cn-fakebold
  #show: show-cn-fakebold
  #set text(10pt,font: ("Consolas","STKaiti"))
  // #set text(top-edge: 0.7em, bottom-edge: -0.3em)
//页脚
  #set page(
    footer: [
    编译原理
    #h(1fr)
    #context([#counter(page).display(
      "1/1",
      both: true,
    )])],
    // fill:black.lighten(10%),
  )
//代码块设置
  #import "@preview/codly:1.0.0": *
  #show: codly-init.with()
  #codly(languages: (
    Tiger: (name: "Tiger",  color: rgb("#CE412B")),
  ))
//注释块设置
  #import "@preview/showybox:2.0.4": showybox
  #import "@preview/colorful-boxes:1.2.0": colorbox, slantedColorbox, outlinebox, stickybox
  #let theo(title, theo,proof) = showybox(
          title: title,
          breakable: true,
          frame: (
            border-color: red.darken(30%),
            title-color: red.darken(30%),
            radius: 0pt,
            thickness: 2pt,
            body-inset: 2em,
            dash: "densely-dash-dotted"
          ),
          theo,
          proof
        )
  #let lemma(title, theo,proof) = showybox(
          title: title,
          breakable: true,
          frame: (
            border-color: green.darken(30%),
            title-color: green.darken(30%),
            radius: 0pt,
            thickness: 2pt,
            body-inset: 2em,
            dash: "densely-dash-dotted"
          ),
          theo,
          proof
        )
  #let corollary(title, theo,proof) = showybox(
          title: title,
          breakable: true,
          frame: (
            border-color: yellow.darken(30%),
            title-color: yellow.darken(30%),
            radius: 0pt,
            thickness: 2pt,
            body-inset: 2em,
            dash: "densely-dash-dotted"
          ),
          theo,
          proof
        )
  #let def(title,def) = showybox(
        breakable: true,
        footer-style: (
          sep-thickness: 0pt,
          align: right,
          color: black,
        ),
        frame: (
            radius: 0pt,
          ),
        title: title, 
        def
      )
  #let note(content) = showybox(
    breakable: true,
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
  #let sum(content) = showybox(
    breakable: true,
    title-style: (
      weight: 900,
      color: green.darken(40%),
      sep-thickness: 0pt,
      align: center
    ),
    frame: (
      title-color: green.lighten(80%),
      border-color: green.darken(40%),
      thickness: (left: 1pt),
      radius: 0pt
    ),
    title: "总结", 
    content
  )
  #let eg(title, content) = showybox(
    breakable: true,
    frame: (
      border-color: blue.darken(30%),
      title-color: blue.darken(30%),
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
                          width: 13cm,
                          content
                        )
  #let red1(content) = underline([#text(fill:red,[#content])])
  #let blue1(content) = underline([#text(fill:blue,[#content])])
  #let green1(content) = underline([#text(fill:green,[#content])])
  #let yellow1(content) = underline([#text(fill:yellow,[#content])])
  #let redb(content) = box(stroke:red,outset:0.6pt,content)
  #let blueb(content) = box(stroke:blue,outset:0.6pt,content)
  #let blkb(content) = box(stroke:black,outset:0.6pt,content)

  #let exist = sym.exists
  #let emptyset = sym.emptyset
  #let in1 = sym.in
  #let omega = sym.omega
  #let alpha = sym.alpha
  #let beta = sym.beta
  #let gamma = sym.gamma
  #let delta = sym.delta
  #let epsilon = sym.epsilon
  #let zeta = sym.zeta
  #let eta = sym.eta
  #let theta = sym.theta
  #let iota = sym.iota
  #let kappa = sym.kappa
  #let lambda = sym.lambda
  #let mu = sym.mu
  #let nu = sym.nu
  #let xi = sym.xi
  #let pi = sym.pi
  #let rho = sym.rho
  #let sigma = sym.sigma
  #let tau = sym.tau
  #let upsilon = sym.upsilon
  #let phi = sym.phi
  #let chi = sym.chi
  #let psi = sym.psi
//绘制图
  #import "@preview/syntree:0.2.1": tree
  #import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
  #import fletcher.shapes: pill, parallelogram, diamond, hexagon, brace
//标题
  #import "@preview/numbly:0.1.0": numbly
  #set heading(numbering: numbly(
    "第{1}章",
    "{1}.{2}",
    "{1}.{2}.{3}",
  ))

//伪代码
  #import "@preview/algo:0.3.6": algo, i, d, comment, code
  #let sudo(title,parameters,code) = algo(
    title: [                    // note that title and parameters
      #set text(size: 10pt)     // can be content
      #emph(title)
    ],
    parameters: ([#math.italic(parameters)],),
    comment-prefix: [#sym.triangle.stroked.r ],
    comment-styles: (fill: rgb(100%, 0%, 0%)),
    indent-size: 15pt,
    indent-guides: 1pt + gray,
    row-gutter: 5pt,
    column-gutter: 5pt,
    inset: 5pt,
    stroke: 1pt + black,
    fill: none,
    code
  )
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
  #import "@preview/timeliney:0.1.0"


#align(center, text(30pt)[
  数值分析笔记
])
#align(center, text(15pt)[
  Hmmmm
])
#align(right, text(10pt)[
  最后编辑于: #datetime.today().display()\
  TODO: 
])
#outline(indent: 2em, depth: 2)

#pagebreak()

= Mathematical Preliminaries
  == 概念
    - #def(
      "Truncation Error",
      [
        the error involved in using a truncated, or finite, summation to approximate the sum of an infinite series
      ]
    )
    - #def(
      "Round-off Error",
      [
        the error produced when performing real number calculations.  It occurs because the arithmetic performed in a machine involves numbers with only a finite number of digits
      ]
    )
    - #def(
      "Normalized decimal floating-point form of a real number",
      [
        $ ±0.d_1 d_2 d_3 ... d_k times 10^n $ where $1 lt.eq d_1 lt.eq 9$ and $0 lt.eq d_i lt.eq 9$(i = 2, 3, ..., k)
      ]
    )
    - #def(
      "rounding and chopping",
      [
        Two common methods for reducing a number to k significant digits:
        + Rounding: if the (k+1)th digit is less than 5, leave the kth digit unchanged; if the (k+1)th digit is 5 or greater, increase the kth digit by 1.
        + Chopping: simply discard all digits after the kth digit. = $"chop"(y+5 times 10^(n-(k+1)))$
      ]
    )
    - #def(
      "absolute error and relative error",
      [
        If p is an approximation to a number p\*, then the absolute error is $|p - p*|$ and the relative error is $(|p - p\*|)/(|p\*|)$ provided that $p* eq.not 0$.
      ]
    )
    - #def(
      "significant digits",
      [
        If p is an approximation to a number p\* and the relative error is less than $5 times 10^(-t)$, then we say that p approximates p\* to at least t significant digits.
        $ (|p-p*|)/(|p|) lt 5 times 10^(-t) $
        - chopping :
          $ |(y-"fl"(y))/y| = |(0.d_1 d_2...d_k d_(k+1)... times 10^n - 0.d_1 d_2...d_k)/(0.d_1 d_2...d_k d_(k+1)...)| lt.eq 10^(-k+1)$
        - rounding :
          $ |(y-"fl"(y))/y| lt.eq 0.5/0.1 times 10^(-k) = 5 times 10^(-k+1) $
      ]
    )
  #stick(
    [
      How will roundoff error affect our results?
      + Subtraction of nearly equal numbers will cause a cancellation of significant digits.
        - a1=0.12345和a2=0.12346都有5个有效数字。然而，a2−a1=0.00001仅剩1个有效数字
      + Dividing by a number with small magnitude (or, equivalently, multiplying by a number with large magnitude) will cause an enlargement of the error.
    ]
  )

  == Algorithms and Convergence
    - #def(
      "稳定/不稳定/条件稳定",
      [
        An algorithm that satisfies that small changes in the initial data produce correspondingly small changes in the final results is called stable; otherwise it is unstable.  An algorithm is called conditionally stableif it is stable only for certain choices of initial data
      ]
    )
  - #def(
    "线性和指数型增长",
    [
      Suppose that E0 > 0 denotes an initial error and Enrepresents the magnitude of an error after nsubsequent operations.  If En = C·n·E0, where Cis a constant independent of n, then the growth of error is said to be linear.  If En = C^n·E0, for some C> 1, then the growth of error is called exponential
    ]
  )
= Solutions of Equations in One Variable

  #stick(
    [目标:Find a root of  f (x) = 0]
  )

  == 二分法
    - 定理:中间值定理
      #theo(
        "Intermediate Value Theorem",
        [
          If  f #in1 C[a, b] and K is any number between f(a) and f(b), then there exists a number p #in1 (a, b) for which f(p) = K.
        ],[

        ]
      )
    - 定理:二分法
      #theo(
        "Bisection Method",
        [
          Suppose that  f #in1 C[a, b] and f(a) · f(b) < 0.  The Bisection method generates a sequence { pn } (n = 0, 1, 2, …) approximating a zero p of f  with\
          $ |p_n -p| lt.eq (b-a)/2^n , "when" n gt.eq 1 $
        ],[
          证明:由中间值定理可知每一步都能找到下一个区间.由闭区间套定理可知极限存在.由连续性可知极限是根.
        ]
      )
    - 二分法算法
      - To find a solution to f (x) = 0 given the continuous function fon the interval[ a, b ], where f (a) and f (b) have opposite signs.Input:endpoints a, b; tolerance TOL; maximum number of iterations Nmax.Output:approximate solution por message of failure.
      #sudo(
        "Bisection Method",
        "f, a, b, tol, Nmax",
        [
          Set i= 1; #i\
            FA= f (a) ; #d\
          While ( i #sym.times Nmax)  do #i\
            Set  p= a+ ( b –a ) / 2 ;#comment([compute pi])#i\ 
              FP= f (p) ;#d \
            If  ( FP== 0 ) or ( b−a) / 2 < TOL then  #i\
              Output (p);\
              STOP; #comment([successful])#d\
            Set  i++;\
            If  sign(FA) · sign(FP) > 0 then #i\
              set a= p ; FA= FP;\
              Else set b= p ; #comment([update ai,bi])  #d #d\
          Output (Method failed after Nmaxiterations); #comment([unsuccessful]) \
          STOP.
        ]
      )
      #note(
        [
          + 在更新p时,为什么不使用p= ( a+ b ) / 2?
            - 这是出于*数值稳定性（numerical stability）*的考虑，尤其是在浮点数运算中。
              - 当 a 和 b 都是非常大的数（例如接近浮点数上限），直接计算 (a + b) 可能会导致溢出（overflow），即使它们的平均值在可表示范围内。
              - 而 a + (b - a)/2 先计算差值 b - a，再除以 2，最后加回 a，避免了中间结果 a + b 的溢出风险。
              -  举例：假设 a = 1e308, b = 1e308 + 2（在 double 精度下可能无法精确表示，但概念上成立）(a + b) 可能溢出为 inf,但 b - a = 2，所以 a + (b - a)/2 = a + 1，结果合理因此，使用 a + (b - a)/2 是一种更安全、更稳健的写法，尤其在通用数值库中常见。


          + 在判断端点时,为什么不使用FA· FP> 0?
            - 原因 1：避免溢出或下溢
              - 如果 FA 和 FP 的绝对值都非常大（或非常小），它们的乘积 FA \* FP 可能：
              - 溢出（overflow） → 得到 inf
              - 下溢（underflow） → 得到 0，即使两者同号
              - 而 sign(FA) \* sign(FP) 只涉及符号（+1, -1, 或 0），不会产生数值问题。
            - 原因 2：避免不必要的计算
              - 乘法 FA \* FP 是浮点运算，而 sign 函数只需检查符号位（在底层可快速实现）。
              - 使用 sign 更高效，且语义更清晰：我们只关心符号是否相同，不关心具体数值大小。
        ]
      )
    - 优缺点:
      + 优点:
        - Simple, only requires a continuous f;
        - Always converges to a solution.
      + 缺点:
        - Slow to converge, and a good intermediate approximation can be inadvertently discarded;
        - Cannot find multiple roots and complex roots.
    #note(
      [
        Practically, we can sketch a graph of f(x) before applying the bisection method.   Or use a subroutine to partition the interval into several sub-intervals [ak, bk] so that f (ak)·f (bk) < 0 even whenf (a)·f (b) > 0.
      ]
    )
  == 定点迭代
    - 定点(不动点):
      - IDEA:To solve f (x) = 0, we can rewrite it in the form x = g (x) and then use the iteration pn = g (pn−1), n = 1, 2, … to generate a sequence that converges to a fixed point p satisfying p = g (p).
    - 定理:不动点定理
      #theo(
        "Fixed Point Theorem",
        [
          Let  gC[a, b] be such that g(x) [a, b], for all xin [a, b].  Suppose, in addition, that g’ exists on (a, b) and that a constant 0 < k< 1 exists with|g’(x)| kfor all x(a, b).  Then, for any number p0in [a, b], the sequence defined by pn= g( pn –1), n1, converges to the unique fixed point pin [a, b].
        ],[
        #corollary(
          "from fixed point theo",
          [
            If  gsatisfies the hypotheses of the Fixed-Point Theorem, then bounds for the error involved in using pnto approximate pare given by (for all n#sym.lt 1)
            - $ |p_n - p| lt.eq (k^n)/(1-k) |p_1 - p_0| $
            - $ |p_n - p| lt.eq 1/(1-k) |p_(n+1) - p_n| $
          ],[
            - $ |p_(n+1) - p_n|gt.eq |p_n-p| - |p_(n+1)-p| gt.eq |p_n-p|-k|p_n-p| $
            - $ |p_(n+1) - p_n| = |g(x_n)-g(x_(n-1)| = |g`(zeta_n)(p_n-p_(n-1))| lt.eq k|p_n - p_(n-1)| lt.eq ... lt.eq k^n|p_1-p_0| $
          ]
        )
        ]
      )
    - 算法:定点迭代法
      - To find a solution to p = g(p),function g ; initial approximation p0; tolerance TOL; maximum number of iterations Nmax.Output:approximate solution por message of failure.
      #sudo(
        "Fixed-Point Iteration Method",
        "g, p0, tol, Nmax",
        [
          Set i= 1; #i\
          While ( i #sym.lt Nmax)  do #i\
            Set  p= g ( p0 ) ;#comment([compute pi])#i\ 
            If  |p – p0| < TOL then  #i\
              Output (p);\
              STOP; #comment([successful])#d\
            Set  i++;\
            Set  p0= p ; #comment([update pi-1])  #d #d\
          Output (Method failed after Nmaxiterations); #comment([unsuccessful]) \
          STOP.
        ]
      )
  == Newton’s Method (Newton-Raphson Method)
    - idea:Linearize a nonlinear function using Taylor’s expansion.
    - 定理:牛顿法收敛性
      #theo(
        "Convergence of Newton`s Method",
        [
          Let  f #in1 $C^2$[a, b].  If p#in1 [a, b] is such that f(p) = 0 and f ’(p) #sym.eq.not 0, then there exists a #sigma > 0 such that Newton’s method generates a sequence { pn} (n= 1, 2, ...) converging to p for any initial approximation p0 #in1 [p – #sigma, p+ #sigma].
        ],[
          Newton’s method is just pn= g( pn –1) for n#sym.gt.eq 1with 
          $ g(x) = x -f(x) / f ’(x) $
          + Is g(x) continuous in a neighborhood of p?
            - f ’(p) #sym.eq.not 0 and is continuous => f ’(x) #sym.eq.not 0 in a neighborhood of p
          + b.Is g’(x) bounded by 0 < k< 1in a neighborhood of p?
            - $ g’(x) = f(x)f''(x)/[f'(x)]^2 arrow.r.double g'(p) = 0$
            - f ”(x) is continuous => g’(x) is small and is continuous in a neighborhood of p
          + Does g(x) map [p –#sigma, p+ #sigma] into itself?
            - $ |g(x) - p| = |g(x)-g(p)| = |g'(#epsilon)||x-p| lt.eq k|x-p| lt |x-p| lt sigma $
            #note(
              [
                The convergence of Newton’s method depends on the selection of the initial approximation.
              ]
            )
        ]
      )
  == 讨论:迭代法的误差
    - 概念 
      #def(
        "order of convergence",
        [
          Suppose { pn} ( n= 0, 1, 2, ...) is a sequence that converges to p, with pn #sym.eq.not p for all n.  If positive constants #alpha and #lambda exist with
            $ lim_(n arrow infinity) (|p_(n+1) - p|) / (|p_n - p|)^alpha = #lambda $
          - then { pn} ( n= 0, 1, 2, ...) converges to p of order alpha, with asymptotic error constant #lambda.
          + #alpha = 1:线性收敛
          + #alpha = 2:二次收敛
        ]
      )
    - 牛顿法的收敛order
      #theo(
        "",
        [
          Let p be a fixed point of g(x).  If there exists some constant #alpha #sym.gt.eq 2 such that g #in1 C^#alpha [p –#sigma, p+ #sigma], g’(p) = ... = g^(#alpha–1) (p) = 0, and g^(#alpha) (p) #sym.eq.not 0.  Then the iterations with pn= g( pn –1), n#sym.gt.eq 1, is of order #alpha.
        ],[
          #image("img/newtown.png")
        ]
      )
    - 牛顿法的优缺点
      - 二次收敛
      - 需要额外计算二阶导
      - denominator consists of the difference of two numbers that are both close to 0.
  == 更多加速收敛的方法
    - aitken's Δ² process
      #image("img/aitken.png")

= 解线性方程组的直接方法 
  == 回顾矩阵运算
    - 矩阵乘法
      #def(
        "matrix multiplication",
        [
          If A is an m times n matrix(m行n列) and B is an n times p(n行p列) matrix, then the product C = AB is the m times p matrix(m行p列) with entries
          $ c_(i j) = sum_(k=1)^n a_(i k)b_(k j) , "for" i= 1, 2, ..., m; j= 1, 2, ..., p $
          ```
          M:
          | a_11 a_12... a_1n |
          | a_21 a_22... a_2n |
          |... ... ... ... |
          | a_m1 a_m2... a_mn |
          ```
          ```
          N:
          | b_11 b_12... b_1p |
          | b_21 b_22... b_2p |
          |... ... ... ... |
          | b_n1 b_n2... b_np |
          ```
          ```
          C = M * N:
          | c_11 c_12 ... c_1p |
          | c_21 c_22 ... c_2p |
          |... ... ... ... |
          | c_m1 c_m2 ... c_mp |
          ```
        ]
      )
    - 矩阵的秩
      #def(
        "rank of a matrix",
        [
          The rank of a matrix A is the number of linearly independent rows or columns of A.
        ]
      )
    - 行列式
      #def(
        "determinant",
        [
          The determinant of a square matrix A is denoted det(A) or |A| and is defined as
          $ det(A) = |A| = a_{11}M_{11} + a_{12}M_{12} + ... + a_{1n}M_{1n} $
          where M\_(ij) is the determinant of the matrix obtained by deleting the ith row and jth column of A.
        ]
      )
  == 线性方程组
    - 高斯消元法 
    - 复杂度:
      - 时间复杂度:O(n^3)
  == 特征值法
    - 见PPT
  == LU分解 
    - 定理:LU分解 
      #theo(
        "LU decomposition",
        [
          If Gaussian elimination can be performed on the linear system Ax= b without row interchanges, then the matrix  can be factored into the product of a lower-triangular matrix(低三角矩阵)  and an upper-triangular matrix(上三角矩阵) U. If L has to be unitary, then the factorization is unique.
        ],[
          #image("img/lu.png")
          #note(
            [
              The factorization with U being unitary is called the Crout’s factorization.  Crout’s factorization can be obtained by the L factorization of At.  That is, find At= LU, then A= UtLt is the Crout’s factorization of A.
            ]
          )
        ]
      )
  == 特殊矩阵 
    - 严格对角矩阵
      #def(
        "strictly diagonally dominant matrix",
        [
          A square matrix A = (aij) is said to be strictly diagonally dominant if
          $ |a_(i i)| > sum_(j=1,j eq.not i)^n |a_(i j)| , "for" i= 1, 2, ..., n $
        ]
      )
      #theo(
        "",
        [
          A strictly diagonally dominant matrix Ais nonsingular.  Moreover, Gaussian elimination can be performed withoutrow or column interchanges, and the computations will be stablewith respect to the growth of roundoff errors
        ],[
          + Ais nonsingular–proof by contradiction. 
          + Gaussian elimination can be performed without row or column interchanges –proof by induction: each of the matrices A(2), A(3), ..., A(n)generated by the Gaussian elimination is strictly diagonally dominant.+ Omitted.
        ]
      )
    - Choleski’s Method for Positive Definite Matrix
      #def(
        "positive definite matrix",
        [
          A symmetric matrix A is said to be positive definite if for any nonzero column vector x, the scalar x^tAx > 0 and if it is symmetric
        ]
      )
      - 性质:
        + A^−1is positive definite as well, and aii> 0.
        + max | aij| #sym.lt.eq max | akk|;  ( aij)^2< aii ajj for each i #sym.eq.not j.
        + Each of A’s leading principal submatricesAkhas a positive determinant.
      - #image("img/pos.png")
      - 算法:
        #sudo(
          "Choleski`s Method for Positive Definite Matrix",
          "To factor the symmetric positive definite  n n matrix  A  into LLt, where L is lower-triangular.Input:the dimension n; entries aij for 1<=i, j<=n of A.Output:the entries lij for 1<=j<i and 1<=i<=n of L.",
          [
            Set l_11 = sqrt(a11)\    
            For j = 2, …, n, set l_j1 = a_j1 / l_11 \                 
            For i = 2, …, n-1, do:#i\
              Set l_ii = sqrt( a_ii - sum_(k=1)^(i-1) (l_(i k))^2 ) \                                
              For j = i+1, …, n, set l_ji = ( a_ji - sum_(k=1)^(i-1) l_(j k) l\_(i k) ) / l_ii #d\                                        
            Set l_nn = sqrt( a_nn - sum_(k=1)^(n-1) (l_(n k))^2 ) \                                  
            Output ( lij  for j = 1, …, i and i = 1, …, n )\
            STOP.  
            
          ]
        )
      - Crout Reduction for Tridiagonal Linear System 
        #image("img/tri.png")
    - 定理 
      #theo(
        "",
        [ 
          If Ais tridiagonal and diagonally dominant.  Moreover, if |b1|>|c1|>0,|bn|>|an|>0,ai #sym.eq.not 0, cn #sym.eq.not 0 Then  A is nonsingular, and the linear system can be solved.
        ],[
          #note(
            [
              + If Ais strictly diagonally dominant, then it is not necessary to have all the entries ai, bi, and cibeing nonzero.
              + The method is stable in a sense that all the values obtained during the process will be bounded by the values of the original entries.
              + The amount of computation is O(n).
            ]
          )
        ]
      )
= Iterative Techniques in Matrix Algebra
  #stick(
    [
      Similar to the fixed-point iterations for solving f(x) = 0 equivalently transform Ax = b               into  x = Tx +c  .  Then start the iteration  x^(k+1) = Tx^k + c from an initial guess x^0 and obtain the (convergent) sequence  x^k           
    ]
  )
  == Norms of Vectors and Matrices
    === Norms of Vectors
      #def(
        "norm of a vector",
        [
          #image("img/vectornorm.png")
        ]
      )
      - 定义向量的收敛
      #def(
        "converge",
        [
          #image("img/conv.png")
        ]
      )
    === Norms of Matrices
      #def(
        "norm of a matrix",
        [
          #image("img/norm.png")
        ]
      )
      - 常用矩阵范数 
        #eg(
          "",
          [
            #image("img/normeg.png")
            #image("img/normeg1.png")
          ]
        )
  == 特征向量和特征值
    #image("img/eigen.png")
  == 解线性方程组的迭代方法
    - 见PPT(.NA05_Ch7_A)