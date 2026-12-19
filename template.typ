#let current-settings = state("worksheet.settings", (:))


#let teacher-mode = state("worksheet.teacher", false)
#let question-number = counter("worksheet.question")

#let worksheet(body, teacher: false, settings: (:), title: auto) = {
  current-settings.update(settings)
  teacher-mode.update(teacher)
  let title = if title == auto { settings.at("title", default: "高等数学练习卷") } else { title }
  set page(paper: settings.at("paper", default: "a4"), margin: settings.at("margin", default: 12.7mm), numbering: "1 / 1")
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
    numbering("1.", previous + 1)
  })

  align(center, text(size: settings.at("title-size", default: 20pt), weight: "bold")[
    #title#if teacher { text(size: settings.at("body-size", default: 12pt), fill: settings.at("answer-color", default: red))[（教师版）] }
  ])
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

#let answer(body) = context {
  let result = text(fill: current-settings.get().at("answer-color", default: red), body)
  if teacher-mode.get() { result } else { hide(result) }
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

#let choice(body) = [（#box(width: 2em, align(center, answer(body)))）]
#let judge(correct) = choice(if correct { $checkmark$ } else { $times$ })

#let options(..args) = layout(size => {
  let items = args.pos().enumerate().map(((i, item)) => [
    #numbering("A.", i + 1) #item
  ])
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
  let height = if height == auto { current-settings.get().at("solution-height", default: 3cm) } else { height }
  block(width: 100%, height: height, answer(body))
}
