// Шаблон отчёта по лабораторной работе (по образцу кафедры АСОИУ, АГТУ).
// Общий для всех лабораторных работ: в файле отчёта достаточно написать
//   #import "template.typ": *
//   #show: report.with(lab-number: 1, title: "...")
// Нужен Typst 0.13 или новее.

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

// Ссылка на рисунок или таблицу без слова «Рисунок»: «на рисунке #n(<fig-board>)» → «на рисунке 1.1»
#let n(target) = ref(target, supplement: none)

// Жёлтая пометка: значение, которое нужно проверить на плате и вписать самому.
// Перед сдачей отчёта все #todo[...] заменить обычным текстом.
#let todo(body) = highlight(fill: rgb("#ffe066"), body)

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

  // ---------- Общие параметры (как в образце) ----------
  set text(font: ("Times New Roman", "Liberation Serif"), size: 12pt, lang: "ru", hyphenate: false)
  // Межстрочный интервал 1,5 (как в Word): шаг строк 20,7 pt при кегле 12 pt
  set par(justify: true, leading: 12.8pt, spacing: 12.8pt, first-line-indent: (amount: 1.25cm, all: true))

  set page(
    paper: "a4",
    margin: (left: 2cm, right: 1.5cm, top: 2.6cm, bottom: 2cm),
    header-ascent: 0.5cm,
    header: context {
      if here().page() > 1 {
        set par(first-line-indent: 0pt, justify: false, leading: 0.4em, spacing: 0.4em)
        align(center, text(size: 12pt, counter(page).display()))
        block(
          width: 100%,
          stroke: (bottom: 0.5pt),
          inset: (bottom: 1.5pt),
          text(size: 10pt, style: "italic", grid(
            columns: (1fr, auto),
            [Кафедра АСОИУ], [09.03.01 #discipline ЛР-#record-book],
          )),
        )
      }
    },
  )

  // ---------- Заголовки ----------
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    set par(first-line-indent: 0pt, justify: false)
    block(width: 100%, above: 0pt, below: 24pt, align(center, upper({
      if it.numbering != none { counter(heading).display(it.numbering); h(0.35em) }
      it.body
    })))
  }
  show heading.where(level: 2): it => {
    set par(first-line-indent: 0pt, justify: false)
    block(above: 24pt, below: 17pt, sticky: true, pad(left: 0.5cm, {
      if it.numbering != none { counter(heading).display(it.numbering); h(0.35em) }
      it.body
    }))
  }

  // ---------- Списки: квадратный маркер, отступ как у абзаца ----------
  set list(marker: [▪], indent: 1.25cm, body-indent: 0.65cm, spacing: 12.8pt)
  set enum(indent: 1.25cm, body-indent: 0.5cm, spacing: 12.8pt)

  // ---------- Рисунки и таблицы: «Рисунок 1.1 – ...», нумерация по разделам ----------
  set figure(numbering: (..nums) => {
    let chapter = counter(heading).get().first()
    numbering("1.1", chapter, ..nums)
  })
  set figure.caption(separator: [ – ])
  show figure.where(kind: image): set figure(supplement: [Рисунок])
  show figure.where(kind: table): set figure(supplement: [Таблица])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure: set block(breakable: false)
  show figure.caption: it => {
    set par(first-line-indent: 0pt, justify: false, leading: 0.5em)
    if it.kind == table {
      align(left, text(size: 12pt, it))
    } else {
      align(center, text(size: 10pt, it))
    }
  }
  show figure.where(kind: image): set block(above: 14pt, below: 18pt)
  show figure.where(kind: table): set block(above: 14pt, below: 18pt)

  // Таблицы: одинарный интервал, без абзацного отступа
  set table(stroke: 0.5pt, inset: (x: 5pt, y: 4pt))
  show table: set par(first-line-indent: 0pt, justify: false, leading: 0.45em, spacing: 0.45em)
  show table: set text(size: 11pt)
  show table: it => { show raw: set text(size: 9pt); it }

  // Программный код
  show raw: set text(font: ("Courier New", "Liberation Mono"), size: 11pt)
  show raw.where(block: true): it => {
    set text(size: 9pt)
    set par(justify: false, leading: 0.42em, first-line-indent: 0pt)
    block(width: 100%, inset: (x: 6pt, y: 6pt), stroke: 0.5pt + luma(160), it)
  }

  // Формулы по центру
  show math.equation.where(block: true): set block(above: 14pt, below: 14pt)

  // ---------- Титульный лист ----------
  {
    set par(first-line-indent: 0pt, justify: false, leading: 5.9pt, spacing: 5.9pt)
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
