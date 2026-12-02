//字体设置
  #import "@preview/cuti:0.2.1": show-cn-fakebold
  #show: show-cn-fakebold
  #set text(10pt,font: ("Consolas","STKaiti"))
  // #set text(top-edge: 0.7em, bottom-edge: -0.3em)
//页脚
#set page(footer: [
  软件工程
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
  #import "@preview/showybox:2.0.1": showybox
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
  #let redb(content) = box(stroke:red,outset:0.6pt,content)
  #let blueb(content) = box(stroke:blue,outset:0.6pt,content)
  #let blkb(content) = box(stroke:black,outset:0.6pt,content)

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
//绘制树
  #import "@preview/syntree:0.2.0": tree
//标题
  #import "@preview/numbly:0.1.0": numbly
  #set heading(numbering: numbly(
    "第{1}章",
    "{1}.{2}",
    "{1}.{2}.{3}",
  ))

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
  软件工程笔记
])
#align(center, text(15pt)[
  Hmmmm\
  (内容照搬PPT)
])
#outline(indent: 2em, depth: 2)
#pagebreak()

= Intro

= Software Engineering
  == 软件工程的定义
    - The IEEE Definition – Software Engineering
      + The application of a systematic, disciplined, quantifiable approach to the development, operation, and maintenance of software; that is, the application of engineering to software.  
      + The study of approaches as in (1).
  == 软件的开发过程
    - Generic Process Framework 
      + Communication (customer collaboration and requirement gathering) 
      + Planning (establishes engineering work plan, describes technical risks, lists resource requirements, work products produced, and defines work schedule) 
      + Modeling (creation of models to help developers and customers understand the requires and software design) 
      + Construction (code generation and testing) 
      + Deployment (software delivered for customer evaluation and feedback)
    - Process Adaptation
      + overall flow of activities, actions, and tasks and the interdependencies among them
      + degree to which actions and tasks are defined within each framework activity
      + degree to which work products are identified and required
      + manner which quality assurance activities are applied
      + manner in which project tracking and control activities are applied
      + overall degree of detail and rigor with which the process is described
      + degree to which the customer and other stakeholders are involved with the project
      + level of autonomy given to the software team
      + degree to which team organization and roles are prescribed
  == 软件开发的原则 
    - General Principles
      + The reason it all exists — Provide Value to users
      + KISS — Keep It Simple, Stupid!
      + Maintain the Vision
      + What you produce, others will consume
      + Be open to the future
      + Plan ahead for reuse
      + Think!

= Software Process Structure
  == 常规的软件开发模式
    #figure(
      caption: "常规的软件开发模式",
      image("img/1.png")
    )
  == 关于Process patterns
    - Process patterns define a set of activities, actions, work tasks, work products and/or related behaviors
    - A template is used to define a pattern
    - Generic software pattern elements 
      + Meaningful pattern name 
      + Intent (objective of pattern) 
      + Type 
        - Task pattern (defines engineering action or work task) 
        - Stage pattern (defines framework activity for the process) 
        - Phase pattern (defines sequence or flow of framework activities that occur within process)
      + Initial context (describes conditions that must be present prior to using pattern) 
      + Solution (describes how to implement pattern correctly) 
      + Resulting context (describes conditions that result when pattern has been implemented successfully) 
      + Related patterns (links to patterns directly related to this one) 
      + Known uses/examples (instances in which pattern is applicable)
  == 任务分配
    #figure(
      caption: "任务分配",
      image("img/2.png")
    )
  == 合作等级 
    - 由 Software Engineering Institute (SEI) of Carnegie Mellon University (CMU)划分的软件工程合作等级
    + Level 0: Incomplete (process is not performed or does not achieve all goals defined for this level)
    + Level 1: Performed (work tasks required to produce required work products are being conducted) 
    + Level 2: Managed (people doing work have access to adequate resources to get job done, stakeholders are actively involved, work tasks and products are monitored, reviewed, and evaluated for conformance to process description) 
    + Level 3: Defined (management and engineering processes documented, standardized, and integrated into organization-wide software process) 
    + Level 4: Quantitatively Managed (software process and products are quantitatively understood and controlled using detailed measures) 
    + Level 5: Optimizing (continuous process improvement is enabled by + quantitative feedback from the process and testing innovative ideas) 

