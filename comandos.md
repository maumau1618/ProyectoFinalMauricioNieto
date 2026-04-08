## Step 0: Authenticate gcloud
```bash
gcloud init
gcloud auth application-default login
```

## Step 1: Project variables (replace placeholders)
```bash
PROJECT_INPUT_ID=<PROJECT_INPUT_ID>
PROJECT_RUNNER_ID=<PROJECT_RUNNER_ID>
PROJECT_PREDICTION_ID=<PROJECT_PREDICTION_ID>

REGION=us-central1
BQ_LOCATION=US

SOURCE_DATASET=mlops_proyecto_final
SOURCE_TABLE=taxis_raw

PROD_DATASET=mlops_proyecto_final
PREDICTIONS_TABLE=ba_modelo_propension_inscripcion
AUX_TABLE=ba_aux_modelo_universo

BUCKET=<BUCKET_NAME>
MODEL_LOCAL_PATH=<LOCAL_PATH_TO_MODEL_JOBLIB>
MODEL_GCS_URI=gs://$BUCKET/models/model.joblib

PIPELINE_JSON_LOCAL=<LOCAL_PATH_TO_PIPELINE_JSON>
PIPELINE_JSON_GCS=gs://$BUCKET/PROJECT_PREDICTION/pipeline_prediction/pipeline_prediction.json
PIPELINE_ROOT=gs://$BUCKET/PROJECT_PREDICTION/pipeline_prediction

CLOUD_RUN_JOB_DIR=./cloud_run_job
AR_REPO=cloud-run-jobs
IMAGE_NAME=vertex-pipeline-runner
IMAGE_URI=$REGION-docker.pkg.dev/$PROJECT_RUNNER_ID/$AR_REPO/$IMAGE_NAME:latest
RUN_JOB_NAME=submit-vertex-pipeline

NOTEBOOK_SUBMITTER_SA=sa-notebook-pipelines@$PROJECT_RUNNER_ID.iam.gserviceaccount.com
RUNJOB_SA=sa-runjob-vertex@$PROJECT_RUNNER_ID.iam.gserviceaccount.com
```

## Step 2: Create service accounts
```bash
gcloud iam service-accounts create sa-notebook-pipelines \
  --display-name="SA for notebook and Vertex Pipeline submit" \
  --project=$PROJECT_RUNNER_ID

gcloud iam service-accounts create sa-runjob-vertex \
  --display-name="SA for Cloud Run Job that submits Vertex Pipeline" \
  --project=$PROJECT_RUNNER_ID
```

## Step 3: Upload model and pipeline template
```bash
gcloud storage cp "$MODEL_LOCAL_PATH" "$MODEL_GCS_URI" --project=$PROJECT_RUNNER_ID
gcloud storage cp "$PIPELINE_JSON_LOCAL" "$PIPELINE_JSON_GCS" --project=$PROJECT_RUNNER_ID
```

## Step 4: IAM for NOTEBOOK_SUBMITTER_SA
```bash
# BigQuery JobUser (project-level)
gcloud projects add-iam-policy-binding $PROJECT_INPUT_ID \
  --member="serviceAccount:$NOTEBOOK_SUBMITTER_SA" \
  --role="roles/bigquery.jobUser"

gcloud projects add-iam-policy-binding $PROJECT_PREDICTION_ID \
  --member="serviceAccount:$NOTEBOOK_SUBMITTER_SA" \
  --role="roles/bigquery.jobUser"

# BigQuery table-level access
bq add-iam-policy-binding \
  --member="serviceAccount:$NOTEBOOK_SUBMITTER_SA" \
  --role="roles/bigquery.dataViewer" \
  $PROJECT_INPUT_ID:$SOURCE_DATASET.$SOURCE_TABLE

bq add-iam-policy-binding \
  --member="serviceAccount:$NOTEBOOK_SUBMITTER_SA" \
  --role="roles/bigquery.dataEditor" \
  $PROJECT_PREDICTION_ID:$PROD_DATASET.$PREDICTIONS_TABLE

bq add-iam-policy-binding \
  --member="serviceAccount:$NOTEBOOK_SUBMITTER_SA" \
  --role="roles/bigquery.dataEditor" \
  $PROJECT_PREDICTION_ID:$PROD_DATASET.$AUX_TABLE

# GCS access
gcloud storage buckets add-iam-policy-binding gs://$BUCKET \
  --member="serviceAccount:$NOTEBOOK_SUBMITTER_SA" \
  --role="roles/storage.objectViewer"

gcloud storage buckets add-iam-policy-binding gs://$BUCKET \
  --member="serviceAccount:$NOTEBOOK_SUBMITTER_SA" \
  --role="roles/storage.objectCreator"

# Vertex AI submit permission
gcloud projects add-iam-policy-binding $PROJECT_RUNNER_ID \
  --member="serviceAccount:$NOTEBOOK_SUBMITTER_SA" \
  --role="roles/aiplatform.user"
```

