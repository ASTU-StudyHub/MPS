/*
 * Лабораторная работа №1.
 * Создание проекта в среде разработки. Использование портов ввода/вывода.
 *
 * Плата: STM32F4 Discovery (STM32F407VG), библиотека SPL.
 *
 * Задание (табл. 3.1 методички): включать/выключать пользовательские
 * светодиоды платы в порядке, заданном вариантом.
 * Светодиоды нумеруются по их номерам в порту D:
 *   1 - PD12 (LD4, зелёный)
 *   2 - PD13 (LD3, оранжевый)
 *   3 - PD14 (LD5, красный)
 *   4 - PD15 (LD6, синий)
 *
 * Как работает программа:
 *   каждое нажатие кнопки USER (синяя, PA0) делает один шаг;
 *   шаги 1..4 - светодиоды по очереди загораются в порядке варианта,
 *   шаги 5..8 - гаснут в том же порядке, затем цикл повторяется.
 *   Если USE_BUTTON = 0, шаги выполняются сами, с паузой STEP_DELAY.
 */

#include "stm32f4xx.h"
#include "stm32f4xx_rcc.h"
#include "stm32f4xx_gpio.h"

/* ===================== Настройки ===================== */

#define VARIANT     7       /* номер своего варианта, 1..10 */
#define USE_BUTTON  1       /* 1 - шаг по кнопке, 0 - шаги автоматически */

#define DEBOUNCE_DELAY  50000UL     /* пауза от дребезга кнопки */
#define STEP_DELAY      3000000UL   /* пауза между шагами в автоматическом режиме */

/* ===================================================== */

#if (VARIANT < 1) || (VARIANT > 10)
#error "VARIANT должен быть от 1 до 10"
#endif

/* Таблица 3.1: порядок включения светодиодов (номера 1..4) для каждого варианта */
static const uint8_t variants[10][4] = {
    {1, 2, 3, 4},   /* вариант 1  */
    {2, 1, 3, 4},   /* вариант 2  */
    {2, 3, 1, 4},   /* вариант 3  */
    {2, 3, 4, 1},   /* вариант 4  */
    {2, 4, 3, 1},   /* вариант 5  */
    {4, 2, 1, 3},   /* вариант 6  */
    {3, 4, 2, 1},   /* вариант 7  */
    {4, 3, 1, 2},   /* вариант 8  */
    {4, 1, 3, 2},   /* вариант 9  */
    {1, 4, 2, 3},   /* вариант 10 */
};

/* Номер светодиода (1..4) -> вывод порта D */
static const uint16_t ledPin[4] = {
    GPIO_Pin_12,    /* 1 - зелёный   */
    GPIO_Pin_13,    /* 2 - оранжевый */
    GPIO_Pin_14,    /* 3 - красный   */
    GPIO_Pin_15,    /* 4 - синий     */
};

#define LED_ALL  (GPIO_Pin_12 | GPIO_Pin_13 | GPIO_Pin_14 | GPIO_Pin_15)

/* Программная задержка. volatile не даёт компилятору выбросить пустой цикл
 * при включённой оптимизации. Длительность зависит от частоты ядра,
 * поэтому значения подбираются экспериментально. */
static void Delay(volatile uint32_t nCount)
{
    while (nCount--) {
    }
}

#if USE_BUTTON
/* Кнопка USER на Discovery подключена к PA0 и к питанию:
 * нажата - на входе 1, отпущена - 0 (на плате стоит резистор к земле). */
static uint8_t ButtonPressed(void)
{
    return GPIO_ReadInputDataBit(GPIOA, GPIO_Pin_0) == Bit_SET;
}

/* Ждать одно нажатие кнопки (нажали и отпустили) с защитой от дребезга */
static void WaitButtonClick(void)
{
    for (;;) {
        while (!ButtonPressed()) {          /* ждём нажатия */
        }
        Delay(DEBOUNCE_DELAY);
        if (ButtonPressed()) {              /* после паузы всё ещё нажата - это не дребезг */
            break;
        }
    }
    while (ButtonPressed()) {               /* ждём отпускания */
    }
    Delay(DEBOUNCE_DELAY);
}
#endif

static void GPIO_Config(void)
{
    GPIO_InitTypeDef gpio;

    /* Включаем тактирование портов A (кнопка) и D (светодиоды) */
    RCC_AHB1PeriphClockCmd(RCC_AHB1Periph_GPIOA | RCC_AHB1Periph_GPIOD, ENABLE);

    /* PA0 - вход без подтяжки (внешний резистор уже есть на плате) */
    GPIO_StructInit(&gpio);
    gpio.GPIO_Pin  = GPIO_Pin_0;
    gpio.GPIO_Mode = GPIO_Mode_IN;
    gpio.GPIO_PuPd = GPIO_PuPd_NOPULL;
    GPIO_Init(GPIOA, &gpio);

    /* PD12..PD15 - двухтактные (push-pull) выходы */
    gpio.GPIO_Pin   = LED_ALL;
    gpio.GPIO_Mode  = GPIO_Mode_OUT;
    gpio.GPIO_OType = GPIO_OType_PP;
    gpio.GPIO_Speed = GPIO_Speed_2MHz;      /* для светодиодов высокая скорость не нужна */
    gpio.GPIO_PuPd  = GPIO_PuPd_NOPULL;
    GPIO_Init(GPIOD, &gpio);

    GPIO_ResetBits(GPIOD, LED_ALL);         /* все светодиоды выключены */
}

int main(void)
{
    const uint8_t *order = variants[VARIANT - 1];
    uint8_t step = 0;                       /* 0..3 - включение, 4..7 - выключение */

    GPIO_Config();

    while (1) {
#if USE_BUTTON
        WaitButtonClick();
#else
        Delay(STEP_DELAY);
#endif
        if (step < 4) {
            GPIO_SetBits(GPIOD, ledPin[order[step] - 1]);
        } else {
            GPIO_ResetBits(GPIOD, ledPin[order[step - 4] - 1]);
        }
        step = (step + 1) % 8;
    }
}
