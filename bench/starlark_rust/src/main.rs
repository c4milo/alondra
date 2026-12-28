//! Runs one Starlark file with starlark-rust, as `bench/run_file.zig` does with alondra. With
//! `--times <n>` it runs the file that many times, each in an empty module, and writes the shortest time.
use starlark::environment::{Globals, Module};
use starlark::eval::Evaluator;
use starlark::syntax::{AstModule, Dialect};
use std::time::Instant;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let mut path = None;
    let mut times = 1;
    let mut arguments = std::env::args().skip(1);
    while let Some(argument) = arguments.next() {
        if argument == "--times" {
            times = arguments.next().ok_or("--times needs a number")?.parse()?;
        } else {
            path = Some(argument);
        }
    }
    let path = path.ok_or("no file")?;
    let source = std::fs::read_to_string(&path)?;
    let globals = Globals::extended_internal();
    let mut shortest = u128::MAX;
    for _ in 0..times {
        let start = Instant::now();
        let file = AstModule::parse(&path, source.clone(), &Dialect::Extended).map_err(|error| error.to_string())?;
        Module::with_temp_heap(|module| {
            let mut evaluator = Evaluator::new(&module);
            evaluator.eval_module(file, &globals).map(|_| ()).map_err(|error| error.to_string())
        })?;
        shortest = shortest.min(start.elapsed().as_nanos());
    }
    if times > 1 {
        eprintln!("{shortest} ns");
    }
    Ok(())
}
