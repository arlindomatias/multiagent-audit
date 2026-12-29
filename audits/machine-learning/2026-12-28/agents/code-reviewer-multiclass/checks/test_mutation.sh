# COD-205. Run from anywhere, after setup_copy.sh. Works on the copy only.
# Expected: all tests pass although preprocessing is now fitted on every sample.
cd /tmp/opencode/code-reviewer-multiclass/repo
sed -i 's/preprocessor.fit(train_features)/preprocessor.fit(features)/' scripts/expression_classification/fit_preprocessing.py
grep -n "preprocessor.fit" scripts/expression_classification/fit_preprocessing.py
cd multiclass_cancer_classification
$HOME/anaconda3/envs/multiclass-cancer/bin/python -m pytest -q -p no:cacheprovider 2>&1 | tail -3
