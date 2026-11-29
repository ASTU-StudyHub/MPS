// Шаблон отчёта по лабораторной работе (кафедра АСОИУ, АГТУ).
// Общий для всех лабораторных работ: в файле отчёта достаточно написать
//   #import "template.typ": *
//   #show: report.with(lab-number: 1, title: "...")
// Нужен Typst 0.14 или новее (в 0.13 отчёт тоже собирается, но заголовок длинной таблицы
// может остаться внизу страницы без строк).
//
// Оформление текста соответствует методическим указаниям «Требования к оформлению
// пояснительной записки курсовых проектов/работ» (кафедра АСОИУ, АГТУ, 2024):
//   поля: левое 20 мм, верхнее 25 мм, правое 15 мм, нижнее 15 мм;
//   текст: Times New Roman 12 пт, интервал 1,5, абзацный отступ 1,25 см, по ширине, без переносов;
//   номер страницы: вверху по центру, 12 пт, в 1,25 см от верхнего края; на титуле не ставится;
//   колонтитул: «Кафедра АСОИУ <шифр документа>», 10 пт, курсив, подчёркнутый, по ширине;
//   раздел: с новой страницы, по центру, прописными, полужирный 12 пт, после 18 пт;
//   подраздел: слева, отступ первой строки 0,5 см, полужирный 12 пт, до и после 12 пт;
//   пункт и подпункт: отступ 0,75 и 1,0 см, полужирный 12 пт, до и после 6 пт;
//   заголовки: одинарный интервал, номер без точки, точка в конце не ставится;
//   перечисления: маркер (номер) на 1,25 см, текст на 1,9 см, интервал 1,5;
//   рисунок: по центру, отбивка 6 пт, подпись «Рисунок 1.1 – Название» под ним, 10 пт, по центру;
//   таблица: подпись «Таблица 1.1 – Название» над ней, слева, полужирная, интервал 1,5, отбивка 6 пт;
//     текст как основной (12 пт, 1,5) без отступа, заголовки граф по центру, остальное сверху слева,
//     высота строки не менее 8 мм; таблица шире половины страницы растягивается на всю ширину;
//     длинная таблица переносится, над её продолжением пишется «Продолжение таблицы 1.1»;
//   формула: отдельной строкой от левого края, Times New Roman 12 пт, отбивка 6 пт,
//     номер «(1.1)» справа ставится только у формул с меткой (на которые есть ссылки);
//   листинг: рисунок в рамке, моноширинный шрифт Courier New;
//   приложение: с новой страницы, «ПРИЛОЖЕНИЕ А» справа, под ним по центру заголовок прописными,
//     рисунки, таблицы и формулы приложения нумеруются «А.1».
//
// Отбивки пересчитаны из правил Word («интервал перед/после» плюс межстрочный интервал строки),
// поэтому расстояния на странице совпадают с документом, оформленным в Word по тем же правилам.

// ---------- Размеры ----------
#let text-width = 21cm - 2cm - 1.5cm   // ширина полосы набора: А4 без левого и правого полей

// Межстрочный интервал Word для Times New Roman: одинарный = 1,149 кегля.
// В Typst строка занимает высоту прописной буквы (0,662 кегля), остальное даёт leading.
#let leading-15 = (1.149 * 1.5 - 0.662) * 1em   // полуторный
#let leading-1 = (1.149 - 0.662) * 1em          // одинарный

// Отбивка между блоками по правилам Word: подстрочная часть предыдущей строки (0,216 кегля),
// интервал после предыдущего абзаца, интервал перед следующим и место над прописной буквой
// первой строки следующего абзаца (в Word добавка межстрочного интервала идёт над строкой).
#let descent(size) = 0.216 * size
#let over-cap(size, mult) = (1.149 * mult - 0.216 - 0.662) * size
#let gap(prev-size: 12pt, after: 0pt, before: 0pt, next-size: 12pt, next-mult: 1.5) = (
  descent(prev-size) + after + before + over-cap(next-size, next-mult)
)

// Номер приложения («А», «Б», ...) или none в основной части: от него зависит нумерация
// рисунков, таблиц и формул.
#let appendix-state = state("appendix", none)

