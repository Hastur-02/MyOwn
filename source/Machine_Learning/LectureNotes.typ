//字体设置
  #import "@preview/cuti:0.2.1": show-cn-fakebold
  #show: show-cn-fakebold
  #set text(10pt,font: ("Consolas","STKaiti"))
  // #set text(top-edge: 0.7em, bottom-edge: -0.3em)
//页脚
  #set page(
    footer: [
    ML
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
  李宏毅机器学习笔记
])
#align(center, text(15pt)[
  Hmmmm
])
#align(right, text(10pt)[
  最后编辑于: #datetime.today().display()\
  TODO: 
])
#outline(indent: 2em, depth: 2)
Website:https://chsiang426.github.io/ML-2021-notes/index.html

#pagebreak()

= 有关机器学习 
== 概念
  - 机器学习:寻找参数

= Neural network:构建函数,计算损失,优化算法
== 构建函数 
  === 激活函数
    + 线性函数:
      - $y = b + omega x$
        + y: 预测目标,
        + x: 输入特征,称为*Feature*
        + b,#omega: 未知参数,其中b相加,称为*Bias*, #omega 乘以x,称为*Weight*
        + 上面的字母全都是矩阵形式
    + sigmoid函数:
      - $ y = b + c^T sigma(b' + omega x) $
        + y: 预测目标
        + x: 输入特征
        + #omega: 权重矩阵,#omega\_ij = weight from j-th input to i-th sigmoid
        + b': 偏置项for sigmoid
        + c: sigmoid的权重
        + b: 最终输出的偏置项
        + #sigma: sigmoid函数,即$sigma(x) = 1/(1+e^{-x})$
      - 一般可将所有参数统称为#theta
    + ReLU函数:
      - $y = b + Sigma_i max(0, b_i+omega_i x_i)$
        + y: 预测目标
        + x: 输入特征
      - 两个ReLU函数合成hard sigmoid函数
    + hard sigmoid函数:
  === 将多层计算连接
    #image("img/netword.png")

== 计算损失 
  === 损失函数
    + 均方误差(MSE):
      - $L(y, hat y) = 1/2 Sigma_{i=1}^n (y_i - hat y_i)^2$
        + $y_i$: 真实值,
        + $hat y_i$: 预测值,
        + $n$: 样本数
    + 交叉熵损失(Cross-Entropy Loss):
      - $L(y, hat y) = -Sigma_{i=1}^n y_i log hat y_i$
        + $y_i$: 真实值,
        + $hat y_i$: 预测值,
        + $n$: 样本数
    + MAE:
      - $L(y, hat y) = Sigma_{i=1}^n |y_i - hat y_i|$
        + $y_i$: 真实值,
        + $hat y_i$: 预测值,
        + $n$: 样本数
    - 尝试不同的参数得到不同的损失,可以获得Error surface
  === 损失分析
    - 训练集上的损失
      - Model bias:模型的描述能力有限,无法描述使损失最小化的函数
      - 训练参数到达局部最小(local minima)/鞍点(saddle point)
        - 解决方法:使用Hessian矩阵计算,确定当前点的性质
    - 测试集上的损失
      - Overfitting:模型过于复杂,在训练集上表现很好,但在测试集上表现很差
        - 解决方法:
          + 增加训练集
          + 限制模型弹性
          + 减少参数/feature数量
    - 交叉验证(Cross-Validation&N-fold Cross-Validation)
      - 分割训练集为训练子集和验证子集
      - 分割训练集为N个子集,每次用N-1个子集训练,1个子集验证,循环N次
          
== 优化算法 
  === 梯度下降法
    - 步骤:
      + 选取初始值#omega\_0 
      + 计算当前损失函数梯度,更新参数
    - 算法 
      #sudo(
        "梯度下降法",
        [#omega, alpha, L],
        [
          (randomly) select #omega\_0\
          while not reached the limit: #i\
            compute $(delta L)/(delta omega)|_(omega = omega_0)$\
            $omega_1 arrow.l omega_0 - eta (delta L)/(delta omega)|_(omega = omega_0)$#d\
          stop
        ]
      )
    - 其中#eta: 学习率,和梯度一同控制更新的步长
  === batch training
    - 对于大数据集,每次使用全部数据计算梯度,计算量大
    - 解决方法: 每次使用部分数据计算梯度
    - 算法:
      + 选取初始值#omega\_0
      + 将数据集划分为多个batch(batch大小为超参数)
      + 在一个*epoch*中:
        + 对于每个batch:
          + 计算梯度(对于每一个Batch而言Loss函数会有区别,以避免陷入局部最小)
          + 更新参数(*Update*)
    - Full batch和batch的比较
      + Full batch: 每次使用全部数据计算梯度,更新参数一次--batch: 每次使用部分数据计算梯度,更新参数多次
      + 考虑到并行计算,更大的Batch运行时间可能更短
      + 使用较小的Batch,可以有效避免局部最小,可以避免过拟合
      #image("img/batch.png")
  === 动量Momentum
    - 考虑前一步的方向和当前梯度的综合方向更新参数,有助于离开critical points
    - 算法:
      #sudo(
        "梯度+动量法",
        [#theta, #lambda, #eta, L],
        [
          (randomly) select #theta\_0\
          set m = 0\
          while not reached the limit: #i\
            commpute g\
            $m arrow.l lambda m - #eta g$\
            $#theta arrow.l theta + m$#d\
          stop
        ]
      )
  === 自适应学习率方法
    - 原本的梯度更新:$theta^(t+1)_i arrow.l theta^t_i - #eta g_i^t$
    - 添加自适应学习率:$theta^(t+1)_i arrow.l theta^t_i - #eta/(sigma_i^t) g_i^t$
      + $sigma_i^t$: 用于调节当前轮次第i个参数的学习率的函数,当梯度过大时,增大$sigma_i^t$,减小学习率,反之亦然
    - #sigma 函数的选择
      + Adagrad: 取前面所有的梯度的平方平均(不能實時考慮梯度的變化情況)
        $ sigma_i^t = sqrt(1/(t+1)Sigma_(i=0)^t (g_i^i)^2) $
      + RMSprop: 取前一个#sigma 函数和当前的梯度的加权平方平均,也就是考虑前几个梯度和当前梯度
        $ sigma_i^t = sqrt(alpha (sigma_i^(t-1))^2 + (1-alpha)(g_i^t)^2) $
     
  === Adam: 结合动量和RMSprop
    - #image("img/adam.png")

  === Learning Rate Scheduling
    - 随着梯度逐渐减小,累计的#sigma 会逐渐减小,可能在后期导致学习率突然变大,因此需要让学习率随时间减小
    - 更新后的公式:
      $theta^(t+1)_i arrow.l theta^t_i - #eta^t/(sigma_i^t) g_i^t$
    - #eta^t: 学习率随时间衰减的函数
      + 选择一:开始大,后来小
      + 选择二:warm up,先从小到大,再逐渐减小,原因在于一开始迭代次数较少,对梯度的感知不准确,使用较小的学习率来进行“探索”,到#sigma 函数累计了足够多的梯度信息再进行较大的更新

== NN的应用:分类任务
  - 使用one-hot vector表示类别
  === 使用softmax进行正则化
    - feature经过NN得到的输出y:
      $ y = b' + W'sigma(b + W x) $
    - 为了将其与label(one-hot vector)进行比较,需要将y正则化为概率分布
    - softmax函数:将y的每一个分量映射为(0,1)之间的数,且所有分量和为1
      $ hat y_i = exp(y_i)/(Sigma_(j=1)^k exp(y_j)) $
    #image("img/soft.png")
    - softmax函数的特点:
      + 原本大的值根小的值的差距更大
  === 使用交叉熵作为损失函数
    #eg(
      "为何交叉熵函数更适合分类问题?",
      [
        考虑一个有3个分量的输出向量$y = [y_1, y_2, y_3]$和对应的标签$y^* = [1, 0, 0]$
        - 如果$y_1$和$y_2$都很小,而$y_3$很大,那么画出来的损失值如下:
        #image("img/cross.png")
        - 使用MSE容易滞留在梯度较为平坦的区域,而交叉熵函数在这种情况下梯度较大,更有利于Loss函数收敛
      ]
    )
    #image("img/class.png")
    
