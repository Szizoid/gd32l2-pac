# gd32l2-pac

[English](#english) · [Русский](#русский)

---

## English

Rust peripheral access crate (PAC) for GigaDevice GD32L2 microcontrollers, under development with generative AI. The first target is the GD32L233RCT6 (Cortex-M23).

> **Work in progress.** Enable the `gd32l233` feature for the register API and add `rt` for interrupt integration with `cortex-m-rt`. The register definitions have yet to be verified on hardware.

This project is inspired by [gd32-rs](https://github.com/gd32-rust/gd32-rs). The PAC is generated from patched CMSIS-SVD files with `svd2rust`.

### Regenerating the PAC

The original `svd/vendor/GD32L23x.svd` comes from [GigaDevice's GD32L23x Device Family Pack 1.0.3](https://www.keil.arm.com/packs/gd32l23x_dfp-gigadevice/versions/).

Run `make generate` with `svdtools` 0.5.0, `svd2rust` 0.37.1 and `rustfmt`. The build normalizes vendor XML access values in `target/generate/`, applies `devices/gd32l233.yaml`, then regenerates the Rust sources in `src/`. `make check` also checks the result for `thumbv8m.base-none-eabi`.

## Русский

Rust-крейт для доступа к периферии (PAC) микроконтроллеров GigaDevice GD32L2. Библиотека создаётся с помощью генеративного ИИ. Первая целевая модель — GD32L233RCT6 (Cortex-M23).

> **В разработке.** Включи feature `gd32l233` для доступа к регистрам и `rt` для интеграции прерываний с `cortex-m-rt`. Определения регистров ещё предстоит проверить на железе.

Проект вдохновлён [gd32-rs](https://github.com/gd32-rust/gd32-rs). PAC генерируется из CMSIS-SVD с патчами через `svd2rust`.

### Генерация PAC

Исходный `svd/vendor/GD32L23x.svd` взят из [пакета GigaDevice GD32L23x_DFP 1.0.3](https://www.keil.arm.com/packs/gd32l23x_dfp-gigadevice/versions/).

Для `make generate` нужны `svdtools` 0.5.0, `svd2rust` 0.37.1 и `rustfmt`. Сборка исправляет нестандартные значения доступа в копии XML в `target/generate/`, применяет `devices/gd32l233.yaml` и обновляет сгенерированный Rust-код в `src/`. `make check` также проверяет сборку для `thumbv8m.base-none-eabi`.