// Номер элемента внутри раздела или приложения: «1.2», «А.1».
#let in-chapter(n) = {
  let letter = appendix-state.get()
  if letter != none { letter + "." + str(n) } else {
    let chapter = counter(heading).get().first()
    str(chapter) + "." + str(n)
  }
}

// ---------- Вспомогательные функции для отчётов ----------

// Заглушка вместо фотографии или скриншота.
// Чтобы вставить снимок, замените в файле отчёта
//   placeholder(...)[...]   на   image("lab1/имя-файла.jpg", height: 7cm)
#let placeholder(height: 7cm, body) = rect(
  width: 100%,
  height: height,
  stroke: (paint: luma(140), thickness: 0.8pt, dash: "dashed"),
  fill: luma(245),
  align(center + horizon, text(size: 11pt, fill: luma(90))[
    #set par(first-line-indent: 0pt, justify: false, leading: 0.5em)
    *МЕСТО ДЛЯ ФОТО / СКРИНШОТА* \
    #body
  ]),
)

// Скриншот с тёмным текстом на светлом фоне по методичке нужно поместить в рамку:
//   image("lab2/fig.png", width: 12cm)   →   framed(image("lab2/fig.png", width: 12cm))
#let framed(body) = box(stroke: 0.5pt, body)

// Ссылка на рисунок, таблицу или формулу без слова «Рисунок»: «на рисунке~#n(<fig-board>)» → «на рисунке 1.1».
// Перед #n ставьте неразрывный пробел «~», чтобы номер не отрывался от слова.
#let n(target) = ref(target, supplement: none)

// Выравнивание в таблице: заголовки граф по центру, в остальных строках столбцы выравниваются
// по верхнему краю и по горизонтали так, как перечислено (по умолчанию по левому краю).
//   table(columns: 3, align: talign(left, right, center), ...)
// Строка 0 таблицы служебная (надпись «Продолжение таблицы», см. ниже), строка 1 — заголовки граф.
#let talign(..cols) = (x, y) => if y <= 1 { center + horizon } else {
  cols.pos().at(x, default: left) + top
}

// Пояснение символов формулы: сразу под формулой, без абзацного отступа, начинается со слова «где»,
// каждый символ с новой строки, в том порядке, в каком они стоят в формуле.
//   $ A = x^2 + c x, $
//   #explain[где $A$~– область допуска; \ $x$~– величина разброса; \ $c$~– коэффициент поправки.]
#let explain(body) = {
  set par(first-line-indent: (amount: 0pt, all: true))
  par(body)
}

// Жёлтая пометка: значение, которое нужно проверить на плате и вписать самому.
// Перед сдачей отчёта все #todo[...] заменить обычным текстом.
#let todo(body) = highlight(fill: rgb("#ffe066"), body)

// Листинг программы, оформленный как рисунок в рамке. Кегль подбирается так, чтобы самая длинная
// строка поместилась в ширину страницы (не больше 10 пт), текст чёрный. Метка для ссылки — параметром:
//   #listing(read("lab1/main.c"), caption: [Листинг программы (файл main.c)], label: <fig-listing>)
#let listing(code, caption: none, lang: none, label: none) = {
  let lines = code.split("\n")
  let longest = calc.max(1, ..lines.map(l => l.clusters().len()))
  let inset = 6pt
  // Courier New и Liberation Mono: ширина символа 0,6 кегля
  let size = calc.min(10pt, (text-width - 2 * inset - 1pt) / (0.6 * longest))
  // Листинг длиннее страницы переносится, подпись оказывается под последней частью
  show figure: set block(breakable: true)
  let fig = figure(
    kind: image,
    caption: caption,
    block(width: 100%, stroke: 0.5pt, inset: inset, breakable: true, align(left, {
      show raw: set text(size: size)
      set par(justify: false, first-line-indent: 0pt, leading: leading-1)
      raw(code, block: true, lang: lang)
    })),
  )
  if label == none { fig } else { [#fig#label] }
}

// Заголовок приложения: «ПРИЛОЖЕНИЕ А» справа, под ним по центру тема прописными.
// С этого места рисунки, таблицы и формулы нумеруются «А.1», «А.2», ...
//   #appendix("А")[Листинг программы]
#let appendix(letter, title) = {
  appendix-state.update(letter)
  heading(level: 1, numbering: none, title)
}

