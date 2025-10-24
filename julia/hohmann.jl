#=

hohmann transfer from earth to mars

launch a rocket from earth with extra velocity (delta-v) in direction of earth's motion.

goal: when rocket reaches mars orbit, velocity direction should match mars velocity direction.

=#
using Plots
include("planets.jl")
include("rocket.jl")

velocity_boost = 2937 # m/s delta-v boost

# --- create rocket starting outside earth's sphere of influence ---
# earth is at (r_earth, 0, 0) and moves in +y direction
# place rocket slightly offset from earth
rocket_initial_position = (earth.r⃗[1] + 1e9, earth.r⃗[2], earth.r⃗[3]) # this is perhaps more than "slightly" offset. oh well.

# rocket velocity = earth's orbital velocity + delta-v boost in Y direction (tangent to orbit)
# earth.v⃗ is (0, v_circular, 0), so add boost to y component
rocket_initial_velocity = (earth.v⃗[1], earth.v⃗[2] + velocity_boost, earth.v⃗[3])

rocket = Planet("Rocket", 1000.0, 1.0, rocket_initial_position, rocket_initial_velocity)

# --- simulation parameters ---
timespan = 1.0 * 365.25 * 24 * 3600  # 1 year to see transfer
dt = 3600.0  # 1 hour time step

# --- run simulation ---
println("\n--- Running simulation ---")
println("simulating earth, mars, sun orbits...")
mars_traj, sun_traj, earth_traj = simulate_orbits(mars, sun, earth, timespan, dt)

println("simulating rocket trajectory...")
rocket_traj, rocket_vels = simulate_rocket_trajectory(rocket, (sun_traj, earth_traj, mars_traj), (sun, earth, mars), timespan, dt)
println("simulation complete!")

# --- analysis ---
sun_x, sun_y = getindex.(sun_traj, 1), getindex.(sun_traj, 2)
earth_x, earth_y = getindex.(earth_traj, 1), getindex.(earth_traj, 2)
mars_x, mars_y = getindex.(mars_traj, 1), getindex.(mars_traj, 2)
rocket_x, rocket_y = getindex.(rocket_traj, 1), getindex.(rocket_traj, 2)

# calculate distance between rocket and mars over time
rocket_mars_distance = sqrt.((rocket_x .- mars_x).^2 .+ (rocket_y .- mars_y).^2)
min_distance = minimum(rocket_mars_distance)
min_index = findfirst(==(min_distance), rocket_mars_distance)
time_of_min_distance = min_index * dt / 3600.0  # in hours

# truncate rocket trajectory at minimum distance
rocket_x_truncated = rocket_x[1:min_index]
rocket_y_truncated = rocket_y[1:min_index]

# get velocities at closest approach
rocket_vel_at_min = rocket_vels[min_index]
rocket_speed = sqrt(sum(rocket_vel_at_min .^ 2))
rocket_direction = atan(rocket_vel_at_min[2], rocket_vel_at_min[1]) * 180 / π  # in degrees

# calculate mars velocity at this time from trajectory
if min_index < length(mars_traj)
	mars_vel = (mars_traj[min_index+1] .- mars_traj[min_index]) ./ dt
else
	mars_vel = (mars_traj[min_index] .- mars_traj[min_index-1]) ./ dt
end
mars_speed = sqrt(sum(mars_vel .^ 2))
mars_direction = atan(mars_vel[2], mars_vel[1]) * 180 / π  # in degrees
direction_difference = abs(rocket_direction - mars_direction)

println("\n--- closest approach analysis ---")
println("minimum distance: $(round(min_distance / 1e6, digits=2)) million km")
println("time of closest approach: $(round(time_of_min_distance/24, digits=2)) days")
println("\nrocket velocity at closest approach:")
println("  speed: $(round(rocket_speed, digits=2)) m/s")
println("  direction: $(round(rocket_direction, digits=2))°")
println("\nmars velocity at closest approach:")
println("  speed: $(round(mars_speed, digits=2)) m/s")
println("  direction: $(round(mars_direction, digits=2))°")
println("\nvelocity direction difference: $(round(direction_difference, digits=2))°")
# --- plotting ---
distance_plot = plot(rocket_mars_distance ./ 1e6,
    title="Rocket to Mars Distance Over Time",
    xlabel="Time (hours)",
    ylabel="Distance (million km)",
    label="Distance",
    legend=:topright)

# add star marker at minimum distance
scatter!([min_index], [min_distance / 1e6],
    marker=:star,
    markersize=10,
    color=:red,
    label="Min: $(round(min_distance/1e6, digits=2)) Mkm")

orbits_plot = plot(sun_x, sun_y, 
                   label="Sun Orbit", 
                   color=:yellow, 
                   alpha=0.3,
                   aspect_ratio=1)

plot!(earth_x, earth_y,
      label="Earth Orbit",
      color=:blue, alpha=0.3)

plot!(mars_x, mars_y,
      label="Mars Orbit",
      color=:red,
      alpha=0.3)

plot!(rocket_x_truncated, rocket_y_truncated,
      label="Rocket Trajectory",
      color=:green,
      linewidth=2)

scatter!([0.0], [0.0],
         marker=:circle,
         markersize=10,
         color=:yellow,
         label="Sun",
         markerstrokewidth=1,
         markerstrokecolor=:orange)

scatter!([earth_x[min_index]], [earth_y[min_index]],
         marker=:circle,
         markersize=8,
         color=:blue,
         label="Earth (final)",
         markerstrokewidth=1,
         markerstrokecolor=:darkblue)

scatter!([mars_x[min_index]], [mars_y[min_index]],
         marker=:circle,
         markersize=8,
         color=:red,
         label="Mars (final)",
         markerstrokewidth=1,
         markerstrokecolor=:darkred)

# save plots
savefig(orbits_plot, "rocket_mars_orbits.png")
savefig(distance_plot, "rocket_mars_distance.png")
println("saved: rocket_mars_distance.png")
println("saved: rocket_mars_orbits.png")
