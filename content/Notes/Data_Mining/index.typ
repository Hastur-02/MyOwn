#import "/config.typ": template
#import "/tufted-lib/components.typ": *
#show: template.with(title: "数据挖掘导论", description: "数据预处理、分类与频繁模式")

= 数据挖掘导论

== Intro 
  === 应用 
    - 可视化
    - 文本挖掘
  === 实验 
    +

== KDD(knowledge discovery)
  === process 
    - database -》data warehouse -》task-relevant data -》knowledge discovery

  === 独立同分布假设 
    - - 先聚类再分类:有更强的信心是独立同分布的

  === 关注点 
    + 中值
    + 均值
    + 众数

== 数据预处理 
  === 数据并不一定都是正确的 
    - 数据缺失处理:填充...
  === 数据清洗 
    ==== Dirty Data  
      - incomplete:缺失数据
    ==== 处理 
      - 处理缺失数据 
        + 忽略该列 
        + 使用均值填充 
      - 处理噪声(通常由于随机的错误产生)
      - 处理数据异常 
        + 使用审计方法
  === 数据整合 
    - 数据可能在不同的DB中
    - 面临复杂查询的时候,需要整合数据
    ==== 处理多数据源 
      - 存在多个数据源的时候,放松ACID要求,允许过程不一致但是结果一致
    ==== correlation analysis 
      - 相关性并不代表因果关系 
      - 相关系数: 
        + correlation coefficient = 
        - 上面度量的是线性相关性,可以使用矩阵表示
        - Cov(X,Y) = E[(X-E(X))(Y-E(Y))]
  === 数据约减
    - 处理高位数据的时候(解方程/存储问题)
    - 离散化操作提取特征
    + 维度约减 
    + 规模约减 
    + 数据压缩
    - 小波变换 
    - PCA的损失(重构损失)
      + 肯定有损失
      + 使用约束限制最低维数
    - Histogram 分析 
      - 当坐标不连续的情况下不合适(比如价格)
    - 采样方法 
      - 对于非均匀样本(男女比例不均衡),需要进行有范围采样

== 分类 classification 
  === 分类与聚类 
    - 前者是有监督学习,后者是无监督学习
  === 预测问题 
    - 分类vs数值预测:前者预测标签,后者给出数值
  === 模型构建与评估 
    - 训练集与测试集
  === 分类方法 
    ==== 决策树 
      - 考虑问题:
      + 每层的属性(分类入口):使用信息增益计算 
      + 选择分类标准(split point):考虑泛化能力(不能使用信息增益,需要将其规范化,防止切的过细)
    ==== 贝叶斯分类器 
      - 特点:

    - 数据集可以尝试可以去除某种属性
  
  === 模型评估方法 
    - ROC曲线

== 频繁模式 frequent pattern
  === Basic Concepts 
    ==== 概念  
      - Frequent pattern: a pattern (a set of items, subsequences, substructures, etc.) that occurs frequently in a data set 
      - First proposed by Agrawal, Imielinski, and Swami [AIS93] in the context of frequent itemsets and association rule mining
      - Motivation: Finding inherent regularities in data
      - What products were often purchased together?— Beer and diapers?!
      - What are the subsequent purchases after buying a PC?
      - What kinds of DNA are sensitive to this new drug?
      - Can we automatically classify web documents?
      - Applications
      - Basket data analysis, cross-marketing, catalog design, sale campaign analysis, Web log (click stream) analysis, and DNA sequence analysis.
    ==== 作用 
      - Foundation for many essential data mining tasks
        + Association, correlation, and causality analysis
        + Sequential, structural (e.g., sub-graph) patterns
        + Pattern analysis in spatiotemporal, multimedia, time-series, and stream data 
        + Classification: discriminative, frequent pattern analysis
        + Cluster analysis: frequent pattern-based clustering
        + Data warehousing: iceberg cube and cube-gradient 
        + Semantic data compression: fascicles
        + Broad applications
    ==== 概念辨析 
      - Frequent patterns 
        #def(
          "频繁项集",
          [
            + *itemset*: A set of one or more items
            + *k-itemset* X = {x1, ..., xk}
            + (absolute) *support*, or, *support count* of X: Frequency or occurrence of an itemset X
            + (relative) *support*, s, is the fraction of transactions that contains X (i.e., the probabilitythat a transaction contains X)
            + An itemset X is *frequent* if X’s support is no less than a minsup threshold
          ]
        )
      - Association rules 
        #def(
          "关联规则",
          [
            Find all the rules X → Y with minimum support and confidence
            + support, s, probability that a transaction contains X #sym.union Y
            + confidence, c, conditional probability that a transaction having X also contains Y
          ]
        )
  === Frequent Itemlist mining methods 
  === Evaluation methods 

== 回顾 
  === DM基本技术组件 
  === 基本流程
