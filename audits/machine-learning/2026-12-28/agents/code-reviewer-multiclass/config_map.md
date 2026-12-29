| Key | Read by | Effect or note |
|---|---|---|
| dataset.directory | project.load_expression, Snakefile | folder under $DATA |
| dataset.checksums | project, make_splits, Snakefile | input verification |
| dataset.expected_shape | project | shape check |
| dataset.classes | load_config, tables, figures | must equal hard-coded CLASS_ORDER |
| split.seed, fractions | make_splits | split only; training seeds hard-coded 42 |
| split.manifest | all stages | path |
| preprocessing.n_features | fit_preprocessing | 1,000 |
| candidates.* | train.py | grids; logistic_c also used by PCA and autoencoder |
| reduction.n_components | train.py | 50 |
| contrast.* | evaluate.py | bootstrap |
| frozen.* | make_splits, fit_preprocessing, train | evaluate only copies them (COD-201) |

No unread key. Hard-coded: seeds; MLP units, dropout, batch 32, epochs 100, patience 12; forest trees 500; autoencoder layout, 10 per cent holdout; figure top 25; report prose and `date` in `config/report.yaml`.
