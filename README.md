# uStepper STM32 Arduino Board Package

Arduino board support package for uStepper STM32 boards. It is based on
[stm32duino/Arduino_Core_STM32](https://github.com/stm32duino/Arduino_Core_STM32);
all credit for the underlying core goes to the stm32duino team.

## Installation

1. In Arduino IDE open **File -> Preferences** and add this URL to
   **Additional Boards Manager URLs**:

   ```
   https://raw.githubusercontent.com/uStepper/uStepperSTM32Hardware/master/package.json
   ```

2. Open **Tools -> Board -> Boards Manager**, search for **uStepper STM32
   boards**, and install the package.
3. Select the uStepper board under **Tools -> Board**.
4. Under **Tools -> Upload method**, choose **HID Bootloader 2.2** for
   touchless USB uploads (the sketch must call `Serial.begin(...)`).

Boards still running the original ST DFU-only firmware need the HID bootloader
provisioned once. See `extras/hid_bootloader` for the binary and flashing
instructions. Holding **boot** and pressing **reset** always enters the ST ROM
DFU bootloader for recovery with STM32CubeProgrammer.

## Included changes for uStepper

- **uStepper S32 board variant and linker script:** flash sector 5 is reserved
  for encoder calibration (`0x0803F800`), so application code cannot overlap the
  calibration record.
- **Bundled Modbus library:** `ModbusRTU` detects cores providing `baudRate()`
  and applies `setBaudrate()`; otherwise call `setBaudrate()` explicitly as
  documented in the uStepper S32 library.

## Related repositories

- [uStepper S32 library](https://github.com/uStepper/uStepperS32)
- [uStepper S32 WiFi Shield](https://github.com/uStepper/uStepperS32WiFiShield)
