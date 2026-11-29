// Шаблон отчёта по лабораторной работе (кафедра АСОИУ, АГТУ).
// Общий для всех лабораторных работ: в файле отчёта достаточно написать
//   #import "template.typ": *
//   #show: report.with(lab-number: 1, title: "...")
// Нужен Typst 0.15 или новее: в 0.14 строки переносятся иначе, и разбивка страниц расходится с проверенной.
//
// Оформление соответствует методическим указаниям «Требования к оформлению пояснительной записки
// курсовых проектов/работ» (кафедра АСОИУ, АГТУ, 2024):
//   поля: левое 20 мм, верхнее 25 мм, правое 15 мм, нижнее 15 мм;
//   текст: Times New Roman 12 пт, интервал 1,5, абзацный отступ 1,25 см, по ширине, без переносов,
//     интервалы перед и после абзаца нулевые, «запрет висячих строк» снят;
//   номер страницы: вверху по центру, 12 пт, колонтитул в 1,25 см от верхнего края; на титуле нет;
//   колонтитул: «Кафедра АСОИУ <шифр документа>», 10 пт, курсив, подчёркнутый, по ширине;
//   раздел: с новой страницы, по центру, прописными, полужирный 12 пт, после 18 пт;
//   подраздел: слева, отступ первой строки 0,5 см, полужирный 12 пт, до и после 12 пт;
//   пункт и подпункт: отступ 0,75 и 1,0 см, полужирный 12 пт, до и после 6 пт;
//   заголовки: одинарный интервал, точка в конце не ставится; под заголовком внизу страницы
//     должно поместиться не менее трёх строк, иначе заголовок переносится;
//   перечисления: маркер (номер) на 1,25 см, текст на 1,9 см, интервал 1,5; пункт не разрывается,
//     при переносе на каждой странице остаётся не меньше двух пунктов;
//   рисунок: по центру, перед ним 6 пт, подпись «Рисунок 1.1 – Название» под ним, 10 пт,
//     интервал 1,5, до и после 6 пт;
//   таблица: подпись «Таблица 1.1 – Название» над ней, слева, полужирная, интервал 1,5,
//     до и после 6 пт; после таблицы 6 пт; текст как основной (12 пт, 1,5) без отступа,
//     заголовки граф по центру, остальное сверху слева; высота строки не менее 8 мм;
//     таблица шире половины страницы растягивается на всю ширину;
//     над продолжением таблицы пишется «Продолжение таблицы 1.1»;
//   формула: отдельной строкой от левого края, Times New Roman 12 пт, сверху и снизу на 6 пт
//     больше обычного; номер «(1.1)» справа ставится у формул с меткой (на которые есть ссылки);
//   листинг: рисунки в рамке, моноширинный шрифт Courier New; длинный листинг делится на
//     рисунки «А.1», «А.2», ... по странице, у каждого своя подпись;
//   приложение: с новой страницы, «ПРИЛОЖЕНИЕ А» справа, под ним по центру заголовок прописными,
//     рисунки, таблицы и формулы приложения нумеруются «А.1».
//
// Строки ставятся так же, как в Word: строка Times New Roman занимает 0,933 кегля над базовой
// линией и 0,216 кегля под ней (одинарный интервал 1,149 кегля), при полуторном интервале
// добавка 0,5745 кегля идёт под строку. Поэтому интервалы «перед» и «после» из методички
// задаются в шаблоне прямо в пунктах, и расстояния на странице совпадают с документом Word.

// ---------- Размеры ----------
#let text-width = 21cm - 2cm - 1.5cm   // ширина полосы набора
#let text-bottom = 297mm - 15mm        // нижний край полосы набора от верха листа

// Параметры текста для строки Word с заданным межстрочным интервалом (1 или 1.5)
#let word-line(mult) = (top-edge: 0.933em, bottom-edge: -(1.149 * mult - 0.933) * 1em)
#let body-line = 1.7235 * 12pt         // строка основного текста: 12 пт, интервал 1,5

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
    #set par(first-line-indent: 0pt, justify: false, leading: 0.3em)
    *МЕСТО ДЛЯ ФОТО / СКРИНШОТА* \
    #body
  ]),
)

