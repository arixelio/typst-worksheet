#let current-settings = state("worksheet.settings", (:))
#let default-answer-color = rgb("#315675")


#let teacher-mode = state("worksheet.teacher", false)
#let question-number = counter("worksheet.question")
#let topics = state("worksheet.topics", ())
#let rates = state("worksheet.rates", (:))

#let format-hundredths(n) = str(calc.quo(n, 100)) + "." + str(100 + calc.rem(n, 100)).slice(1)

#let section-scores(location) = {
  let headings = selector(heading.where(level: 1))
  let next = query(headings.after(location, inclusive: false)).first(default: none)
  let marks = selector(<worksheet-score>).after(location)
  if next != none { marks = marks.before(next.location()) }
  query(marks).map(it => it.value)
}

#let points(value) = [
  #assert(value > 0, message: "Question points must be positive.")
  #metadata(value) <worksheet-score>
  #context {
    let section = query(selector(heading.where(level: 1)).before(here())).last(default: none)
    if section == none or section-scores(section.location()).any(score => score != value) {
      [（#value 分）]
    }
  }
]

#let section(title, body) = [
  #heading(level: 1, title)
  #body
]

#let question(body, breakable: false) = {
  block(breakable: breakable, above: 1em, below: 1em)[
    #enum([
      #metadata(none) <worksheet-question-start>
      #body
      #context {
        let start = query(selector(<worksheet-question-start>).before(here())).last()
        let scores = query(selector(<worksheet-score>).after(start.location()).before(here()))
        assert(scores.len() <= 1 and (query(<worksheet-score>).len() == 0 or scores.len() == 1), message: "Use points(value) exactly once in every question, or omit it from all questions.")
      }
      #metadata(none) <worksheet-question-end>
    ])
  ]
}