= Process Models 
  == 不同的软件开发模型 
    #note(
      [
        - If prescriptive process models strive for structure and order, are they inappropriate for a software world that thrives on change? 
        - Yet, if we reject traditional process models (and the order they imply) and replace them with something less structured, do we make it impossible to achieve coordination and coherence in software work?
      ]
    )
    - Waterfall Model (传统的瀑布模型)
      #figure(
        caption: "传统的瀑布模型",
        image("img/3.png")
      )
    - V-Model (增量模型)
      #figure(
        caption: "增量模型",
        image("img/4.png")
      )
    - Incremental Model (增量模型)
      #figure(
        caption: "增量模型",
        image("img/5.png")
      )
    - The Rapid Application Development (RAD) Model (快速应用开发模型)
      #figure(
        caption: "快速应用开发模型",
        image("img/6.png")
      )
    - Evolutionary Model (进化模型)
      #figure(
        caption: "进化模型",
        image("img/7.png")
      )
    - Spiral Model (螺旋模型)
      #figure(
        caption: "螺旋模型",
        image("img/8.png")
      )
    - concurrent development (并发开发)
      + Defines a series of events that will trigger transitions from state to state for each of the activities, actions or tasks.
      + Especially good for client/server applications.
      + Defines a network of activities instead of linear sequence of events.
  == Specialized Process Models
    - Component based development — the process to apply when reuse is a development objective
    - Formal methods — emphasizes the mathematical specification of requirements
    - Aspect-Oriented Software Development — provides a process and methodological approach for defining, specifying, designing, and constructing aspects
  == The Unified Process 
    - A “use-case driven, architecture-centric, iterative and incremental” software process closely aligned with the Unified Modeling Language (UML)
      #figure(
        caption: "统一建模语言",
        image("img/9.png")
      )
      #figure(
        caption: "统一建模语言",
        image("img/10.png")
      )
  == 团队/个人模型 
    - Personal Software Process (PSP)
      - Recommends five framework activities:
          + Planning
          + High-level design
          + High-level design review
          + Development
          + Postmortem
      - Stresses the need for each software engineer to identify errors early and as important, to understand the types of errors
    - Team Software Process (TSP)
      + Each project is “launched” using a “script” that defines the tasks to be accomplished
      + Teams are self-directed
      + Measurement is encouraged
      + Measures are analyzed with the intent of improving the team process

= Agile Development
  == The Manifesto（宣言） for Agile Software Development
    #stick(
      [
        - In 2001,Kent Beck and 16 other noted software developers, writers, and consultants state:
        - “We are uncovering better ways of developing software by doing it and helping others do it.  Through this work we have come to value: 
          + Individuals and interactions over processes and tools 
          + Working software over comprehensive documentation 
          + Customer collaboration over contract negotiation 
          + Responding to change over following a plan 
        - That is, while there is value in the items on the right, we value the items on the left more.”

      ]
    )
  == 什么是Agility(敏捷)?
    - Effective (rapid and adaptive) response to change
    - Effective communication among all stakeholders
    - Drawing the customer onto the team
    - Organizing a team so that it is in control of the work performed
    - Yielding Rapid, incremental delivery of software
  == 敏捷开发的过程
    - Is driven by customer descriptions of what is required (scenarios)
    - Recognizes that plans are short-lived
    - Develops software iteratively with a heavy emphasis on construction activities
    - Delivers multiple ‘software increments’
    - Adapts as changes occur
  == 敏捷开发的原则
    + Our highest priority is to satisfy the customer through early and continuous delivery of valuable software.
    + Welcome changing requirements, even late in development. Agile processes harness change for the customer's competitive advantage. 
    + Deliver working software frequently, from a couple of weeks to a couple of months, with a preference to the shorter timescale. 
    + Business people and developers must work together daily throughout the project.  
    + Build projects around motivated individuals. Give them the environment and support they need, and trust them to get the job done. 
    + The most efficient and effective method of conveying information to and within a development team is face–to–face conversation.
    + Working software is the primary measure of progress. 
    + Agile processes promote sustainable (可持续的) development. The sponsors, developers, and users should be able to maintain a constant pace indefinitely (无限期地).  
    + Continuous attention to technical excellence and good design enhances agility.  
    + Simplicity – the art of maximizing the amount of work not done – is essential.  
    + The best architectures, requirements, and designs emerge from self–organizing teams. 
    + At regular intervals, the team reflects on how to become more effective, then tunes and adjusts its behavior accordingly.
  == human factor 
    - the process molds to the needs of the people and team, not the other way around
    - key traits must exist among the people on an agile team and the team itself:
      + Competence.
      + Common focus.
      + Collaboration.
      + Decision-making ability.
      + Fuzzy problem-solving ability.
      + Mutual trust and respect.
      + Self-organization.
  == Extreme Programming (XP)
    - The most widely used agile process, originally proposed by Kent Beck
    - XP Planning
      + Begins with the creation of “user stories”
      + Agile team assesses each story and assigns a cost
      + Stories are grouped to for a deliverable increment
      + A commitment （许诺） is made on delivery date
      + After the first increment “project velocity” is used to help define subsequent delivery dates for other increments
    - XP Design
      + Follows the KIS principle
      + Encourage the use of CRC cards (see Chapter 8)
      + For difficult design problems, suggests the creation of “spike solutions”—a design prototype
      + Encourages “refactoring”—an iterative refinement of the internal program design
    - XP Coding
      + Recommends the construction of a unit test for a store before coding commences
      + Encourages “pair programming”
    - XP Testing
      + All unit tests are executed daily
      + “Acceptance tests” are defined by the customer and executed to assess customer visible functionality
  == Adaptive Software Development (ASD)
  == Dynamic Systems Development Method (DSDM)
    - Promoted by the DSDM Consortium (www.dsdm.org)
    - DSDM—distinguishing features
      - Similar in most respects to XP
      - Nine guiding principles
        + Active user involvement is imperative （ 必要的）. 
        + DSDM teams must be empowered（授权） to make decisions.
        + The focus is on frequent delivery of products. 
        + Fitness for business purpose is the essential criterion for acceptance of deliverables.
        + Iterative and incremental development is necessary to converge（聚集） on an accurate business solution.
        + All changes during development are reversible（可逆的）.
        + Requirements are baselined at a high level
        + Testing is integrated throughout the life-cycle.

  == Industrial XP (IXP)
  == Scrum
    - Originally proposed by Schwaber and Beedle
    - Scrum—distinguishing features
      + Development work is partitioned into “packets”
      + Testing and documentation are on-going （不间断地）as the product is constructed
      + Work occurs in “sprints”（冲刺） and is derived from a “backlog” （待定项）of existing requirements
      + Meetings are very short and sometimes conducted without chairs
      + “demos” are delivered to the customer with the time-box（时间段） allocated

  == Agile Unified Process（AUP） 
    - Each AUP iteration addresses these activities:
      + Modeling
      + Implementation
      + Testing
      + Deployment
      + Configuration and project management
      + Environment management

