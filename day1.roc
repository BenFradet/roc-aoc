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

dict_file! = |path| {
	reader = File.open_reader!(path)?
	dict = reader.lines().fold!(
		Ok(Dict.empty()),
		|d, result| {
			nr = result?
      match d {
        Ok(dct) => Ok(dct.update(nr, add_occ))
        _ => d
      }
		},
	)
	dict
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
