{
  writeShellApplication,
  python3,
}:

let
  pythonEnv = python3.withPackages (ps: [
    ps.pyyaml
    ps.tomlkit
  ]);
in
writeShellApplication {
  name = "fuck-agents";

  runtimeInputs = [ pythonEnv ];

  text = ''
    exec python3 - "$@" <<'PY'
    from __future__ import annotations

    import argparse
    import os
    import re
    import sys
    import tempfile
    from collections import defaultdict
    from dataclasses import dataclass
    from pathlib import Path
    from typing import Sequence

    import tomlkit
    import yaml
    from yaml.constructor import ConstructorError


    AGENT_NAME_RE = re.compile(r"[A-Za-z0-9][A-Za-z0-9_-]*\Z")


    class UniqueKeyLoader(yaml.SafeLoader):
        """Safe YAML loader that rejects duplicate mapping keys."""


    def _construct_unique_mapping(loader, node, deep=False):
        loader.flatten_mapping(node)
        mapping = {}

        for key_node, value_node in node.value:
            key = loader.construct_object(key_node, deep=deep)
            try:
                duplicate = key in mapping
            except TypeError as error:
                raise ConstructorError(
                    "while constructing a mapping",
                    node.start_mark,
                    "found an unhashable mapping key",
                    key_node.start_mark,
                ) from error

            if duplicate:
                raise ConstructorError(
                    "while constructing a mapping",
                    node.start_mark,
                    f"found duplicate key {key!r}",
                    key_node.start_mark,
                )

            mapping[key] = loader.construct_object(value_node, deep=deep)

        return mapping


    UniqueKeyLoader.add_constructor(
        yaml.resolver.BaseResolver.DEFAULT_MAPPING_TAG,
        _construct_unique_mapping,
    )


    @dataclass(frozen=True)
    class AgentSource:
        key: str
        path: Path
        layout: str


    @dataclass(frozen=True)
    class ParsedAgent:
        name: str
        description: str
        instructions: str
        source: AgentSource
        ignored_metadata: tuple[str, ...]


    def build_parser() -> argparse.ArgumentParser:
        parser = argparse.ArgumentParser(
            prog="fuck-agents",
            description="Inspect canonical agents and convert them for supported platforms.",
        )
        subparsers = parser.add_subparsers(dest="command")

        show_parser = subparsers.add_parser(
            "show",
            help="List agents or print one agent's Markdown source.",
        )
        show_parser.add_argument("name", nargs="?", help="Agent name to display.")

        convert_parser = subparsers.add_parser(
            "convert",
            help="Convert canonical agents to a platform-specific format.",
        )
        target_group = convert_parser.add_mutually_exclusive_group(required=True)
        target_group.add_argument(
            "-t", "--target", choices=("codex",), help="Conversion target."
        )
        target_group.add_argument(
            "-tf",
            dest="target_force",
            choices=("codex",),
            metavar="TARGET",
            help="Target shorthand that also enables --force (e.g. -tf codex).",
        )
        convert_parser.add_argument(
            "-f", "--force", action="store_true", help="Overwrite existing output files."
        )

        return parser


    def find_repository_root(start: Path | None = None) -> tuple[Path, Path]:
        """Find the nearest ancestor containing a real .agents/agents directory."""
        current = (start or Path.cwd()).resolve()

        for candidate in (current, *current.parents):
            dot_agents = candidate / ".agents"
            source_dir = dot_agents / "agents"

            if dot_agents.is_symlink() or source_dir.is_symlink():
                continue

            if source_dir.is_dir():
                return candidate, source_dir

        raise RuntimeError(
            "Could not find .agents/agents/ from the current directory or its parents."
        )


    def discover_agents(source_dir: Path) -> list[AgentSource]:
        """Discover both <name>.md and <name>/agent.md layouts."""
        found: list[AgentSource] = []

        try:
            children = sorted(source_dir.iterdir(), key=lambda p: (p.name.casefold(), p.name))
        except OSError as error:
            raise RuntimeError(f"Cannot read agent source directory: {error}") from error

        for child in children:
            if child.is_symlink():
                continue

            if child.is_file() and child.suffix == ".md":
                found.append(AgentSource(child.stem, child, "file"))
                continue

            if child.is_dir():
                agent_file = child / "agent.md"
                if agent_file.is_symlink():
                    continue
                if agent_file.is_file():
                    found.append(AgentSource(child.name, agent_file, "directory"))

        return found


    def read_agent_source(path: Path) -> str:
        try:
            return path.read_text(encoding="utf-8-sig")
        except UnicodeDecodeError as error:
            raise ValueError(f"file is not valid UTF-8: {error}") from error
        except OSError as error:
            raise ValueError(f"cannot read file: {error}") from error


    def split_frontmatter(content: str) -> tuple[str, str]:
        """Return (YAML frontmatter, Markdown body), preserving body bytes as text."""
        lines = content.splitlines(keepends=True)

        if not lines or lines[0].strip() != "---":
            raise ValueError("missing YAML frontmatter (the file must start with ---).")

        closing_index = None
        for index, line in enumerate(lines[1:], start=1):
            if line.strip() == "---":
                closing_index = index
                break

        if closing_index is None:
            raise ValueError("YAML frontmatter is not closed by a second --- delimiter.")

        yaml_text = "".join(lines[1:closing_index])
        markdown_body = "".join(lines[closing_index + 1 :])
        return yaml_text, markdown_body


    def parse_agent(source: AgentSource) -> ParsedAgent:
        if not AGENT_NAME_RE.fullmatch(source.key):
            raise ValueError(
                f"invalid source name {source.key!r}; use letters, numbers, '_' or '-', "
                "and start with a letter or number."
            )

        content = read_agent_source(source.path)
        yaml_text, instructions = split_frontmatter(content)

        try:
            metadata = yaml.load(yaml_text, Loader=UniqueKeyLoader)
        except yaml.YAMLError as error:
            raise ValueError(f"invalid YAML frontmatter: {error}") from error

        if not isinstance(metadata, dict):
            raise ValueError("YAML frontmatter must be a mapping/object.")

        name = metadata.get("name")
        description = metadata.get("description")

        if not isinstance(name, str) or not name.strip():
            raise ValueError("frontmatter field 'name' is required and must be a non-empty string.")

        if not isinstance(description, str) or not description.strip():
            raise ValueError(
                "frontmatter field 'description' is required and must be a non-empty string."
            )

        if not AGENT_NAME_RE.fullmatch(name):
            raise ValueError(
                f"invalid frontmatter agent name {name!r}; use letters, numbers, '_' or '-'."
            )

        if name != source.key:
            raise ValueError(
                f"frontmatter name {name!r} does not match source name {source.key!r}."
            )

        ignored_metadata = tuple(
            sorted(
                str(key)
                for key, value in metadata.items()
                if key not in ("name", "description")
                and not (key == "mode" and value == "subagent")
            )
        )

        return ParsedAgent(
            name=name,
            description=description,
            instructions=instructions,
            source=source,
            ignored_metadata=ignored_metadata,
        )


    def show_agents(source_dir: Path, name: str | None) -> int:
        agents = discover_agents(source_dir)

        if name is not None:
            matches = [agent for agent in agents if agent.key == name]
            if not matches:
                print(f"[error]: agent {name!r} was not found.", file=sys.stderr)
                return 1
            if len(matches) > 1:
                print(f"[error]: agent {name!r} is ambiguous; found:", file=sys.stderr)
                for match in matches:
                    print(f"  - {match.path.relative_to(source_dir)}", file=sys.stderr)
                return 1

            try:
                sys.stdout.write(read_agent_source(matches[0].path))
            except ValueError as error:
                print(f"[error]: {error}", file=sys.stderr)
                return 1
            return 0

        if not agents:
            print("No agents found.")
            return 0

        print("Available agents:")
        for agent in agents:
            location = agent.path.relative_to(source_dir)
            print(f"  {agent.key:<24} ({location})")

        return 0


    def ensure_output_dir(root: Path) -> Path:
        codex_dir = root / ".codex"
        output_dir = codex_dir / "agents"

        if codex_dir.is_symlink() or output_dir.is_symlink():
            raise RuntimeError("Refusing to write through a symlink at .codex/ or .codex/agents/.")

        if codex_dir.exists() and not codex_dir.is_dir():
            raise RuntimeError(".codex exists but is not a directory.")

        if output_dir.exists() and not output_dir.is_dir():
            raise RuntimeError(".codex/agents exists but is not a directory.")

        try:
            output_dir.mkdir(parents=True, exist_ok=True)
        except OSError as error:
            raise RuntimeError(f"Cannot create .codex/agents/: {error}") from error

        return output_dir


    def render_codex_toml(agent: ParsedAgent) -> str:
        document = tomlkit.document()
        document.add("name", agent.name)
        document.add("description", agent.description)

        document.add(
          "developer_instructions",
          tomlkit.string(
              f"\n{agent.instructions}",
              multiline=True,
          ),
        )
        rendered = tomlkit.dumps(document)

        try:
            round_trip = tomlkit.parse(rendered)
            if round_trip["developer_instructions"] != agent.instructions:
                raise ValueError("multiline TOML serialization changed the instructions")
        except (KeyError, tomlkit.exceptions.TOMLKitError, ValueError):
            document["developer_instructions"] = tomlkit.string(agent.instructions)
            rendered = tomlkit.dumps(document)

        parsed = tomlkit.parse(rendered)
        if parsed["developer_instructions"] != agent.instructions:
            raise ValueError("could not serialize Markdown instructions without changing content")

        return rendered


    def atomic_write(path: Path, content: str, force: bool) -> bool:
        """Write atomically. Return False when an existing file was skipped."""
        if not force:
            flags = os.O_WRONLY | os.O_CREAT | os.O_EXCL
            flags |= getattr(os, "O_NOFOLLOW", 0)
            try:
                fd = os.open(path, flags, 0o644)
            except FileExistsError:
                return False

            try:
                with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as output:
                    output.write(content)
                    output.flush()
                    os.fsync(output.fileno())
            except BaseException:
                try:
                    path.unlink(missing_ok=True)
                except OSError:
                    pass
                raise
            return True

        fd, temporary_name = tempfile.mkstemp(
            prefix=f".{path.name}.", suffix=".tmp", dir=path.parent
        )
        temporary_path = Path(temporary_name)

        try:
            with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as output:
                output.write(content)
                output.flush()
                os.fsync(output.fileno())

            os.chmod(temporary_path, 0o644)
            os.replace(temporary_path, path)
            return True
        except BaseException:
            try:
                os.close(fd)
            except OSError:
                pass
            try:
                temporary_path.unlink(missing_ok=True)
            except OSError:
                pass
            raise


    def convert_codex(root: Path, source_dir: Path, force: bool) -> int:
        sources = discover_agents(source_dir)
        if not sources:
            print("No agents found.")
            return 0

        grouped: dict[str, list[AgentSource]] = defaultdict(list)
        for source in sources:
            grouped[source.key.casefold()].append(source)

        failed = 0
        parsed_agents: list[ParsedAgent] = []

        for key, duplicates in sorted(grouped.items()):
            if len(duplicates) > 1:
                failed += len(duplicates)
                print(
                    f"[error]: duplicate agent source name {key!r}; all matching sources skipped:",
                    file=sys.stderr,
                )
                for source in duplicates:
                    print(f"  - {source.path.relative_to(source_dir)}", file=sys.stderr)
                continue

            source = duplicates[0]
            try:
                parsed_agents.append(parse_agent(source))
            except ValueError as error:
                failed += 1
                print(f"[error]: {source.path.relative_to(source_dir)}: {error}", file=sys.stderr)

        if not parsed_agents:
            print(f"Complete: 0 converted, 0 skipped, {failed} failed.")
            return 1 if failed else 0

        try:
            output_dir = ensure_output_dir(root)
        except RuntimeError as error:
            print(f"[error] {error}", file=sys.stderr)
            return 1

        converted = 0
        skipped = 0

        for agent in parsed_agents:
            output_file = output_dir / f"{agent.name}.toml"

            if agent.ignored_metadata:
                fields = ", ".join(agent.ignored_metadata)
                print(
                    f"[warning]: {agent.name}: metadata not mapped to Codex "
                    f": {fields}",
                    file=sys.stderr,
                )

            try:
                content = render_codex_toml(agent)
                written = atomic_write(output_file, content, force)
            except (OSError, ValueError, tomlkit.exceptions.TOMLKitError) as error:
                failed += 1
                print(f"[error]: {agent.name}: {error}", file=sys.stderr)
                continue

            if written:
                converted += 1
                print(f"[converted]: {agent.source.path.relative_to(root)} -> {output_file.relative_to(root)}")
            else:
                skipped += 1
                print(f"[skipped]: {output_file.relative_to(root)} (already exists; use --force to overwrite)")

        print(
            f"Complete: {converted} converted, {skipped} skipped, {failed} failed."
        )
        return 1 if failed else 0


    def main(argv: Sequence[str] | None = None) -> int:
        parser = build_parser()
        args = parser.parse_args(argv)

        if args.command is None:
            parser.print_help()
            return 0

        try:
            root, source_dir = find_repository_root()
        except RuntimeError as error:
            print(f"[error]: {error}", file=sys.stderr)
            return 1

        if args.command == "show":
            return show_agents(source_dir, args.name)

        target = args.target or args.target_force
        force = args.force or args.target_force is not None

        if target == "codex":
            return convert_codex(root, source_dir, force)

        print(f"[error]: unsupported target {target!r}.", file=sys.stderr)
        return 2


    if __name__ == "__main__":
        raise SystemExit(main())
    PY
  '';
}
