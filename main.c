#include "ch32fun.h"
#include <stdio.h>

// We'll blink the LED on pin PD0 (adjust this pin if your board uses a different pin)
#define LED_PIN PD0

int main()
{
    // Initialize system clock and peripherals
    SystemInit();

    // Enable clocks for GPIO ports
    funGpioInitAll();

    // Configure the LED pin as output (10MHz push-pull)
    funPinMode(LED_PIN, GPIO_Speed_10MHz | GPIO_CNF_OUT_PP);

    while (1)
    {
        // Turn the LED on
        funDigitalWrite(LED_PIN, FUN_HIGH);
        Delay_Ms(250);

        // Turn the LED off
        funDigitalWrite(LED_PIN, FUN_LOW);
        Delay_Ms(250);
    }
}
