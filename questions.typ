#import "template.typ": *

#let settings = (
  // All supported settings are listed below with their template defaults.
  // Document title; an explicit title argument overrides this setting.
  title: "高等数学练习卷",
  // Optional introduction below the title; none or "" hides it.
  description: none,
  // Show class, name, and date fields in both editions.
  show-student-info: false,

  // Page size and margins; margins also accept a dictionary such as (x: 15mm, y: 20mm).
  paper: "a4",
  margin: 12.7mm,

  // Body fonts in fallback order and base text size.
  fonts: ("Libertinus Serif", "Noto Serif CJK SC"),
  body-size: 12pt,
  // Main title size.
  title-size: 20pt,
  // Section heading font, weight, size, and spacing below the heading.
  // The heading font also applies to continuation headers.
  heading-font: "Noto Sans CJK SC",
  heading-weight: 400,
  heading-size: 14pt,
  heading-below: 1.2em,
  // Fixed option column width and gap; options stack when they do not fit.
  option-column-width: 35mm,
  option-gap: 5mm,

  // Teacher answer text, solutions, correct-option outlines, and title suffix.
  answer-color: rgb("#315675"),
  // Minimum blank width; blanks under the same heading share the widest width.
  blank-width: 2cm,
  // Default student writing space; a solution's height argument overrides it.
  solution-height: 3cm,
)

#show: worksheet.with(title: "章末练习", teacher: false, settings: settings)

#section("填空题")[
  #question[
    #difficulty(0.85)#note[试卷]#topic(("三角函数极限", "等价无穷小"))$lim_(x -> 0) (1 - cos 3x) / x^2 =$ #blank[$9/2$] #points(4)
  ]

  #question[
    #difficulty(0.70)#note[试卷]#topic(("对数求导", "乘积求导"))设 $f(x) = x^x$，$x > 0$，则 $f'(2) =$ #blank(width: 4cm)[$4(1 + ln 2)$] #points(4)
  ]

  #question[
    #difficulty(0.75)#note[试卷]#topic(("隐函数求导", "切线斜率"))曲线 $x^2 + x y + y^2 = 3$ 在点 $(1, 1)$ 处的切线斜率为 #blank[$-1$] #points(4)
  ]

  #question[
    #difficulty(0.65)#note[试卷]#topic(("变上限积分求导", "链式法则"))设 $F(x) = integral_0^(x^2) e^(-t^2) dif t$，则 $F'(x) =$ #blank(width: 3cm)[$2x e^(-x^4)$] #points(4)
  ]

  #question[
    #difficulty(0.80)#note[试卷]#topic(("定积分的对称性", "牛顿–莱布尼茨公式"))定积分 $integral_(-1)^1 (x^3 + cos x) dif x =$ #blank(width: 3cm)[$2 sin 1$] #points(4)
  ]
]

#section("选择题（每题只有一个正确选项）")[
  #question[
    #difficulty(0.75)#note[试卷]#topic(("等价无穷小", "麦克劳林展开"))当 $x -> 0$ 时，与 $ln(1 + x) - x$ 等价的无穷小是 #choice[C] #points(5)

    #options[$x$][$x^2$][$-x^2 / 2$][$x^2 / 2$]
  ]

  #question[
    #difficulty(0.85)#note[试卷]#topic(("导数与极值",))函数 $f(x) = x^3 - 3x$ 的极大值点的横坐标为 #choice[A] #points(5)

    #options[$-1$][$0$][$1$][$3$]
  ]

  #question[
    #difficulty(0.80)#note[试卷]#topic(("拉格朗日中值定理",))对函数 $f(x) = x^2$ 在区间 $[1, 3]$ 上应用拉格朗日中值定理，所得的 $xi$ 为 #choice[B] #points(5)

    #options[$3/2$][$2$][$5/2$][$4$]
  ]

  #question[
    #difficulty(0.70)#note[试卷]#topic(("反常积分判敛",))反常积分 $integral_1^infinity 1/x^p dif x$ 收敛的充要条件是 #choice[D] #points(5)

    #options[$p < 0$][$p > 0$][$p >= 1$][$p > 1$]
  ]
]

