app [main!] {
	cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
	roc: "0.1.0",
}

import cli.File
import cli.Path
import cli.Stdout
import cli.Stderr

indexes = Dict.from_list([('r', 0), ('o', 1), ('y', 2), ('g', 3), ('b', 4), ('v', 5)])

indexes_sorted = Dict.from_list([('r', 0), ('v', 1), ('b', 2), ('g', 3), ('y', 4), ('o', 5)])

get_distance = |current_idx, next_index| {
	if current_idx == next_index {
		6
	} else {
		d = next_index - current_idx
		if d < 0 {
			6 + d
		} else {
			d
		}
	}
}

distance! = |current_char, next_char| {
	match (indexes.get(current_char), indexes.get(next_char)) {
		(Ok(ci), Ok(ni)) => Ok(get_distance(ci, ni))
		(Err(e), _) => Err(e)
		(_, Err(e)) => Err(e)
	}
}

sort = |a, b| {
	if a == b {
		Same
	} else {
		ai = indexes_sorted.get(a) ?? 0
		bi = indexes_sorted.get(b) ?? 0
		if ai < bi {
			Before
		} else {
			After
		}
	}
}

dist! = |acc, next_char| {
	(current_char, distance) = acc?
	if current_char == next_char {
		Ok((current_char, distance + 6))
	} else {
		d = distance!(current_char, next_char)?
		Ok((next_char, distance + d))
	}
}

run! = |args| {
	first_arg = List.get(args, 0) ? |_| ZeroArgsGiven
	path = Path.from_os_str(first_arg)
	reader = File.open_reader!(path) ? |err| FileReadFailed(first_arg, err)
	first_line = reader.read_line!() ? |err| FileReadFailed(first_arg, err)
	cs = first_line.to_utf8()
	p1 = cs.fold(Ok(('r', 0)), dist!)
	_ = Stdout.line!("${p1 |> Str.inspect}")
	p2 = cs.sort_with(sort).fold(Ok(('r', 0)), dist!)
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

# no failure report
expect {
	t1 = "roygbv".to_utf8().fold(Ok(('r', 0)), dist!)
	t2 = "vbgyor".to_utf8().fold(Ok(('r', 0)), dist!)
	t3 = "vvvvvv".to_utf8().fold(Ok(('r', 0)), dist!)
	t1 == Ok(('v', 11)) and t2 == Ok(('r', 30)) and t3 == Ok(('v', 35))
}
