/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    IMPORT LOCAL MODULES/SUBWORKFLOWS
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/

//
// MODULE: Loaded from modules/local/
//
include { INPUTCHECK                        } from '../modules/local/inputcheck/main'
include { GRAPHTOOLPARSER                   } from '../modules/local/graphtoolparser/main'
include { MULTIQCFORMATTER                  } from '../modules/local/multiqcformatter/main'
include { NETWORKANNOTATION                 } from '../modules/local/networkannotation/main'
include { SAVEMODULES                       } from '../modules/local/savemodules/main'
include { VISUALIZEMODULES                  } from '../modules/local/visualizemodules/main'
include { VISUALIZEMODULESDRUGS             } from '../modules/local/visualizemodulesdrugs/main'
include { GT2TSV as GT2TSV_MODULES          } from '../modules/local/gt2tsv/main'
include { GT2TSV as GT2TSV_NETWORK          } from '../modules/local/gt2tsv/main'
include { DIGEST_DIGEST as DIGEST_REFERENCEFREE  } from '../modules/local/digest/digest/main'
include { DIGEST_DIGEST as DIGEST_REFERENCEBASED } from '../modules/local/digest/digest/main'
include { DIGEST_SETUP                      } from '../modules/local/digest/setup/main'
include { MODULEOVERLAP                     } from '../modules/local/moduleoverlap/main'
include { DRUGPREDICTIONS                   } from '../modules/local/drugpredictions/main'
include { TOPOLOGY                          } from '../modules/local/topology/main'
include { DRUGSTONEEXPORT                   } from '../modules/local/drugstoneexport/main'

//
// SUBWORKFLOW: Consisting of a mix of local and nf-core/modules
//
include { GT_BIOPAX             } from '../subworkflows/local/gt_biopax/main'
include { NETWORKEXPANSION      } from '../subworkflows/local/networkexpansion/main'
include { GT_SEEDPERTURBATION    } from '../subworkflows/local/gt_seedperturbation/main'
include { GT_NETWORKPERTURBATION } from '../subworkflows/local/gt_networkperturbation/main'

include { readTsvAsListOfMaps   } from '../subworkflows/local/utils_nfcore_diseasemodulediscovery_pipeline/main'

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    IMPORT NF-CORE MODULES/SUBWORKFLOWS
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/

//
// MODULE: Installed directly from nf-core/modules
//                                                //Evaluation
include { GPROFILER2_GOST        } from '../modules/nf-core/gprofiler2/gost/main'
include { MULTIQC                } from '../modules/nf-core/multiqc/main'
include { paramsSummaryMap       } from 'plugin/nf-schema'
include { paramsSummaryMultiqc   } from '../subworkflows/nf-core/utils_nfcore_pipeline'
include { softwareVersionsToYAML } from '../subworkflows/nf-core/utils_nfcore_pipeline'
include { methodsDescriptionText } from '../subworkflows/local/utils_nfcore_diseasemodulediscovery_pipeline'
include { multiqcTsvFromList     } from '../subworkflows/local/utils_nfcore_diseasemodulediscovery_pipeline'

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    Channel guide
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

ch_seeds: [ val(meta[id,seeds_id,network_id]), path(seeds) ]
    meta.id:
        - unique identifier for the specific seed file (combination of seeds_id and network_id)
        - used for process tags and output file names
    meta.seeds_id:
        - identifier for the input seed file (network_id not included)
        - used for naming modules (together with meta.id from ch_network)
        - used for merging ch_seeds and ch_modules (only in combination with meta.network_id!)
    meta.network_id:
        - used for merging ch_seeds and ch_network
        - used for merging ch_seeds and ch_modules (only in combination with meta.seeds_id!)
    seeds:
        - path to the seed file

ch_network: [ val(meta[id,network_id]), path(network) ]
    meta.id:
        - unique identifier for the specific network file (network_id)
        - used for process tags and output file names
        - used of naming modules (together with meta.seeds_id from ch_seeds)
    meta.network_id:
        - identifier for the input network file
        - used for merging ch_seeds and ch_network
    network:
        - path to the network file

