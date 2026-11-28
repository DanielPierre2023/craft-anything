//! Windows only: embed the app icon and version info (VERSIONINFO) into `add-craft.exe`.
//!
//! On every other target this does nothing. A missing resource compiler is a warning, so a
//! cross-compile from macOS or Linux still links, unless `ADD_CRAFT_REQUIRE_WINRES=1` (set by
//! the release workflow) turns it into an error.

fn main() {
    println!("cargo:rerun-if-changed=build.rs");
    println!("cargo:rerun-if-changed=../../assets/app-icon/add-craft.ico");
    println!("cargo:rerun-if-env-changed=ADD_CRAFT_REQUIRE_WINRES");
    if std::env::var("CARGO_CFG_TARGET_OS").as_deref() != Ok("windows") {
        return;
    }
    let mut res = winresource::WindowsResource::new();
    res.set_icon("../../assets/app-icon/add-craft.ico")
        .set("ProductName", "ADD Craft")
        .set("FileDescription", "ADD Craft: find out how any software works")
        .set("LegalCopyright", "Copyright (c) the ArtCraft Team and the Craft Anything contributors; modifications (c) 2026 ADD Individual Solutions Ltd. MIT OR Apache-2.0.")
        .set("OriginalFilename", "add-craft.exe")
        .set("InternalName", "add-craft");
    if let Err(e) = res.compile() {
        if std::env::var_os("ADD_CRAFT_REQUIRE_WINRES").is_some() {
            println!("cargo::error=embedding Windows resources failed: {e}");
            return;
        }
        println!("cargo:warning=add-craft.exe built without icon/version resources: {e}");
    }
}
