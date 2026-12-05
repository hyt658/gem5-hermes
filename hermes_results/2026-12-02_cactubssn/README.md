# cactuBSSN (12/02)

`cactuBSSN_s` was the only other SPEC CPU2017 program with notable LLC MPKI
early in its run, so we ran it with Hermes. Final setting, threshold +5,
20M warmup and 50M measured, after 100M (`ff100M`) or 300M (`ff300M`) of
fast-forward. Commands are in `benches_cactu.txt` and `configs_cactu.txt`.
The `_st` runs add `--hermes-stores` (store Hermes).

| | ff100M | ff300M |
|---|---:|---:|
| LLC MPKI (baseline) | 6.09 | 6.09 |
| LLC misses that are stores (`ReadExReq`) | 304,594 of 304,623 | same |
| IPC, baseline | 1.4235 | 1.4235 |
| Hermes-O / base | 0.0% | 0.0% |
| Hermes-P / base | 0.0% | 0.0% |
| Hermes-O + store Hermes / base | -0.18% | -0.21% |
| Store POPET accuracy / coverage | 99.8% / 99.98% | 99.8% / 99.98% |

Almost every LLC miss is a store, so load Hermes has nothing to predict.
Store Hermes predicts the stores well, but without the TSO store limit
stores are not on the critical path, so IPC does not improve.
