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

### Генерация PAC

Исходный `svd/vendor/GD32L23x.svd` взят из [пакета GigaDevice GD32L23x_DFP 1.0.3](https://www.keil.arm.com/packs/gd32l23x_dfp-gigadevice/versions/).

Для `make generate` нужны `svdtools` 0.5.0, `svd2rust` 0.37.1 и `rustfmt`. Сборка исправляет нестандартные значения доступа в копии XML в `target/generate/`, применяет `devices/gd32l233.yaml` и обновляет сгенерированный Rust-код в `src/`. `make check` также проверяет сборку для `thumbv8m.base-none-eabi`.
