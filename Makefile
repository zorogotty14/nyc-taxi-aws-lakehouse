.PHONY: infra-up infra-down upload pipeline docs clean

# Load .env if it exists
ifneq (,$(wildcard ./.env))
  include .env
  export
endif

# ── Infrastructure ────────────────────────────────────────────────────────────

infra-up:
	cd terraform && \
	terraform init && \
	terraform plan \
	  -var="snowflake_account=$(SNOWFLAKE_ACCOUNT)" \
	  -var="snowflake_user=$(SNOWFLAKE_USER)" \
	  -var="snowflake_password=$(SNOWFLAKE_PASSWORD)" && \
	terraform apply -auto-approve \
	  -var="snowflake_account=$(SNOWFLAKE_ACCOUNT)" \
	  -var="snowflake_user=$(SNOWFLAKE_USER)" \
	  -var="snowflake_password=$(SNOWFLAKE_PASSWORD)"

infra-down:
	cd terraform && terraform destroy -auto-approve \
	  -var="snowflake_account=$(SNOWFLAKE_ACCOUNT)" \
	  -var="snowflake_user=$(SNOWFLAKE_USER)" \
	  -var="snowflake_password=$(SNOWFLAKE_PASSWORD)"

# ── Data ingestion ────────────────────────────────────────────────────────────

install-ingestion:
	pip install -r ingestion/requirements.txt

upload:
	python ingestion/upload_raw.py --year $(YEAR) --month $(MONTH) --bucket $(RAW_BUCKET)

upload-sample:
	python ingestion/upload_raw.py --year 2024 --month 1 --bucket $(RAW_BUCKET)
	python ingestion/upload_raw.py --year 2024 --month 2 --bucket $(RAW_BUCKET)

# ── dbt ───────────────────────────────────────────────────────────────────────

install-dbt:
	pip install dbt-snowflake dbt-utils

dbt-debug:
	cd dbt_project && dbt debug

dbt-seed:
	cd dbt_project && dbt seed

dbt-run:
	cd dbt_project && dbt run

dbt-test:
	cd dbt_project && dbt test

dbt-docs:
	cd dbt_project && dbt docs generate && dbt docs serve

# Run full pipeline: seed → run → test
pipeline:
	cd dbt_project && dbt seed && dbt run && dbt test

# Run only gold models
gold:
	cd dbt_project && dbt run --select gold

# Run incremental silver refresh
silver:
	cd dbt_project && dbt run --select silver

# Full refresh (ignore incremental state — reprocess everything)
full-refresh:
	cd dbt_project && dbt run --full-refresh

# ── Housekeeping ──────────────────────────────────────────────────────────────

clean:
	cd dbt_project && dbt clean