= CNN(convolutional neural network)
- 以图像识别为例,输入:图片,输出:图像内容
== 作为输入的图像
  - 一个图像表示为像素数#sym.times 通道数的矩阵
  - 问题:参数过多,假设神经元数量为n,那么第一层需要的权重数量为像素数#sym.times 通道数#sym.times n,计算量过大,增加了过拟合的风险
== 卷积层
  === 神经元
      #image("img/ob1.png")
    - *修改1*:每个神经元只连接局部的输入区域,称为感受野(receptive field)
      - 动机:神经元并不需要关注全部的输入,而是局部的输入,即可识别图像类型
      + 假设一个感受野的大小为3x3,3通道,那么对应的一个神经元的权重矩阵为3x3x3
        - 感受野的大小:占用像素,称为*kernel size*
        - 通道数:输入的颜色通道数,称为*channel*
        - 对应的神经元数量:输出的类别数,称为*output channel*
      + 感受野的特点:
        - 可以重叠
        - *一个感受野可以对应多个神经元*(比如64)
        - 可以存在不同大小/形状的感受野
        #image("img/ob12.png")
      + 如何使用感受野分割图像
        - *stride*:每次移动的像素数,称为*stride*
        - *padding*:为了保证边缘像素也能被感受野覆盖,在图像边缘添加额外的像素,称为*padding*.常见的padding方式:
          - 补0,补均值,补边缘值
    - *修改2*:负责不同的感受野,但是用于侦测相同特征的神经元共用参数
      - 动机:为了侦测到不同的特征,我们会将一个感受野的像素作为多个神经元(比如64)的输入,对于侦测相同特征的神经元,我们希望它们使用相同的权重参数,以减少参数数量
      + 将用于侦测某个特定特征,被不同的神经元共享的一组参数$w_1,w_2,w_3...$称为一个*Filter*
        #image("img/6.png")
        #image("img/7.png")
        #note([
          Filter的数量除了和检测的特征有关，还和输入的channel有关，比如一張圖片的channel有RGB，那麼Filter的数量就會是64*3。
        ])
      + 神经元的数量并没有减少,而是需要训练的参数的数量减少了
    - 一般而言，model bias 小、model 的 flexibility 很高的時候，比較容易 overfitting。fully connected layer 可以有各式各樣的變化，但是它可能沒有辦法在任何特定的任務上做好;CNN 的 bias 比較大，它是專門為影像設計的，所以它在影像上仍然可以做得好
      #image("img/bias.png")
    #stick(
      [
        我们实现的对于全连接层的修改,跟*卷积*这两个字有什么关系?
      ]
    )
  === Filter
    - 上面的描述中我们使用神经元的视角,一个神经元对应一个感受野,而一个感受野对应多个神经元,从Filter的视角来看,我们使用一个Filter,“扫描”整个图像,这里我们不将Filter看成一组参数,而是一个矩阵,称为*卷积核(*convolution kernel)
    + 卷积核与图像的像素进行卷积,得到一个新的图像,称为*feature map*
      #image("img/convo.png")
      - feature map中的值代表了检测区域与卷积核的关联度,包含了检测区域图像与卷积(filter)目标特征的关联度
    + 使用多个(对应output channel的数量,如64)Filter,对整个图像进行卷积,可以得到64个feature map,每个feature map代表了输入图像的不同区域的特征
      #image("img/feature.png")
    + 多层卷积
      - 假设上一层的Filter是64个,那么上一层得到的就是一个4x4x64的feature map(64称为*output channel*),第二层的每一个卷积核大小为nxnx64(卷积核高度64必须和输入的channel数量匹配),
      #image("img/convo2.png")
      #note(
        [
          在考慮第二層中3×3 的範圍，在原圖實際上考慮了5×5範圍的pattern。當卷積層越來越深時，即使只是3×3 的 filter，看到的範圍實際上是會越來越大
        ]
      )
  === 感受野和Filter是一个东西
    - 一个感受野连接的神经元参数就是Filter中的一个参数
    + 感受野和Filter,目的都是让神经元学习到图像的局部特征
    + 感受野神经元共用参数,就是filter扫描整个图像(覆盖不同的感受野)


