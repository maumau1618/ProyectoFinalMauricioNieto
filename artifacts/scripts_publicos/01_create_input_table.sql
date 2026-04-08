-- Script 1: Create input table
-- Replace <PROJECT_INPUT_ID> and keep dataset/table names if desired.

CREATE SCHEMA IF NOT EXISTS `<PROJECT_INPUT_ID>.mlops_proyecto_final`
OPTIONS (
  description = 'Input dataset for MLOps project',
  location = 'US'
);

CREATE TABLE IF NOT EXISTS `<PROJECT_INPUT_ID>.mlops_proyecto_final.taxis_raw` (
  pickup TIMESTAMP,
  dropoff TIMESTAMP,
  passengers INT64,
  distance FLOAT64,
  fare FLOAT64,
  tip FLOAT64,
  tolls FLOAT64,
  total FLOAT64,
  color STRING,
  payment STRING,
  pickup_zone STRING,
  dropoff_zone STRING,
  pickup_borough STRING,
  dropoff_borough STRING
);
