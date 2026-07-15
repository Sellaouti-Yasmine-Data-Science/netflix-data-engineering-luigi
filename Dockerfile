FROM python:3.11-slim

WORKDIR /app

COPY pyproject.toml README.md ./
COPY src ./src

RUN pip install --no-cache-dir .

COPY data/sample_netflix_titles.csv ./data/sample_netflix_titles.csv

CMD ["python", "-m", "netflix_luigi_pipeline.cli",
     "--input", "data/sample_netflix_titles.csv",
     "--output-dir", "outputs",
     "--clean-output"]
