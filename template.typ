#import "config.typ": settings

#let teacher-mode = state("worksheet.teacher", false)
#let question-number = counter("worksheet.question")

#let worksheet(body, teacher: false, title: settings.title) = {
  teacher-mode.update(teacher)
  set page(paper: settings.paper, margin: settings.margin, numbering: "1 / 1")
  set text(lang: "zh", font: settings.fonts, size: settings.body-size)
  set heading(numbering: "一、")
  show heading.where(level: 1): set text(
    font: settings.heading-font,
    weight: settings.heading-weight,
    size: settings.heading-size,
  )
  show heading.where(level: 1): set block(below: settings.heading-below)
  set par(leading: 0.8em)
  // Native lists restart at 1, so use a shared counter across sections.
  set enum(spacing: 1em, numbering: _ => context {
    let previous = question-number.get().first()
    question-number.step()
    numbering("1.", previous + 1)
  })

  align(center, text(size: settings.title-size, weight: "bold")[
    #title#if teacher { text(size: settings.body-size, fill: settings.answer-color)[（教师版）] }
  ])
  if settings.show-student-info {
    v(4mm)
    let field = box(width: 30mm, stroke: (bottom: 0.6pt))[#h(1pt)]
    [班级：#field #h(1fr) 姓名：#field #h(1fr) 日期：#field]
  }
  body
}

#let editions(body, title: settings.title) = context {
  if target() == "bundle" {
    for edition in ("student", "teacher") {
      document(edition + ".pdf", {
        // Bundle documents share counters.
        counter(heading).update(0)
        question-number.update(0)
        worksheet(body, title: title, teacher: edition == "teacher")
      })
    }
  } else {
    worksheet(body, title: title)
  }
}

#let answer(body) = context {
  let result = text(fill: settings.answer-color, body)
  if teacher-mode.get() { result } else { hide(result) }
}

#let blank(body, width: settings.blank-width) = context {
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
  let width = settings.option-column-width.to-absolute()
  let gap = settings.option-gap.to-absolute()
  let row-width = items.len() * width + (items.len() - 1) * gap
  if row-width <= size.width and items.all(item => measure(item).width <= width) {
    grid(columns: (width,) * items.len(), column-gutter: gap, ..items)
  } else {
    grid(columns: (1fr,), row-gutter: 0.6em, ..items)
  }
})

#let solution(body, height: settings.solution-height) = block(width: 100%, height: height, answer(body))
