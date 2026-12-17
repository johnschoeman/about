// Usage: typst compile resume/resume.typ public/resume.pdf
//        typst compile --input data=variants/foo.toml resume/resume.typ out.pdf
// Renders entries with `generic = true`. Variant files share master.toml's schema.

#let data = toml(sys.inputs.at("data", default: "master.toml"))

#set document(title: data.name + " - Resume", author: data.name)
#set page(paper: "us-letter", margin: (x: 0.7in, y: 0.6in))
#set text(font: ("Liberation Sans", "DejaVu Sans"), size: 9.5pt)
#set par(justify: false, leading: 0.55em)
#set list(indent: 0.6em, body-indent: 0.5em, spacing: 0.45em)
#show link: set text(fill: rgb("#1d4ed8"))

#let section(title) = {
  v(0.8em)
  text(size: 10.5pt, weight: "bold", tracking: 0.05em, upper(title))
  v(-0.5em)
  line(length: 100%, stroke: 0.5pt + luma(150))
  v(-0.2em)
}

#let dates(s, e) = if e == "" or e == s { s } else { s + " – " + e }

#let role(r) = block(breakable: false, below: 0.9em)[
  #grid(
    columns: (1fr, auto),
    text(weight: "bold", r.title),
    text(fill: luma(90), dates(r.start, r.end) + if r.location != "" { " · " + r.location } else { "" }),
  )
  #v(-0.2em)
  #list(..r.bullets)
]

#let company(c) = {
  let roles = c.roles.filter(r => r.generic)
  if roles.len() > 0 {
    block(sticky: true, below: 0.5em)[
      #text(weight: "bold", size: 10.5pt, c.name)
      #if c.note != "" [ #text(fill: luma(90), style: "italic")[ — #c.note] ]
    ]
    for r in roles { role(r) }
  }
}

// Header
#align(center)[
  #text(size: 22pt, weight: "bold", data.name) \
  #text(size: 10.5pt, fill: luma(60), data.headline) \
  #v(0.2em)
  #data.location ·
  #link("mailto:" + data.links.email, data.links.email) ·
  #link(data.links.site, "johnschoeman.com") ·
  #link(data.links.github, "github.com/johnschoeman") ·
  #link(data.links.linkedin, "linkedin.com/in/john-schoeman-36894658")
]

#section("Summary")
#data.summary

#section("Skills")
#for s in data.skills [
  *#s.group:* #s.items.join(" • ") \
]

#section("Experience")
#for c in data.companies { company(c) }

#section("Education")
#for e in data.education.filter(e => e.generic) [
  #grid(
    columns: (1fr, auto),
    [*#e.school* — #e.detail],
    text(fill: luma(90), e.year),
  )
]
