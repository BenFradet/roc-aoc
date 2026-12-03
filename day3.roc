app [main!] {
	cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
	roc: "0.1.0",
}

import cli.File
import cli.Path
import cli.Stdout
import cli.Stderr

parse_grid! = |lines| {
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

count_squares = |grid| {
	poss = grid.fold_with_index(
		Set.empty(),
		|positions, row, i| {
			row.fold_with_index(
				positions,
				|inner_positions, c, j| {
					if c == '#' {
						inner_positions.insert((i, j))
					} else {
						inner_positions
					}
				},
			)
		},
	)

	poss.fold(
		(0, 0),
		|(answer1, answer2), (i0, j0)| {
			poss.fold(
				(answer1, answer2),
				|(inner_answer1, inner_answer2), (i1, j1)| {
					di : I32
					di = i1.to_i32_wrap() - i0.to_i32_wrap()
					dj : I32
					dj = j1.to_i32_wrap() - j0.to_i32_wrap()
					(i2, j2) = (i1.to_i32_wrap() + dj, j1.to_i32_wrap() - di)
					(i3, j3) = (i2.to_i32_wrap() - di, j2.to_i32_wrap() - dj)

					if i0 <= i1 and j0 < j1 and poss.contains((i2.to_u64_wrap(), j2.to_u64_wrap())) and poss.contains((i3.to_u64_wrap(), j3.to_u64_wrap())) {
						ia2 = inner_answer2 + 1
						ia1 = if i0 == i1 {
							inner_answer1 + 1
						} else {
							inner_answer1
						}
						(ia1, ia2)
					} else {
						(inner_answer1, inner_answer2)
					}
				},
			)
		},
	)
}

run! = |args| {
	first_arg = List.get(args, 0) ? |_| ZeroArgsGiven
	path = Path.from_os_str(first_arg)
	reader = File.open_reader!(path) ? |err| FileReadFailed(first_arg, err)
	grid = parse_grid!(reader.lines())?
	res = count_squares(grid)
	Stdout.line!("${res |> Str.inspect}")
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

expect {
	res = count_squares([['#', '.', '.', '#'], ['.', '.', '.', '.'], ['.', '.', '.', '.'], ['#', '.', '.', '#']])
	res == (1, 1)
}
