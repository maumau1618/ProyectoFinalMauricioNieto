-- Script 2: Create predictions history table
-- Replace <PROJECT_PREDICTION_ID>.

CREATE SCHEMA IF NOT EXISTS `<PROJECT_PREDICTION_ID>.mlops_proyecto_final`
OPTIONS (
  description = 'Prediction dataset for MLOps project',
  location = 'US'
);

CREATE TABLE IF NOT EXISTS `<PROJECT_PREDICTION_ID>.mlops_proyecto_final.ba_modelo_propension_inscripcion` (
  prediction_id STRING NOT NULL,
  run_id STRING,
  prediction_ts TIMESTAMP NOT NULL,
  model_name STRING,
  model_version STRING,
  distance FLOAT64,
  fare FLOAT64,
  passengers INT64,
  hour INT64,
  day_of_week STRING,
  predicted_tip FLOAT64 NOT NULL,
  actual_tip FLOAT64,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP()
)
PARTITION BY DATE(prediction_ts)
CLUSTER BY model_name, model_version, day_of_week;