// Скриншот с тёмным текстом на светлом фоне по методичке нужно поместить в рамку:
//   image("lab2/fig.png", width: 12cm)   →   framed(image("lab2/fig.png", width: 12cm))
#let framed(body) = box(stroke: 0.5pt, body)

// Рисунок из нескольких частей в один ряд: под каждой частью «а)», «б)», ..., общая подпись
// под рядом расшифровывает части:
//   #figure(parts(image(...), image(...)), caption: [Название: а)~...; б)~...]) <fig-...>
#let parts(gutter: 0.4cm, ..items) = {
  let items = items.pos()
  let letters = ("а", "б", "в", "г", "д", "е", "ж", "з")
  grid(
    columns: items.len() * (1fr,),
    column-gutter: gutter,
    row-gutter: 0.216 * 12pt + 6pt,
    align: center + bottom,
    ..items,
    ..range(items.len()).map(i => text(size: 10pt, letters.at(i) + ")")),
  )
}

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

// Пояснение символов формулы: сразу под формулой, без абзацного отступа, первая строка «где»,
// затем каждый символ с новой строки в том порядке, в каком они стоят в формуле.
//   $ A = x^2 + c x, $
//   #explain[$A$~– область допуска; \ $x$~– величина разброса; \ $c$~– коэффициент поправки.]
#let explain(body) = {
  set par(first-line-indent: (amount: 0pt, all: true), justify: false)
  par[где \ #body]
}

// Жёлтая пометка: значение, которое нужно проверить на плате и вписать самому.
// Перед сдачей отчёта все #todo[...] заменить обычным текстом.
#let todo(body) = highlight(fill: rgb("#ffe066"), body)