#section("判断题")[
  #question[
    #difficulty(0.90)#note[试卷]#topic(("连续与可导",))若函数在某点连续，则它在该点一定可导.#judge(false) #points(4)
  ]

  #question[
    #difficulty(0.75)#note[试卷]#topic(("非负连续函数的零积分",))若 $f$ 在 $[0, 1]$ 上连续且非负，且 $integral_0^1 f(x) dif x = 0$，则 $f$ 在该区间上恒为零.#judge(true) #points(4)
  ]

  #question[
    #difficulty(0.85)#note[试卷]#topic(("导数与极值",))若 $f'(x_0) = 0$，则 $x_0$ 一定是 $f$ 的极值点.#judge(false) #points(4)
  ]
]

#section("解答题")[
  #question[
    #difficulty(0.65)#note[试卷]#topic(("麦克劳林展开", "等价无穷小"))求极限 $lim_(x -> 0) (e^x - 1 - x) / (x sin x)$. #points(12)

    #solution(height: 4.7cm)[
      解：由麦克劳林公式，$e^x - 1 - x = x^2 / 2 + o(x^2)$，$x sin x = x^2 + o(x^2)$.

      分子、分母同除以 $x^2$，得原极限为 $lim_(x -> 0) (1/2 + o(1)) / (1 + o(1)) = 1/2$.
    ]
  ]

  #question[
    #difficulty(0.70)#note[试卷]#topic(("乘积求导", "闭区间最值"))求函数 $f(x) = x e^(-x)$ 在 $[0, 3]$ 上的最大值与最小值，并指出取得这些值的位置. #points(12)

    #solution(height: 4.8cm)[
      解：$f'(x) = (1 - x)e^(-x)$.令 $f'(x) = 0$，得 $x = 1$.

      当 $0 < x < 1$ 时，$f'(x) > 0$；当 $1 < x < 3$ 时，$f'(x) < 0$.

      比较 $f(0) = 0$、$f(1) = 1/e$ 和 $f(3) = 3/e^3$，知最大值为 $f(1) = 1/e$，最小值为 $f(0) = 0$.
    ]
  ]

  #question[
    #difficulty(0.55)#note[试卷]#topic(("换元积分法", "牛顿–莱布尼茨公式"))计算定积分 $integral_0^1 x ln(1 + x^2) dif x$. #points(12)

    #solution(height: 4.8cm)[
      解：令 $u = 1 + x^2$，则 $dif u = 2x dif x$.当 $x$ 从 $0$ 变到 $1$ 时，$u$ 从 $1$ 变到 $2$.

      原式 $= 1/2 integral_1^2 ln u dif u = 1/2 [u ln u - u]_1^2 = 1/2 (2 ln 2 - 1) = ln 2 - 1/2$.
    ]
  ]

  #question[
    #difficulty(0.45)#note[试卷]#topic(("平面区域面积", "旋转体体积"))求曲线 $y = x^2$ 与直线 $y = 2x$ 所围区域的面积，以及该区域绕 $x$ 轴旋转一周所得立体的体积. #points(12)

    #solution(height: 5cm)[
      解：由 $x^2 = 2x$ 得 $x = 0$ 或 $x = 2$.在 $[0, 2]$ 上，$2x >= x^2 >= 0$.

      面积 $S = integral_0^2 (2x - x^2) dif x = [x^2 - x^3/3]_0^2 = 4/3$.

      旋转截面的外半径为 $2x$，内半径为 $x^2$，故体积为

      $V = pi integral_0^2 ((2x)^2 - (x^2)^2) dif x = pi [(4x^3)/3 - x^5/5]_0^2 = (64 pi)/15$.
    ]
  ]
]