== 池化层
  - 目的:降低计算量,提高模型的鲁棒性
  - pooling 本身沒有需要训练參數，所以並不是一個 layer。行為類似於 activation function（sigmoid、ReLU ），是一個 operator
  - 常见的池化层:
    + Max Pooling:
      - 取池化窗口内的最大值作为输出
    + Average Pooling:
      - 取池化窗口内的平均值作为输出
  - pooling 對於 rerformance 會帶來一點傷害,可能忽略图像的细节。如果運算資源足夠，現今很多 network 的架構的設計往往就不做 pooling，改為全 convolution

== 全连接层
  - 全连接层的输入是图像经过卷积层(和池化层)后的输出，输出是分类的结果

== 经典CNN架构
  - Convolutional Layer → Pooling → ...（循環）→ Flatten（把矩陣拉直排成向量） → FC → Softmax
    #image("img/CNN.png")
  - 缺点:
    + 无法处理放大/缩小/旋转/倒置后的特征,所以在做影像辨識的時候，往往都要做 data augmentation，把訓練數據截一小塊出來放大縮小、把圖片旋轉，CNN 才會做到好的結果(可以用 Spacial Transformer Layer 處理這個問題)


== CNN架构应用
  - Alpha Go
  - NLP

= Self-Attention
== 作为输入的向量序列
  + 输入是文字
    - 一个词条对应一个向量(one-hot vector)
    - 一个词条对应一个包含语义信息的向量(embedding vector),这种向量的相似度可以衡量词条之间的相似度
  + 输入是语音
    - 将一帧内的音频信号转为向量序列
  + 图
