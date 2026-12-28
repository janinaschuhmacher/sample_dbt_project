# Local dbt Core + DuckDB Workspace

This project is a local learning workspace for dbt Core and DuckDB. 
It builds a small data model with synthetic data. 

## Layout

- `data/`: local DuckDB database location; database files are ignored by Git.
- `macros/`: macros for checking satellite change logic and for generating hash keys.
- `models/`: contains staging tables, data quality checks, and dbt models.
- `seeds/`: synthetic data sources in the form of csv tables.
- `specs/`: optional design notes, including the [Sales Order Hub example](specs/sales_order_hub.md).
- `dbt_project.yml`: dbt project identity and model discovery configuration.
- `requirements.txt`: pinned dbt-duckdb adapter dependency.

## Data Model Visualisation

<img src="./docs/dbt_project_data_model_v2.png" alt="Data vault model visualization" width="800"/>

The Data Model consists of three hubs (Customers -> Sales Orders -> Sales Order Position Items) with one satellite containing detail information each.

## Create the Python environment

From this directory in WSL, check that Python is at least 3.10, then create and
activate a project-local virtual environment:

```bash
python3 --version
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```


## Configure the dbt profile

For dbt Core, the default profile file is `~/.dbt/profiles.yml` in the WSL home
directory. The profile name below must match `profile` in `dbt_project.yml`.

If the file does not exist, create it after making its parent directory:

```bash
mkdir -p ~/.dbt
nano ~/.dbt/profiles.yml
```

Add this profile block, replacing `<your-linux-username>` with the username
shown by `whoami`:

```yaml
dbt_learning_local:
  target: dev
  outputs:
    dev:
      type: duckdb
      path: /home/<your-linux-username>/repos/dbt_project/data/learning.duckdb
```

If `profiles.yml` already exists, do not replace it. Add only the
`dbt_learning_local:` block at the top level, or merge its `outputs` and
`target` under that profile if the profile name is already present. Keep all
other profiles unchanged. The configured database path should be an absolute
Linux path under this project. The adapter resolves relative `path` values
from the profile file's location, not from the project directory.


## Verify the setup

With `.venv` active and the profile configured, run these from the project
directory:

```bash
dbt --version
dbt debug --project-dir . --profiles-dir ~/.dbt
dbt parse --project-dir . --profiles-dir ~/.dbt
```

`dbt debug` checks the local adapter connection and may create
`data/learning.duckdb`. `dbt parse` checks the project configuration.

## Build the project

With `.venv` active and the profile configured, run this from the project
directory:

```bash
dbt build --project-dir . --profiles-dir ~/.dbt
```

`dbt build` runs the seeds, models, and configured tests in dependency order.

### Useful checks

- Connect DBeaver to the DuckDB file (`/your/path/learning.duckdb`) to browse your schemas and tables, or run SQL queries.
- Run `dbt build` twice and check that the row counts don't change.
- Update the synthetic source data and run `dbt build` again to see how the model reacts to new data.

## Formatting

The project uses SQLFluff for formatting and linting the SQL files.

Install the formatting/linting tools in the project venv:

```bash
source .venv/bin/activate
python -m pip install sqlfluff sqlfluff-templater-dbt
```

The project includes a root `.sqlfluff` file with the config.

Useful commands:

```bash
source .venv/bin/activate
sqlfluff lint models
sqlfluff fix models
```

`sqlfluff lint models` checks for issues, and `sqlfluff fix models` applies the
safe automatic fixes. The dbt parse/build commands are the main validation
for the project logic. SQLFluff is mainly about style and consistency.
