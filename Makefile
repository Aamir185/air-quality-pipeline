.PHONY: help setup run extract transform freshness publish record app sql docs test lint chaos save

DBT_FLAGS := --project-dir transform --profiles-dir transform --target dev

help:       ## Show this list
	@grep -E '^[a-z]+:.*##' $(MAKEFILE_LIST) | sed -E 's/:.*## / - /'

setup:      ## Install everything
	uv sync

# Results of the last run are cleared first, so a failure is never blamed on the wrong step.
run:        ## Run the whole pipeline, and log whether it worked
	@rm -f transform/target/run_results.json
	@$(MAKE) --no-print-directory extract transform publish || \
		{ $(MAKE) --no-print-directory record status=failure; exit 1; }
	@$(MAKE) --no-print-directory record
	@echo "Pipeline finished. Start the dashboard with: make app"

extract:    ## Fetch readings from the API into data/raw
	uv run python ingest.py

transform:  ## Build the tables and test them
	uv run dbt build $(DBT_FLAGS)

freshness:  ## Check that the raw data is recent
	uv run dbt source freshness $(DBT_FLAGS)

publish:    ## Copy the tested tables to data/marts for the dashboard
	uv run python publish.py

record:     ## Add this run to the pipeline health log
	uv run python monitor.py $(or $(status),success)

app:        ## Open the dashboard
	uv run streamlit run app.py

sql:        ## Run an exercise or a query file, e.g. make sql f=1
	@uv run python run_sql.py $(f)

docs:       ## Open the table documentation and lineage graph
	uv run dbt docs generate $(DBT_FLAGS)
	uv run dbt docs serve $(DBT_FLAGS)

test:       ## Test the Python code
	uv run pytest -q

lint:       ## Check code style
	uv run ruff check .
	uv run ruff format --check .

chaos:      ## Simulate something going wrong
	@uv run python chaos.py

# Only the daily job commits data, so your copy never clashes with it. Your local
# data is set aside, not deleted ("git stash list"), and make run fetches it again.
save:       ## Send your code changes to GitHub, e.g. make save m="Track my cities"
	git add --all -- . ':!data'
	git diff --cached --quiet || git commit -m "$(or $(m),Update my pipeline)"
	git stash push --quiet --include-untracked -m "local data" -- data
	git pull --rebase --quiet
	git push