== 作为输出的向量序列
  + 每一个向量对应一个输出标签,用于标注等工作
  + 一组向量对应一个输出标签,用于判断/分类
  + 自行决定输出标签数量,称为*_Seq2Seq_*模型
== 原理
  === 以标注工作为例
    - 输入是一组向量,每一个向量是一个词语,使用自注意层处理后可以得到综合单个词语和整个句子的语义信息,然后连接到全连接输出层进行单个词语的处理,自注意力模型不是只能用一次，可以疊加很多次，與 FC 可以交替使用
      #image("img/12.png")
  === 输入与输出
    + 輸入：一串的 vector，這些 vector 可能是整個 network 的 input，也可能是某個 hidden layer 的output
    + 輸出：處理 input 以後，每一個 b 都是考慮了所有的 a 以後才生成出來的
      #image("img/self.png")
  === 步骤
    + 对于向量$a_1$,计算和其他向量的相似度$alpha_(1,i)$
      - 计算方式一:点积,计算$a_1$和$a_i$的相似度,先分别使用$W_q a_1$和$W_k a_i$计算出向量$q_1$和$k_i$,再计算$alpha = q_1^T k_i$,这里的q指的是*query*,k指的是*key*
      - 计算方式二:Addtive
    + 得到$alpha_(1,i)$后,使用softmax函数进行正则化,得到$alpha‘_(1,i)$
    + 使用$W_v a_i$计算出向量$v_i$(*value*),然后乘以$alpha’_(1,i)$,得到结果$b_i = Sigma_(i=1) alpha’_(1,i) v_i$
    - 谁的注意力分数/相关性越大,谁的v值在结果中的占比就越大
  === 步骤(矩阵形式)
    + 计算Q,K,V矩阵:
      $Q = W_q I$
      $K = W_k I$
      $V = W_v I$
      - I是当前的输入[$a_1,a_2,...,a_n$],注意$a_i$是向量
      #image("img/18.png")
    + 计算注意力矩阵(*attention matrix*):
      $A = K^T Q$
      $A’ = "softmax"(A)$
      #image("img/19.png")
    + 计算输出矩阵
      $O = V A‘$
      #image("img/20.png")
  === 特点
    + 可处理任意长度的序列
    + 需要学习的参数为$W_q,W_k,W_v$
    + 与RNN(Recurrent Neural Network)相比,Self-Attention 计算量小,速度快,可以处理长序列,而且不需要像RNN那样按照次序输入数据
      #image("img/self3.png")