= Human Aspects of Software Engineering
  ==  Characteristics Of A Software Engineer
    + Sense of individual responsibility
    + Acutely aware of the needs of team members and stakeholders 
    + Brutally honest about design flaws and offers constructive criticism
    + Resilient（有弹性的、抗压的） under pressure 
    + Heightened sense of fairness
    + Attention to detail 
    + Pragmatic
    
  == The Psychology Of Software Engineering
    + Behavioral Model for Software Engineering
    
  == The Software Team
    + Sense of purpose
    + Sense of involvement
    + Sense of trust
    + Sense of improvement
    + Diversity of team member skill sets

  == Agile Teams  
    === Generic Agile Teams
      - Stress individual competency coupled with group collaboration as critical success factors
      - People trump process and politics can trump people
      - Agile teams as self-organizing and have many structures
        - An adaptive team structure
        - Uses elements of Constantine’s random, open, and synchronous structures
        - Significant autonomy
      - Planning is kept to a minimum  and  constrained only by business requirements and organizational standards
      - (Ex. Daily meeting for Scrum)

    === XP Team Values
      - Communication – close informal (verbal,口头的) communication among team members and stakeholders and establishing meaning for metaphors（象征，隐喻） as part of continuous feedback；
      - Simplicity – design for immediate needs nor future needs
      - Feedback – derives from the implemented software, the customer, and other team members
      - Courage – the discipline to resist pressure to design for unspecified future requirements
      - Respect – among team members and stakeholders

= Principles that Guide Practice
    - Principles that Guide Process (8);
    - Principles that Guide Practice(8);
    - Communication Principles(10); 
    - Planning Principles(10);

    - Modeling Principles (10);
      + Agile Modeling Principles(10);
      + Requirements Modeling Principles(5);
      + Design Modeling Principles(10); 
      + Living Modeling Principles(8); 

    - Construction Principles: 
      + Coding Principles(9);
      + Preparation Principles(5);
      + Validation Principles(3);
      + Testing Principles(9);

    - Deployment Principles(5);
    - Work Practices (10)
    - Agile Modeling Principles 

