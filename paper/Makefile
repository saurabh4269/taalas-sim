# Build the preprint. From the repo root: make -C paper
# Outputs paper/main.pdf.

# python3 needs matplotlib (Debian python3-matplotlib, or pip).
# The repo .venv is for the model and does not have to provide it.
PY := python3

.PHONY: all figs clean

all: main.pdf

figs:
	$(PY) figs/make_figs.py

main.pdf: main.tex refs.bib figs
	pdflatex -interaction=nonstopmode main.tex
	bibtex main
	pdflatex -interaction=nonstopmode main.tex
	pdflatex -interaction=nonstopmode main.tex

clean:
	rm -f main.aux main.bbl main.blg main.log main.out main.pdf figs/block.pdf figs/util.pdf
