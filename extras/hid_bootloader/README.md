# uStepper S32 HID bootloader

This folder contains the USB HID bootloader for the uStepper S32 (STM32F401CC),
the binary to flash it, and the modified source files used to build it.

With this bootloader installed, sketches are uploaded from the Arduino IDE
without pressing the `boot` and `reset` switches.

| Item | Value |
| --- | --- |
| Base source | [Serasidis/STM32_HID_Bootloader](https://github.com/Serasidis/STM32_HID_Bootloader) 2.2.2 (`bootloader/F4`) |
| MCU | STM32F401CC (STM32F401xC, 256 KB flash / 64 KB RAM) |
| Bootloader | `hid_bootloader_uStepperS32_F401CC.bin`, 16064 bytes |
| Bootloader address | `0x08000000` (first 16 KB sector) |
| Application address | `0x08004000` |
| USB IDs | `1209:BEBA` (STM32duino HID bootloader) |
| Clock | HSE 20 MHz -> SYSCLK 84 MHz, USB 48 MHz |
| Status LED | PC13 (green LED) |
| Reset magic | RTC backup register DR4, value `0x424C` (`BL_HID` in the Arduino core) |

The bootloader stays in HID mode when the application sets the `0x424C` RTC
backup magic, or when no plausible application vector table is found at
`0x08004000`. Otherwise it starts the application.

## Flashing the bootloader (one time per board)

The ST ROM DFU bootloader can always be entered with the buttons:

1. Hold **boot**.
2. Press and release **reset**.
3. Release **boot**.

Then flash the bootloader with STM32CubeProgrammer, which is part of the
uStepper STM32 board package installation:

```powershell
& "C:\Program Files\STMicroelectronics\STM32Cube\STM32CubeProgrammer\bin\STM32_Programmer_CLI.exe" `
  -c port=USB1 -e all `
  -w hid_bootloader_uStepperS32_F401CC.bin 0x08000000 -v
```

Press **reset** once the programming has finished. With no valid application in
flash the bootloader stays in HID mode, so the first sketch can be uploaded with
**HID Bootloader 2.2** immediately. (You can also flash an application at
`0x08004000` with STM32CubeProgrammer while the board is in DFU.)

## Using it

In the Arduino IDE select:

- **Tools -> Upload method -> HID Bootloader 2.2**
- the uStepper S32 USB CDC port

Then press **Upload**. No buttons are needed. The sketch must initialize the USB
CDC port (`Serial.begin(...)`), because the upload reset sequence is sent over
that port by `hid-flash`.

The ROM DFU bootloader remains available (boot + reset), so a board can always be
recovered with **STM32CubeProgrammer (DFU)**.

## Rebuilding the bootloader

Clone the upstream bootloader and overlay these files:

```text
bootloader/F4/Src/main.c                  <- src/main.c
bootloader/F4/Inc/main.h                  <- src/main.h
bootloader/F4/Inc/stm32f4xx_hal_conf.h    <- src/stm32f4xx_hal_conf.h
bootloader/F4/Makefile                    <- src/Makefile
bootloader/F4/STM32F401CC_FLASH.ld        <- src/STM32F401CC_FLASH.ld
```

Then add the STM32F401 device header and startup file from the board package:

```text
system/Drivers/CMSIS/Device/ST/STM32F4xx/Include/stm32f401xc.h
  -> bootloader/F4/Drivers/CMSIS/Device/ST/STM32F4xx/Include/stm32f401xc.h

system/Drivers/CMSIS/Device/ST/STM32F4xx/Source/Templates/gcc/startup_stm32f401xc.s
  -> bootloader/F4/startup_stm32f401xc.s
```

Build with the ARM toolchain from the board package (`arm-none-eabi-gcc`), for
example with `make` after putting its `bin` folder on `PATH`:

```text
make -C bootloader/F4 GCC_PATH=<...>/xpack-arm-none-eabi-gcc-10.3.1-2.3/bin
```

The result is `bootloader/F4/build/hid_bootloader.bin`. It must fit in the first
16 KB flash sector (the current build is 16064 bytes).

## Changes vs. the upstream F407 bootloader

- Device changed from STM32F407 to STM32F401xC; F401 linker script, startup file
  and device header.
- Clock changed from the upstream HSE 8 MHz / 72 MHz setup to the uStepper
  20 MHz HSE: PLLM 10, PLLN 168, PLLP 4 (84 MHz), PLLQ 7 (48 MHz USB), flash
  latency 2, voltage scale 2.
- LED moved to PC13; the optional force-boot input is PB2 (pulled up, active low).
- The bootloader stays in HID mode when there is no valid application vector
  table at `0x08004000`, so a blank board enumerates as `1209:BEBA` and can be
  programmed without the ROM DFU.

## License

The bootloader is based on the Serasidis STM32_HID_Bootloader project (MIT) and
the STM32 HAL/CMSIS sources bundled with it. See the upstream project for the
full license texts.
