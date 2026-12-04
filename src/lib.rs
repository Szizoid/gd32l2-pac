#![no_std]

#[cfg(feature = "gd32l233")]
mod generic;
#[cfg(feature = "gd32l233")]
pub use generic::*;

#[cfg(feature = "gd32l233")]
#[allow(non_camel_case_types)]
pub mod gd32l233;
