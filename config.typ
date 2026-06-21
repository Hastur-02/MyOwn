#import "tufted-lib/tufted.typ" as tufted

/// 全局模板配置
#let template = tufted.tufted-web.with(
  header-links: (
    "/": "Home",
    "/Notes/": "Notes",
  ),

  website-title: "Hmmmm's Notes",
  author: "@Hmmmm",
  description: "课程笔记，使用 Typst 编写",
  website-url: "https://Hmmmm.github.io/",
  lang: "zh",
  feed-dir: ("/Notes/",),

  header-elements: (
    [你好 Ciallo～(∠・ω< )⌒☆],
  ),
  footer-elements: (
    "© 2026 Hmmmm",
    [Powered by #link("https://github.com/Yousa-Mirage/Tufted-Blog-Template")[Tufted-Blog-Template]],
  ),
)
