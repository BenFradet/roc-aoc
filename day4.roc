app [main!] {
	cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
	roc: "0.1.0",
}

import cli.File
import cli.Path
import cli.Stdout
import cli.Stderr

sized : List(U8), U64 -> Bool
sized = |barcode, size| {
	is : List(U64)
	is = (0..<size).iter().collect()
	is.all(
		|i| {
			colours : List(U8)
			colours = barcode.sublist({ start: i, len: barcode.len() }).iter().step_by(size).keep_if(|c| c != '?').collect()
			match colours.get(0) {
				Ok(item) => colours.all(|c| c == item)
				_ => True
			}
		},
	)
}

solve_barcode : List(U8) -> U64
solve_barcode = |barcode| {
  sizes : List(U64)
  sizes = (1..<barcode.len()).iter().collect()
  sizes.find_first(|size| sized(barcode, size)) ?? barcode.len()
}

parse_barcodes! = |lines| {
	lines.fold!(
		Ok([]),
		|a, r| {
			str = r?
			match a {
				Ok(arrs) => Ok(arrs.append(str.to_utf8()))
				_ => a
			}
		},
	)
}

parse_one_barcode! = |lines| {
	lines.fold!(
		Ok([]),
		|a, r| {
			str = r?
			match a {
				Ok(arrs) => Ok(arrs.concat(str.to_utf8()))
				_ => a
			}
		},
	)
}

run! = |args| {
	first_arg = List.get(args, 0) ? |_| ZeroArgsGiven
	path = Path.from_os_str(first_arg)
	reader = File.open_reader!(path) ? |err| FileReadFailed(first_arg, err)
	barcodes = parse_barcodes!(reader.lines())?
  p1 = barcodes.map(solve_barcode).sum()
	_ = Stdout.line!("${p1 |> Str.inspect}")
	reader2 = File.open_reader!(path) ? |err| FileReadFailed(first_arg, err)
  barcode = parse_one_barcode!(reader2.lines())?
  p2 = solve_barcode(barcode)
	Stdout.line!("${p2 |> Str.inspect}")
}

main! = |args| {
	match run!(args) {
		Ok(_) => Ok({})
		Err(ZeroArgsGiven) => {
			_ = Stderr.line!("expected 1 arg, got none")
			Err(Exit(1))
		}
		Err(err) => Err(err)
	}
}
