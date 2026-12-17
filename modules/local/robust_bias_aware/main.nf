process ROBUSTBIASAWARE {
    tag "$meta.id"
    label 'process_low'
    conda "${moduleDir}/environment.yml"
    container "${workflow.containerEngine in ['singularity', 'apptainer'] && !task.ext.singularity_pull_docker_container
        ? 'https://community-cr-prod.seqera.io/docker/registry/v2/blobs/sha256/67/67199b2eb61066ca8819cdeac0ae810a96f46d8d77e0697d38371004493d4625/data'
        : 'community.wave.seqera.io/library/robust_bias_aware:839067d9844ef042'}" // automatically generated

    input:
    tuple val(meta), path(seeds), path (network)
    val idspace

    output:
    tuple val(meta), path("${meta.id}.graphml")  , emit: module
    tuple val("${task.process}"), val('python'), eval("python --version | sed 's/Python //g'"), emit: versions_python, topic: versions
    tuple val("${task.process}"), val('robust-bias-aware'), eval("pip show robust-bias-aware | sed -n 's/^Version: //p'"), emit: versions_robustbiasaware, topic: versions
    script:
    def args = task.ext.args ?: ''          // Get possible alpha, beta, n, and tau arguments for robust, see TODO above
    // robust-bias-aware only provides study bias scores for gene symbols, Entrez and UniProt IDs.
    // Other ID spaces (Ensembl) fall back to GENE_SYMBOL, so no scores match and no bias correction is applied.
    def identifier ="${idspace}" == "SYMBOL" ? "GENE_SYMBOL":
                    "${idspace}" == "ENTREZ" ? "${idspace}":
                    "${idspace}" == "UNIPROT" ? "${idspace}":
                    "GENE_SYMBOL"
    """
    robust-bias-aware --seeds $seeds --outfile "${meta.id}.graphml" --namespace $identifier --network $network  $args
    """
}
