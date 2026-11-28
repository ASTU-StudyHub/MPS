# Настройка STM32CubeIDE на macOS для лаб на SPL

Шаги 1–2 делаются один раз, шаги 3–6 — для каждого нового проекта (лабы).

## 1. Что подготовить

- **STM32CubeIDE** — st.com → поиск «STM32CubeIDE» → Get Software → версия для macOS.
  Сайт попросит войти в myST или оставить почту. Если при установке macOS предложит поставить Rosetta — соглашайся.
- **ST-LINK Server** — отдельный пакет, без него не работает отладка и прошивка
  (ошибка «ST-Link Server is required to launch the debug session»). Обычно файл `st-stlink-server-….pkg`
  лежит рядом с CubeIDE в скачанном установщике (.dmg); если его там нет — st.com → поиск «ST-LINK-SERVER» →
  версия для macOS. Установить, перезапустить CubeIDE. Если попросит Rosetta — соглашаться.
- **Отдельный драйвер ST-LINK на macOS не нужен.**
- **Кабель.** На плате разъём mini-USB (CN1, сверху, рядом с ST-LINK). Для Mac нужен кабель
  USB-C → mini-USB или переходник USB-C → USB-A + обычный кабель. Кабель должен передавать данные:
  «зарядные» кабели плату не увидят.

## 2. Библиотека SPL

Пакет STSW-STM32065 (SPL v1.9.0): st.com → поиск «STSW-STM32065» → Get Software. В репозиторий архив
не входит (75 МБ). Для лабы 1 нужные файлы из него уже разложены в `lab1/`, так что архив понадобится
только для следующих лаб.

## 3. Создать проект

1. File → New → STM32 Project.
2. Вкладка **MCU/MPU Selector** → в поиске `STM32F407VG` → выбрать **STM32F407VGTx** → Next.
3. Project Name: `lab1`. Targeted Language: C, Binary Type: Executable, **Targeted Project Type: Empty** → Finish.

CubeIDE создаст папки `Inc`, `Src`, `Startup` и скрипт линкера `STM32F407VGTX_FLASH.ld`.

## 4. Скопировать файлы в проект

Папку проекта открыть в Finder: правый клик по проекту → Show In → System Explorer.

Скопируй через Finder:

| Из `lab1/` | В папку проекта | Что ещё сделать |
|---|---|---|
| всё из `Inc/` | `Inc/` | — |
| всё из `Src/` | `Src/` | созданный CubeIDE `main.c` заменить |
| `Startup/startup_stm32f40_41xxx.s` | `Startup/` | **удалить** `startup_stm32f407vgtx.s` |

Потом в CubeIDE нажми на проект и **F5** (Refresh), чтобы он увидел новые файлы.

> Копируй только папки `Inc`, `Src`, `Startup`. Файл `example_main.c` из папки лабы вместе с ними не клади:
> CubeIDE компилирует все `.c` в проекте, и получится ошибка `multiple definition of 'main'`.
> Пример прошивается отдельно (раздел 7).

Частота уже настроена под кварц 8 МГц платы Discovery (SPL по умолчанию рассчитана на 25 МГц):
`PLL_M = 8` в `Src/system_stm32f4xx.c` и `HSE_VALUE = 8000000` в `Inc/stm32f4xx.h`. Ядро работает на 168 МГц.

Кроме того, в файлах из `lab1/` исправлены две недоработки самой SPL 1.9.0, из-за которых
сыпались предупреждения: перевёрнутые «Legacy aliases» констант `DBGMCU_..._TIMx_STOP` в `stm32f4xx.h`
и лишняя `;` после `while` в `system_stm32f4xx.c`. Поэтому для следующих лаб бери `Inc/` и
`system_stm32f4xx.c` отсюда, а не заново из архива.

### Для следующих лаб

`Inc/`, `Startup/` и `system_stm32f4xx.c` те же, что в лабе 1. Меняется только `main.c` и набор `.c`
из SPL (`Libraries/STM32F4xx_StdPeriph_Driver/src/` в архиве), которые нужно положить в `Src/`:

