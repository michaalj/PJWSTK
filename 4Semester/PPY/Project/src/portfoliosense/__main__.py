"""Entry point for ``python -m portfoliosense``."""

from portfoliosense.cli.commands import app


def main() -> None:  # pragma: no cover
    app()


if __name__ == "__main__":  # pragma: no cover
    main()
