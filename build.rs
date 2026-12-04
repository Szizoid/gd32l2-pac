#[cfg(all(feature = "rt", feature = "gd32l233"))]
use std::{env, fs, path::PathBuf};

fn main() -> std::io::Result<()> {
    #[cfg(all(feature = "rt", feature = "gd32l233"))]
    {
        let out_dir = PathBuf::from(env::var_os("OUT_DIR").expect("Cargo sets OUT_DIR"));
        let device = "src/gd32l233/device.x";
        fs::copy(device, out_dir.join("device.x"))?;
        println!("cargo:rustc-link-search={}", out_dir.display());
        println!("cargo:rerun-if-changed={device}");
    }
    println!("cargo:rerun-if-changed=build.rs");
    Ok(())
}