#let topic(..items) = context {
  let start = query(selector(<worksheet-question-start>).before(here())).last(default: none)
  assert(start != none, message: "Place topic inside a question block.")
  let end = query(selector(<worksheet-question-end>).after(here())).first()
  let scores = query(selector(<worksheet-score>).after(start.location()).before(end.location()))
  assert(scores.len() <= 1 and (query(<worksheet-score>).len() == 0 or scores.len() == 1), message: "Use points(value) exactly once in every question, or omit it from all questions.")
  let points = scores.first(default: none)
  points = if points == none { none } else { points.value }
  if teacher-mode.get() {
    let names = items.pos().flatten().map(name => {
      if type(name) == content and name.func() == text { name.text.trim() } else { name.trim() }
    }).dedup()
    assert(names.len() > 0 and not names.contains(""), message: "Provide positive points and at least one topic.")
    let number = question-number.get().first()
    if points != none { topics.update(rows => rows + ((number, names, points),)) }
    text(size: 9pt, fill: rgb("#426078"))[\[#names.join("、")\]]
    h(3pt)
  }
}

#let topic-table() = context {
  let rows = topics.get()
  if rows.len() > 0 {
    let groups = (:)
    let total = 0
    let by-question = rates.get()
    let expected = 0
    let expected-label(value) = if value == none { "—" } else {
      format-hundredths(calc.round(value * 100))
    }
    for (number, names, points) in rows {
      total += points
      let rate = by-question.at(str(number), default: none)
      let earned = if rate != none { points * rate }
      expected = if expected != none and earned != none { expected + earned }
      for name in names {
        let group = groups.at(name, default: (numbers: (), score: 0, expected: 0))
        group.numbers.push(str(number))
        group.score += points / names.len()
        group.expected = if group.expected != none and earned != none {
          group.expected + earned / names.len()
        }
        groups.insert(name, group)
      }
    }
    let fmt(value) = str(calc.round(value, digits: 2))
    let mean-rate(numbers) = {
      let values = numbers.dedup().filter(key => key in by-question).map(key => by-question.at(key))
      if values.len() == 0 { return "—" }
      format-hundredths(calc.round(values.sum() * 100 / values.len()))
    }
    let summary = groups.pairs().sorted(key: row => {
      let value = row.last().expected
      if value == none { calc.inf } else { -value }
    })
    let cells = summary.map(((name, group)) => (
      name, group.numbers.join("、"), fmt(group.score),
      mean-rate(group.numbers), expected-label(group.expected),
    )).flatten()
    block(above: 12pt, below: 5pt, sticky: true)[
      *知识点分值分布* #h(1fr) #text(size: 9pt, fill: gray)[多知识点题按知识点均分]
    ]
    set text(size: 10pt)
    table(
      columns: (1fr, 20%, 12%, 18%, 16%),
      align: (left, left, right, right, right),
      inset: (x: 7pt, y: 3pt),
      stroke: (y: 0.4pt + rgb("#cfdae1")),
      fill: (_, y) => if y == 0 or y == groups.len() + 1 { rgb("#dfeaf1") } else if calc.even(y) { rgb("#f5f8fa") },
      table.header([*知识点*], [*题号*], [*分值*], [*平均难度系数*], [*期望得分*]),
      ..cells,
      [*合计*], [#rows.len() 题], fmt(total), [—], expected-label(expected),
    )
  }
}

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

#let render-worksheet(body, teacher: false, settings: (:), title: auto) = {
  current-settings.update(settings)
  teacher-mode.update(teacher)
  if teacher {
    topics.update(())
    rates.update((:))
  }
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
  show heading.where(level: 1): it => {
    let section = counter(heading).get().first()
    let values = section-scores(it.location())
    if values.len() == 0 or it.numbering == none {
      it
    } else {
      let title = it.body
      let note = ""
      if title.func() == text and title.text.ends-with("）") and title.text.contains("（") {
        let parts = title.text.split("（")
        title = parts.first()
        note = "，" + parts.slice(1).join("（").replace(regex("）$"), "")
      }
      let each = if values.dedup().len() == 1 { [每题 #values.first() 分，] }
      block(sticky: true)[#numbering(it.numbering, section)#title（#(each)共 #values.sum() 分#note）]
    }
  }
  set par(leading: 0.8em)
  // Native lists restart at 1, so use a shared counter across sections.
  set enum(spacing: 1em, body-indent: 0.2em, number-align: left + top, numbering: _ => context {
    let previous = question-number.get().first()
    question-number.step()
    metadata("worksheet.question")
    numbering("1.", previous + 1)
  })

  // Lay out each question independently so the gap follows its actual number width.
  show enum: it => {
    if it.children.len() <= 1 { return it }
    let fields = it.fields()
    let children = fields.remove("children")
    for (index, child) in children.enumerate() {
      enum(..fields, child)
      if index + 1 < children.len() and it.spacing != auto {
        v(it.spacing, weak: true)
      }
    }
  }

  align(center, text(size: settings.at("title-size", default: 20pt), weight: "bold")[
    #title#if teacher { text(size: settings.at("body-size", default: 12pt), fill: settings.at("answer-color", default: default-answer-color))[（教师版）] }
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
  if teacher { topic-table() }
}

#let worksheet(body, teacher: false, settings: (:), title: auto) = context {
  if target() == "bundle" {
    for edition in ("student", "teacher") {
      document(edition + ".pdf", {
        // Bundle documents share counters.
        counter(heading).update(0)
        question-number.update(0)
        render-worksheet(body, settings: settings, title: title, teacher: edition == "teacher")
      })
    }
  } else {
    render-worksheet(body, settings: settings, title: title, teacher: teacher)
  }
}

#let note(body) = context {
  if teacher-mode.get() {
    let label = if type(body) == content and body.func() == text { body.text.trim() } else { body }
    let (ink, background) = if label == "试卷" {
      (rgb("#6941a5"), rgb("#eee5fa"))
    } else {
      (rgb("#315675"), rgb("#dfeaf1"))
    }
    box(
      fill: background, radius: 3pt,
      height: 16pt,
      inset: (x: 4pt, y: 0pt),
      align(horizon, text(size: 9pt, weight: "bold", top-edge: "cap-height", bottom-edge: "baseline", fill: ink, label)),
    )
    h(3pt)
  }
}

#let difficulty(rate) = context {
  assert(rate >= 0 and rate <= 1, message: "Expected a score rate between 0 and 1.")
  if teacher-mode.get() {
    let n = calc.round(rate * 100)
    let (ink, background) = if n >= 80 {
      (rgb("#146443"), rgb("#d9f5e5"))
    } else if n >= 60 {
      (rgb("#795000"), rgb("#ffefb0"))
    } else {
      (rgb("#a32936"), rgb("#ffe0e2"))
    }
    let label = format-hundredths(n)
    let key = str(question-number.get().first())
    rates.update(previous => previous + ((key): rate))
    box(
      fill: background, radius: 3pt,
      height: 16pt,
      inset: (x: 4pt, y: 0pt),
      align(horizon, text(size: 9pt, weight: "bold", top-edge: "cap-height", bottom-edge: "baseline", fill: ink, label)),
    )
    h(3pt)
  }
}

#let answer(body) = context {
  if teacher-mode.get() {
    text(fill: current-settings.get().at("answer-color", default: default-answer-color), body)
  } else {
    hide(body)
  }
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
#let choice(body) = context {
  let letters = if type(body) == content and body.func() == text and body.text.match(regex("^[A-Z]+$")) != none {
    body.text.clusters()
  } else { () }
  selected-option.update((question-number.get(), letters))
  let width = if letters.len() > 1 { 4em } else { 2em }
  [（#box(width: calc.max(width.to-absolute(), measure(body).width), align(center, answer(body)))）]
}
#let judge(correct) = choice(if correct { $checkmark$ } else { $times$ })

#let options(..args) = layout(size => {
  let selected = selected-option.get()
  let items = args.pos().enumerate().map(((i, item)) => {
    let letter = numbering("A", i + 1)
    let option = [#letter. #item]
    if teacher-mode.get() and selected != none and selected.first() == question-number.get() and letter in selected.last() {
      let color = current-settings.get().at("answer-color", default: default-answer-color)
      box(stroke: 0.7pt + color, outset: (x: 3pt, y: 2pt), text(fill: color, option))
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
    block(width: 100%, {
      set text(fill: current-settings.get().at("answer-color", default: default-answer-color))
      body
    })
  } else {
    let space = if height == auto { current-settings.get().at("solution-height", default: 3cm) } else { height }
    block(width: 100%, height: space)[]
  }
}
