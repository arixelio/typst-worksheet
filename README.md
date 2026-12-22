# Typst Worksheet

Edit `questions.typ` to write questions and answers for both editions. Use `= Section title` for each section and `+ Question` for each question. Question numbers continue across sections. Indent separate paragraphs of options or solutions by two spaces to keep them in the same list item. Use native Typst syntax for equations, images, and tables.

## Use from another project

On Linux, run these commands once from the repository root. If `typst info` reports a different package path, use that path instead.

```sh
mkdir -p ~/.local/share/typst/packages/local/worksheet
ln -s "$PWD" ~/.local/share/typst/packages/local/worksheet/0.1.0
```

The link points to this checkout. Changes to `template.typ` affect all projects using this version on recompilation.

## Preview and compile

Use a single `questions.typ` file in any project after registering the package. For example, to override the default title, use the following code.

```typst
#import "@local/worksheet:0.1.0": *
#show: editions.with(title: "数学练习题")

= 填空题
+ $1 + 1 =$ #blank[2]
```

Open `questions.typ` to preview the student edition. To generate both `dist/student.pdf` and `dist/teacher.pdf` in one run, enable Typst 0.15's experimental bundle export.

```sh
typst compile --features bundle --format bundle questions.typ dist
```

The student edition leaves space for answers. The teacher edition uses a muted dark blue for answers and solutions, and outlines each correct multiple-choice option in the same color. Override the color with `answer-color` in `settings`. Share only `student.pdf` with students because the source files contain the answers.

## Worksheet functions

| Example | Behavior |
| --- | --- |
| `#note[作业]` | Displays the supplied content in square brackets at 0.85 times the surrounding text size, e.g. `[作业]`, in both editions. |
| `#topic("换元积分法", "定积分", points: 12)` | Add once per question. Only teachers see the topics and the final breakdown by topic, question number, points, average difficulty, and expected points. |
| `#difficulty(0.75)` | Place immediately after the list marker, as in `+ #difficulty(0.75)Question`, to show 简单, 中等, or 困难 to students and the numeric estimated score rate to teachers. Set `show-student-difficulty: false` in `settings` to hide labels only in the student edition. Values range from 0 to 1. Green means easy (0.80–1.00), yellow means moderate (0.60–0.79), and red means difficult (0.00–0.59). The sample rates are estimates. |
| `#blank[5]` | All blanks under the same heading use the widest answer or requested minimum width, whichever is greater. The default minimum is 2 cm. |
| `#choice[B]` | Places the answer letter in parentheses and boxes the matching option in the teacher edition. |
| `#choice[ACD]` | Places multiple answer letters in wider parentheses and boxes every matching option in the teacher edition. Write the letters together without separators. |
| `#options[One][Two][Three][Four]` | Aligns options across questions using fixed columns. If a labeled option exceeds its column or the row exceeds the available width, all options stack vertically. |
| `#judge(true)` | Shows a check mark for `true` or a cross for `false` in the teacher edition. |
| `#solution(height: 3cm)[Worked solution]` | Reserves writing space in the student edition (3 cm by default). Teacher solutions fit their content. |

## Settings

Pass a dictionary to `editions` or `worksheet` to customize the worksheet. All settings are optional and use the template defaults when omitted.

```typst
#let settings = (
  title: "数学练习题",
  description: "满分 100 分，建议用时 60 分钟。",
  show-student-info: true,
  answer-color: rgb("#315675"),
  blank-width: 3cm,
)

#show: editions.with(settings: settings)
```

### Document and page

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `title` | String or content | `"高等数学练习卷"` | Main worksheet title. An explicit `title:` argument to `editions` or `worksheet` takes precedence. |
| `description` | String or content | `none` | Introduction centered below the title in 10.5 pt dark gray text. Use `none` or `""` to hide it without reserving space. |
| `show-student-info` | Boolean | `false` | Show the class, name, and date fields in both editions. |
| `show-student-difficulty` | Boolean | `true` | Show difficulty badges in the student edition. Teachers always see the numeric score rate. |
| `paper` | String | `"a4"` | Typst paper size, such as `"a4"` or `"a5"`. |
| `margin` | Length or dictionary | `12.7mm` | Page margins. Use a single length for all sides or a dictionary such as `(x: 15mm, y: 20mm)`. |

### Typography and spacing

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `fonts` | Font name or array of names | `("Libertinus Serif", "Noto Serif CJK SC")` | Body font and fallback fonts, in priority order. |
| `body-size` | Length | `12pt` | Base text size for questions and answers. |
| `title-size` | Length | `20pt` | Main worksheet title size. |
| `heading-font` | Font name | `"Noto Sans CJK SC"` | Font for first-level section headings and continuation headers. |
| `heading-weight` | Integer or string | `400` | First-level section heading weight, such as `400` for regular or `700` for bold. |
| `heading-size` | Length | `14pt` | First-level section heading size. |
| `heading-below` | Length | `1.2em` | Vertical space below first-level section headings. |
| `option-column-width` | Length | `35mm` | Width of each option column when options fit on one row. |
| `option-gap` | Length | `5mm` | Horizontal gap between adjacent option columns. Together with the default column width, this places adjacent option labels 40 mm apart. |

### Answers and writing space

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `answer-color` | Color | `rgb("#315675")` | Teacher-edition answer and solution text, correct-option outlines, and teacher-edition title suffix. The sample `questions.typ` overrides this with `red`. |
| `blank-width` | Length | `2cm` | Default minimum width for fill-in-the-blank answers. Blanks in the same section expand to fit the widest answer or requested minimum width. |
| `solution-height` | Length | `3cm` | Default writing-space height for each solution in the student edition. Teacher solutions fit their content. |

Use `#blank(width: 4cm)[5]` to request at least 4 cm for the entire blank group. A solution's `height` overrides the student writing space for that question only.

The sample uses Noto Serif CJK SC for Chinese text and was tested with Typst 0.15.1.

## Section scores

Use plain headings such as `= 解答题`. Give each question exactly one score using `#topic(("换元积分法",), points: 12)` or, for a question without topics, `#score(12)`. Both editions calculate section totals from these entries. Equal scores appear once in the heading. Mixed scores appear beside each question, with only the total in the heading. Parenthesized instructions such as `= 选择题（每题只有一个正确选项）` are preserved. The introductory description is free text.

## Topic scoring

The table lists topics by descending expected points, with missing estimates last. Ties follow the order in which topics first appear.

Pass topic names as separate strings or as a list, e.g. `#topic(("换元积分法", "定积分"), points: 12)`. Each distinct topic receives an equal share of the question's points (6 each here). Use the same name across questions to group their numbers and scores. Set `points` for every question to match the exam. It defaults to 1. The total includes only tagged questions.

The average difficulty column shows the arithmetic mean of the difficulty rates for each topic, rounded to two decimals. Each rated question counts once regardless of points. Unrated questions are skipped, and a dash indicates no available rating.

Expected points sum each question’s allocated points multiplied by its difficulty rate. The total counts each tagged question once. If any contributing question lacks a rate, the affected topic and total show a dash. Values are rounded only for display.
