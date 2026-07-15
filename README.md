<div align="center">

<img src="assets/netflix-data-engineering-banner.svg" alt="Netflix data engineering banner" width="100%">

# Netflix Data Engineering Pipeline with Luigi

**ETL · Workflow orchestration · Data quality · Feature engineering · Automated outputs**

Prepared by **Yasmine Sellaouti**

[Clean notebook](notebooks/Netflix_Data_Engineering_Luigi.ipynb) ·
[Original notebook](archive/original_submission.ipynb) ·
[Architecture](docs/architecture.md) ·
[Data-quality strategy](docs/data-quality.md)

</div>

## Project overview

This project transforms a simple Netflix catalogue notebook into a structured,
testable and reproducible **data-engineering workflow orchestrated by Luigi**.

The pipeline validates the source schema, cleans catalogue records, engineers
analysis-ready features, creates aggregations, generates four visualizations
and writes a manifest describing the completed outputs.

## What the pipeline produces

```text
outputs/
├── cleaned_data.csv
├── transformed_data.csv
├── genre_summary.csv
├── catalogue_summary.json
├── pipeline_manifest.json
└── charts/
    ├── additions_over_time.png
    ├── content_types.png
    ├── titles_by_decade.png
    └── top_genres.png
```

## Architecture

![Pipeline architecture](assets/pipeline-architecture.svg)

Luigi models every transformation as a task with explicit dependencies and
deterministic output targets.

```mermaid
flowchart LR
    A[Netflix CSV] --> B[Schema validation and cleaning]
    B --> C[Feature engineering]
    C --> D[Genre aggregation]
    C --> E[Catalogue summary]
    C --> F[Visualizations]
    D --> G[Pipeline manifest]
    E --> G
    F --> G
```

## Data-quality improvements

### Targeted handling of missing values

The original notebook applied `dropna()` to the complete table. That can
remove a large number of valid titles because optional metadata such as
director, cast and country is frequently missing.

The revised pipeline:

- validates all expected source columns;
- drops records only when core fields are missing;
- fills optional text fields with `Unknown`;
- removes duplicate `show_id` values;
- validates content types;
- parses release years, dates and durations;
- keeps cleaning logic separate from orchestration.

### Correct Luigi reruns

The submitted notebook called:

```python
luigi.build(..., force=True)
```

`force` is not a supported `luigi.build` core parameter in the installed
version, causing the pipeline to fail before task execution.

The repository uses a valid build call and provides:

```text
--clean-output
```

to intentionally delete previous targets before a full rerun.

## Engineered features

| Feature | Description |
|---|---|
| `title_upper` | Uppercase title for normalized text workflows |
| `is_movie` | Binary Movie indicator |
| `release_decade` | Release year grouped by decade |
| `num_genres` | Number of listed genres |
| `primary_genre` | First listed genre |
| `primary_country` | First listed country |
| `director_count` | Number of listed directors |
| `cast_count` | Number of listed cast members |
| `duration_value` | Numeric duration |
| `duration_unit` | Minutes or seasons |
| `year_added` | Year the title was added |
| `month_added` | Month the title was added |

## Example outputs

The repository contains outputs generated from a small **synthetic** dataset
to verify the workflow.

### Top genres

![Example top genres](results/example/charts/top_genres.png)

### Titles by release decade

![Example titles by decade](results/example/charts/titles_by_decade.png)

These charts demonstrate the pipeline only and are not findings about the
full Netflix catalogue.

## Repository structure

```text
.
├── .github/workflows/python-checks.yml
├── archive/original_submission.ipynb
├── assets/
│   ├── netflix-data-engineering-banner.svg
│   └── pipeline-architecture.svg
├── data/
│   ├── README.md
│   └── sample_netflix_titles.csv
├── docs/
│   ├── architecture.md
│   ├── data-quality.md
│   └── reproducibility.md
├── notebooks/Netflix_Data_Engineering_Luigi.ipynb
├── results/example/
├── src/netflix_luigi_pipeline/
│   ├── cli.py
│   ├── processing.py
│   ├── tasks.py
│   └── visualization.py
├── tests/test_processing.py
├── Dockerfile
├── Makefile
├── luigi.cfg
├── pyproject.toml
└── requirements.txt
```

## Quick start

### 1. Clone

```bash
git clone https://github.com/YOUR-USERNAME/netflix-data-engineering-luigi.git
cd netflix-data-engineering-luigi
```

### 2. Install

```bash
python -m venv .venv
pip install -e .
```

### 3. Add the dataset

Place the full file at:

```text
data/netflix_titles.csv
```

### 4. Run the full pipeline

```bash
python -m netflix_luigi_pipeline.cli       --input data/netflix_titles.csv       --output-dir outputs       --clean-output
```

Or use the installed command:

```bash
run-netflix-pipeline       --input data/netflix_titles.csv       --output-dir outputs
```

### 5. Run the included sample

```bash
make sample
```

### 6. Run tests

```bash
pytest -q
```

## Docker

Build and run the pipeline with the included synthetic sample:

```bash
docker build -t netflix-luigi-pipeline .
docker run --rm netflix-luigi-pipeline
```

## Reproducibility

- original notebook preserved unchanged;
- cleaned notebook uses repository-relative paths;
- pure transformations separated from Luigi tasks;
- deterministic output locations;
- synthetic sample for CI;
- GitHub Actions runs tests and a sample pipeline;
- source dataset excluded from Git.

## Potential improvements

- store curated outputs in Parquet;
- add Great Expectations or Pandera validation;
- use a central Luigi scheduler and monitoring UI;
- load transformed data into PostgreSQL or a warehouse;
- containerize the Luigi scheduler and worker separately;
- add incremental processing and source-change checksums;
- publish pipeline metadata and data-lineage information.

## License

Repository code is released under the [MIT License](LICENSE). The complete
Netflix catalogue dataset is not included and remains subject to its source
terms.

## Author

**Yasmine Sellaouti**
