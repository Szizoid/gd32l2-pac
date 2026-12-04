# gd32l2-pac

[English](#english) · [Русский](#русский)

---

## English

Rust peripheral access crate (PAC) for GigaDevice GD32L2 microcontrollers, under development with generative AI. The first target is the GD32L233RCT6 (Cortex-M23).

> **Work in progress.** Enable the `gd32l233` feature for the register API and add `rt` for interrupt integration with `cortex-m-rt`. The register definitions have yet to be verified on hardware.

This project is inspired by [gd32-rs](https://github.com/gd32-rust/gd32-rs). The PAC is generated from patched CMSIS-SVD files with `svd2rust`.

### Chip and features

| Feature | Purpose |
| --- | --- |
| `gd32l233` | Register API for GD32L233. Development targets the GD32L233RCT6. |
| `rt` | Interrupt vector integration with `cortex-m-rt`. |
| `critical-section` | Enables `Peripherals::take()`. The firmware supplies a critical-section implementation. |

### Example

The crate is available from GitHub during development. For the example below, use the Cortex-M critical-section implementation if your firmware does not already provide one.

```toml
[dependencies]
gd32l2-pac = { git = "https://github.com/Szizoid/gd32l2-pac", features = ["gd32l233", "critical-section"] }
cortex-m = { version = "0.7.7", features = ["critical-section-single-core"] }
```

This function takes the peripheral singleton, enables the GPIOA clock, and reads the input register.

```rust
use gd32l2_pac::gd32l233::Peripherals;

fn read_gpioa() -> Option<u32> {
    let dp = Peripherals::take()?;
    dp.rcu.ahben().modify(|_, w| w.paen().enabled());
    Some(dp.gpioa.istat().read().bits())
}
```

### Register coverage

The generated API includes clock and power control, Flash, GPIO, interrupts and DMA, serial interfaces, timers and watchdogs, ADC and DAC, analog comparators and voltage reference, RTC, clock trimming, USB device registers, segment LCD, TRNG, and the cryptographic accelerator. Register-level patches cover typed configuration and flag access. The USB API exposes controller and endpoint registers. USB packet-memory management belongs in the driver.

### Linking an application

Enable `gd32l233` and `rt`, use `cortex-m-rt`, and build for `thumbv8m.base-none-eabi` with `-Tlink.x`. Put `memory.x` on the linker search path in your application. For the GD32L233RCT6, use 256 KiB of Flash at `0x08000000` and 32 KiB of SRAM at `0x20000000`. The PAC supplies `device.x` and the device interrupt table. See the [CI firmware fixture](https://github.com/Szizoid/gd32l2-pac/tree/main/.github/package-smoke) for a complete minimal example.

CI builds the crate archive, links that firmware against its contents, and checks the USART0 and default-handler entries in the ELF vector table. The register definitions are still awaiting hardware validation. Open register questions include the EXTI trigger and pending bits for lines 18 and 20, the DMAMUX request-ID width, and the ADC injected-conversion fields. See the [GD32L23x user manual](https://www.gd32mcu.com/data/documents/userManual/GD32L23x_User_Manual_Rev2.6.pdf) and [GD32L233 errata](https://www.gd32mcu.com/download/down/document_id/419/path_type/1).

### Regenerating the PAC

The original `svd/vendor/GD32L23x.svd` comes from [GigaDevice's GD32L23x Device Family Pack 1.0.3](https://www.keil.arm.com/packs/gd32l23x_dfp-gigadevice/versions/).

Run `make generate` with `svdtools` 0.5.0, `svd2rust` 0.37.1 and `rustfmt`. The build normalizes vendor XML access values in `target/generate/`, applies `devices/gd32l233.yaml`, then regenerates the Rust sources in `src/`. `make check` also checks the result for `thumbv8m.base-none-eabi`.

## Русский

Rust-крейт для доступа к периферии (PAC) микроконтроллеров GigaDevice GD32L2. Библиотека создаётся с помощью генеративного ИИ. Первая целевая модель — GD32L233RCT6 (Cortex-M23).

> **В разработке.** Включи feature `gd32l233` для доступа к регистрам и `rt` для интеграции прерываний с `cortex-m-rt`. Определения регистров ещё предстоит проверить на железе.

Проект вдохновлён [gd32-rs](https://github.com/gd32-rust/gd32-rs). PAC генерируется из CMSIS-SVD с патчами через `svd2rust`.

### Микроконтроллер и фичи

| Фича | Назначение |
| --- | --- |
| `gd32l233` | Доступ к регистрам GD32L233. Разработка ориентирована на GD32L233RCT6. |
| `rt` | Интеграция таблицы прерываний с `cortex-m-rt`. |
| `critical-section` | Включает `Peripherals::take()`. Реализацию критической секции подключает прошивка. |

### Пример

На этапе разработки крейт можно подключить из GitHub. Для примера ниже подойдёт реализация критических секций из `cortex-m`, если в прошивке ещё нет своей.

```toml
[dependencies]
gd32l2-pac = { git = "https://github.com/Szizoid/gd32l2-pac", features = ["gd32l233", "critical-section"] }
cortex-m = { version = "0.7.7", features = ["critical-section-single-core"] }
```

Функция однократно получает доступ к периферии, включает тактирование GPIOA и читает входной регистр.

```rust
use gd32l2_pac::gd32l233::Peripherals;

fn read_gpioa() -> Option<u32> {
    let dp = Peripherals::take()?;
    dp.rcu.ahben().modify(|_, w| w.paen().enabled());
    Some(dp.gpioa.istat().read().bits())
}
```

### Покрытие регистров

В PAC доступны тактирование и питание, Flash, GPIO, прерывания и DMA, последовательные интерфейсы, таймеры и watchdog, АЦП и ЦАП, компараторы и опорное напряжение, RTC, подстройка частоты, регистры USB Device, сегментный ЖК-контроллер, TRNG и криптоускоритель. Патчи добавляют типизированные настройки и уточняют доступ к флагам. PAC предоставляет регистры USB-контроллера и конечных точек. Память пакетов настраивает USB-драйвер.

### Линковка приложения

Включи `gd32l233` и `rt`, подключи `cortex-m-rt` и собирай приложение для `thumbv8m.base-none-eabi` с `-Tlink.x`. Добавь `memory.x` приложения в путь поиска линковщика. Для GD32L233RCT6 укажи 256 КиБ Flash по адресу `0x08000000` и 32 КиБ SRAM по адресу `0x20000000`. PAC предоставляет `device.x` и таблицу прерываний микроконтроллера. Полный минимальный пример есть в [проекте прошивки для CI](https://github.com/Szizoid/gd32l2-pac/tree/main/.github/package-smoke).

CI собирает архив крейта, линкует прошивку с его содержимым и сверяет записи USART0 и обработчика по умолчанию в таблице векторов ELF. Определения регистров ещё предстоит проверить на плате. Открытые вопросы касаются битов триггера и ожидания для линий EXTI 18 и 20, ширины идентификатора запроса DMAMUX и полей инжектированных преобразований ADC. См. [руководство GD32L23x](https://www.gd32mcu.com/data/documents/userManual/GD32L23x_User_Manual_Rev2.6.pdf) и [errata GD32L233](https://www.gd32mcu.com/download/down/document_id/419/path_type/1).

### Генерация PAC

Исходный `svd/vendor/GD32L23x.svd` взят из [пакета GigaDevice GD32L23x_DFP 1.0.3](https://www.keil.arm.com/packs/gd32l23x_dfp-gigadevice/versions/).

Для `make generate` нужны `svdtools` 0.5.0, `svd2rust` 0.37.1 и `rustfmt`. Сборка исправляет нестандартные значения доступа в копии XML в `target/generate/`, применяет `devices/gd32l233.yaml` и обновляет сгенерированный Rust-код в `src/`. `make check` также проверяет сборку для `thumbv8m.base-none-eabi`.
