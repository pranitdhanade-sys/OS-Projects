void kernel_main() {
    char* video = (char*) 0xB8000;

    const char* text = "Hello from C kernel!";

    for (int i = 0; text[i] != '\0'; i++) {
        video[i * 2] = text[i];
        video[i * 2 + 1] = 0x07;
    }

    while (1) {
        __asm__("hlt");
    }
}