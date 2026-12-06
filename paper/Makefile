# Build the preprint. From the repo root: make -C paper
# Outputs paper/main.pdf.

# python3 needs matplotlib (Debian python3-matplotlib, or pip).
# The repo .venv is for the model and does not have to provide it.
PY := python3

.PHONY: all figs paper-figs clean anon

all: main.pdf

# Prefer repo-root `make paper-figs` (storage model + receipts). This target
# calls the same pipeline when invoked from paper/ only.
paper-figs:
	$(MAKE) -C .. paper-figs

# Double-blind build. Drops the author block. Writes main_anon.pdf.
anon:
	printf '%s\n' '\def\ANON{}\input{main.tex}' > anon_driver.tex
	pdflatex -interaction=nonstopmode -jobname=main_anon anon_driver.tex
	bibtex main_anon
	pdflatex -interaction=nonstopmode -jobname=main_anon anon_driver.tex
	pdflatex -interaction=nonstopmode -jobname=main_anon anon_driver.tex

figs: paper-figs

main.pdf: main.tex refs.bib figs
	pdflatex -interaction=nonstopmode main.tex
	bibtex main
	pdflatex -interaction=nonstopmode main.tex
	pdflatex -interaction=nonstopmode main.tex

clean:
	rm -f main.aux main.bbl main.blg main.log main.out main.pdf \
	  main_anon.aux main_anon.bbl main_anon.blg main_anon.log main_anon.out main_anon.pdf \
	  anon_driver.tex figs/block.pdf figs/util.pdf figs/dataflow.pdf figs/crossover.pdf figs/scaling.pdf figs/manifest.json
