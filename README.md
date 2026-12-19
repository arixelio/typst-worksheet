# Typst Worksheet

Edit `questions.typ` to write questions and answers for both editions. Use `= Section title` for each section and `+ Question` for each question. Question numbers continue across sections. Indent separate paragraphs of options or solutions by two spaces to keep them in the same list item. Use native Typst syntax for equations, images, and tables.

## Preview and compile

Open `student.typ` or `teacher.typ` to preview an edition. Run these commands from the project directory to generate both PDFs.

```sh
typst compile student.typ
typst compile teacher.typ
```

The student edition leaves space for answers. The teacher edition shows answers in red in the same space. Share only `student.pdf` with students because the source files contain the answers.

## Worksheet functions

| Example | Behavior |
| --- | --- |
| `#blank[5]` | All blanks under the same heading use the widest answer or requested minimum width, whichever is greater. The default minimum is 2 cm. |
| `#choice[B]` | Places the answer letter in parentheses. |
| `#options[One][Two][Three][Four]` | Aligns options across questions using fixed columns. If a labeled option exceeds its column or the row exceeds the available width, all options stack vertically. |
| `#judge(true)` | Shows a check mark for `true` or a cross for `false` in the teacher edition. |
| `#solution(height: 3cm)[Worked solution]` | Reserves 3 cm by default. Increase the height for longer solutions to prevent overlap. |

## Customize the layout

In `config.typ`, `option-column-width` defaults to 25 mm and `option-gap` defaults to 5 mm. This places adjacent option labels 30 mm apart.

Both editions hide the student information row by default. Set `show-student-info: true` in `config.typ` to show the class, name, and date fields together.

Edit the `settings` dictionary in `config.typ` to set the title, paper size, margins, fonts, text sizes, answer color, and default writing space for both editions. Use `#blank(width: 4cm)[5]` to request at least 4 cm for the entire group. A solution's `height` applies only to that solution.

The sample uses Noto Serif CJK SC for Chinese text and was tested with Typst 0.15.1.