= Understanding Requirements
  == Requirements Engineering
    - Inception—ask a set of questions that establish …
      + basic understanding of the problem
      + the people who want a solution
      + the nature of the solution that is desired, and 
      + the effectiveness of preliminary communication and collaboration between the customer and the developer

    - Elicitation （引出）—elicit requirements from all stakeholders

    - Elaboration—create an analysis model that identifies data, function and behavioral requirements

    - Negotiation—agree on a deliverable system that is realistic for developers and customers

  == Inception
    - Identify stakeholders
      - “who else do you think I should talk to?”

    - Recognize multiple points of view

    - Work toward collaboration

    - The first set of context-free questions
      + Who is behind the request for this work?
      + Who will use the solution?
      + What will be the economic benefit of a successful solution
      + Is there another source for the solution that you need?


  == Quality Function Deployment（QFD）
    - Function deployment determines the “value” (as perceived by the customer) of each function required of the system

    - Information deployment identifies data objects and events

    - Task deployment examines the behavior of the system

    - Value analysis determines the relative priority of requirements

    - It identifies three types of requirements
      + Normal requirements
      + Expected requirements
      + Exciting requirements

  == Non-Functional Requirements
    - Non-Functional Requirments  (NFR) – quality attribute, performance attribute, security attribute, or general system constraint. A two phase process is used to determine which NFR’s are compatible: 

      + The first phase is to create a matrix using each NFR as a column heading and the system SE guidelines (准则) a row labels

      + The second phase is for the team to prioritize each NFR using a set of decision rules to decide which to implement by classifying each NFR and guideline pair as complementary (补充的), overlapping, conflicting, or independent

  == Elicitation Work Products
    - a statement of need and feasibility.
    - a bounded statement of scope for the system or product
    - a list of customers, users, and other stakeholders who participated in requirements elicitation 
    - a description of the system’s technical environment.
    - a list of requirements (preferably organized by function) and the domain constraints that apply to each
    - a set of usage scenarios that provide insight into the use of the system or product under different operating conditions.
    - any prototypes developed to better define requirements

  == Use-cases
    - A collection of user scenarios that describe the thread of usage of a system

    - Each scenario is described from the point-of-view of an “actor”—a person or device that interacts with the software in some way

    - Each scenario answers the following questions:
      + Who is the primary actor, the secondary actor (s)?
      + What are the actor’s goals?
      + What preconditions should exist before the story begins?
      + What main tasks or functions are performed by the actor?
      + What extensions might be considered as the story is described?
      + What variations in the actor’s interaction are possible?
      + What system information will the actor acquire, produce, or change?
      + Will the actor have to inform the system about changes in the external environment?
      + What information does the actor desire from the system?
      + Does the actor wish to be informed about unexpected changes?

    === Use-Case Diagram
    === Building the Analysis Model
      - Elements of the analysis model
        - Scenario-based elements
          - Use-case and user-case diagram
          - Sequence of activities within certain context
        - Class-based elements
          - Class diagram
        - Behavioral elements
          - State diagram
        - Flow-oriented elements
          - Data flow diagram
    === Analysis Patterns
      - Pattern name:  A descriptor that captures the essence of the pattern. 
      - Intent: Describes what the pattern accomplishes or represents 
      - Motivation:  A scenario that illustrates how the pattern can be used to address the problem.
      - Forces and context:  A description of external issues (forces) that can affect how the pattern is used and also the external issues that will be resolved when - the pattern is applied. 
      - Solution:  A description of how the pattern is applied to solve the problem with an emphasis on structural and behavioral issues.
      - Consequences:  Addresses what happens when the pattern is applied and what trade-offs exist during its application.
      - Design:  Discusses how the analysis pattern can be achieved through the use of known design patterns.
      - Known uses:  Examples of uses within actual systems.
      - Related patterns:  One or more analysis patterns that are related to the named pattern because (1) it is commonly used with the named pattern; (2) it is structurally similar to the named pattern; (3) it is a variation of the named pattern.

  == Negotiating Requirements
    - Identify the key stakeholders
      - These are the people who will be involved in the negotiation
    - Determine each of the stakeholders “win conditions”
      - Win conditions are not always obvious
    - Negotiate
      - Work toward a set of requirements that lead to “win-win”

  == Requirements Monitoring
    - Especially needs in incremental development
      + Distributed debugging – uncovers errors and determines their cause
      + Run-time verification (证实) – determines whether software matches its specification
      + Run-time validation(确认) – assesses whether evolving software meets user goals
      + Business activity monitoring – evaluates whether a system satisfies business goals
      + Evolution and co-design – provides information to stakeholders as the system evolves

  == Validating Requirements
    - Is each requirement consistent with the overall objective for the system/product?

    - Have all requirements been specified at the proper level of abstraction? That is, do some requirements provide a level of technical detail that is inappropriate at this stage?

    - Is the requirement really necessary or does it represent an add-on (附加的)feature that may not be essential to the objective of the system?

    - Is each requirement bounded and unambiguous?

    - Does each requirement have attribution? That is, is a source (generally, a specific individual) noted for each requirement? 

    - Do any requirements conflict with other requirements?

    - Is each requirement achievable in the technical environment that will house the system or product?

    - Is each requirement testable, once implemented?

    - Does the requirements model properly reflect the information, function and behavior of the system to be built.

    - Has the requirements model been “partitioned” in a way that exposes progressively more detailed information about the system.

    - Have requirements patterns been used to simplify the requirements model. Have all patterns been properly validated? Are all patterns consistent with customer requirements?	



