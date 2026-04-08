# MLOps Final Project - Vertex AI Pipeline + Cloud Run Job

This repository contains a public-safe template for an end-to-end MLOps workflow on Google Cloud:

- Train a regression model for taxi tip prediction
- Build and run a Vertex AI Pipeline for batch inference
- Orchestrate pipeline submission from a Cloud Run Job
- Store outputs in BigQuery (predictions + auxiliary universe table)

## Architecture

1. Input data is read from BigQuery (source project).
2. A Vertex AI Pipeline runs two stages:
   - Data extraction/preparation
   - Prediction + write to BigQuery (prediction project)
3. The pipeline can be submitted from:
   - Notebook workflow
   - Cloud Run Job workflow

## Public-Safe Contents

Use these files for a public repository:

- [comandos.md](comandos.md): Sanitized setup and deployment commands with placeholders.
- [notebooks/train_model_public.ipynb](notebooks/train_model_public.ipynb): Public training notebook template.
- [notebooks/pipeline_prediction_public.ipynb](notebooks/pipeline_prediction_public.ipynb): Public inference pipeline notebook template.
- [artifacts/scripts_publicos/01_create_input_table.sql](artifacts/scripts_publicos/01_create_input_table.sql)
- [artifacts/scripts_publicos/02_create_predictions_table.sql](artifacts/scripts_publicos/02_create_predictions_table.sql)
- [artifacts/scripts_publicos/03_create_aux_table.sql](artifacts/scripts_publicos/03_create_aux_table.sql)
- [cloud_run_job/main.py](cloud_run_job/main.py): Cloud Run Job entrypoint that submits Vertex pipeline jobs.

Private/local files are excluded via [ .gitignore ](.gitignore).

## Repository Structure

- [cloud_run_job/](cloud_run_job/): Job launcher for Vertex pipeline submission
- [notebooks/](notebooks/): Training and pipeline notebooks (public templates + local/private originals)
- [artifacts/scripts_publicos/](artifacts/scripts_publicos/): Public BigQuery DDL templates
- [comandos.md](comandos.md): End-to-end public command guide

## Quick Start

1. Configure your GCP variables in [comandos.md](comandos.md) placeholders.
2. Create BigQuery datasets/tables using scripts from [artifacts/scripts_publicos/](artifacts/scripts_publicos/).
3. Upload model and pipeline template to GCS.
4. Apply IAM bindings for submitter SA and Cloud Run Job SA.
5. Build and deploy the Cloud Run Job image.
6. Execute the Cloud Run Job to submit the Vertex Pipeline.

## Environment Variables (Cloud Run Job)

The launcher in [cloud_run_job/main.py](cloud_run_job/main.py) expects these env vars:

- PROJECT_ID
- LOCATION
- TEMPLATE_PATH
- PIPELINE_SERVICE_ACCOUNT
- SOURCE_PROJECT
- SOURCE_DATASET
- SOURCE_TABLE
- PRODUCTION_PROJECT
- PRODUCTION_DATASET
- PREDICTIONS_TABLE
- AUX_TABLE
- MODEL_GCS_URI

## Security Notes

- Do not commit real project IDs, service-account emails, local file paths, credential files, or bucket names.
- Keep using placeholders in public docs and notebooks.
- Validate [ .gitignore ](.gitignore) before each commit.

## License

Add your preferred license before publishing (for example, MIT or Apache-2.0).
