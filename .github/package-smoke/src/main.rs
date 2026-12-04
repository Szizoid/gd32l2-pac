#![no_std]
#![no_main]

use core::panic::PanicInfo;
use cortex_m_rt::entry;
use gd32l2_pac::gd32l233::{Peripherals, interrupt};

#[entry]
fn main() -> ! {
    let peripherals = Peripherals::take().unwrap();
    peripherals.rcu.ahben().modify(|_, w| w.paen().enabled());
    loop {
        cortex_m::asm::wfi();
    }
}

#[interrupt]
fn USART0() {
    cortex_m::asm::nop();
}

#[panic_handler]
fn panic(_: &PanicInfo<'_>) -> ! {
    loop {
        cortex_m::asm::bkpt();
    }
}
