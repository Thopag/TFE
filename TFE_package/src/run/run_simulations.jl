export make_simulations

function used_simulation(p_model, u0, duration, with_nociceptor, with_projection_neuron)

    simulation_function = choose_simulation_function(with_nociceptor, with_projection_neuron)
    @time sol_n, sol_pn, sol_s = simulation_function(u0, (0.0, duration), p_model)
    return sol_n, sol_pn, sol_s
end

function plot_simulations(plt, p_model, sol_n, sol_pn, sol_s, i; color = nothing, label = nothing)

    # Check if multi or single simulation
    if !isnothing(color) && !isnothing(label)
        plot!(plt[1], [], [], color=color, label=label)
    end

    # --------------------- NOCICEPTOR --------------------- #
    if !isnothing(sol_n)
        t = sol_n.t
        t_spikes = sol_n.t_spikes
        n = p_model.nociceptor
        n_current = retrieve_nociceptor_currents(sol_n, p_model)

        mean_freq, init_freq, init_1_freq, init_3_freq, sust_freq, pattern = get_firing_pattern(t_spikes, p_model.stimulation.off)
        println("DRG neuron init frequency: $(init_freq) - sustained frequency: $(sust_freq) - pattern: $(pattern)")

        voltage = 1
        if voltage != 0
            yticks= [-90, -65, -40, 0, 30]
            ylabel!(plt[voltage], "Voltage (mV)", ylims=(-100,50), yticks=yticks)

            plot!(plt[voltage], t, sol_n.V, color = something(color, :black), label="", linewidth=1.0)
        end

        instant_freq = 0
        if instant_freq != 0
            freqs = instant_freqs(t_spikes)
            ylabel!(plt[instant_freq], "Instant freq (Hz)")

            plot!(plt[instant_freq], t_spikes[1:end-1], freqs, color = something(color, :black), label="", marker=:circle, markersize=3, markerstrokecolor = :match, markerstrokewidth = 0.0)
            # hline!(plt[instant_freq], [init_freq], color = :red, label="f_init")
            # hline!(plt[instant_freq], [init_3_freq], color = :green, label="f_init_3")
            # hline!(plt[instant_freq], [sust_freq], color = :blue, label="f_sust")
        end

        current_space = 0
        if current_space != 0 
            VEC_Iion = [n_current.INaV1p3, n_current.INaV1p7, n_current.INaV1p8, n_current.IK_dr, n_current.IK_M, n_current.IK_AHP, n_current.ILeak]
            Iion_labels = ["INaV1p3","INaV1p7","INaV1p8","IK_dr","IK_M","IK_AHP","ILeak"]
            Iion_colors = [:blue, :red, :green, :orange, :purple, :brown, :grey]

            # VEC_Iion = [n_current.INaV1p3, n_current.INaV1p7, n_current.INaV1p8, n_current.IK_dr .+ n_current.IK_M .+ n_current.IK_AHP, n_current.ILeak]
            # Iion_labels = ["INaV1p3","INaV1p7","INaV1p8","IK","ILeak"]
            # Iion_colors = [:blue, :red, :green, :orange, :grey]

            add_current_space(plt[current_space], plt[current_space+1], plt[current_space+2], t, VEC_Iion, Iion_colors, Iion_labels)
        end

        current = 0
        if current != 0
            alpha = 0.6
            ylabel!(plt[current], "I (µA/cm2)", ylims=:native)

            IK = n_current.IK_AHP .+ n_current.IK_M .+ n_current.IK_dr
            INa = n_current.INaV1p7 .+ n_current.INaV1p8 .+ n_current.INaV1p3

            # plot!(plt[current], t, n_current.ILeak, color = :grey, label="ILeak", alpha=alpha)
            # plot!(plt[current], t, n_current.INaV1p7, color = :red, label="INaV1p7", alpha=alpha)
            # plot!(plt[current], t, .- n_current.INaV1p8, color = something(color, :green), label="", alpha=alpha)
            # plot!(plt[current], t, n_current.INaV1p3, color = :blue, label="INaV1p3", alpha=alpha)

            # plot!(plt[current], t, n_current.IK_dr, color = :orange, label="IK_dr", alpha=alpha)
            # plot!(plt[current], t, n_current.IK_M, color = :purple, label="IK_M", alpha=alpha)
            # plot!(plt[current], t, n_current.IK_AHP, color = :brown, label="IK_AHP", alpha=alpha)

            # plot!(plt[current], t, abs.(INa), color = something(color, :black), label="", alpha=alpha)
            # plot!(plt[current], t, abs.(IK), color = something(color, :black), label="", alpha=alpha, ls=:dash)

            plot!(plt[current], t, abs.(IK .+ INa), color = something(color, :black), label="", alpha=alpha)
        end

        gate = 0
        if gate != 0
            alpha = 0.9
            ylabel!(plt[gate], "Opening K_AHP (-)")

            # Nav1p3 = sol_n.h3 .* (sol_n.m3 .^ 3)
            # plot!(plt[gate], t, Nav1p3, color = :blue, label="Nav1.3", alpha=alpha)

            # Nav1p7 = sol_n.h7 .* (sol_n.m7 .^ 3)
            # plot!(plt[gate], t, Nav1p7, color = :red, label="Nav1.7", alpha=alpha)

            #Nav1p8 = sol_n.h8 .* (sol_n.m8 .^ 3)
            #plot!(plt[gate], t, Nav1p8, color = something(color, :green), label="", alpha=alpha)

            # ylabel!(plt[gate], "h8 (-)")
            # plot!(plt[gate], t, sol_n.h8, color = something(color, :green), label="", alpha=alpha)
            # plot!(plt[gate], t, TFE_package.h8_inf.(sol_n.V), color = something(color, :green), label="", alpha=alpha, ls=:dash)

            # ylabel!(plt[gate+1], "m8 (-)")
            # plot!(plt[gate+1], t, sol_n.m8, color = something(color, :green), label="", alpha=alpha)
            # plot!(plt[gate+1], t, TFE_package.m8_inf.(sol_n.V), color = something(color, :green), label="", alpha=alpha, ls=:dash)

            # ylabel!(plt[gate], "ldr (-)")
            # plot!(plt[gate], t, sol_n.ldr, color = something(color, :orange), label="", alpha=alpha)
            # plot!(plt[gate], t, TFE_package.ldr_inf.(sol_n.V), color = something(color, :orange), label="", alpha=alpha, ls=:dash)

            # ylabel!(plt[gate], "Activation K_dr (-)")
            # plot!(plt[gate], t, sol_n.ndr, color = something(color, :orange), label="", alpha=alpha)
            #plot!(plt[gate], t, TFE_package.ndr_inf.(sol_n.V), color = something(color, :orange), label="", alpha=alpha, ls=:dash)

            # Kdr = sol_n.ldr .* (sol_n.ndr .^ 3)
            # plot!(plt[gate], t, sol_n.ndr, color = something(color, :orange), label="", alpha=alpha)

            KAHP = sol_n.zAHP
            plot!(plt[gate], t, KAHP, color = something(color, :brown), label="", alpha=alpha)

            # ylabel!(plt[gate+1], "Activation K_M (-)")
            # plot!(plt[gate+1], t, sol_n.nM, color = something(color, :purle), label="", alpha=alpha)
        end

        dV_dt = 0
        if dV_dt != 0
            Iion = n_current.INaV1p3 .+ n_current.INaV1p7 .+ n_current.INaV1p8 .+ n_current.IK_dr .+ n_current.IK_M .+ n_current.IK_AHP .+ n_current.ILeak
            alpha = 0.6

            ylabel!(plt[dV_dt], "dV_dt", ylims=(-1, 10))

            plot!(plt[dV_dt], t, (n_current.Iext .- Iion) ./ n.C, color = something(color, :black), label="", alpha=alpha)
        end
    end

    # --------------------- PROJECTION NEURON --------------------- #
    if !isnothing(sol_pn)
        t = sol_pn.t
        t_spikes = sol_pn.t_spikes
        pn = p_model.projection_neuron
        pn_current = retrieve_projection_neuron_currents(sol_pn, p_model)
        
        mean_freq, init_freq, init_1_freq, init_3_freq, sust_freq, pattern = get_firing_pattern(t_spikes, p_model.stimulation.off)
        println("¨Projection neuron init frequency: $(init_freq) - sustained frequency: $(sust_freq) - pattern: $(pattern)")

        voltage = 0
        if voltage != 0
            yticks= [-90, -65, -40, 0, 30]
            ylabel!(plt[voltage], "PrjN Voltage (mV)", ylims=(-100,50), yticks=yticks)

            plot!(plt[voltage], t, sol_pn.V, color = something(color, :black), label="", linewidth=1.0)
        end

        instant_freq = 0
        if instant_freq != 0
            freqs = instant_freqs(t_spikes)
            ylabel!(plt[instant_freq], "Instant freq (Hz)")

            plot!(plt[instant_freq], t_spikes[1:end-1], freqs, color = something(color, :black), label="", marker=:circle, markersize=3, markerstrokecolor = :match, markerstrokewidth = 0.0)
            hline!(plt[instant_freq], [init_freq], color = :red, label="f_init")
            hline!(plt[instant_freq], [init_3_freq], color = :green, label="f_init_3")
            hline!(plt[instant_freq], [sust_freq], color = :blue, label="f_sust")
        end
    end

    # --------------------- SYNAPSE --------------------- #
    if !isnothing(sol_s)
        t = sol_s.t
        s_current = retrieve_synapse_currents(sol_s, p_model)
    end
