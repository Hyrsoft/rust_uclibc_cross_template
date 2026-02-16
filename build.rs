use std::env;

fn main() {
    let target = env::var("TARGET").unwrap_or_default();
    
    // 只在交叉编译到 uclibc 目标时链接 auxval_stub
    if target.contains("uclibc") {
        // 获取项目根目录
        let manifest_dir = env::var("CARGO_MANIFEST_DIR").unwrap();
        let stub_dir = format!("{}/uclibc_stub", manifest_dir);
        
        // 使用 link-arg 确保在最后链接，解决链接顺序问题
        println!("cargo:rustc-link-arg=-L{}", stub_dir);
        println!("cargo:rustc-link-arg=-Wl,--push-state,--whole-archive");
        println!("cargo:rustc-link-arg=-lauxval_stub");
        println!("cargo:rustc-link-arg=-Wl,--pop-state");
    }
}
