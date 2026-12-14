
function make_1D_parameters(u0, duration, DIV, p_stim, nociceptor_parameter, with_nociceptor, with_projection_neuron)

    # -------- Inter Parameter -------- #
    amplif = [1.0, 1.5, 2.0, 2.5, 3.0]

    VEC_inter_parameter = amplif
    VEC_label = ["$(k*100.0) %" for k in VEC_inter_parameter]

    parameter_label = "% of NaV1.7 upregulation"

    # -------- Create the VEC_p_model -------- #

    n = nociceptor_parameter(;)
    pn = projection_neuron_parameter(;)
    s = synapse_parameter(;)
    lido = lidocaine_parameter(;)
    stim = p_stim

    VEC_p_noci = [nociceptor_parameter(;g_NaV1p7 = 60.0 * p) for p in VEC_inter_parameter]
    VEC_p_model = [model_parameter(;stimulation=stim, nociceptor=i, projection_neuron=pn, synapse=s, lidocaine=lido) for i in VEC_p_noci]

    f_1D = file_1D(u0, duration, VEC_p_model, VEC_label, parameter_label
                                                            , DIV, with_nociceptor, with_projection_neuron)

    return f_1D
end