end

function make_simulations(VEC_p_model, u0, duration, VEC_label, DIV, with_nociceptor, with_projection_neuron; file_prefix = "default")

    println("")
    println("%%%%%%%%%%%%%%%%%%%%%%% INFO %%%%%%%%%%%%%%%%%%%%%%%")
    println("Parameter set type : [$DIV]")
    println("Simulation of [$duration] ms")
    println("Nociceptor is [$(with_nociceptor)] and projection neuron is [$(with_projection_neuron)]")
    println("%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%")
    println("")

    n_fig = 1
    size = (400, 175*n_fig)

    xlimits = (275.0, duration)
    xticks = [300.0, duration]
    # x_label_size = 9
    # x_tick_size = 9
    
    plt = plot(layout = (n_fig, 1), link = :x, xlims=xlimits, size = size, xaxis = nothing, bottom_margin = 0mm, margin = 5mm)
    plot!(plt[end], xaxis = "Time (ms)", xticks=xticks)
    
    for i in 1:(n_fig)
        plot!(plt[i], xticks=xticks)
        plot!(plt[i], legendfontsize=6)
    end

    for i in 1:(n_fig-1)
        plot!(plt[i], xformatter = _ -> "")
    end
    
    L = length(VEC_p_model)
    if L > 1
        VEC_color = palette(:rainbow, L)
        for (i,(p_model, label, color)) in enumerate(zip(VEC_p_model, VEC_label, VEC_color))

            println("-------------- $(i)/$(L) ---------------")
            sol_n, sol_pn, sol_s = used_simulation(p_model, u0, duration, with_nociceptor, with_projection_neuron)
        
            println("---- plot ----")
            plot_simulations(plt, p_model, sol_n, sol_pn, sol_s, i; color = color, label = label)
            println("----------------------------------------") 
        end
    else # if L == 1
        p_model = VEC_p_model[1]
        println("-------------- Single ---------------")
        sol_n, sol_pn, sol_s = used_simulation(p_model, u0, duration, with_nociceptor, with_projection_neuron)

        println("---- plot ----")
        plot_simulations(plt, p_model, sol_n, sol_pn, sol_s, 1)
        println("----------------------------------------") 
    end

    savefig(plt, "plots/simulation/$(file_prefix).svg")
    return
end