ch_modules: [ val(meta[id,module_id,amim,seeds_id,network_id]), path(module) ]
    meta.id:
        - unique identifier for the specific module file (combination of seeds_id, network_id, and amim)
        - used for process tags and output file names
    meta.module_id:
        - currently the same as meta.id
    meta.seeds_id:
        - identifier for the input seed file (network_id not included)
        - used for merging ch_modules and ch_seeds (only in combination with meta.network_id!)
    meta.network_id:
        - identifier for the input network file
        - used for merging ch_modules and ch_seeds (only in combination with meta.seeds_id!)
    meta.amim:
        - identifier for the network expansion method
    module:
        - path to the module file

*/

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    RUN MAIN WORKFLOW
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/

workflow DISEASEMODULEDISCOVERY {

    take:
    multiqc_config
    multiqc_logo
    multiqc_methods_description
    outdir
    ch_seeds                // channel: [ val(meta[id,seeds_id,network_id]), path(seeds) ]
    ch_network              // channel: [ val(meta[id,network_id]), path(network) ]
    ch_perturbed_networks    // channel: [ val(meta[id,network_id]), [path(perturbed_networks)] ]
    id_space                    //  string: ID space of the seeds and networks
    networkexpansion_options    //     map: Options for the network expansion tools (skip flags and tool parameters)
    skip_visualization          // boolean: Skip the module visualization
    visualization_max_nodes     // integer: Maximum number of nodes of a module to be visualized
    skip_drugstone_export       // boolean: Skip the Drugst.One export
    drugstone_max_nodes         // integer: Maximum number of nodes of a module for Drugst.One
    run_annotation              // boolean: Run the module annotation and BioPAX conversion
    add_variants                // boolean: Add genomic variants to the BioPAX files
    validate_online             // boolean: Validate the BioPAX files online
    skip_evaluation             // boolean: Skip the module evaluation
    skip_gprofiler              // boolean: Skip the g:Profiler overrepresentation analysis
    skip_digest                 // boolean: Skip DIGEST
    digest_mapping_files        //  string: Path to pre-downloaded DIGEST mapping files
    skip_digest_reference_free  // boolean: Skip the reference-free DIGEST evaluation
    skip_digest_reference_based // boolean: Skip the reference-based DIGEST evaluation
    run_seed_perturbation       // boolean: Run the seed perturbation based evaluation
    run_network_perturbation    // boolean: Run the network perturbation based evaluation
    n_network_perturbations     // integer: Number of perturbed networks to generate
    skip_drug_predictions       // boolean: Skip the drug prioritization
    drugstone_algorithms        //  string: Comma-separated Drugst.One drug prioritization algorithms
    include_indirect_drugs      // boolean: Include indirect drugs in the drug prioritization
    include_non_approved_drugs  // boolean: Include non-approved drugs in the drug prioritization
    result_size                 // integer: Number of drugs returned by the drug prioritization

    main:

    // Value channels of params used by processes
    ch_id_space = channel.value(id_space)
    ch_validate_online = channel.value(validate_online)

    // Channels
    ch_multiqc_files = channel.empty()
    ch_seeds_empty_status = channel.empty()
    ch_module_empty_status = channel.empty()
    ch_visualization_skipped_status = channel.empty()
    ch_drugstone_skipped_status = channel.empty()

    // Run network parser for  networks, supported by graph-tool
    GRAPHTOOLPARSER(ch_network, 'gt')
    ch_network_multiqc = GRAPHTOOLPARSER.out.multiqc
        .map{ _meta, path -> path }
        .collectFile(
            cache: false,
            storeDir: "${outdir}/mqc_summaries",
            name: 'input_network_mqc.tsv',
            keepHeader: true,
            sort: { file -> file.text }
        )
    ch_multiqc_files = ch_multiqc_files.mix(ch_network_multiqc)
    ch_network_gt = GRAPHTOOLPARSER.out.network

    // Check input
    // channel: [ val(meta[id,seeds_id,network_id]), path(seeds), path(network) ]
    ch_seeds_network = ch_seeds
        .map{ meta, seeds -> [meta.network_id, meta, seeds]}
        .combine(ch_network_gt.map{meta, network -> [meta.network_id, network]}, by: 0)
        .map{_key, meta, seeds, network -> [meta, seeds, network]}

    INPUTCHECK(ch_seeds_network)
    ch_seeds = INPUTCHECK.out.seeds
    ch_seeds_multiqc = INPUTCHECK.out.multiqc
        .map{ _meta, path -> path }
        .collectFile(
            cache: false,
            storeDir: "${outdir}/mqc_summaries",
            name: 'input_seeds_mqc.tsv',
            keepHeader: true,
            sort: { file -> file.text }
        )
    ch_multiqc_files = ch_multiqc_files.mix(ch_seeds_multiqc)

    // Save status for workflow summary
    ch_seeds_empty_status = ch_seeds_network
        .map{meta, _seeds, _network -> meta.id}
        .join(INPUTCHECK.out.seeds.map{ meta, seeds -> [meta.id, seeds]}, by: 0, remainder: true)
        .map{id, seeds -> [id, seeds == null] }

    // Add seeds modules to module channel
    // channel: [ val(meta[id,module_id,amim,seeds_id,network_id]), path(module)]
    ch_modules = INPUTCHECK.out.seeds_module
        .map{meta, path ->
            def dup = meta.clone()
            dup.amim = "no_tool"
            dup.id = meta.id + "." + dup.amim
            dup.module_id = dup.id
            [ dup, path ]
        }

    /*
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        NETWORK EXPANSION
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    */

    // Network expansion tools
    NETWORKEXPANSION(ch_seeds, ch_network_gt, networkexpansion_options)
    ch_modules = ch_modules.mix(NETWORKEXPANSION.out.modules) // channel: [ val(meta[id,module_id,amim,seeds_id,network_id]), path(module)]

    // Topology evaluation
    TOPOLOGY(ch_modules)
    ch_topology_multiqc = TOPOLOGY.out.topology
        .map{ _meta, path -> path }
        .collectFile(
            cache: false,
            storeDir: "${outdir}/mqc_summaries",
            name: 'topology_mqc.tsv',
            keepHeader: true
        )
    ch_multiqc_files = ch_multiqc_files.mix(ch_topology_multiqc)

    // Add topology information to module metadata
    // channel: [ val(meta[id,module_id,amim,seeds_id,network_id]), val(topology[nodes,edges]) ]
    ch_topology = TOPOLOGY.out.topology
        .map{meta, path -> [meta, readTsvAsListOfMaps(path)]}.transpose() // Parse topology information from tsv file
        .map{meta, topology -> [meta, topology + ["nodes": topology["nodes"].toInteger(), "edges": topology["edges"].toInteger()]]} // Parse to integer
        .map{meta, topology -> [meta, topology.subMap("nodes", "edges")]} // Select only nodes and edges

    // channel: [ val(meta[id,module_id,amim,seeds_id,network_id,nodes,edges]), path(module) ]
    ch_modules = ch_modules
        .join(ch_topology, by: 0, failOnDuplicate: true, failOnMismatch: true) // Join topology information to module metadata
        .map{meta, module, topology -> [meta + topology, module]}

    // Annotate with network properties
    // channel: [ val(meta[id,module_id,amim,seeds_id,network_id]), path(module), path(network) ]
    ch_module_network = ch_modules
        .map{ meta, module -> [meta.network_id, meta, module]}
        .combine(ch_network_gt.map{meta, network -> [meta.network_id, network]}, by: 0)
        .map{_network_id, meta, module, network -> [meta, module, network]}

    NETWORKANNOTATION(ch_module_network)
    ch_modules = NETWORKANNOTATION.out.module

    // Save modules
    SAVEMODULES(ch_modules)
    ch_nodes_tsv_not_empty = SAVEMODULES.out.nodes_tsv
        .filter{meta, _module -> meta.nodes > 0} // Filter out empty modules

    // Separate empty modules
    ch_modules_empty_not_empty = ch_modules
        .branch{ meta, _module ->
            empty: meta.nodes == 0
            not_empty: meta.nodes > 0
        }
    ch_modules_not_empty = ch_modules_empty_not_empty.not_empty

    // Save status for workflow summary
    ch_module_empty_status = ch_module_empty_status
        .mix(ch_modules_empty_not_empty.empty.map {meta, _module -> [meta.id, true] })
        .mix(ch_modules_empty_not_empty.not_empty.map {meta, _module -> [meta.id, false] })

    // Warning for empty modules in MultiQC report
    ch_modules_empty_not_empty
        .empty
        .map {meta, _module -> "$meta.id\t$meta.nodes" }
        .collect()
        .map { tsv_data ->
            def header = ["Module\tNodes"]
            multiqcTsvFromList(tsv_data, header)
        }
        .collectFile(
            cache: false,
            storeDir: "${outdir}/mqc_summaries",
            name: "warn_empty_modules_mqc.tsv",
        ).set { ch_modules_empty_multiqc }
    ch_multiqc_files = ch_multiqc_files.mix(ch_modules_empty_multiqc)

    // Visualize modules
    if(!skip_visualization){
        ch_visualization_input = ch_modules_not_empty
            .branch {meta, _module ->
                fail: meta.nodes > visualization_max_nodes
                pass: true
            }

        // Save status for workflow summary
        ch_visualization_skipped_status = ch_visualization_skipped_status
            .mix(ch_visualization_input.fail.map {meta, _module -> [meta.id, true] })
            .mix(ch_visualization_input.pass.map {meta, _module -> [meta.id, false] })

        // MultiQC report warning for too many nodes
        ch_visualization_input
            .fail
            .map {meta, _module -> "$meta.id\t$meta.nodes" }
            .collect()
            .map { tsv_data ->
                def header = ["Module\tNodes"]
                multiqcTsvFromList(tsv_data, header)
            }
            .collectFile(
                cache: false,
                storeDir: "${outdir}/mqc_summaries",
                name: "warn_visualization_max_nodes_mqc.tsv",
            ).set { ch_visualization_multiqc }
        ch_multiqc_files = ch_multiqc_files.mix(ch_visualization_multiqc)

        VISUALIZEMODULES(ch_visualization_input.pass)
    }

    // Drugstone export
    if(!skip_drugstone_export){
        ch_drugstone_export_input = ch_modules_not_empty
            .branch {meta, _module ->
                fail: meta.nodes > drugstone_max_nodes
                pass: true
            }

        // Save status for workflow summary
        ch_drugstone_skipped_status = ch_drugstone_skipped_status
        .mix(ch_drugstone_export_input.fail.map {meta, _module -> [meta.id, true] })
        .mix(ch_drugstone_export_input.pass.map {meta, _module -> [meta.id, false] })

        // MultiQC report warning for too many nodes
        ch_drugstone_export_input
            .fail
            .map {meta, _module -> "$meta.id\t$meta.nodes" }
            .collect()
            .map { tsv_data ->
                def header = ["Module\tNodes"]
                multiqcTsvFromList(tsv_data, header)
            }
            .collectFile(
                cache: false,
                storeDir: "${outdir}/mqc_summaries",
                name: "warn_drugstone_max_nodes_mqc.tsv",
            ).set { ch_drugstone_multiqc }
        ch_multiqc_files = ch_multiqc_files.mix(ch_drugstone_multiqc)

        DRUGSTONEEXPORT(ch_drugstone_export_input.pass, ch_id_space)
        ch_drugstone_export_multiqc = DRUGSTONEEXPORT.out.link
            .map{ _meta, path -> path }
            .collectFile(
                cache: false,
                storeDir: "${outdir}/mqc_summaries",
                name: 'drugstone_link_mqc.tsv',
                keepHeader: true
            )
        ch_multiqc_files = ch_multiqc_files.mix(ch_drugstone_export_multiqc)
    }

    // Annotation and BIOPAX conversion
    if(run_annotation){
        if( id_space != "symbol" & id_space != "ensembl" ){
            GT_BIOPAX(ch_modules, ch_id_space, ch_validate_online, add_variants)
        } else {
            log.warn("Ignoring --run_annotation: annotation and BioPAX conversion currently only support uniprot or entrez IDs")
        }
    }

    /*
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        MODULE EVALUATION
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    */

    if(!skip_evaluation){
        GT2TSV_MODULES(ch_modules_not_empty, "gene_id")     // g:Profiler query, read from the gene_id column
        GT2TSV_NETWORK(ch_network_gt, "")                   // g:Profiler background, a one-column file is read without header

        // channel: [ val(meta), path(nodes) ]
        ch_nodes = GT2TSV_MODULES.out.nodes

        // Module overlap
        ch_overlap_input = ch_nodes_tsv_not_empty
            .multiMap { meta, nodes ->
                ids: meta.id
                nodes: nodes
            }
        MODULEOVERLAP(
            ch_overlap_input.ids.collect(),
            ch_overlap_input.nodes.collect()
        )
        ch_multiqc_files = ch_multiqc_files
            .mix(MODULEOVERLAP.out.jaccard_multiqc)
            .mix(MODULEOVERLAP.out.shared_multiqc)
            .mix(MODULEOVERLAP.out.jaccard_no_seeds_multiqc)
            .mix(MODULEOVERLAP.out.shared_no_seeds_multiqc)

        // Overrepresentation analysis
        if(!skip_gprofiler){
            ch_gprofiler_input = ch_nodes
                .map{ meta, path -> [meta.network_id, meta, path]}
                .combine(GT2TSV_NETWORK.out.nodes.map{meta, path -> [meta.id, path]}, by: 0)
                .multiMap{_key, meta, nodes, network ->
                    nodes: [meta, nodes]
                    network: [meta, network]
                }

            GPROFILER2_GOST (
                ch_gprofiler_input.nodes,
                [[],[]],
                ch_gprofiler_input.network
            )
        }

        // Digest
        if(!skip_digest){
            // Mapping files: use the provided directory or download them once for all DIGEST runs
            if(digest_mapping_files){
                ch_digest_mapping_files = channel.value(file(digest_mapping_files, checkIfExists: true))
            } else if(!skip_digest_reference_free || !skip_digest_reference_based){
                DIGEST_SETUP()
                ch_digest_mapping_files = DIGEST_SETUP.out.mapping_files
            }

            // Reference-free evaluation
            if(!skip_digest_reference_free){
                ch_digest_reference_free_input = ch_nodes_tsv_not_empty
                .map{ meta, nodes -> [meta.network_id, meta, nodes]}
                .combine(ch_network_gt.map{meta, network -> [meta.id, network]}, by: 0)
                .multiMap{_key, meta, nodes, network ->
                    nodes: [meta, nodes]
                    network: network
                }

                DIGEST_REFERENCEFREE (ch_digest_reference_free_input.nodes, ch_id_space, ch_digest_reference_free_input.network, ch_id_space, ch_digest_mapping_files, "subnetwork")
                ch_multiqc_files = ch_multiqc_files.mix(
                    DIGEST_REFERENCEFREE.out.multiqc
                    .map{ _meta, path -> path }
                    .collectFile(
                        cache: false,
                        storeDir: "${outdir}/mqc_summaries",
                        name: 'digest_reference_free_mqc.tsv',
                        keepHeader: true)
                )
            }

            // Reference-based evaluation
            if(!skip_digest_reference_based){
                ch_digest_reference_based_input = ch_nodes_tsv_not_empty
                    .filter{ meta, _nodes -> meta.amim != "no_tool" } // Filter out no_tool modules
                    .map{ meta, nodes -> [meta.network_id, meta, nodes]}
                    .combine(ch_network_gt.map{meta, network -> [meta.id, network]}, by: 0)
                    .multiMap{_key, meta, nodes, network ->
                        nodes: [meta, nodes]
                        network: network
                    }

                DIGEST_REFERENCEBASED (ch_digest_reference_based_input.nodes, ch_id_space, ch_digest_reference_based_input.network, ch_id_space, ch_digest_mapping_files, "subnetwork-set")
                ch_multiqc_files = ch_multiqc_files.mix(
                    DIGEST_REFERENCEBASED.out.multiqc
                    .map{ _meta, path -> path }
                    .collectFile(
                        cache: false,
                        storeDir: "${outdir}/mqc_summaries",
                        name: 'digest_reference_based_mqc.tsv',
                        keepHeader: true)
                )
            }
        }
    }

    // Seed perturbation based evaluation
    if(run_seed_perturbation){
        // Only use seed files with at least two nodes for the seed perturbation analysis
        // The information comes from the meta map of the "no_tool" disease modules, which are equivalent to the seed sets
        ch_filtered_seeds = ch_modules
            .filter{meta, _path -> meta.amim == "no_tool"}
            .map{meta, _module -> [meta.seeds_id, meta.network_id, meta.nodes]}
            .join(ch_seeds.map{meta, seeds -> [meta.seeds_id, meta.network_id, meta, seeds]}, by: [0,1], failOnDuplicate: true, failOnMismatch: true)
            .branch{_seeds_id, _network_id, nodes, _meta, _seeds ->
                fail: nodes < 2
                pass: true
            }
        ch_seed_perturbation_input  = ch_filtered_seeds.pass.map{_seeds_id, _network_id, _nodes, meta, seeds -> [meta, seeds]}
        GT_SEEDPERTURBATION(
            ch_modules.filter{ meta, _path -> meta.amim != "no_tool" }, // Filter out no_tool modules
            ch_seed_perturbation_input,
            ch_network_gt,
            networkexpansion_options,
            outdir
        )
        ch_multiqc_files = ch_multiqc_files
            .mix(GT_SEEDPERTURBATION.out.multiqc_summary)
            .mix(GT_SEEDPERTURBATION.out.multiqc_jaccard)
    }

    // Network perturbation based evaluation
    if(run_network_perturbation){
        GT_NETWORKPERTURBATION(
            ch_modules.filter{ meta, _path -> meta.amim != "no_tool" }, // Filter out no_tool modules
            ch_seeds,
            ch_network_gt,
            ch_perturbed_networks,
            n_network_perturbations,
            networkexpansion_options,
            outdir
        )
        ch_multiqc_files = ch_multiqc_files
            .mix(GT_NETWORKPERTURBATION.out.multiqc_summary)
            .mix(GT_NETWORKPERTURBATION.out.multiqc_jaccard)
    }

    /*
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        DRUG PRIORITIZATION
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    */

    if(!skip_drug_predictions){
        def valid_algorithms = ['trustrank', 'closeness', 'degree']

        // Split the algorithms and check if they are valid
        ch_algorithms_drugs = channel
            .of(drugstone_algorithms.split(','))
            .filter { algorithm ->
                if (!valid_algorithms.contains(algorithm)) {
                    throw new IllegalArgumentException("Invalid algorithm: $algorithm. Must be one of: ${valid_algorithms.join(', ')}")
                }
                return true
            }

        ch_drugstone_input = ch_nodes_tsv_not_empty
            .branch {meta, _module ->
                fail: meta.nodes > drugstone_max_nodes
                pass: true
            }

        ch_drugstone_input = ch_drugstone_input.pass
            .combine(ch_algorithms_drugs)
            .map { meta, module, algorithm ->
                [meta + [id: meta.id + "." + algorithm, drug_algorithm: algorithm], module, algorithm]
            }
            .multiMap { meta, module, algorithm ->
                module: [meta, module]
                algorithm: algorithm
            }
        ch_include_indirect_drugs = channel.value(include_indirect_drugs).map{flag -> flag ? 1 : 0}
        ch_include_non_approved_drugs = channel.value(include_non_approved_drugs).map{flag -> flag ? 1 : 0}
        DRUGPREDICTIONS(ch_drugstone_input.module, ch_id_space, ch_drugstone_input.algorithm, ch_include_indirect_drugs, ch_include_non_approved_drugs, result_size)

        if(!skip_visualization){
            ch_drug_visualization_input = DRUGPREDICTIONS.out.drug_predictions
                .map{ meta, _algorithm, drug_predictions -> [meta, drug_predictions] }
                .filter{ meta, _drug_predictions -> meta.nodes <= visualization_max_nodes }       // Filter out modules with too many nodes
                .map{ meta, drug_predictions -> [meta.module_id, meta, drug_predictions] }              // Format for combining with modules
                .combine(ch_modules_not_empty.map{meta, module -> [meta.module_id, module]}, by: 0)     // Combine with modules
                .map{_module_id, meta, drug_predictions, module -> [meta, module, drug_predictions] }    // Format for visualization

            VISUALIZEMODULESDRUGS(ch_drug_visualization_input)
        }
    }

    // Format complex MultiQC input files
    MULTIQCFORMATTER(
        GRAPHTOOLPARSER.out.node_degree.map{_meta, path -> path}.collect().map{networks ->
            def header = new File("$projectDir/assets/network_node_degree_distribution_header.yaml").toPath()
            [header, networks]
        }
    )
    ch_multiqc_files = ch_multiqc_files.mix(MULTIQCFORMATTER.out.multiqc)

    // Collate and save software versions
    //
    def topic_versions = channel.topic("versions")
        .distinct()
        .branch { entry ->
            versions_file: entry instanceof Path
            versions_tuple: true
        }

    def topic_versions_string = topic_versions.versions_tuple
        .map { process, tool, version ->
            // quote the version so YAML keeps it a string (e.g. 2.77 instead of the float 2.77, 1.20 instead of 1.2)
            // TODO: workaround for https://github.com/nf-core/tools/issues/4500, revert to the template code once that is fixed
            [ process[process.lastIndexOf(':')+1..-1], "  ${tool}: \"${version}\"" ]
        }
        .groupTuple(by:0)
        .map { process, tool_versions ->
            tool_versions.unique().sort()
            "${process}:\n${tool_versions.join('\n')}"
        }

    def ch_collated_versions = softwareVersionsToYAML(topic_versions.versions_file)
        .mix(topic_versions_string)
        .collectFile(
            storeDir: "${outdir}/pipeline_info",
            name: 'nf_core_'  +  'diseasemodulediscovery_software_'  + 'mqc_'  + 'versions.yml',
            sort: true,
            newLine: true
        )

    //
    // MODULE: MultiQC
    //
    ch_multiqc_files = ch_multiqc_files.mix(ch_collated_versions)
    def ch_summary_params = paramsSummaryMap(workflow, parameters_schema: "nextflow_schema.json")
    def ch_workflow_summary = channel.value(paramsSummaryMultiqc(ch_summary_params))
    ch_multiqc_files = ch_multiqc_files.mix(ch_workflow_summary.collectFile(name: 'workflow_summary_mqc.yaml'))
    def ch_multiqc_custom_methods_description = multiqc_methods_description
        ? file(multiqc_methods_description, checkIfExists: true)
        : file("${projectDir}/assets/methods_description_template.yml", checkIfExists: true)
    def ch_methods_description = channel.value(methodsDescriptionText(ch_multiqc_custom_methods_description))
    ch_multiqc_files = ch_multiqc_files.mix(ch_methods_description.collectFile(name: 'methods_description_mqc.yaml', sort: true))
    MULTIQC(
        ch_multiqc_files.flatten().collect().map { files ->
            [
                [id: 'diseasemodulediscovery'],
                files,
                multiqc_config
                    ? file(multiqc_config, checkIfExists: true)
                    : file("${projectDir}/assets/multiqc_config.yml", checkIfExists: true),
                multiqc_logo ? file(multiqc_logo, checkIfExists: true) : [],
                [],
                [],
            ]
        }
    )
    emit:
    seeds_empty_status              = ch_seeds_empty_status             // channel: [id, boolean]
    module_empty_status             = ch_module_empty_status            // channel: [id, boolean]
    visualization_skipped_status    = ch_visualization_skipped_status   // channel: [id, boolean]
    drugstone_skipped_status        = ch_drugstone_skipped_status       // channel: [id, boolean]
    multiqc_report = MULTIQC.out.report.map { _meta, report -> [report] }.toList() // channel: /path/to/multiqc_report.html
}

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    THE END
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/
