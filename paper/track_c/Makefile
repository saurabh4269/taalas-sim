# Track C FCCM long-paper build (8 pp excluding references; CI anon gate 10 pp total).
# From repo root:
#   make track-c-pipeline   # from repo root
#   make -C paper/track_c anon

PY := python3
ROOT := ../..

.PHONY: generated anon all clean

generated:
	PYTHONPATH=$(ROOT) $(PY) -m eval.track_c.pipeline --out $(CURDIR)/generated

all: generated main.pdf

anon: generated
	printf '%s\n' '\def\ANON{}\input{main.tex}' > anon_driver.tex
	pdflatex -interaction=nonstopmode -jobname=main_anon anon_driver.tex
	bibtex main_anon
	pdflatex -interaction=nonstopmode -jobname=main_anon anon_driver.tex
	pdflatex -interaction=nonstopmode -jobname=main_anon anon_driver.tex

main.pdf: main.tex generated
	pdflatex -interaction=nonstopmode main.tex
	bibtex main
	pdflatex -interaction=nonstopmode main.tex
	pdflatex -interaction=nonstopmode main.tex

clean:
	rm -f main.aux main.bbl main.blg main.log main.out main.pdf \
	  main_anon.aux main_anon.bbl main_anon.blg main_anon.log main_anon.out main_anon.pdf \
	  anon_driver.tex