= Requirements Modeling：Scenario-Based Methods 
  == Requirements Analysis
    === 目标 objectives
      + Describe what the customer requires
      + Establish a basis for the creation of a software design
      + Define a set of requirements that can be validated
      + Requirements analysis allows the software engineer (called an analyst or modeler in this role) to:
      + elaborate on basic requirements established during earlier requirement engineering tasks
      + build models that depict user scenarios, functional activities, problem classes and their relationships, system and class behavior, the flow of data as it is transformed, constraints that software must meet. 
    === Rules of Thumb
      - The model should focus on requirements that are visible within the problem or business domain. The level of abstraction should be relatively high. 
      - Each element of the analysis model should add to an overall understanding of software requirements and provide insight into the information domain, function and behavior of the system.
      - Delay consideration of infrastructure and other non-functional models until design. 
      - Minimize coupling throughout the system. 
      - Be certain that the analysis model provides value to all stakeholders. 
      - Keep the model as simple as it can be. 

  == Domain Analysis
    === 目标 objectives
      - Software domain analysis is the identification, analysis, and specification of common requirements from a specific application domain, typically for reuse on multiple projects within that application domain . . . 
      #figure(
        caption: "软件域分析",
        image("img/11.png")
      )

  == Scenario-Based Modeling
    - Use-cases are simply an aid to defining what exists outside the system (actors) and what should be performed by the system
      + What should we write about?
      + How much should we write about it?
      + How detailed should we make our description? 
      + How should we organize the description? 
    === Use-Case 
      + a scenario that describes a “thread of usage” for a system
      + actors represent roles people or devices play as the system functions
      + users can play a number of different roles for a given scenario
    === 开发use-case
      + What are the main tasks or functions that are performed by the actor?
      + What system information will the actor acquire, produce or change?
      + Will the actor have to inform the system about changes in the external environment?
      + What information does the actor desire from the system?
      + Does the actor wish to be informed about unexpected changes?
        #figure(
          caption: "Use-Case Diagram",
          image("img/UseCase.png")
        )
    === Reviewing Use-Cases
      - Use-cases are written first in narrative form and mapped to a template if formality is needed
      - Each primary scenario should be reviewed and refined to see if alternative interactions are possible
        - Can the actor take some other action at this point?
        - Is it possible that the actor will encounter an error condition at some point? If so, what?
        - Is it possible that the actor will encounter some other behavior at some point? If so, what?
    === Activity and Swim Lane Diagrams(活动图和泳道图)
      - Activity diagram supplements the use-case by providing a diagrammatic representation of procedural flow
        #figure(
          caption: "Activity Diagram",
          image("img/activity.png")
        )
      - Swim lane diagram allows the modeler to represent the flow of activities described by the use-case and at the same time indicate which actor (if there are multiple actors involved in a specific use-case) or analysis class has responsibility for the action described by an activity rectangle
        #figure(
          caption: "Swim Lane Diagram",
          image("img/swimlane.png")
        )

= Requirements Modeling：Class-Based Methods 
  == 面向对象
    === CRC(Class-Responsibility-Collaboration)
      + 组成

= Requirements Modeling：Behavioral ,Patterns and Web apps 
  == 


= Quality guidelines 
  == 特点
    + 清晰的architecture
    + 模块化设计
  == fundamental concepts 
    + 
  == design class Characteristics
    + complete 
    + primitiveness 

  == data modeling

= Quality view 
  == 制造商的角度


*四个层次*
- component 
- interface 
- architecture 
- data 


  === architecture
    - FMR 
    - data flow architecture
    - call and return architecture
    - layered architecture
    - data- centered architecture

    - 画图:
      + archetypes 
      + component structure


= Ch.14 COmponent-level deisign
  == 

= Ch.22 测试 
  == 量化方式 
    - 用于测试结果的度量标准

= 测试传统软件 
  == 穷举测试和选择性测试 
    ===
= Ch.31  Project Management Concepts
  == 4P 
    + People — the most important element of a successful project
    + Product — the software to be built
    + Process — the set of framework activities and software engineering tasks to get the job done
    + Project — all work required to make the product a reality

