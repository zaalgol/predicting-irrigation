# Predicting Irrigation Need — Project Description

## Overview

Kaggle Playground Series Season 6 Episode 4.

Goal: classify agricultural fields into one of three irrigation need levels — **Low**, **Medium**, or **High** — given soil, weather, crop, and field characteristics.

Evaluation metric: `balanced_accuracy_score` (mean per-class recall across all three classes). Every class contributes equally regardless of frequency.

Key challenge: the High class is severely imbalanced at ~3.3% of training labels. Poor recall on High hurts the score as much as poor recall on Low.

---

## Data

| File | Rows | Columns |
|---|---|---|
| `data/train.csv` | 630,000 | 21 (20 features + target) |
| `data/test.csv` | 270,000 | 20 (no target) |
| `data/submission.csv` | 270,000 | 2 (id, Irrigation_Need) |

No missing values or duplicate rows in either split.

**Numerical features (11):** `Soil_pH`, `Soil_Moisture`, `Organic_Carbon`, `Electrical_Conductivity`, `Temperature_C`, `Humidity`, `Rainfall_mm`, `Sunlight_Hours`, `Wind_Speed_kmh`, `Field_Area_hectare`, `Previous_Irrigation_mm`

**Categorical features (8):** `Soil_Type` (4 values), `Crop_Type` (6), `Crop_Growth_Stage` (4), `Season` (3), `Irrigation_Type` (4), `Water_Source` (4), `Mulching_Used` (2), `Region` (5)

**Target distribution:** Low 58.7% / Medium 37.9% / High 3.3%

---

## Feature Engineering

Implemented in `engineer_features(df, irr_bin_edges=None)` inside the notebook.

| Feature | Formula |
|---|---|
| `Moisture_Deficit` | `100 - Soil_Moisture` |
| `Water_Stress` | `Rainfall_mm / (Temperature_C + 1)` |
| `Log_Rainfall` | `log1p(Rainfall_mm)` |
| `Crop_Season` | `Crop_Type + '_' + Season` (string interaction) |
| `Mulching_binary` | `1` if `Mulching_Used == 'Yes'`, else `0` |
| `Previous_Irrigation_bin` | 3-bin ordinal cut of `Previous_Irrigation_mm` |

`Previous_Irrigation_bin` bin edges are computed from the training set only and passed explicitly when processing the test set to prevent bin-edge leakage.

---

## Preprocessing

- Categorical features encoded with `OrdinalEncoder` (fit on train + test combined; `unknown_value=-1`)
- All features concatenated into a single `float32` numpy array (24 columns total: 16 numerical + 8 encoded categorical — the 7 original categoricals excluding `Mulching_Used`, plus the engineered `Crop_Season`)
- Categorical column indices (positions 16–23) tracked separately for LightGBM's `categorical_feature` parameter

---

## Modelling

All models evaluated with 5-fold `StratifiedKFold`. Each fold reports both train-fold and OOF balanced accuracy to monitor overfitting.

| Model | Notes | OOF BAS |
|---|---|---|
| LightGBM baseline | `class_weight='balanced'`, default params | — |
| LightGBM tuned | 50-trial Optuna study (3-fold inner CV) | — |
| XGBoost | Per-sample inverse-frequency weights | — |
| CatBoost | `auto_class_weights='Balanced'`; no `cat_features` (data is float32) | — |
| Soft-vote ensemble | Average probabilities of LightGBM (tuned), XGBoost, and CatBoost | — |
| Stacking | LogisticRegression meta-learner on 9-column OOF probabilities | — |

Scores are filled in after each notebook run. The soft-vote ensemble is used for the final submission to keep the probability scale consistent with threshold optimisation.

### Class imbalance experiments

Three strategies compared on the baseline LightGBM:
1. `class_weight='balanced'` — selected as best or competitive
2. SMOTE applied inside each fold (never touches the validation split)
3. Manual class weight: High x10, others x1

Each strategy reports train BAS, OOF BAS, and gap per fold.

### Hyperparameter tuning

Optuna study on LightGBM, 50 trials, objective = mean OOF BAS on a 3-fold inner CV. Parameters searched: `n_estimators`, `learning_rate`, `max_depth`, `num_leaves`, `subsample`, `colsample_bytree`, `min_child_samples`.

---

## Threshold Optimisation

After ensemble training, a grid search over 150 thresholds (0.05–0.80) finds the best High-class probability cutoff on OOF soft-vote probabilities. Any test sample with P(High) above this threshold is classified as High regardless of argmax, boosting High recall and balanced accuracy.

The same threshold is applied to `test_proba_ensemble` in the submission step (consistent probability scale).

---

## Submission

All three models are retrained on the full training set. Soft-vote probabilities on the test set are computed, the tuned High-class threshold is applied, and predictions are decoded back to string labels (`Low` / `Medium` / `High`).

Sanity checks before saving:
- Row count matches test set
- ID order preserved
- All labels are valid

Output saved to `data/submission.csv`. Submit to Kaggle to obtain the test balanced accuracy; compare against the local OOF score to detect distribution shift.

---

## Stack

- Language: Python 3
- Notebook: `app/irrigation_prediction.ipynb`
- Key libraries: `lightgbm`, `xgboost`, `catboost`, `optuna`, `imbalanced-learn`, `scikit-learn`, `pandas`, `numpy`, `matplotlib`, `seaborn`
- Dependencies: `requirements.txt`
