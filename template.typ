#let current-settings = state("worksheet.settings", (:))


#let teacher-mode = state("worksheet.teacher", false)
#let question-number = counter("worksheet.question")

#let continuation-header(settings) = context {
  let page-no = here().page()
  let sections = heading.where(level: 1)
  let markers = selector(sections).or(metadata.where(value: "worksheet.question"))
  let first = query(markers).find(it => it.location().page() == page-no)
  if page-no > 1 and first != none and first.func() != heading {
    let section = query(selector(sections).before(first.location())).last(default: none)
    if section != none {
      let title = section.body
      if title.func() == text {
        title = title.text.split(regex("[（(]")).first().trim()
      }
      set text(font: settings.at("heading-font", default: "Noto Sans CJK SC"), size: 9pt, fill: rgb("#666666"))
      block(width: 100%, inset: (bottom: 3pt), stroke: (bottom: 0.45pt + rgb("#bbbbbb")))[
        #if section.numbering != none {
          numbering(section.numbering, ..counter(heading).at(section.location()))
        }#title（续）
      ]
    }
  }
}

#let worksheet(body, teacher: false, settings: (:), title: auto) = {
  current-settings.update(settings)
  teacher-mode.update(teacher)
  let title = if title == auto { settings.at("title", default: "高等数学练习卷") } else { title }
  set page(
    paper: settings.at("paper", default: "a4"),
    margin: settings.at("margin", default: 12.7mm),
    numbering: "1 / 1",
    header: continuation-header(settings),
    header-ascent: 5pt,
  )
  set text(lang: "zh", font: settings.at("fonts", default: ("Libertinus Serif", "Noto Serif CJK SC")), size: settings.at("body-size", default: 12pt))
  set heading(numbering: "一、")
  show heading.where(level: 1): set text(
    font: settings.at("heading-font", default: "Noto Sans CJK SC"),
    weight: settings.at("heading-weight", default: 400),
    size: settings.at("heading-size", default: 14pt),
  )
  show heading.where(level: 1): set block(below: settings.at("heading-below", default: 1.2em))
  set par(leading: 0.8em)
  // Native lists restart at 1, so use a shared counter across sections.
  set enum(spacing: 1em, numbering: _ => context {
    let previous = question-number.get().first()
    question-number.step()
    metadata("worksheet.question")
    numbering("1.", previous + 1)
  })

  align(center, text(size: settings.at("title-size", default: 20pt), weight: "bold")[
    #title#if teacher { text(size: settings.at("body-size", default: 12pt), fill: settings.at("answer-color", default: red))[（教师版）] }
  ])
  let description = settings.at("description", default: none)
  if description != none and description != "" {
    block(width: 100%, above: 6pt, below: 8pt, sticky: true)[
      #align(center, text(size: 10.5pt, fill: rgb("#555555"), description))
    ]
  }
  if settings.at("show-student-info", default: false) {
    v(4mm)
    let field = box(width: 30mm, stroke: (bottom: 0.6pt))[#h(1pt)]
    [班级：#field #h(1fr) 姓名：#field #h(1fr) 日期：#field]
  }
  body
}

#let editions(body, settings: (:), title: auto) = context {
  if target() == "bundle" {
    for edition in ("student", "teacher") {
      document(edition + ".pdf", {
        // Bundle documents share counters.
        counter(heading).update(0)
        question-number.update(0)
        worksheet(body, settings: settings, title: title, teacher: edition == "teacher")
      })
    }
  } else {
    worksheet(body, settings: settings, title: title)
  }
}

#let difficulty(rate) = context {
  assert(rate >= 0 and rate <= 1, message: "Expected a score rate between 0 and 1.")
  if teacher-mode.get() or current-settings.get().at("show-student-difficulty", default: true) {
    let n = calc.round(rate * 100)
    let (level, ink, background) = if n >= 80 {
      ("简单", rgb("#146443"), rgb("#d9f5e5"))
    } else if n >= 60 {
      ("中等", rgb("#795000"), rgb("#ffefb0"))
    } else {
      ("困难", rgb("#a32936"), rgb("#ffe0e2"))
    }
    let label = if teacher-mode.get() {
      str(calc.quo(n, 100)) + "." + str(100 + calc.rem(n, 100)).slice(1)
    } else { level }
    box(
      fill: background, radius: 3pt,
      inset: (x: 4pt, y: 2pt),
      text(size: 9pt, weight: "bold", fill: ink, label),
    )
    h(5pt)
  }
}

#let answer(body) = context {
  if teacher-mode.get() { body } else { hide(body) }
}

#let blank(body, width: auto) = context {
  let width = if width == auto { current-settings.get().at("blank-width", default: 2cm) } else { width }
  // Each heading starts a new group, including unnumbered headings.
  let section = query(selector(heading).before(here())).len()
  let widest = state("worksheet.blank." + str(section), 0pt)
  let required = calc.max(width.to-absolute(), measure(body).width)
  widest.update(previous => calc.max(previous, required))
  box(
    width: calc.max(required, widest.final()),
    stroke: (bottom: 0.6pt), inset: (bottom: 2pt),
    align(center, answer(body)),
  )
}

#let selected-option = state("worksheet.selected-option", none)
#let choice(body) = {
  context {
    selected-option.update((question-number.get(), body))
  }
  [（#box(width: 2em, align(center, answer(body)))）]
}
#let judge(correct) = choice(if correct { $checkmark$ } else { $times$ })

#let options(..args) = layout(size => {
  let selected = selected-option.get()
  let items = args.pos().enumerate().map(((i, item)) => {
    let letter = numbering("A", i + 1)
    let option = [#letter. #item]
    if teacher-mode.get() and selected == (question-number.get(), [#letter]) {
      box(stroke: 0.7pt + black, outset: (x: 3pt, y: 2pt), option)
    } else {
      option
    }
  })
  let width = current-settings.get().at("option-column-width", default: 35mm).to-absolute()
  let gap = current-settings.get().at("option-gap", default: 5mm).to-absolute()
  let row-width = items.len() * width + (items.len() - 1) * gap
  if row-width <= size.width and items.all(item => measure(item).width <= width) {
    grid(columns: (width,) * items.len(), column-gutter: gap, ..items)
  } else {
    grid(columns: (1fr,), row-gutter: 0.6em, ..items)
  }
})

#let solution(body, height: auto) = context {
  if teacher-mode.get() {
    block(width: 100%, body)
  } else {
    let space = if height == auto { current-settings.get().at("solution-height", default: 3cm) } else { height }
    block(width: 100%, height: space)[]
  }
}
