
function make_1D_parameters(u0, duration, DIV, p_stim, nociceptor_parameter, with_nociceptor, with_projection_neuron)

    # -------- Inter Parameter -------- #
    inhibs = [get_lidocaine_inhibition(0.0)[2], get_lidocaine_inhibition(100.0)[2], get_lidocaine_inhibition(1000.0)[2]]
    shifts = [abs(lido_h7(0.0)), abs(lido_h7(100.0)), abs(lido_h7(1000.0))]

    VEC_inter_parameter = inhibs
    VEC_label = ["$k" for k in VEC_inter_parameter]

    VEC_inter_parameter_2 = shifts
    VEC_label = ["0.0", "100.0", "1000.0"]

    parameter_label = "Lidocaine concentration (µM)"

    # -------- Create the VEC_p_model -------- #
    n = nociceptor_parameter(;)
    pn = projection_neuron_parameter(;)
    s = synapse_parameter(;)
    lido = lidocaine_parameter(;)
    stim = p_stim

    VEC_p_lido = [lidocaine_parameter(;shift_h3 = 0.0 * p, shift_h7 = 1.0 * p, shift_h8 = 0.0 * p , shift_m8 = 0.0 * p,
                                                                shift_Mgblock = 0.0 * p, with_shift = true)
                                                                                     for p in VEC_inter_parameter_2]
    VEC_p_noci = [nociceptor_parameter(;g_NaV1p7 = 60.0 * (1-p)) for p in VEC_inter_parameter]

    VEC_p_model = [model_parameter(;stimulation=stim, nociceptor=j, projection_neuron=pn, synapse=s, lidocaine=i) for (i,j) in zip(VEC_p_lido,VEC_p_noci) ]

    f_1D = file_1D(u0, duration, VEC_p_model, VEC_label, parameter_label
                                                            , DIV, with_nociceptor, with_projection_neuron)

    return f_1D
end