// Листинг программы: рисунки в рамке, моноширинный шрифт. Кегль подбирается так, чтобы самая
// длинная строка поместилась в ширину страницы (не больше 10 пт). Листинг длиннее страницы
// делится на несколько рисунков, каждый на своей странице и со своей подписью; перед ними
// абзац со ссылкой на эти рисунки. Ставится в приложении сразу после заголовка:
//   #listing(read("lab1/main.c"), [Листинг программы индивидуального задания (файл main.c)])
#let listing(code, title, lang: none) = context {
  let lines = code.trim(at: end).split("\n")
  let longest = calc.max(1, ..lines.map(l => l.clusters().len()))
  let inset = 6pt
  // Courier New и Liberation Mono: ширина символа 0,6 кегля
  let size = calc.min(10pt, (text-width - 2 * inset - 1pt) / (0.6 * longest))
  let line-h = 1.149 * size
  // Место на рисунок: рамка, подпись в одну строку (10 пт, интервал 1,5) и отбивки
  let caption-h = 1.7235 * 10pt
  let frame-h = 2 * inset + 0.216 * 12pt + 6pt + caption-h
  let page-lines = int((text-bottom - 25mm - frame-h) / line-h)
  // Первая часть идёт после абзаца со ссылкой и отбивки 6 пт перед рисунком
  let first-lines = int((text-bottom - here().position().y - body-line - 6pt - frame-h) / line-h)
  // Деление на части: по возможности на пустой строке, но не раньше чем за строку до конца места
  let chunks = ()
  let start = 0
  let room = first-lines
  while start < lines.len() {
    let end = calc.min(lines.len(), start + room)
    if end < lines.len() {
      let blank = range(calc.max(start + 1, end - 1), end).rev().find(i => lines.at(i).trim() == "")
      if blank != none { end = blank }
    }
    let chunk = lines.slice(start, end)
    while chunk.len() > 0 and chunk.first().trim() == "" { chunk = chunk.slice(1) }
    while chunk.len() > 0 and chunk.last().trim() == "" { chunk = chunk.slice(0, -1) }
    if chunk.len() > 0 { chunks.push(chunk) }
    start = end
    room = page-lines
  }
  let count = chunks.len()
  let first = counter(figure.where(kind: image)).get().first() + 1
  let number(i) = in-chapter(first + i)
  par[Текст программы приведён на #if count == 1 [рисунке~#number(0)] else [рисунках~#number(0)–#number(count - 1)].]
  for (i, chunk) in chunks.enumerate() {
    let part = if count == 1 { none } else if i == 0 [, начало] else if i == count - 1 [, окончание] else [, продолжение]
    figure(
      kind: image,
      caption: [#title#part],
      block(width: 100%, stroke: 0.5pt, inset: inset, align(left, {
        show raw: set text(size: size, ..word-line(1))
        set par(justify: false, first-line-indent: 0pt, leading: 0pt)
        raw(chunk.join("\n"), block: true, lang: lang)
      })),
    )
    if i < count - 1 { pagebreak() }
  }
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
  set text(
    font: ("Times New Roman", "Liberation Serif"),
    size: 12pt,
    lang: "ru",
    hyphenate: false,
    overhang: false,                     // знаки препинания не выходят на правое поле
    costs: (widow: 0%, orphan: 0%),      // «запрет висячих строк» снят (методичка, 1.1.10)
    ..word-line(1.5),
  )
  set par(
    justify: true,
    leading: 0pt,
    spacing: 0pt,                        // интервалы перед и после абзаца равны нулю
    first-line-indent: (amount: 1.25cm, all: true),
    // как в Word: пробелы при выключке по ширине только растягиваются
    justification-limits: (spacing: (min: 100%, max: 150%), tracking: (min: 0pt, max: 0pt)),
  )
  set block(spacing: 0pt)

  // Строка не разрывается внутри обозначений вида ST-LINK, 12–15, ввода/вывода, Src/main.c
  show regex("[\p{L}\p{N}_.]+(?:[-–/][\p{L}\p{N}_.]+)+"): it => box(it)
  // Число не отрывается от единицы измерения, знак № от номера
  show regex("\d (?:МГц|кГц|Гц|мс|мкс|нс|с|мм|см|бит|Кбайт|Мбайт|байт|В|мА)(?:[^\p{L}]|$)"): it => it.text.replace(" ", "\u{a0}")
  show regex("№ \d"): it => it.text.replace(" ", "\u{a0}")

  // ---------- Страница и колонтитул ----------
  // Верх строки колонтитула с номером страницы в 1,25 см от края листа, во второй строке
  // шифр документа, подчёркнутый на всю ширину, как подчёркнутая строка, выровненная в Word по ширине.
  set page(
    paper: "a4",
    margin: (left: 2cm, top: 2.5cm, right: 1.5cm, bottom: 1.5cm),
    header: none,
    background: context {
      if here().page() > 1 {
        set par(first-line-indent: 0pt, justify: false, leading: 0pt, spacing: 0pt)
        set block(spacing: 0pt)
        place(top + left, dx: 2cm, dy: 1.25cm, block(width: text-width, {
          set text(..word-line(1))
          align(center, text(size: 12pt, counter(page).display()))
          block(width: 100%, stroke: (bottom: 0.5pt), inset: (bottom: 1.45pt), text(
            size: 10pt,
            style: "italic",
            bottom-edge: "baseline",
          )[Кафедра~АСОИУ #h(1fr) 09.03.01~#discipline.replace(" ", "\u{a0}")~ЛР-#record-book])
        }))
      }
    },
  )

  // ---------- Заголовки ----------
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold", ..word-line(1))
  show heading: set par(justify: false, first-line-indent: 0pt, leading: 0pt, spacing: 0pt)

  // Заголовок не остаётся внизу страницы: если под ним не помещаются три строки текста,
  // он переносится на следующую страницу (методичка, 1.1.10). За заголовком стоит пустой
  // неразрывный блок высотой в три строки, а отрицательный отступ возвращает текст под заголовок.
  let keep-lines(above, below, body) = {
    block(above: above, below: below, sticky: true, body)
    block(above: 0pt, below: 0pt, breakable: false, width: 100%, height: 3 * body-line)
    v(-3 * body-line)
  }

  // Раздел (и «Введение», «Заключение», приложение): с новой страницы, по центру, прописными
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    block(width: 100%, above: 0pt, below: 18pt, sticky: true, context {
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
  let sub-heading(it, indent, space) = keep-lines(space, space, {
    h(indent)
    if it.numbering != none { counter(heading).display(it.numbering); [ ] }
    it.body
  })
  show heading.where(level: 2): it => sub-heading(it, 0.5cm, 12pt)
  show heading.where(level: 3): it => sub-heading(it, 0.75cm, 6pt)
  show heading.where(level: 4): it => sub-heading(it, 1cm, 6pt)

  // ---------- Перечисления: маркер (номер) на 1,25 см, текст на 1,9 см ----------
  set list(
    marker: box(width: 0.65cm, align(left, [▪])),
    indent: 1.25cm,
    body-indent: 0pt,
    spacing: 0pt,
  )
  set enum(
    numbering: (..nums) => box(width: 0.65cm, align(left, numbering("1.", ..nums))),
    indent: 1.25cm,
    body-indent: 0pt,
    spacing: 0pt,
  )
  // На следующую страницу не переносится один пункт перечисления (методичка, 1.1.6): последние
  // два пункта не разрываются и держатся друг за друга, остальные переносятся как обычные абзацы.
  // Каждый пункт выводится отдельным блоком.
  let keep-items(it) = {
    if it.at("label", default: none) == <report-list> { return it }
    let fields = it.fields()
    let items = fields.remove("children")
    let _ = fields.remove("label", default: none)
    let is-enum = it.func() == enum
    let number = if is-enum {
      let start = fields.remove("start", default: auto)
      if start == auto { 1 } else { start }
    }
    let count = items.len()
    for (i, item) in items.enumerate() {
      let single = if is-enum {
        let own = item.at("number", default: none)
        if own != none and own != auto { number = own }
        enum(..fields, start: number, enum.item(number, item.body))
        number += 1
      } else {
        list(..fields, item)
      }
      block(
        width: 100%,
        breakable: i < count - 2,
        sticky: i == count - 2,
        [#single<report-list>],
      )
    }
  }
  show list: keep-items
  show enum: keep-items

  // ---------- Рисунки и таблицы: «Рисунок 1.1 – ...», нумерация в пределах раздела ----------
  set figure(numbering: (..nums) => in-chapter(nums.pos().last()))
  set figure.caption(separator: [ – ])
  // Между рисунком и подписью: подстрочная часть строки с рисунком и 6 пт перед подписью
  show figure.where(kind: image): set figure(supplement: [Рисунок], gap: 0.216 * 12pt + 6pt)
  show figure.where(kind: table): set figure(supplement: [Таблица], gap: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  // Рисунки не разрываются, таблицы переносятся на следующую страницу с надписью «Продолжение таблицы»
  show figure: set block(breakable: false)
  show figure.where(kind: table): set block(breakable: true)
  show figure: set par(first-line-indent: 0pt)
  show figure.caption: it => {
    set par(first-line-indent: 0pt, justify: false)
    if it.kind == table {
      // Слева, полужирная, интервал 1,5; не отрывается от таблицы
      block(width: 100%, sticky: true, align(left, text(size: 12pt, weight: "bold", it)))
    } else {
      // По центру, 10 пт, интервал 1,5
      align(center, text(size: 10pt, it))
    }
  }
  // Перед рисунком и после подписи 6 пт; перед подписью таблицы и после таблицы 6 пт
  show figure: set block(above: 6pt, below: 6pt)

  // ---------- Таблицы ----------
  // Текст как основной (12 пт, интервал 1,5) без абзацного отступа; высота строки не менее 8 мм.
  // Строка таблицы не ниже 8 мм: строка текста с интервалом 1,5 занимает 7,3 мм, остальное
  // делится поровну на поля ячейки сверху и снизу.
  set table(stroke: 0.5pt, inset: (x: 0.19cm, y: (8mm - body-line) / 2), align: talign())
  show table: set par(first-line-indent: 0pt, justify: false)
  show table.cell: it => {
    if it.y <= 1 { return it }
    layout(size => {
      // Текст в широкой графе выравнивается по ширине, в узкой по левому краю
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
            // Как подпись таблицы: слева, полужирная, интервал 1,5, после 6 пт
            pad(bottom: 6pt, text(weight: "bold")[Продолжение таблицы~#number])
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
  show raw.where(block: true): set text(..word-line(1))
  show raw.where(block: true): set par(justify: false, first-line-indent: 0pt, leading: 0pt)

  // ---------- Формулы ----------
  // Отдельной строкой от левого края, все знаки шрифтом Times New Roman: однобуквенные переменные
  // курсивом, остальное прямым. Из математического шрифта берутся только дробные черты.
  show math.equation: it => {
    let tnr = ("Times New Roman", "Liberation Serif")
    let mop(class, s) = math.class(class, text(font: tnr, style: "normal", s))
    show regex("^[\p{Latin}\p{Greek}]$"): l => math.upright(text(font: tnr, style: "italic", l.text))
    show regex("[\p{L}\p{N}][\p{L}\p{N}_ ,.]*"): l => text(font: tnr, l.text)
    show "=": mop("relation", "=")
    show "+": mop("binary", "+")
    show "−": mop("binary", "−")
    show "⋅": mop("binary", "·")
    show "(": mop("opening", "(")
    show ")": mop("closing", ")")
    show ",": mop("punctuation", ",")
    show ".": mop("punctuation", ".")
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
  // Над формулой и под ней на 6 пт больше, чем между строками текста (методичка, 1.1.9)
  show math.equation.where(block: true): set block(
    above: (0.933 - 0.662) * 12pt + 6pt,
    below: (1.7235 - 0.933 - 0.216) * 12pt + 6pt,
  )

  // ---------- Титульный лист (по образцу кафедры) ----------
  // Строки ставятся по базовым линиям образца: y — расстояние от верха листа до базовой линии
  // первой строки блока, строки внутри блока идут через одинарный интервал.
  {
    let at(y, x: 0mm, width: text-width, align-to: left, size: 12pt, body) = place(
      top + left,
      dx: x,
      dy: y - 25mm,
      block(width: width, {
        set text(size: size, top-edge: "baseline", bottom-edge: "baseline")
        set par(first-line-indent: 0pt, justify: false, leading: 1.149em, spacing: 1.149em)
        align(align-to, body)
      }),
    )
    place(top + left, dx: 0mm, dy: 0.92mm, image("img/logo.png", width: 3.1cm))
    at(32.6mm, x: 34mm, width: text-width - 34mm, align-to: center, text(weight: "bold", style: "italic")[
      Федеральное агентство по рыболовству \
      Федеральное государственное бюджетное образовательное \
      учреждение высшего образования \
      «Астраханский государственный технический университет»
    ])
    at(50.21mm, x: 34mm, width: text-width - 34mm, align-to: center, size: 6pt, text(weight: "bold")[
      Система менеджмента качества в области образования, воспитания, науки и инноваций сертифицирована \
      ООО «ДКС РУС» по международному стандарту ISO 9001:2015
    ])
    at(73.83mm)[
      Институт информационных технологий и коммуникаций \
      Направление подготовки 09.03.01 «Информатика и вычислительная техника» \
      Профиль «Автоматизированные системы обработки информации и управления» \
      Кафедра «Автоматизированные системы обработки информации и управления»
    ]
    at(131.15mm, align-to: center, size: 20pt, text(weight: "bold")[ОТЧЁТ])
    at(137.24mm, align-to: center, size: 14pt)[по лабораторной работе № #lab-number]
    // Название работы может занять несколько строк: ниже стоящие блоки сдвигаются на них
    context {
      let name = text(size: 16pt, weight: "bold", top-edge: "baseline", bottom-edge: "baseline")[«#title»]
      let extra = measure(block(width: text-width, {
        set par(leading: 1.149em, justify: false)
        name
      })).height
      at(145.8mm, align-to: center, size: 16pt, name)
      at(153.67mm + extra, align-to: center, size: 14pt)[по дисциплине «#discipline»]
      let sign = 180.59mm + extra
      at(sign)[Отчёт принят \ «#h(0.1em)\_\_\_\_» \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_ #year г. \ Руководитель \ \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_]
      at(sign + 23.71mm)[Оценка: «\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_»]
      at(sign, x: 100mm, width: text-width - 100mm)[Работа выполнена \ обучающимся группы #group \ #student \ \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_]
      at(sign + 23.71mm, x: 100mm, width: text-width - 100mm)[Руководитель \ #teacher]
    }
    at(278.05mm, align-to: center, text(weight: "bold")[Астрахань – #year])
    pagebreak()
  }

  body
}
