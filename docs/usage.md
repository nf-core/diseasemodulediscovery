# nf-core/diseasemodulediscovery: Usage

## :warning: Please read this documentation on the nf-core website: [https://nf-co.re/diseasemodulediscovery/usage](https://nf-co.re/diseasemodulediscovery/usage)

> _Documentation of pipeline parameters is generated automatically from the pipeline schema and can no longer be found in markdown files._

## Introduction

**nf-core/diseasemodulediscovery** is a bioinformatics pipeline for network medicine hypothesis generation, designed for identifying active/disease modules. Developed and maintained by the [RePo4EU](https://repo4.eu/) consortium, it aims to characterize the molecular mechanisms of diseases by analyzing the local neighborhood of disease-associated genes or proteins (seeds) within a molecular interaction network. The pipeline includes multiple disease module detection algorithms and an evaluation framework to compare the results returned by different methods.

## Running the pipeline

The typical command for running the pipeline is as follows:

```bash
nextflow run nf-core/diseasemodulediscovery \
   -profile docker \
   --seeds ./seeds.txt \
   --network ./ppi.csv \
   --id_space entrez \
   --outdir ./results
```

This will launch the pipeline with the `docker` configuration profile. See below for more information about profiles.

`--seeds` has to point to a text file with seed genes or proteins, without a header and one line per entry. Format example:

```csv title="seeds.txt"
2717
175
4669
4125
348
4126
411
```

`--network` has to point to file containing a background network. This can be a CSV edge list (without header), or a .gt, .graphml, or .dot file. Alternatively, you can choose one of the available background networks ([see below](#available-networks)). Format example:

```csv title="ppi.csv"
3920,5476
113457,4214
113457,7132
113457,1326
113457,1147
113457,3551
113457,29110
113457,8717
113457,9641
113457,9020
```

`--id_space` has to indicate the ID space your genes or proteins are using. For genes Entrez IDs, Ensembl IDs, and HGNC Symbols are supported. For proteins UniProt-AC IDs are supported.

Note that the pipeline will create the following files in your working directory:

```bash
work                # Directory containing the nextflow working files
<OUTDIR>            # Finished results in specified location (defined with --outdir)
.nextflow_log       # Log file from Nextflow
# Other nextflow hidden files, eg. history of pipeline runs and old logs.
```

If you wish to repeatedly use the same parameters for multiple runs, rather than specifying each flag in the command, you can specify these in a params file.

Pipeline settings can be provided in a `yaml` or `json` file via `-params-file <file>`.

> [!WARNING]
> Do not use `-c <file>` to specify parameters as this will result in errors. Custom config files specified with `-c` must only be used for [tuning process resource specifications](https://nf-co.re/docs/running/run-pipelines#configuring-pipelines), other infrastructural tweaks (such as output directories), or module arguments (args).

The above pipeline run specified with a params file in yaml format:

```bash
nextflow run nf-core/diseasemodulediscovery -profile docker -params-file params.yaml
```

with:

```yaml title="params.yaml"
input: './samplesheet.csv'
outdir: './results/'
<...>
```

You can also generate such `YAML`/`JSON` files via [nf-core/launch](https://nf-co.re/launch).

### Available networks

Instead of providing your own network file, you can choose from a variety of already prepared human PPI networks by specifying a key word instead of a file path. The available networks are:

| Key word                   | Version    | Nodes\* | Edges\*   | Description                                                                                                                                                                                                                                                 |
| -------------------------- | ---------- | ------- | --------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `string_min900`            | v12.0      | 11,971  | 93,559    | Human PPI network obtained from [STRING](https://string-db.org/), including highest-confidence physical and functional interactions with a score greater than 0.9.                                                                                          |
| `string_min700`            | v12.0      | 15,788  | 224,045   | Human PPI network obtained from [STRING](https://string-db.org/), including high-confidence physical and functional interactions with a score greater than 0.7.                                                                                             |
| `string_physical_min900`   | v12.0      | 7,722   | 34,141    | Human PPI network obtained from [STRING](https://string-db.org/), including highest-confidence physical interactions with a score greater than 0.9.                                                                                                         |
| `string_physical_min700`   | v12.0      | 10,465  | 78,878    | Human PPI network obtained from [STRING](https://string-db.org/), including highest-confidence physical interactions with a score greater than 0.7.                                                                                                         |
| `biogrid`                  | 4.4.242    | 18,101  | 865,553   | Human PPI network obtained from [BioGRID](https://thebiogrid.org/).                                                                                                                                                                                         |
| `hippie_high_confidence`   | v2.3       | 13,246  | 112,202   | Human PPI network obtained from [HIPPIE](https://cbdm-01.zdv.uni-mainz.de/~mschaefer/hippie/index.php), including only high-confidence interactions with a [score greater than 0.73](https://cbdm-01.zdv.uni-mainz.de/~mschaefer/hippie/information.php).   |
| `hippie_medium_confidence` | v2.3       | 16,613  | 637,499   | Human PPI network obtained from [HIPPIE](https://cbdm-01.zdv.uni-mainz.de/~mschaefer/hippie/index.php), including only medium-confidence interactions with a [score greater than 0.63](https://cbdm-01.zdv.uni-mainz.de/~mschaefer/hippie/information.php). |
| `iid`                      | 18.03.2025 | 19,598  | 1,202,716 | Human PPI network obtained from [IID](https://thebiogrid.org/).                                                                                                                                                                                             |
| `nedrex`                   | 18.03.2025 | 18,718  | 935,139   | Human PPI network queried from [NeDRexDB](https://nedrex.net/), including only experimentally validated interactions.                                                                                                                                       |
| `nedrex_high_confidence`   | 18.03.2025 | 12,827  | 95,944    | Human PPI network queried from [NeDRexDB](https://nedrex.net/), including only experimentally validated high-confidence interactions with a score greater than 13.5.                                                                                        |

`*The numbers of nodes and edges refer to the UniProt ID versions.`

Usage example:

```bash
nextflow run nf-core/diseasemodulediscovery \
   -profile docker \
   --seeds ./seeds.txt \
   --network string_min900 \
   --id_space uniprot \
   --outdir ./results
```

This will automatically download and apply the `string_min900` network.
The prepared networks are hosted via [Zenodo](https://zenodo.org/records/15049754).
All networks are available for all supported ID spaces.
The correct ID space is automatically determined based on the `--id_space` parameter.
For details on the network preparation procedure (including ID mapping, links to original sources, and network sizes) see the corresponding [git repo](https://github.com/REPO4EU/network_preparation).

### Multiple seed files or networks

You can also use the `--seeds` and `--network` parameters to define multiple files as comma-separated lists:

```bash
nextflow run nf-core/diseasemodulediscovery \
   -profile <docker/singularity/conda> \
   --seeds <SEED_FILE_1,SEED_FILE_2,...> \
   --network <NETWORK_FILE_1,NETWORK_FILE_2,...> \
   --outdir <OUTDIR>
```

If multiple files are provided for both options, the pipeline will run for every possible combination of seeds and network files.

In case you are only interested in specific combinations, seeds-network pairs can be specified via a CSV samplesheet:

```csv, title="samplesheet.csv"
seeds,network
seed_file_1.csv,network_1.csv
seed_file_2.csv,network_2.csv
seed_file_2.csv,network_1.csv
```

Each row defines a seeds-network pair.

You can run the pipeline with a samplesheet using the `--input` parameter instead of `--seeds` and `--network`:

```bash
nextflow run nf-core/diseasemodulediscovery \
   -profile <docker/singularity/conda> \
   --input samplesheet.csv \
   --outdir <OUTDIR>
```

### Skipping steps

Most pipeline steps can be skipped using `--skip_<PIPELINE_STEP>`. E.g., if you are only interested in module discovery, you can skip the evaluation steps using:

```bash
nextflow run nf-core/diseasemodulediscovery \
   -profile <docker/singularity/conda> \
   --input samplesheet.csv \
   --outdir <OUTDIR> \
   --skip_evaluation
```

You can then later continue the pipeline (including evaluation) using the `-resume` option:

```bash
nextflow run nf-core/diseasemodulediscovery \
   -profile <docker/singularity/conda> \
   --input samplesheet.csv \
   --outdir <OUTDIR> \
   -resume
```

To see the full list of skipping options, please refer to the [parameter documentation](https://nf-co.re/diseasemodulediscovery/parameters).

### Perturbation-based analyses

Since the input perturbation-based analyses workflows can be computationally expensive, the pipeline does not run them by default.

Use `--run_seed_perturbation` to perform a leave-one-out analysis. This option sequentially removes each seed gene or protein from the seed file input. The module identification methods are then rerun on these perturbed datasets to evaluate their robustness to small input changes and their ability to reintegrate the omitted seeds.

Use `--run_network_perturbation` to repeatedly rewire the edges of the input network while preserving the degree of each node. The pipeline then reruns the module identification methods on these rewired networks. If rewiring has little effect, it suggests that the modules are driven mainly by node degree rather than by specific edge connections.

The pipeline saves the rewired networks (please refer to the [output documentation](https://nf-co.re/diseasemodulediscovery/output)), which can be reused in future analyses with the same original input network. To do so, provide the path to the folder containing the rewired networks via the `--perturbed_networks` parameter. If multiple networks are used, the folders specified in `--perturbed_networks` must be given in the same order as the corresponding input networks.

```bash
nextflow run nf-core/diseasemodulediscovery \
   -profile <docker/singularity/conda> \
   --seeds <SEED_FILE> \
   --network <NETWORK_FILE_1,NETWORK_FILE_2,...> \
   --perturbed_networks <PATH_TO_PERTURBED_NETWORK_FOLDER_1,PATH_TO_PERTURBED_NETWORK_FOLDER_2,...> \
   --outdir <OUTDIR>
```

Alternatively, they can be specified using the samplesheet:

```csv, title="samplesheet.csv"
seeds,network,perturbed_networks
seed_file_1.csv,network_1.csv,/path/to/perturbed/networks/network_1
seed_file_2.csv,network_2.csv,/path/to/perturbed/networks/network_2
seed_file_2.csv,network_1.csv,/path/to/perturbed/networks/network_1
```

### DIGEST mapping files

DIGEST relies on precomputed mapping files (~720 MB), which the pipeline downloads from the DIGEST API once per run. This takes several minutes and requires internet access. To reuse the files in later runs, save them with `--save_digest_mapping_files` and pass the saved directory via `--digest_mapping_files`, which skips the download:

```bash
nextflow run nf-core/diseasemodulediscovery \
   -profile <docker/singularity/conda> \
   --input samplesheet.csv \
   --outdir <OUTDIR> \
   --digest_mapping_files <OLD_OUTDIR>/reference/digest/mapping_files
```

This is also the way to run DIGEST on compute nodes without internet access: download the files once on a machine with internet access and point `--digest_mapping_files` to them.

### Module annotation

The pipeline can annotate the disease modules with biological data (targeting drugs, side effects, associated disorders, cellular localization) queried from [NeDRexDB](https://nedrex.net/), and export them in [BioPAX](https://www.biopax.org/) format. Since this step queries an external database and validating the BioPAX files can take some time, it is not run by default. Use `--run_annotation` to enable it. It is currently only supported for Entrez and UniProt IDs (`--id_space entrez` or `--id_space uniprot`).

The resulting BioPAX files are validated with the [BioPAX Validator](https://github.com/BioPAX/validator). Use `--add_variants` to also add genetic variants to the BioPAX files (this disables the validation).

```bash
nextflow run nf-core/diseasemodulediscovery \
   -profile <docker/singularity/conda> \
   --seeds <SEED_FILE> \
   --network <NETWORK_FILE> \
   --run_annotation \
   --outdir <OUTDIR>
```

### Using the pipeline with a different organism or custom ID space

The pipeline is currently designed for human data, and all [inbuilt networks](#available-networks) are available for humans only. However, most steps are agnostic of the organism and the ID space of the network nodes and seeds. By providing your own [seed and network files](#running-the-pipeline) and [skipping the steps](#skipping-steps) that rely on matching node IDs to external, human-specific resources, you can run the pipeline with completely custom node IDs. The steps that need to be skipped are:

- **ROBUST (bias-aware)** (`--skip_robust_bias_aware`) – maps node IDs to a human study-bias dataset
- **g\:Profiler** (`--skip_gprofiler`) and **DIGEST** (`--skip_digest`) – functional evaluation against external annotations. If your IDs are valid genes/proteins of a [supported organism](https://biit.cs.ut.ee/gprofiler/page/organism-list), you can keep g:Profiler by setting `--gprofiler_organism <organism>` instead of skipping it.
- **Drugst.One export** (`--skip_drugstone_export`) and **drug prioritization** (`--skip_drug_predictions`) – rely on Drugst.One
- **Module annotation** (`--run_annotation`) – queries NeDRex, which only contains human data. It is disabled by default, so do not enable it.

```bash
nextflow run nf-core/diseasemodulediscovery \
   -profile <docker/singularity/conda> \
   --seeds <CUSTOM_ID_SPACE_SEED_FILE> \
   --network <CUSTOM_ID_SPACE_NETWORK_FILE> \
   --skip_robust_bias_aware \
   --skip_gprofiler \
   --skip_digest \
   --skip_drugstone_export \
   --skip_drug_predictions \
   --outdir <OUTDIR>
```

> [!NOTE]
> The node IDs in your seed and network files must use the same ID space. Since all steps that depend on `--id_space` are skipped here, the parameter can be left at its default value.

### OS specifics

The pipeline works best in combination with Linux. Furthermore, some Docker images in the pipeline are natively only available for `amd64` but not the `arm` architecture.
Here are some tips to get the pipeline running with a different OS or architecture:

**macOS**

With macOS and Apple silicon, we had better experiences using the free version of [orbstack](https://orbstack.dev/download) instead of Docker Desktop for deploying the containers.

**Windows**

The most reliable solution is to work with the [Windows Subsystem for Linux (WSL)](https://documentation.ubuntu.com/wsl/latest/howto/install-ubuntu-wsl2/).

**What if it keeps failing?**

Most pipeline steps are not essential. If the pipeline keeps failing because of a specific process, you may be able to just [skip](#skipping-steps) that one.

### Updating the pipeline

When you run the above command, Nextflow automatically pulls the pipeline code from GitHub and stores it as a cached version. When running the pipeline after this, it will always use the cached version if available - even if the pipeline has been updated since. To make sure that you're running the latest version of the pipeline, make sure that you regularly update the cached version of the pipeline:

```bash
nextflow pull nf-core/diseasemodulediscovery
```

### Reproducibility

It is a good idea to specify the pipeline version when running the pipeline on your data. This ensures that a specific version of the pipeline code and software are used when you run your pipeline. If you keep using the same tag, you'll be running the same version of the pipeline, even if there have been changes to the code since.

First, go to the [nf-core/diseasemodulediscovery releases page](https://github.com/nf-core/diseasemodulediscovery/releases) and find the latest pipeline version - numeric only (eg. `1.3.1`). Then specify this when running the pipeline with `-r` (one hyphen) - eg. `-r 1.3.1`. Of course, you can switch to another version by changing the number after the `-r` flag.

This version number will be logged in reports when you run the pipeline, so that you'll know what you used when you look back in the future. For example, at the bottom of the MultiQC reports.

To further assist in reproducibility, you can use share and reuse [parameter files](#running-the-pipeline) to repeat pipeline runs with the same settings without having to write out a command with every single parameter.

> [!TIP]
> If you wish to share such profile (such as upload as supplementary material for academic publications), make sure to NOT include cluster specific paths to files, nor institutional specific profiles.

## Core Nextflow arguments

> [!NOTE]
> These options are part of Nextflow and use a _single_ hyphen (pipeline parameters use a double-hyphen)

### `-profile`

Use this parameter to choose a configuration profile. Profiles can give configuration presets for different compute environments.

Several generic profiles are bundled with the pipeline which instruct the pipeline to use software packaged using different methods (Docker, Singularity, Podman, Shifter, Charliecloud, Apptainer, Conda) - see below.

> [!IMPORTANT]
> We highly recommend the use of Docker or Singularity containers for full pipeline reproducibility, however when this is not possible, Conda is also supported.

The pipeline also dynamically loads configurations from [https://github.com/nf-core/configs](https://github.com/nf-core/configs) when it runs, making multiple config profiles for various institutional clusters available at run time. For more information and to check if your system is supported, please see the [nf-core/configs documentation](https://github.com/nf-core/configs#documentation).

Note that multiple profiles can be loaded, for example: `-profile test,docker` - the order of arguments is important!
They are loaded in sequence, so later profiles can overwrite earlier profiles.

If `-profile` is not specified, the pipeline will run locally and expect all software to be installed and available on the `PATH`. This is _not_ recommended, since it can lead to different results on different machines dependent on the computer environment.

- `test`
  - A profile with a complete configuration for automated testing
  - Includes links to test data so needs no other parameters
- `docker`
  - A generic configuration profile to be used with [Docker](https://docker.com/)
- `singularity`
  - A generic configuration profile to be used with [Singularity](https://sylabs.io/docs/)
- `podman`
  - A generic configuration profile to be used with [Podman](https://podman.io/)
- `shifter`
  - A generic configuration profile to be used with [Shifter](https://nersc.gitlab.io/development/shifter/how-to-use/)
- `charliecloud`
  - A generic configuration profile to be used with [Charliecloud](https://charliecloud.io/)
- `apptainer`
  - A generic configuration profile to be used with [Apptainer](https://apptainer.org/)
- `wave`
  - A generic configuration profile to enable [Wave](https://seqera.io/wave/) containers. Use together with one of the above (requires Nextflow `24.03.0-edge` or later).
- `conda`
  - A generic configuration profile to be used with [Conda](https://conda.io/docs/). Please only use Conda as a last resort i.e. when it's not possible to run the pipeline with Docker, Singularity, Podman, Shifter, Charliecloud, or Apptainer.

### `-resume`

Specify this when restarting a pipeline. Nextflow will use cached results from any pipeline steps where the inputs are the same, continuing from where it got to previously. For input to be considered the same, not only the names must be identical but the files' contents as well. For more info about this parameter, see [this blog post](https://www.nextflow.io/blog/2019/demystifying-nextflow-resume.html).

You can also supply a run name to resume a specific run: `-resume [run-name]`. Use the `nextflow log` command to show previous run names.

### `-c`

Specify the path to a specific config file (this is a core Nextflow command). See the [nf-core website documentation](https://nf-co.re/usage/configuration) for more information.

## Custom configuration

### Resource requests

Whilst the default requirements set within the pipeline will hopefully work for most people and with most input data, you may find that you want to customise the compute resources that the pipeline requests. Each step in the pipeline has a default set of requirements for number of CPUs, memory and time. For most of the pipeline steps, if the job exits with any of the error codes specified [here](https://github.com/nf-core/rnaseq/blob/4c27ef5610c87db00c3c5a3eed10b1d161abf575/conf/base.config#L18) it will automatically be resubmitted with higher resources request (2 x original, then 3 x original). If it still fails after the third attempt then the pipeline execution is stopped.

To change the resource requests, please see the [max resources](https://nf-co.re/docs/running/configuration/nextflow-for-your-system#set-max-resources) and [customise process resources](https://nf-co.re/docs/running/configuration/nextflow-for-your-system#customize-process-resources) section of the nf-core website.

### Custom Containers

In some cases, you may wish to change the container or conda environment used by a pipeline steps for a particular tool. By default, nf-core pipelines use containers and software from the [biocontainers](https://biocontainers.pro/) or [bioconda](https://bioconda.github.io/) projects. However, in some cases the pipeline specified version maybe out of date.

To use a different container from the default container or conda environment specified in a pipeline, please see the [updating tool versions](https://nf-co.re/docs/running/configuration/nextflow-for-your-system#update-tool-versions) section of the nf-core website.

### Custom Tool Arguments

A pipeline might not always support every possible argument or option of a particular tool used in pipeline. Fortunately, nf-core pipelines provide some freedom to users to insert additional parameters that the pipeline does not include by default.

To learn how to provide additional arguments to a particular tool of the pipeline, please see the [customising tool arguments](https://nf-co.re/docs/running/configuration/nextflow-for-your-system#modifying-tool-arguments) section of the nf-core website.

### nf-core/configs

In most cases, you will only need to create a custom config as a one-off but if you and others within your organisation are likely to be running nf-core pipelines regularly and need to use the same settings regularly it may be a good idea to request that your custom config file is uploaded to the `nf-core/configs` git repository. Before you do this please can you test that the config file works with your pipeline of choice using the `-c` parameter. You can then create a pull request to the `nf-core/configs` repository with the addition of your config file, associated documentation file (see examples in [`nf-core/configs/docs`](https://github.com/nf-core/configs/tree/master/docs)), and amending [`nfcore_custom.config`](https://github.com/nf-core/configs/blob/master/nfcore_custom.config) to include your custom profile.

See the main [Nextflow documentation](https://www.nextflow.io/docs/latest/config.html) for more information about creating your own configuration files.

If you have any questions or issues please send us a message on [Slack](https://nf-co.re/join/slack) on the [`#configs` channel](https://nfcore.slack.com/channels/configs).

## Running in the background

Nextflow handles job submissions and supervises the running jobs. The Nextflow process must run until the pipeline is finished.

The Nextflow `-bg` flag launches Nextflow in the background, detached from your terminal so that the workflow does not stop if you log out of your session. The logs are saved to a file.

Alternatively, you can use `screen` / `tmux` or similar tool to create a detached session which you can log back into at a later time.
Some HPC setups also allow you to run nextflow within a cluster job submitted your job scheduler (from where it submits more jobs).

## Nextflow memory requirements

In some cases, the Nextflow Java virtual machines can start to request a large amount of memory.
We recommend adding the following line to your environment to limit this (typically in `~/.bashrc` or `~./bash_profile`):

```bash
NXF_OPTS='-Xms1g -Xmx4g'
```
