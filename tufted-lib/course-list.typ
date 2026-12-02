// Shared by the homepage and the Notes index, which sit at different URL depths.
#import "blog-entry.typ": blog-entry

#let course-list(prefix: "") = {
  let courses = (
    ("Compiler_Principles", "2024 ZJU 编译原理课程笔记", "2024"),
    ("Operating_Systems", "操作系统原理与实践笔记", ""),
    ("Assembly_IO", "汇编与接口", ""),
    ("Software_Engineering", "软件工程笔记", ""),
    ("Data_Mining", "数据挖掘导论", ""),
    ("Numerical_Analysis", "数值分析", ""),
    ("Machine_Learning", "李宏毅机器学习笔记", ""),
  )
  for (slug, title, date) in courses {
    blog-entry(path: prefix + slug + "/", title: title, date: date)
  }
}