| Что используется | Файлы |
|---|---|
| всегда | `stm32f4xx_rcc.c`, `stm32f4xx_gpio.c` |
| прерывания (NVIC, EXTI) | `misc.c`, `stm32f4xx_exti.c`, `stm32f4xx_syscfg.c` |
| таймеры, ШИМ | `stm32f4xx_tim.c` |
| АЦП | `stm32f4xx_adc.c` |
| ЦАП | `stm32f4xx_dac.c` |
| USART | `stm32f4xx_usart.c` |
| SPI | `stm32f4xx_spi.c` |
| DMA | `stm32f4xx_dma.c` |

> Все `.c` из SPL сразу не копируй: часть из них (например, `stm32f4xx_fmc.c`) предназначена для других моделей и не соберётся.

## 5. Настройки проекта

Project → Properties → C/C++ Build → Settings. Сверху **Configuration: [All configurations]**.

Tool Settings → **MCU GCC Compiler → Preprocessor → Define symbols (-D)** → кнопка «+», добавить по одному:

```
USE_STDPERIPH_DRIVER
STM32F40_41xxx
```

Apply and Close.

## 6. Сборка, прошивка, отладка

1. **Сборка:** Project → Build Project (молоток). В Console должно быть `0 errors`, размер прошивки около 2 КБ (`text ≈ 1976`).
2. Подключить плату кабелем к разъёму mini-USB.
3. **Прошивка + отладка:** правый клик по проекту → Debug As → STM32 C/C++ Application → OK.
   Если откроется окно **STLinkUpgrade** (прошивка отладчика на плате устарела): **Open in update mode** →
   **Upgrade** → дождаться окончания, плату в это время не отключать → закрыть окно, переподключить
   USB-кабель и снова Debug As. Это нужно сделать один раз.
4. Откроется режим отладки, программа остановится в начале `main`. **Resume (F8)** — программа пошла, жми синюю кнопку.
5. **Регистры** (пункт 2 хода работы): Window → Show View → **SFRs** → GPIOD → ODR / IDR. На паузе (Suspend) видно, какие биты выставлены.
6. Просто прошить без отладки: Run As → STM32 C/C++ Application. После прошивки можно нажать чёрную кнопку RESET.
7. **Значения переменных во время работы** (без паузы): Window → Show View → **Live Expressions** →
   «Add new expression» → имя глобальной переменной (например `seconds`). Значения обновляются на лету.

## 7. Пример из методички (задание 1 каждой лабы)

В одном проекте не может быть двух функций `main`, поэтому пример прошивается вместо своей программы:

1. Скопировать `labN/example_main.c` в папку `Src` проекта, в CubeIDE нажать **F5**.
2. Правый клик по `Src/main.c` → **Resource Configurations → Exclude from Build…** → отметить Debug и Release → OK.
3. Debug As → STM32 C/C++ Application, Resume (F8), проверить и сфотографировать.
4. Вернуть свою программу: правый клик по `example_main.c` → **Delete**; правый клик по `main.c` →
   Resource Configurations → Exclude from Build… → снять обе галочки. Пересобрать и прошить.

## Частые ошибки

| Сообщение | Что делать |
|---|---|
| `Please select first the target STM32F4xx device` | Не добавлен define `STM32F40_41xxx` или добавлен только для одной конфигурации (шаг 5) |
| `undefined reference to 'GPIO_Init'` (или другая функция SPL) | В `Src/` нет нужного `.c` из SPL |
| `multiple definition of 'Reset_Handler'` / `g_pfnVectors` | Не удалён старый `startup_stm32f407vgtx.s` |
| `ST-Link Server is required to launch the debug session` | Не установлен пакет ST-LINK Server (см. шаг 1). Обходной путь: Run → Debug Configurations → вкладка Debugger → Debug probe: **ST-LINK (OpenOCD)** |
| `No ST-LINK detected` | Кабель не в том разъёме (нужен mini-USB сверху), кабель без передачи данных, или плата занята другой программой |
| Светодиоды не реагируют | Проверь `VARIANT` и `USE_BUTTON` в `main.c`, нажми RESET |
