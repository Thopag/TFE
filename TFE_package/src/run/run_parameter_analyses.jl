export run_parameter_analyses, plot_parameter_analyses

function run_parameter_analyses(f_1D::File1D)

    # -------- amp vectors -------- #

    VEC_amp = 0.0:3.0:300.0

    println("")
    println("----------- Start Parameter Analyses -----------")
    println("With amps values : [$VEC_amp]")
    println("")

    @time results = parameter_analyses(VEC_amp, f_1D)
    println("------------ End Parameter Analyses ------------")

    return results
end

function print_I_rheo_I_s(VEC_amp, VEC_pattern, label)

    indice = findfirst(x -> x >= 1, VEC_pattern)
    if !isnothing(indice)
        println("Rheobase for [$(label)] : [$(VEC_amp[indice])]")
    else
        println("Rheobase for [$(label)] : [nothing]")
    end

    indice = findfirst(x -> x >= 3, VEC_pattern)
    if !isnothing(indice)
        println("Spiking apperance for [$(label)] : [$(VEC_amp[indice])]")
    else
        println("Spiking apperance for [$(label)] : [nothing]")
    end
    return
end

function plot_frequency_response(n_data::AnalyseData, pn_data::AnalyseData, VEC_amp, VEC_label, file_prefix)

    spiking_filtering = true

    take_idx = 1:length(VEC_label)
    L = length(take_idx)
    VEC_color = palette(:rainbow, L)

    m_size = 2.0
    size = (500, 300)

    n_M_freq       = n_data.M_freq
    n_M_pattern    = n_data.M_pattern
    pn_M_freq       = pn_data.M_freq
    pn_M_pattern    = pn_data.M_pattern

    plt = plot(xlabel="DRGN frequency (Hz)", ylabel="PrjN Frequency (Hz)", size=size, legendfontsize=4, legend=:bottomright)

    j = 0
    for (i,(n_VEC_freq, n_VEC_pattern, pn_VEC_freq, pn_VEC_pattern, label)) in 
                        enumerate(zip(eachcol(n_M_freq), eachcol(n_M_pattern), eachcol(pn_M_freq), eachcol(pn_M_pattern), VEC_label))

        VEC_afferent = n_VEC_freq
        VEC_response = pn_VEC_freq

        if spiking_filtering
            binary_value  = ifelse.(2 .<= n_VEC_pattern .<= 3, 1, 0)
            VEC_afferent = VEC_afferent[binary_value .== 1]
            VEC_response = VEC_response[binary_value .== 1 ]
        end

        if i in take_idx
            j += 1
            c = VEC_color[j]
            scatter!(plt, [], [], color=c, label=label)
            scatter!(plt , VEC_afferent, VEC_response, marker=:circle, markersize=m_size, linealpha=1.0, markeralpha=0.9, label="", markerstrokecolor = :match, markerstrokewidth = 0.0, color = c)
        end
    end

    savefig(plt, "plots/default/$(file_prefix)_response.svg")
    return plt
end

