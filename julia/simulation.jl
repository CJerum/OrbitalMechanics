#= 

a. Add the orbital motion of Mars to this script and use realistic values of the distance and velocity of Mars. Include only the influence of the Sun on Mars to determine its orbit. Make sure that you check the step size you use for these simulations.

=#

using Plots
include("planets.jl")

# simulation parameters
timespan = 2 * 365.25 * 24 * 3600  # 2 years in seconds
dt = 3600.0  # 1 hour time step in seconds

println("Running Mars-Sun simulation...")
mars_trajectory, sun_trajectory = simulate_orbits(mars, sun, nothing, timespan, dt)
println("Mars-Sun simulation complete!")

# extract x,y coordinates using broadcasting
sun_x, sun_y = getindex.(sun_trajectory, 1), getindex.(sun_trajectory, 2)
mars_x, mars_y = getindex.(mars_trajectory, 1), getindex.(mars_trajectory, 2)

plot(sun_x, sun_y, label="Sun Orbit", aspect_ratio=1, dpi=600,marker=:circle,markercolor=:yellow, markersize=8)
plot!(mars_x, mars_y, label="Mars Orbit")
savefig("mars_orbit_sun_only.png")
println("Saved: mars_orbit_sun_only.png")

#=

b. Now include the force between the Earth and Mars in your simulations. Compare the details of the orbit of Mars obtained in this manner with the orbit you obtained in part a).

=#

println("\nRunning Mars-Sun-Earth simulation...")
mars_trajectory_with_earth, sun_trajectory, earth_trajectory = simulate_orbits(mars, sun, earth, timespan, dt)
println("Mars-Sun-Earth simulation complete!")

# extract x,y coordinates for all bodies
sun_x, sun_y = getindex.(sun_trajectory, 1), getindex.(sun_trajectory, 2)
earth_x, earth_y = getindex.(earth_trajectory, 1), getindex.(earth_trajectory, 2)
mars_with_x, mars_with_y = getindex.(mars_trajectory_with_earth, 1), getindex.(mars_trajectory_with_earth, 2)

sun_orbit_plot = plot(sun_x, sun_y,
           label="Sun Orbit",
          legend=false,
          aspect_ratio=1)

plot!(earth_x, earth_y,
      label="Earth Orbit")

plot!(mars_with_x, mars_with_y,
      label="Mars Orbit with Earth Influence")

plot!(mars_x, mars_y,
      label="Mars Orbit without Earth Influence",
      linestyle=:dash,
      alpha=0.6)

# add planet dots at final positions
scatter!([sun_x[end]], [sun_y[end]],
         label="",
         color=:blue,
         markersize=8)

scatter!([earth_x[end]], [earth_y[end]],
         label="",
         color=:orange,
         markersize=6)

scatter!([mars_with_x[end]], [mars_with_y[end]],
         label="",
         color=:green,
         markersize=6)

scatter!([mars_x[end]], [mars_y[end]], label="", color=:purple, markersize=6, alpha=0.6)

# calculate distance difference
diff = sqrt.((mars_with_x .- mars_x).^2 .+ (mars_with_y .- mars_y).^2)

distance_plot = plot(1:length(diff), diff,
                     label="",
                     xlabel="Timestep",
                     color=:green,
                     ylabel="Distance (m)",
                     title="Orbital Divergence",
                     legend=false)

# create zoomed-in plot of final mars positions
final_mars_with = [mars_with_x[end], mars_with_y[end]]
final_mars_without = [mars_x[end], mars_y[end]]

# calculate actual distance between the two final positions
distance_between = sqrt((final_mars_with[1] - final_mars_without[1])^2 +
                       (final_mars_with[2] - final_mars_without[2])^2)

# zoom: make window only 6x the separation distance
x_center = (final_mars_with[1] + final_mars_without[1]) / 2
y_center = (final_mars_with[2] + final_mars_without[2]) / 2
zoom_size = distance_between * 6

zoom_xlims = (x_center - zoom_size/2, x_center + zoom_size/2)
zoom_ylims = (y_center - zoom_size/2, y_center + zoom_size/2)

zoom_plot = plot(xlims=zoom_xlims, ylims=zoom_ylims,
                 aspect_ratio=1,
                 xlabel="x (m)",
                 ylabel="y (m)",
                 title="Final Position Zoom",
                 legend=false,  # legend will be in bottom-left instead
                 xrotation=45,  # rotate x labels to prevent cutoff
                 bottom_margin=10Plots.mm,  # add margin for rotated labels
                 left_margin=5Plots.mm)

scatter!(zoom_plot, [final_mars_with[1]], [final_mars_with[2]],
         label="With Earth", color=:green, markersize=12)
scatter!(zoom_plot, [final_mars_without[1]], [final_mars_without[2]],
         label="Without Earth", color=:purple, markersize=12, alpha=0.6)

layout1 = @layout [ # i would prefer not to talk about this layout syntax ever again, nor how long it took to figure it out :')
    [a{0.7h,0.9w}
     c{0.3h}]  [d{0.4h}
                 b{0.6h}]
]

# orbit legend (left half of bottom-left)
orbit_legend = plot([NaN], [NaN],
                    label="Sun Orbit",
                    legend=:top,
                    title="Orbits",
                    framestyle=:none)
plot!(orbit_legend, [NaN], [NaN], label="Earth Orbit")
plot!(orbit_legend, [NaN], [NaN], label="Mars with Earth")
plot!(orbit_legend, [NaN], [NaN], label="Mars without Earth", linestyle=:dash)

# zoom legend (right half of bottom-left)
zoom_legend = plot([NaN], [NaN],
                   label="With Earth",
                   color=:green,
                   marker=:circle,
                   markersize=8,
                   legend=:top,
                   title="Zoom Plot",
                   framestyle=:none,
                   linealpha=0)

plot!(zoom_legend, [NaN], [NaN],
      label="Without Earth",
      color=:purple,
      marker=:circle,
      markersize=8,
      linealpha=0)

# combine legends into single plot for bottom-left cell
legends_combined = Plots.plot(orbit_legend, zoom_legend, layout=(1,2))

# plot order: left col [orbit, legends], right col [distance, zoom]
# positions: 1=orbit(left top), 2=legends(left bottom), 3=distance(right top), 4=zoom(right bottom)
final_plot = Plots.plot(sun_orbit_plot, legends_combined, distance_plot, zoom_plot,
                        layout=layout1, dpi=600, size=(1400, 1000))

savefig("mars_orbit_with_earth.png")
println("Saved: mars_orbit_with_earth.png")
                                         