## Step 5: IAM for RUNJOB_SA
```bash
# Vertex AI submit permission
gcloud projects add-iam-policy-binding $PROJECT_RUNNER_ID \
  --member="serviceAccount:$RUNJOB_SA" \
  --role="roles/aiplatform.user"

# Required: Cloud Run Job needs to read template from GCS
gcloud storage buckets add-iam-policy-binding gs://$BUCKET \
  --member="serviceAccount:$RUNJOB_SA" \
  --role="roles/storage.objectViewer"

# Required: RUNJOB_SA can actAs NOTEBOOK_SUBMITTER_SA
gcloud iam service-accounts add-iam-policy-binding $NOTEBOOK_SUBMITTER_SA \
  --member="serviceAccount:$RUNJOB_SA" \
  --role="roles/iam.serviceAccountUser" \
  --project=$PROJECT_RUNNER_ID
```

## Step 6: Build and push Cloud Run Job image
```bash
gcloud artifacts repositories create $AR_REPO \
  --repository-format=docker \
  --location=$REGION \
  --description="Images for Cloud Run Jobs" \
  --project=$PROJECT_RUNNER_ID

gcloud builds submit "$CLOUD_RUN_JOB_DIR" \
  --tag "$IMAGE_URI" \
  --project=$PROJECT_RUNNER_ID
```

## Step 7: Create/update and execute Cloud Run Job
```bash
gcloud run jobs create $RUN_JOB_NAME \
  --image "$IMAGE_URI" \
  --region=$REGION \
  --project=$PROJECT_RUNNER_ID \
  --service-account=$RUNJOB_SA \
  --tasks=1 \
  --max-retries=0 \
  --set-env-vars="PROJECT_ID=$PROJECT_RUNNER_ID,LOCATION=$REGION,TEMPLATE_PATH=$PIPELINE_JSON_GCS,PIPELINE_SERVICE_ACCOUNT=$NOTEBOOK_SUBMITTER_SA,SOURCE_PROJECT=$PROJECT_INPUT_ID,SOURCE_DATASET=$SOURCE_DATASET,SOURCE_TABLE=$SOURCE_TABLE,PRODUCTION_PROJECT=$PROJECT_PREDICTION_ID,PRODUCTION_DATASET=$PROD_DATASET,PREDICTIONS_TABLE=$PREDICTIONS_TABLE,AUX_TABLE=$AUX_TABLE,MODEL_GCS_URI=$MODEL_GCS_URI"

gcloud run jobs update $RUN_JOB_NAME \
  --image "$IMAGE_URI" \
  --region=$REGION \
  --project=$PROJECT_RUNNER_ID \
  --service-account=$RUNJOB_SA \
  --tasks=1 \
  --max-retries=0 \
  --set-env-vars="PROJECT_ID=$PROJECT_RUNNER_ID,LOCATION=$REGION,TEMPLATE_PATH=$PIPELINE_JSON_GCS,PIPELINE_SERVICE_ACCOUNT=$NOTEBOOK_SUBMITTER_SA,SOURCE_PROJECT=$PROJECT_INPUT_ID,SOURCE_DATASET=$SOURCE_DATASET,SOURCE_TABLE=$SOURCE_TABLE,PRODUCTION_PROJECT=$PROJECT_PREDICTION_ID,PRODUCTION_DATASET=$PROD_DATASET,PREDICTIONS_TABLE=$PREDICTIONS_TABLE,AUX_TABLE=$AUX_TABLE,MODEL_GCS_URI=$MODEL_GCS_URI"

gcloud run jobs execute $RUN_JOB_NAME \
  --region=$REGION \
  --project=$PROJECT_RUNNER_ID \
  --wait
```
