#= 

a. Add the orbital motion of Mars to this script and use realistic values of the distance and velocity of Mars. Include only the influence of the Sun on Mars to determine its orbit. Make sure that you check the step size you use for these simulations.

=#
using Plots
using CairoMakie
using ProgressMeter
include("planets.jl")

# simulation parameters
timespan = 2 * 365.25 * 24 * 3600  # 2 years in seconds
dt = 3600.0  # 1 hour time step in seconds

println("Running Mars-Sun simulation...")
mars_trajectory, sun_trajectory = simulate_orbits(mars, sun, nothing, timespan, dt)
println("Mars-Sun simulation complete!")

Plots.plot([r[1] for r in sun_trajectory], [r[2] for r in sun_trajectory],
     label="Sun Orbit", aspect_ratio=1, dpi=600)
Plots.plot!([r[1] for r in mars_trajectory], [r[2] for r in mars_trajectory],
      label="Mars Orbit")
Plots.savefig("mars_orbit_sun_only.png")
println("Saved: mars_orbit_sun_only.png")

#=

b. Now include the force between the Earth and Mars in your simulations. Compare the details of the orbit of Mars obtained in this manner with the orbit you obtained in part a).

=#

println("\nRunning Mars-Sun-Earth simulation...")
mars_trajectory_with_earth, sun_trajectory, earth_trajectory = simulate_orbits(mars, sun, earth, timespan, dt)
println("Mars-Sun-Earth simulation complete!")

Plots.plot([r[1] for r in sun_trajectory], [r[2] for r in sun_trajectory],
     label="Sun Orbit", aspect_ratio=1, dpi=600)
Plots.plot!([r[1] for r in earth_trajectory], [r[2] for r in earth_trajectory],
      label="Earth Orbit")
Plots.plot!([r[1] for r in mars_trajectory_with_earth], [r[2] for r in mars_trajectory_with_earth],
      label="Mars Orbit with Earth Influence")
Plots.plot!([r[1] for r in mars_trajectory], [r[2] for r in mars_trajectory],
      label="Mars Orbit without Earth Influence", linestyle=:dash,)
Plots.savefig("mars_orbit_with_earth.png")
println("Saved: mars_orbit_with_earth.png")
                                         
# calculate distance difference at each timestep
diff = [sqrt(sum((r_with .- r_without).^2)) for (r_with, r_without) in zip(mars_trajectory_with_earth, mars_trajectory)]
max_diff = maximum(diff)
avg_diff = sum(diff) / length(diff)
println("Maximum difference in Mars trajectory due to Earth's influence: ", max_diff, " m")
println("Average difference in Mars trajectory due to Earth's influence: ", avg_diff, " m")

#=
c. Create animated visualization from precomputed trajectories
=#

println("\nCreating animation...")

# scale to AU for better visualization
AU = 1.496e11  # astronomical unit in meters

# create figure
fig = Figure(size = (1200, 800))
ax = Axis(fig[1, 1],
    xlabel = "x (AU)",
    ylabel = "y (AU)",
    aspect = DataAspect(),
    title = "Mars-Sun-Earth Orbital System"
)

# extract x,y coordinates in AU
mars_x = [r[1] / AU for r in mars_trajectory_with_earth]
mars_y = [r[2] / AU for r in mars_trajectory_with_earth]
sun_x = [r[1] / AU for r in sun_trajectory]
sun_y = [r[2] / AU for r in sun_trajectory]
earth_x = [r[1] / AU for r in earth_trajectory]
earth_y = [r[2] / AU for r in earth_trajectory]

n_frames = min(500, length(mars_x))  # limit to 500 frames
skip = div(length(mars_x), n_frames)  # skip factor

# create progress bar for animation
frames_list = collect(1:skip:length(mars_x))
prog = Progress(length(frames_list), desc="Rendering animation: ")

# create animation
record(fig, "orbital_animation.mp4", frames_list; framerate=30) do frame
    empty!(ax)

    # plot trails (last 100 points)
    trail_length = min(100, div(frame, skip))
    start_idx = max(1, frame - trail_length * skip)

    CairoMakie.lines!(ax, 
                    mars_x[start_idx:skip:frame], mars_y[start_idx:skip:frame],
                    color = :red, 
                    linewidth = 1, 
                    alpha = 0.5)
    CairoMakie.lines!(ax, 
                    sun_x[start_idx:skip:frame], sun_y[start_idx:skip:frame],
                    color = :orange, 
                    linewidth = 1, 
                    alpha = 0.5)

    CairoMakie.lines!(ax, 
                    earth_x[start_idx:skip:frame],
                    earth_y[start_idx:skip:frame],
                    color = :blue, 
                    linewidth = 1, 
                    alpha = 0.5)

    # plot current positions
    CairoMakie.scatter!(ax, 
                    [mars_x[frame]], [mars_y[frame]],
                    color = :red, 
                    markersize = 15, 
                    label = "Mars")
    CairoMakie.scatter!(ax, 
                    [sun_x[frame]], [sun_y[frame]],
                    color = :orange, 
                    markersize = 25, 
                    label = "Sun")
    CairoMakie.scatter!(ax, 
                        [earth_x[frame]], 
                        [earth_y[frame]],
                        color = :blue, markersize = 15, label = "Earth")

    # add legend on first frame
    if frame == 1
        axislegend(ax, position = :rt)
    end

    # set axis limits
    CairoMakie.xlims!(ax, -2, 2)
    CairoMakie.ylims!(ax, -2, 2)

    # update progress bar
    next!(prog)
end

println("\nAnimation saved to orbital_animation.mp4")

