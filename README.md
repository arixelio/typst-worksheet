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

The student edition leaves space for answers. The teacher edition uses the body text color for answers and draws a thin black box around each correct multiple-choice option. Share only `student.pdf` with students because the source files contain the answers.

## Worksheet functions

| Example | Behavior |
| --- | --- |
| `#difficulty(0.75)` | Place immediately after the list marker, as in `+ #difficulty(0.75)Question`, to show 简单, 中等, or 困难 to students and the numeric estimated score rate to teachers. Set `show-student-difficulty: false` in `settings` to hide labels only in the student edition. Values range from 0 to 1. Green means easy (0.80–1.00), yellow means moderate (0.60–0.79), and red means difficult (0.00–0.59). The sample rates are estimates. |
| `#blank[5]` | All blanks under the same heading use the widest answer or requested minimum width, whichever is greater. The default minimum is 2 cm. |
| `#choice[B]` | Places the answer letter in parentheses and boxes the matching option in the teacher edition. |
| `#options[One][Two][Three][Four]` | Aligns options across questions using fixed columns. If a labeled option exceeds its column or the row exceeds the available width, all options stack vertically. |
| `#judge(true)` | Shows a check mark for `true` or a cross for `false` in the teacher edition. |
| `#solution(height: 3cm)[Worked solution]` | Reserves writing space in the student edition (3 cm by default). Teacher solutions fit their content. |

## Customize the layout

Set `description` in the `settings` dictionary to a short introduction. Both editions center it below the title in 10.5 pt dark gray text. Omit the setting or use `""` to hide it without reserving space.

In `questions.typ`, `option-column-width` defaults to 35 mm and `option-gap` defaults to 5 mm. This places adjacent option labels 40 mm apart.

Both editions hide the student information row by default. Set `show-student-info: true` in `questions.typ` to show the class, name, and date fields together.

Pass a dictionary with `#show: editions.with(settings: settings)`. Edit the `settings` dictionary in `questions.typ` to set the title, paper size, margins, fonts, text sizes, answer color, and default student writing space. Use `#blank(width: 4cm)[5]` to request at least 4 cm for the entire group. A solution's `height` overrides the student writing space for that question only.

The sample uses Noto Serif CJK SC for Chinese text and was tested with Typst 0.15.1.
