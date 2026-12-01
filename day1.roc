app [main!] {
	cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
	roc: "0.1.0",
}

import cli.File
import cli.Path
import cli.Stdout
import cli.Stderr

lines = |reader| Stream.custom(
	Reading(reader),
	Err(Unknown),
	|state| match state {
		Finished => Err(NoMore)
		Reading(current) => match current.read_line!() {
			Ok(line) => Ok((Ok(line), Reading(current)))
			Err(EndOfInput) => Err(NoMore)
			Err(err) => Ok((Err(err), Finished))
		}
	},
)

add_occ = |nr| match nr {
	Err(Missing) => Ok(1)
	Ok(count) => Ok(count + 1)
}

# couldn't make the fold work
dict_file! = |path| {
	reader = File.open_reader!(path)?
	var $dict = Dict.empty()
	for! result in reader.lines() {
		nr = result?
		$dict = Dict.update($dict, nr, add_occ)
	}
	Ok($dict)
	# Ok(Stream.fold!(line_stream, Dict.empty, |dict, nr| dict.update(nr, add_occ)))
}

run! = |args| {
	first_arg = List.get(args, 0) ? |_| ZeroArgsGiven
	path = Path.from_os_str(first_arg)
	dict = dict_file!(path)?
	for entry in dict.to_list().sort_by(|t| t.1).take_first(3) {
		_ = Stdout.line!("${entry |> Str.inspect}")
	}
  Ok({})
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
