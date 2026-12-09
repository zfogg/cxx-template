use std::env;

fn main() {
    println!("cargo:rerun-if-env-changed=CXX_TEMPLATE_LIB_DIR");
    println!("cargo:rerun-if-env-changed=CXX_TEMPLATE_LINK");
    let dir = env::var("CXX_TEMPLATE_LIB_DIR")
        .expect("Set CXX_TEMPLATE_LIB_DIR to the installed native library directory");
    println!("cargo:rustc-link-search=native={dir}");
    let linkage = env::var("CXX_TEMPLATE_LINK").unwrap_or_else(|_| "static".into());
    match linkage.as_str() {
        "static" => {
            let name = if env::var("CARGO_CFG_TARGET_OS").unwrap() == "windows" {
                "cxx-template-static"
            } else {
                "cxx-template"
            };
            println!("cargo:rustc-link-lib=static={name}");
        }
        "shared" => println!("cargo:rustc-link-lib=dylib=cxx-template"),
        _ => panic!("CXX_TEMPLATE_LINK must be static or shared"),
    }
}
