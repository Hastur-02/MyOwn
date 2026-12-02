// Resolve site-root links from the current page, including on GitHub project sites.
#let site-link(url) = if url.starts-with("/") and not url.starts-with("//") {
  sys.inputs.at("site-root", default: "/") + url.slice(1)
} else {
  url
}

#let template-links(content) = {
  // Open external links and non-web resources in a new tab
  show link: it => {
    if type(it.dest) == str {
      // 1. Determine whether it is an external link (starting with http)
      let is-external = it.dest.starts-with("http")

      // 2. Determine whether it is a "non-web page resource"
      let is-resource = it.dest.contains(".") and not it.dest.ends-with(".html")

      if is-external or is-resource {
        html.a(
          href: it.dest,
          target: "_blank",
          rel: ("noopener", "noreferrer"),
          it.body,
        )
      } else {
        it // Internal page link (.html) or anchor link (#top), keep as is
      }
    } else {
      it // Internal reference object, keep as is
    }
  }

  content
}
