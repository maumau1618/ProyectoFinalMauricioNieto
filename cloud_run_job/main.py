import os
from google.cloud import aiplatform


def get_env(name: str, default: str = None, required: bool = False) -> str:
    value = os.getenv(name, default)
    if required and not value:
        raise ValueError(f"Missing required environment variable: {name}")
    return value


def main() -> None:
    project_id = get_env("PROJECT_ID", required=True)
    location = get_env("LOCATION", "us-central1")
    template_path = get_env("TEMPLATE_PATH", required=True)
    pipeline_service_account = get_env("PIPELINE_SERVICE_ACCOUNT")

    source_project = get_env("SOURCE_PROJECT", required=True)
    source_dataset = get_env("SOURCE_DATASET", required=True)
    source_table = get_env("SOURCE_TABLE", required=True)
    production_project = get_env("PRODUCTION_PROJECT", required=True)
    production_dataset = get_env("PRODUCTION_DATASET", required=True)
    predictions_table = get_env("PREDICTIONS_TABLE", required=True)
    aux_table = get_env("AUX_TABLE", required=True)
    model_gcs_uri = get_env("MODEL_GCS_URI", required=True)

    aiplatform.init(project=project_id, location=location)

    job = aiplatform.PipelineJob(
        display_name="pipeline-prediccion-proyecto-final",
        template_path=template_path,
        enable_caching=False,
        project=project_id,
        location=location,
        parameter_values={
            "source_project": source_project,
            "source_dataset": source_dataset,
            "source_table": source_table,
            "production_project": production_project,
            "production_dataset": production_dataset,
            "predictions_table": predictions_table,
            "aux_table": aux_table,
            "model_gcs_uri": model_gcs_uri,
        },
    )

    print("Submitting Vertex Pipeline job...")
    if pipeline_service_account:
        job.submit(service_account=pipeline_service_account)
    else:
        job.submit()

    print(f"Submitted: {job.resource_name}")


if __name__ == "__main__":
    main()
