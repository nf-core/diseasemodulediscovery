# nf-core/diseasemodulediscovery: Changelog

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/)
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## v1.1.0dev - [date]

### `Added`

### `Fixed`

### `Dependencies`

### `Deprecated`

## v1.0.0 - Awakening Andromeda - [2026-12-22]

Initial release of nf-core/diseasemodulediscovery, created with the [nf-core](https://nf-co.re/) template.

### Credits

Special thanks to the following for their contributions to the release:

- [Johannes Kersting](https://github.com/JohannesKersting)
- [Lisa Spindler](https://github.com/lspindler2509)
- [Quim Aguirre](https://github.com/quimaguirre)
- [Quirin Manz](https://github.com/quirinmanz)
- [Chloé Bucheron](https://github.com/ChloeBubu)
- [Houyem Toukabri](https://github.com/htoukabri)
- [Mo Tan](https://github.com/Schansiate)
- [Tanja Pock](https://github.com/tanjapock)
- [Fernando M. Delgado-Chaves](https://github.com/fmdelgado)

Thank you to everyone else who has helped out and reviewed the pipeline, especially:

- [Judith Bernett](https://github.com/JudithBernett)
- [Louis Le Nézet](https://github.com/LouisLeNezet)

### `Added`

- Input of seed genes/proteins and molecular interaction networks via `--seeds` and `--network`, or as combinations in a samplesheet via `--input`, with Entrez, gene symbol, UniProt, or Ensembl IDs.
- Prepared human networks that can be used by name, e.g., `--network string_physical_min900` (variants of STRING, BioGRID, HIPPIE, IID, and NeDRex).
- Disease module inference with DIAMOnD, DOMINO, ROBUST, ROBUST (bias-aware), first neighbors, and random walk with restart (RWR).
- Module evaluation:
  - Over-representation analysis with g:Profiler.
  - Functional coherence analysis with DIGEST.
  - Network topology analysis and pairwise overlaps between modules.
  - Seed perturbation-based evaluation of robustness and seed rediscovery (`--run_seed_perturbation`).
  - Network perturbation-based evaluation of robustness (`--run_network_perturbation`), optionally with precomputed perturbed networks (`--perturbed_networks`).
- Drug prioritization and export of the modules to the network medicine web tool Drugst.One.
- Visualization of the modules and the prioritized drugs as static and interactive networks.
- Annotation of the modules with biological data from NeDRexDB and conversion to BioPAX (`--run_annotation`).
- Summary of all results and evaluations in a MultiQC report.

### `Fixed`

### `Dependencies`

### `Deprecated`
