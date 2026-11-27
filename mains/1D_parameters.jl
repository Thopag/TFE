
function make_1D_parameters(u0, duration, DIV, p_stim, nociceptor_parameter, with_nociceptor, with_projection_neuron)

    # -------- Inter Parameter -------- #
    # inhibs = [get_lidocaine_inhibition(0.0)[2], get_lidocaine_inhibition(100.0)[2], get_lidocaine_inhibition(1000.0)[2]]
    # shifts = [abs(lido_h7(0.0)), abs(lido_h7(100.0)), abs(lido_h7(1000.0))]
    stimulations = 0.0:0.0

    inhibs = [0.0, 0.6]
    amplif = [1.0, 1.6]

    VEC_inter_parameter = inhibs
    VEC_label = ["$(k*100) % inhib" for k in VEC_inter_parameter]

    # VEC_inter_parameter_2 = shifts
    # VEC_label = ["" for (k,m) in zip(VEC_inter_parameter,VEC_inter_parameter_2)]

    parameter_label = ""

    # -------- Create the VEC_p_model -------- #
    C = 0.0
    # inhib = get_lidocaine_inhibition(C)[3]
    # shift = abs(lido_h8(C)) + abs(lido_m8(C))

    # inhib = get_lidocaine_inhibition(C)[3]
    # shift = abs(lido_h7(C))

    inhib = 0.0
    shift = 0.0

    n = nociceptor_parameter(;) # g_NaV1p7 = 60.0 * (1-inhib))
    pn = projection_neuron_parameter(;)
    s = synapse_parameter(;)
    lido = lidocaine_parameter(; shift_h8 = 0.0 * shift, shift_m8 = 0.0 * shift, shift_h7 = 0.0 * shift, with_shift = true)
    stim = p_stim

    VEC_p_stim = [change_stimulation_amp(amp, stim) for amp in stimulations]

    VEC_p_lido = [lidocaine_parameter(;shift_h3 = 0.0 * p, shift_h7 = 1.0 * p, shift_h8 = 0.0 * p , shift_m8 = 0.0 * p,
                                                                shift_Mgblock = 0.0 * p, with_shift = true)
                                                                                     for p in VEC_inter_parameter]

    VEC_p_noci = [nociceptor_parameter(;g_K_dr = 3.5 *3, g_K_AHP = 0.0, g_NaV1p7 = 0.0, g_NaV1p8 = 30.0* (1-p)) for p in VEC_inter_parameter]
    VEC_p_proj = [projection_neuron_parameter(;) for p in VEC_inter_parameter]
    VEC_p_syn = [synapse_parameter(;g_NMDA = 1.0 * (1-p)) for p in VEC_inter_parameter]

    VEC_p_model = [model_parameter(;stimulation=stim, nociceptor=i, projection_neuron=pn, synapse=s, lidocaine=lido) for i in VEC_p_noci]
    #VEC_p_model = [model_parameter(;stimulation=stim, nociceptor=j, projection_neuron=pn, synapse=s, lidocaine=i) for (i,j) in zip(VEC_p_lido,VEC_p_noci) ]
    #VEC_p_model = [model_parameter(;stimulation=k, nociceptor=j, projection_neuron=pn, synapse=s, lidocaine=i) for (i,j,k) in zip(VEC_p_lido,VEC_p_noci, VEC_p_stim) ]

    f_1D = file_1D(u0, duration, VEC_p_model, VEC_label, parameter_label
                                                            , DIV, with_nociceptor, with_projection_neuron)

    return f_1D
end