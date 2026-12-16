//
// Prepares the input for ROBUST_BIAS_AWARE and runs the tool
//

include { GRAPHTOOLPARSER   } from '../../../modules/local/graphtoolparser/main'
include { ROBUSTBIASAWARE   } from '../../../modules/local/robust_bias_aware/main'

workflow GT_ROBUSTBIASAWARE {
    take:
    ch_seeds                                // channel: [ val(meta[id,seeds_id,network_id]), path(seeds) ]
    ch_network                              // channel: [ val(meta[id,network_id]), path(network) ]
    idspace

    main:

    GRAPHTOOLPARSER(ch_network, "robust")

    def idspaceUpper = idspace.toUpperCase()

    // Warn once per run if the study bias scores cannot be applied
    // TODO: remove the Entrez case once robust-bias-aware reads the Entrez IDs of its study bias scores as strings
    idspaceUpper.subscribe { id ->
        if (id == "ENSEMBL") {
            log.warn "ROBUST (bias-aware) provides no study bias scores for Ensembl IDs. It runs without bias correction."
        } else if (id == "ENTREZ") {
            log.warn "ROBUST (bias-aware) currently cannot apply its study bias scores to Entrez IDs (bug in robust-bias-aware 0.0.1). It runs without bias correction."
        }
    }

    // channel: [ val(meta[id,seeds_id,network_id), path(seeds), path(network) ]
    ch_robust_bias_aware_input = ch_seeds
        .map{ meta, seeds -> [meta.network_id, meta, seeds]}
        .combine(GRAPHTOOLPARSER.out.network.map{ meta, network -> [meta.network_id, meta, network]}, by: 0)
        .map{_network_id, seeds_meta, seeds, network_meta, network ->
            def meta = seeds_meta + network_meta
            meta.id = seeds_meta.seeds_id + "." + network_meta.id
            meta.amim = "robust_bias_aware"
            [meta, seeds, network]
        }

    ROBUSTBIASAWARE(ch_robust_bias_aware_input, idspaceUpper)

    emit:
    module   = ROBUSTBIASAWARE.out.module  // channel: [ val(meta[id,module_id,amim,seeds_id,network_id]), path(module) ]
}
