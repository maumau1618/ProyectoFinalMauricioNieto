-- Script 3: Create auxiliary universe table
-- Replace <PROJECT_PREDICTION_ID>.

CREATE SCHEMA IF NOT EXISTS `<PROJECT_PREDICTION_ID>.mlops_proyecto_final`
OPTIONS (
  description = 'Prediction dataset for MLOps project',
  location = 'US'
);

CREATE TABLE IF NOT EXISTS `<PROJECT_PREDICTION_ID>.mlops_proyecto_final.ba_aux_modelo_universo` (
  distance FLOAT64,
  fare FLOAT64,
  passengers INT64,
  hour INT64,
  day_of_week STRING,
  model_name STRING,
  model_version STRING,
  load_ts TIMESTAMP
)
PARTITION BY DATE(load_ts)
CLUSTER BY model_name, model_version;
