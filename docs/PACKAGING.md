# PACKAGING

Included:
- Project source files and folders
- requirements.txt
- README.md
- docs/
Excluded:
- .venv/
- local runtime artifacts

How created:
- requirements.txt regenerated from .venv if present.
- Project copied to a temp folder with exclusions, then zipped.