#let report(
  lab-number: 1,
  title: "",
  discipline: "Микропроцессорные системы",
  student: "Генераловым В. В.",        // в творительном падеже: «выполнена ... кем»
  group: "ЗИНРб-51",
  teacher: "к.т.н., доцент Белов С. В.",
  record-book: "20245597",              // номер в колонтитуле «ЛР-...»
  year: 2026,
  body,
) = {
  set document(title: "Отчёт по лабораторной работе № " + str(lab-number) + ". " + title)

  // ---------- Основной текст ----------
  set text(font: ("Times New Roman", "Liberation Serif"), size: 12pt, lang: "ru", hyphenate: false)
  set par(
    justify: true,
    leading: leading-15,
    spacing: leading-15,   // интервалы перед и после абзаца равны нулю
    first-line-indent: (amount: 1.25cm, all: true),
  )

  // ---------- Страница и колонтитул ----------
  // Номер страницы стоит в 1,25 см от верхнего края листа, под ним строка с шифром документа.
  set page(
    paper: "a4",
    margin: (left: 2cm, top: 2.5cm, right: 1.5cm, bottom: 1.5cm),
    header: none,
    background: context {
      if here().page() > 1 {
        set par(first-line-indent: 0pt, justify: false)
        // Верх строки с номером в 1,25 см от края листа
        place(top + left, dx: 2cm, dy: 1.25cm, block(width: text-width, align(center,
          text(size: 12pt, top-edge: "ascender", counter(page).display()),
        )))
        // Следующая строка (одинарный интервал): шифр документа, подчёркнутый на всю ширину,
        // как подчёркнутая строка, выровненная в Word по ширине
        place(top + left, dx: 2cm, dy: 1.25cm + 1.149 * 12pt + over-cap(10pt, 1), block(
          width: text-width,
          stroke: (bottom: 0.5pt),
          inset: (bottom: 1.1pt),
          text(size: 10pt, style: "italic")[Кафедра~АСОИУ #h(1fr) 09.03.01~#discipline.replace(" ", "\u{a0}")~ЛР-#record-book],
        ))
      }
    },
  )

  // ---------- Заголовки ----------
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(justify: false, first-line-indent: 0pt, leading: leading-1)

  // Раздел (и «Введение», «Заключение», приложение): с новой страницы, по центру, прописными
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    block(width: 100%, above: 0pt, below: gap(after: 18pt), sticky: true, context {
      let letter = appendix-state.get()
      // В приложении первая строка «ПРИЛОЖЕНИЕ А» справа (в Word: отступ первой строки 13–14 см)
      if letter != none { align(right, upper[Приложение #letter]) }
      align(center, upper({
        if it.numbering != none { counter(heading).display(it.numbering); [ ] }
        it.body
      }))
    })
  }
  // Подраздел, пункт, подпункт: слева, отступ первой строки 0,5 / 0,75 / 1,0 см
  show heading.where(level: 2): it => block(
    above: gap(before: 12pt, next-mult: 1), below: gap(after: 12pt), sticky: true, {
      h(0.5cm)
      if it.numbering != none { counter(heading).display(it.numbering); [ ] }
      it.body
    },
  )
  show heading.where(level: 3): it => block(
    above: gap(before: 6pt, next-mult: 1), below: gap(after: 6pt), sticky: true, {
      h(0.75cm)
      if it.numbering != none { counter(heading).display(it.numbering); [ ] }
      it.body
    },
  )
  show heading.where(level: 4): it => block(
    above: gap(before: 6pt, next-mult: 1), below: gap(after: 6pt), sticky: true, {
      h(1cm)
      if it.numbering != none { counter(heading).display(it.numbering); [ ] }
      it.body
    },
  )

  // ---------- Перечисления: маркер (номер) на 1,25 см, текст на 1,9 см ----------
  set list(
    marker: box(width: 0.65cm, align(left, [▪])),
    indent: 1.25cm,
    body-indent: 0pt,
    spacing: leading-15,
  )
  set enum(
    numbering: (..nums) => box(width: 0.65cm, align(left, numbering("1.", ..nums))),
    indent: 1.25cm,
    body-indent: 0pt,
    spacing: leading-15,
  )

  // ---------- Рисунки и таблицы: «Рисунок 1.1 – ...», нумерация в пределах раздела ----------
  set figure(numbering: (..nums) => in-chapter(nums.pos().last()))
  set figure.caption(separator: [ – ])
  show figure.where(kind: image): set figure(supplement: [Рисунок], gap: 6pt + over-cap(10pt, 1))
  show figure.where(kind: table): set figure(supplement: [Таблица], gap: descent(12pt) + 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  // Рисунки не разрываются, таблицы переносятся на следующую страницу с надписью «Продолжение таблицы»
  show figure: set block(breakable: false)
  show figure.where(kind: table): set block(breakable: true)
  show figure: set par(first-line-indent: 0pt)
  show figure.caption: it => {
    set par(first-line-indent: 0pt, justify: false)
    if it.kind == table {
      // Слева, полужирная, интервал 1,5; не отрывается от таблицы
      set par(leading: leading-15)
      block(width: 100%, sticky: true, align(left, text(size: 12pt, weight: "bold", it)))
    } else {
      // По центру, 10 пт, обычная
      set par(leading: leading-15)
      align(center, text(size: 10pt, it))
    }
  }
  // Отбивка 6 пт до и после рисунка (подписи) и таблицы
  show figure.where(kind: image): set block(
    above: descent(12pt) + 6pt,
    below: gap(prev-size: 10pt, after: 6pt),
  )
  show figure.where(kind: table): set block(above: gap(before: 6pt), below: 6pt + over-cap(12pt, 1.5))

  // ---------- Таблицы ----------
  // Текст как основной (12 пт, интервал 1,5) без абзацного отступа; высота строки не менее 8 мм.
  set table(
    stroke: 0.5pt,
    inset: (x: 0.19cm, y: (8mm - 0.662 * 12pt) / 2),
    align: talign(),
  )
  show table: set par(first-line-indent: 0pt, justify: false, leading: leading-15, spacing: leading-15)
  // Текст в широкой графе выравнивается по ширине, в узкой по левому краю
  show table.cell: it => {
    if it.y <= 1 { return it }
    layout(size => {
      set par(justify: size.width > 8cm)
      it
    })
  }
  // Перестройка таблицы:
  //  1) таблица шире половины страницы растягивается на всю ширину пропорционально ширине граф;
  //  2) в начало повторяющейся головки добавляется служебная строка без рамки: на первой странице
  //     она пустая и нулевой высоты, на следующих в ней надпись «Продолжение таблицы 1.2».
  show table: it => {
    if it.at("label", default: none) == <report-table> { return it }
    // measure() в Typst 0.13 работает только внутри context
    context {
      let fields = it.fields()
      let children = fields.remove("children")
      let _ = fields.remove("label", default: none)
      let cols = it.columns
      if type(cols) == int { cols = range(cols).map(_ => auto) }
      let ncols = cols.len()

      if cols.all(c => c == auto) {
        let inset-x = 0.19cm
        let widths = range(ncols).map(_ => 0pt)
        let taken = (:)
        let (row, col) = (0, 0)
        let cells = ()
        for child in children {
          if child.func() == table.header or child.func() == table.footer { cells += child.children }
          else if child.func() == table.hline or child.func() == table.vline { }
          else { cells.push(child) }
        }
        for cell in cells {
          while taken.at(str(row) + ":" + str(col), default: false) {
            col += 1
            if col >= ncols { col = 0; row += 1 }
          }
          let is-cell = cell.func() == table.cell
          let colspan = if is-cell { cell.at("colspan", default: 1) } else { 1 }
          let rowspan = if is-cell { cell.at("rowspan", default: 1) } else { 1 }
          for r in range(row, row + rowspan) {
            for c in range(col, calc.min(ncols, col + colspan)) { taken.insert(str(r) + ":" + str(c), true) }
          }
          if colspan == 1 {
            let body = if is-cell { cell.body } else { cell }
            widths.at(col) = calc.max(widths.at(col), measure(body).width + 2 * inset-x)
          }
        }
        let total = widths.sum()
        if total > text-width / 2 and total < text-width {
          fields.insert("columns", widths.map(w => (w / total) * 1fr))
        }
      }

      let continued = table.cell(
        colspan: ncols,
        inset: 0pt,
        stroke: (top: none, left: none, right: none, bottom: 0.5pt),
        align: left + top,
        context {
          let number = in-chapter(counter(figure.where(kind: table)).get().first())
          [#metadata(number)<report-table-head>]
          let heads = query(<report-table-head>).filter(m => m.value == number)
          if heads.len() > 0 and heads.first().location().page() != here().page() {
            set par(leading: leading-15)
            pad(bottom: descent(12pt) + 6pt, text(weight: "bold")[Продолжение таблицы #number])
          }
        },
      )
      let i = children.position(c => c.func() == table.header)
      if i == none {
        children.insert(0, table.header(continued))
      } else {
        let head = children.at(i)
        let head-fields = head.fields()
        let head-children = head-fields.remove("children")
        children.at(i) = table.header(..head-fields, continued, ..head-children)
      }
      [#table(..fields, ..children)<report-table>]
    }
  }

  // ---------- Программный код ----------
  // В тексте: моноширинный шрифт того же кегля, что и основной текст
  show raw: set text(font: ("Courier New", "Liberation Mono"), size: 12pt)
  show raw.where(block: true): set par(justify: false, first-line-indent: 0pt, leading: leading-1)

  // ---------- Формулы ----------
  // Отдельной строкой от левого края, отбивка 6 пт, символы шрифтом Times New Roman.
  // Знаки операций и дробные черты берутся из математического шрифта (Times New Roman им не является),
  // буквы и цифры заменяются на Times New Roman: однобуквенные переменные курсивом, остальное прямым.
  show math.equation: it => {
    let tnr = ("Times New Roman", "Liberation Serif")
    show regex("^[\p{Latin}\p{Greek}]$"): l => math.upright(text(font: tnr, style: "italic", l.text))
    show regex("[\p{L}\p{N}][\p{L}\p{N}_ ,.]*"): l => text(font: tnr, l.text)
    it
  }
  set math.equation(numbering: (..nums) => "(" + in-chapter(nums.pos().first()) + ")")
  // Номер ставится только у формул с меткой, на которые есть ссылки
  show math.equation.where(block: true): it => {
    if it.numbering != none and not it.has("label") {
      counter(math.equation).update(v => v - 1)
      math.equation(it.body, block: true, numbering: none)
    } else { it }
  }
  show math.equation.where(block: true): set align(left)
  show math.equation.where(block: true): set block(
    above: gap(before: 6pt, next-mult: 1),
    below: 6pt + over-cap(12pt, 1.5),
  )

  // ---------- Титульный лист ----------
  {
    set par(first-line-indent: 0pt, justify: false, leading: leading-1, spacing: leading-1)
    v(0.45cm)
    grid(
      columns: (3.9cm, 1fr),
      align: (left + top, center + horizon),
      image("img/logo.png", width: 3.8cm),
      {
        set text(weight: "bold", style: "italic")
        [Федеральное агентство по рыболовству \
         Федеральное государственное бюджетное образовательное \
         учреждение высшего образования \
         «Астраханский государственный технический университет»]
        v(1.5pt)
        text(size: 6pt, style: "normal")[
          Система менеджмента качества в области образования, воспитания, науки и инноваций сертифицирована \
          ООО «ДКС РУС» по международному стандарту ISO 9001:2015
        ]
      },
    )
    v(2.2cm)
    [Институт информационных технологий и коммуникаций \
     Направление подготовки 09.03.01 «Информатика и вычислительная техника» \
     Профиль «Автоматизированные системы обработки информации и управления» \
     Кафедра «Автоматизированные системы обработки информации и управления»]
    v(4.1cm)
    align(center, {
      text(size: 20pt, weight: "bold")[ОТЧЁТ]
      v(2pt)
      text(size: 14pt)[по лабораторной работе № #lab-number]
      v(6pt)
      text(size: 16pt, weight: "bold")[«#title»]
      v(6pt)
      text(size: 14pt)[по дисциплине «#discipline»]
    })
    v(2.4cm)
    grid(
      columns: (10cm, 1fr),
      row-gutter: 0pt,
      [Отчёт принят \
       «#h(0.1em)\_\_\_\_» \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_ #year г. \
       Руководитель \
       \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_
       #v(10pt)
       Оценка: «\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_»],
      [Работа выполнена \
       обучающимся группы #group \
       #student \
       \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_
       #v(10pt)
       Руководитель \
       #teacher],
    )
    v(1fr)
    align(center, text(weight: "bold")[Астрахань – #year])
    pagebreak()
  }

  body
}
