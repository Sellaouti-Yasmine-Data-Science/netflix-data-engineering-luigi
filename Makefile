.PHONY: install test sample clean

install:
	pip install -e ".[dev]"

test:
	pytest -q

sample:
	python -m netflix_luigi_pipeline.cli     	  --input data/sample_netflix_titles.csv     	  --output-dir outputs     	  --clean-output

clean:
	rm -rf outputs .pytest_cache .ruff_cache