function plot_data_analyse(data::AnalyseData, VEC_label, VEC_amp, inter_axe_label, file_prefix)

    take_idx = 1:length(VEC_label)
    #take_idx = [1, 3, 5, 7]
    L = length(take_idx)
    VEC_color = palette(:rainbow, L)

    # ----- INIT PLOTS ----- #

    m_size = 1.25
    l_thick = 1.5
    size = (400, 250)
    xticks = VEC_amp[1]:50:VEC_amp[end]
    
    # p_init_freqs   = plot(xlabel="Stimulation (pA)", ylabel= "Init Frequency (Hz)" , xticks=xticks, size=size)
    # p_sust_freqs   = plot(xlabel="Stimulation (pA)", ylabel= "Sust Frequency (Hz)" , xticks=xticks, size=size)

    p_peaks      = plot(xlabel="Stimulation (pA)", ylabel= "Peak count (-)" , xticks=xticks, size=size)
    p_both_freqs = plot(xlabel="Stimulation (pA)", ylabel= "Frequency (Hz)" , xticks=xticks, size=size) #, ylims=(-3.0, 100.0), yticks=0.0:10.0:100.0)
    p_height     = plot(xlabel="Stimulation (pA)", ylabel= "Height (mV)"    , xticks=xticks, size=size)
    p_width      = plot(xlabel="Stimulation (pA)", ylabel= "Width (ms)"     , xticks=xticks, size=size)

    p_pattern = plot(left_margin = 5mm,bottom_margin = 5mm, margin = 5mm)
    plot!(p_pattern, xtickfontsize = 8, xguidefontsize = 11, yguidefontsize = 9, size=size)
    plot!(p_pattern, xticks=xticks, xlabel="Stimulation (pA)", ylabel=inter_axe_label, yticks = (1:length(take_idx), VEC_label[take_idx]))

    # Add color legend to pattern plot
    # plot!(p_pattern, legend=:topright, legendfontsize=7)
    # for (c, l) in zip(colors_list, pattern_list)
    #     scatter!(p_pattern, [], [], marker=:square, color = c, label = l, markersize = 4)
    # end
    
    # ----- Fill plots ----- #

    M_first_h       = data.M_first_peak_h
    M_first_w       = data.M_first_peak_w
    M_init_freq     = data.M_init_freq
    M_init_1_freq   = data.M_init_1_freq
    M_init_3_freq   = data.M_init_3_freq
    M_sust_freq     = data.M_sust_freq
    M_mean_freq     = data.M_mean_freq
    M_peak_count    = data.M_peak_count
    M_pattern       = data.M_pattern

    j = 0
    for (i,(VEC_first_h, VEC_first_w, VEC_init_freq, VEC_init_1_freq, VEC_init_3_freq, VEC_sust_freq, VEC_mean_freq, VEC_peak_count, VEC_pattern, label)) in 
                        enumerate(zip(eachcol(M_first_h), eachcol(M_first_w), eachcol(M_init_freq), eachcol(M_init_1_freq), eachcol(M_init_3_freq), eachcol(M_sust_freq), eachcol(M_mean_freq), eachcol(M_peak_count), eachcol(M_pattern), VEC_label))

        pattern_color = colors_list[VEC_pattern .+ 1]

        if i in take_idx
            j += 1
            c = VEC_color[j]

            print_I_rheo_I_s(VEC_amp, VEC_pattern, label)

            plot!(p_height      , VEC_amp, VEC_first_h    , marker=:circle, markersize=m_size, linealpha=0.6, markeralpha=0.9, label=label, markerstrokewidth = 0.0, color = c)
            plot!(p_width       , VEC_amp, VEC_first_w    , marker=:circle, markersize=m_size, linealpha=0.6, markeralpha=0.9, label=label, markerstrokewidth = 0.0, color = c)
            plot!(p_peaks       , VEC_amp, VEC_peak_count , marker=:circle, markersize=m_size, linealpha=1.0, markeralpha=0.9, label=label, markerstrokewidth = 0.0, color = c)

            # plot!(p_both_freqs  , VEC_amp, VEC_init_freq    , linealpha=0.8, label=label, color = :darkblue, markercolor = :match, lw=l_thick)
            plot!(p_both_freqs  , VEC_amp, VEC_sust_freq    , linealpha=0.8, label=label, color = :darkred, markercolor = :match, lw=l_thick)
            plot!(p_both_freqs  , VEC_amp, VEC_init_1_freq  , linealpha=0.7, label=label, color = :purple , markercolor = :match, lw=l_thick)
            # plot!(p_both_freqs  , VEC_amp, VEC_init_3_freq  , linealpha=0.7, label=label, color = :orange , markercolor = :match, lw=l_thick)
            plot!(p_both_freqs  , VEC_amp, VEC_mean_freq    , linealpha=0.7, label=label, color = :black, lw=l_thick)

            # plot!(p_init_freqs  , VEC_amp, VEC_init_freq  , marker=:circle, markersize=m_size, linealpha=1.0, markeralpha=0.9, label=label, markerstrokewidth = 0.0, color = c)
            # plot!(p_sust_freqs  , VEC_amp, VEC_sust_freq  , marker=:circle, markersize=m_size, linealpha=1.0, markeralpha=0.9, label=label, markerstrokewidth = 0.0, color = c)

            bar!(p_pattern, VEC_amp, fill(j+0.5, length(VEC_amp)), fillto=fill(j-0.45, length(VEC_amp)), lw=0, linecolor=:match, bar_width=(VEC_amp[1]-VEC_amp[2])*1.05, label="", color=pattern_color)
        end
    end

    # --- save --- #

    # savefig(p_init_freqs, "plots/default/$(file_prefix)_init_freq.svg")
    # savefig(p_sust_freqs, "plots/default/$(file_prefix)_sust_freq.svg")

    # savefig(p_peaks, "plots/default/$(file_prefix)_peaks-curve.svg")
    savefig(p_both_freqs, "plots/default/$(file_prefix)_all_freqs.svg")
    # savefig(p_height, "plots/default/$(file_prefix)_first_height.svg")
    # savefig(p_width, "plots/default/$(file_prefix)_first_width.svg")

    savefig(p_pattern, "plots/default/$(file_prefix)_pattern.svg")

    return
end

function plot_parameter_analyses(results::AnalyseResults, f_1D::File1D; file_prefix = "default")

    VEC_label = f_1D.VEC_label
    inter_axe_label = f_1D.parameter_label

    VEC_amp = results.VEC_amp

    if !isnothing(results.nociceptor)
        println("----- nociceptor -----")
        plot_data_analyse(results.nociceptor, VEC_label, VEC_amp, inter_axe_label, "$(file_prefix)_nociceptor")
    else
        println("(plot_parameter_analyses) No nociceptor")
    end

    if !isnothing(results.projection_neuron)
        println("----- projection neuron -----")
        plot_data_analyse(results.projection_neuron, VEC_label, VEC_amp, inter_axe_label, "$(file_prefix)_projection_neuron")
    else
        println("(plot_parameter_analyses) No projection neuron")
    end

    # if !isnothing(results.projection_neuron) && !isnothing(results.nociceptor)
    #     plot_frequency_response(results.nociceptor, results.projection_neuron, VEC_amp, VEC_label, file_prefix)
    # else
    #     println("(plot_parameter_analyses) No response")
    # end

    return
end