== 多头注意力机制(Multi-head Self-attention)
  + 原理:
    - 在使用q和k计算注意力矩阵时,由于一个输入的向量可能需要关注不同的上下文信息(也就是需要计算不同层面的相关性),因此需要多个query和key进行计算,head的数量是训练时的超参数
  + 方法
    - 对于一个输入向量$a_1$,使用$W_q$得到q_1,再得到$q_(1,1),q_(1,2)$
    - 同理得到$k_1,k_(1,1),k_(1,2)$和$v_1,v_(1,1),v_(1,2)$
    - 从同一个编号的query和key计算注意力矩阵
    - 最终得到两个输出矩阵$b_(1,1),b_(1,2)$,将其拼接并进行运算传入下一层
== positional encoding
  - 目的:为输入的向量增加位置信息,使得模型能够捕捉到不同位置作为特征
  - 方法:每個位置用一個 vector e_i来表示它是 sequence 的第 i 個，然後加到原向量中
  #note([
    e_i的生成方法有很多種
  ])
== 应用 
  === NLP
    - Transformer
    - BERT
  === 语音
    - 使用truncated Self-Attention,考虑一部分的语音而不是全部的语音
  === 图像
    - CNN其实是一种特殊的Self-Attention,可以用在图像的特征提取上
    #image("img/self2.png")
  === 图 
    - GNN(Graph Neural Network)

= Transformer
  #image("05-Transformer-1,05-Transformer-2,05-Transformer-3/05-Transformer-1.svg")
  #image("05-Transformer-1,05-Transformer-2,05-Transformer-3/05-Transformer-2.svg")
  #image("05-Transformer-1,05-Transformer-2,05-Transformer-3/05-Transformer-3.svg")
  #image("05-Transformer-1,05-Transformer-2,05-Transformer-3/05-Transformer-4.svg")
  #image("05-Transformer-1,05-Transformer-2,05-Transformer-3/05-Transformer-5.svg")
  #image("05-Transformer-1,05-Transformer-2,05-Transformer-3/05-Transformer-6.svg")
  #image("05-Transformer-1,05-Transformer-2,05-Transformer-3/05-Transformer-7.svg")
  #image("05-Transformer-1,05-Transformer-2,05-Transformer-3/05-Transformer-8.svg")
  #image("05-Transformer-1,05-Transformer-2,05-Transformer-3/05-Transformer-9.svg")
  #image("05-Transformer-1,05-Transformer-2,05-Transformer-3/05-Transformer-10.svg")
  #image("05-Transformer-1,05-Transformer-2,05-Transformer-3/05-Transformer-11.svg")
  #image("05-Transformer-1,05-Transformer-2,05-Transformer-3/05-Transformer-12.svg")
  #image("05-Transformer-1,05-Transformer-2,05-Transformer-3/05-Transformer-13.svg")
  #image("05-Transformer-1,05-Transformer-2,05-Transformer-3/05-Transformer-14.svg")
  #image("05-Transformer-1,05-Transformer-2,05-Transformer-3/05-Transformer-15.svg")

= RML 
  == 训练流程
    + 初始化agent参数
    + 与环境交互得到{(s_1,a_1,r_1),(s_2,a_2,r_2),...,(s_t,a_t,r_t)}
    + 定义损失函数:(Advantage Actor-Critic)
      $ L = Sigma A_n e_n$
      - A_n是通过计算G‘和V(s)得到的对某一个动作的评价,越大说明越希望出现这个动作
      - e_n是a_n和agent输出的概率分布的交叉熵,越大说明agent越有可能输出这个动作
      - 那么分为以下情况:
        + A_n > 0:
          - 说明agent认为这个动作是好的,为了最小化L,那么e_n应该越小越好
        + A_n < 0:
          - 说明agent认为这个动作是坏的,为了最小化L,那么e_n应该越大越好
#note([
  + batch大小
  + (CNN)stride
  + (Self-Attention)head数量
])