// Many additional examples for nextflow modules are available at https://github.com/nf-core/modules/tree/master/modules/nf-core

process DIAMOND {                           // Process name, should be all upper case
    tag "$meta.id"                          // Used to display the process in the progress overview
    label 'process_low'                     // Used to allocate resources; see conf/base.config for label-specific settings

    conda "${moduleDir}/environment.yml"
    container "${workflow.containerEngine in ['singularity', 'apptainer'] && !task.ext.singularity_pull_docker_container
        ? 'https://community-cr-prod.seqera.io/docker/registry/v2/blobs/sha256/b4/b42ba862e2053b1a7fa79819ed06dfe667c796e790ed6d2c9757ee94b55bea74/data'
        : 'community.wave.seqera.io/library/diamond:45ab8c0af709ba4a'}" // automatically generated

    input:                                            // Define the input channels
    tuple val(meta), path(seeds), path (network)      // Paths to seeds file and network file
    val n                                             // DIAMOnD specific parameter "n"
    val alpha                                         // DIAMOnD spefific parameter "alpha"

    output:                                 // Define output files, "emit" is only used to access the corresponding outputs externally
    tuple val(meta), path("${meta.id}.first_${n}_added_nodes_weight_${alpha}.txt")   , emit: module       // Define a pattern for the output file (can also be the full name, if known), emit -> the active module
    tuple val("${task.process}"), val('python'), eval("python --version | sed 's/Python //g'"), emit: versions_python, topic: versions
    tuple val("${task.process}"), val('diamond-module'), eval("python -c \"from importlib.metadata import version; print(version('diamond-module'))\""), emit: versions_diamondmodule, topic: versions
    tuple val("${task.process}"), val('networkx'), eval('python -c "import networkx; print(networkx.__version__)"'), emit: versions_networkx, topic: versions
    tuple val("${task.process}"), val('scipy'), eval('python -c "import scipy; print(scipy.__version__)"'), emit: versions_scipy, topic: versions
    tuple val("${task.process}"), val('numpy'), eval('python -c "import numpy; print(numpy.__version__)"'), emit: versions_numpy, topic: versions

    // Access inputs, parameters, etc. with the "$" operator
    script:
    """
    diamond-module \\
        $network \\
        $seeds \\
        $n \\
        $alpha \\
        ${meta.id}.first_${n}_added_nodes_weight_${alpha}.txt
    """
}
