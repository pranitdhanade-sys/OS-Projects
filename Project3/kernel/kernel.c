#include <stdint.h>

volatile uint16_t* vga = (uint16_t*)0xB8000;

void kernel_main()
{
    const char* msg = "Professional Kernel Started";

    for(int i = 0; msg[i] != '\0'; i++)
    {
        vga[i] = (0x07 << 8) | msg[i];
    }

    while(1);
}