/*
 * Пример программы из методических указаний (лабораторная работа №1).
 * Переключает светодиод LD3 (оранжевый, PD13) при нажатии кнопки USER (PA0).
 *
 * Код взят из методички без изменений логики, только отформатирован
 * (в методичке у второго комментария опечатка: «входа» вместо «выхода»).
 *
 * Нужен для задания 1 хода работы: временно замените им Src/main.c
 * в проекте CubeIDE, прошейте плату и проверьте работу. Потом верните
 * main.c индивидуального задания.
 *
 * Чего ожидать: кнопка на плате при нажатии даёт 1, а пример ждёт 0,
 * поэтому светодиод переключается в момент ОТПУСКАНИЯ кнопки
 * (и один раз сразу после запуска).
 */

#include "stm32f4xx.h"
#include "stm32f4xx_rcc.h"
#include "stm32f4xx_gpio.h"

void Delay(uint32_t nCount)
{
    while (nCount--)
    {
    }
}

int main(void)
{
    GPIO_InitTypeDef gpioConf;

    // инициализация входа, подключенного к кнопке
    RCC_AHB1PeriphClockCmd(RCC_AHB1Periph_GPIOA, ENABLE);
    gpioConf.GPIO_Pin  = GPIO_Pin_0;
    gpioConf.GPIO_Mode = GPIO_Mode_IN;
    GPIO_Init(GPIOA, &gpioConf);

    RCC_AHB1PeriphClockCmd(RCC_AHB1Periph_GPIOD, ENABLE);
    // инициализация выхода, подключенного к светодиоду
    gpioConf.GPIO_Pin   = GPIO_Pin_13;
    gpioConf.GPIO_Mode  = GPIO_Mode_OUT;
    gpioConf.GPIO_Speed = GPIO_Speed_100MHz;
    gpioConf.GPIO_OType = GPIO_OType_PP;
    gpioConf.GPIO_PuPd  = GPIO_PuPd_NOPULL;
    GPIO_Init(GPIOD, &gpioConf);

    while (1) {
        if (GPIO_ReadInputDataBit(GPIOA, GPIO_Pin_0) == 0) {
            if (GPIO_ReadOutputDataBit(GPIOD, GPIO_Pin_13))
                GPIO_ResetBits(GPIOD, GPIO_Pin_13);
            else
                GPIO_SetBits(GPIOD, GPIO_Pin_13);
            Delay(5000);
            while (GPIO_ReadInputDataBit(GPIOA, GPIO_Pin_0) == 0);
            Delay(5000);
        }
    }
}
