#=

hohmann transfer from mars to earth (reverse)

launch a rocket from mars with reduced velocity (delta-v) opposite to direction of mars's motion.

goal: when rocket reaches earth orbit, velocity direction should match earth velocity direction.

=#
using Plots
include("planets.jl")
include("rocket.jl")

# --- reposition planets for reverse hohmann transfer ---
# coordinate system: xy-plane with counterclockwise orbits viewed from +z axis
# angle = 0° is +x axis, angle increases counterclockwise
# velocity perpendicular to radius: if position at angle θ, velocity at angle (θ + 90°)
# mars starts at 0 degrees (positive x-axis)
# earth positioned so it arrives at perihelion when rocket does

r_earth = 1.496e11  # earth orbital radius in meters
r_mars = 2.2832e11  # mars orbital radius in meters
v_earth_orbital = 29788.9  # earth orbital velocity in m/s
v_mars_orbital = 24077.0   # mars orbital velocity in m/s

# initial for earth (degrees)
# negative = behind mars in position
# hohmann transfer calculation: transfer time = 259.26 days, earth advances 255.52°
# for rendezvous at perihelion (180° from mars), earth should start at: 180° - 255.52° = -75.52°
# theoretical optimal phase angle for mars→earth hohmann transfer
θ_earth = -75.52  # starting angle in degrees

# mars at 0 degrees on positive x-axis
# velocity in +y direction (counterclockwise orbit)
mars.r⃗ = (r_mars, 0.0, 0.0)
mars.v⃗ = (0.0, v_mars_orbital, 0.0)

# earth at θ_earth angle
# velocity perpendicular to radius (add 90° to position angle for counterclockwise)
earth.r⃗ = (r_earth * cosd(θ_earth), r_earth * sind(θ_earth), 0.0)
earth.v⃗ = (v_earth_orbital * cosd(θ_earth + 90), v_earth_orbital * sind(θ_earth + 90), 0.0)

velocity_reduction = 2657 # m/s (best found through trial and error)

# --- create rocket starting outside mars's sphere of influence ---
# place rocket radially outward from mars (away from sun)
# mars sphere of influence radius ≈ 0.6 million km
rocket_offset = 1e9  # 1000 km radial offset in meters (outside sphere of influence)
rocket_initial_position = (mars.r⃗[1] + rocket_offset, mars.r⃗[2], mars.r⃗[3])

# rocket velocity = mars's orbital velocity - delta-v reduction
# mars velocity is (0, v_mars_orbital, 0), so subtract velocity_reduction from y component
rocket_initial_velocity = (mars.v⃗[1], mars.v⃗[2] - velocity_reduction, mars.v⃗[3])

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

# calculate distance between rocket and earth over time
rocket_earth_distance = sqrt.((rocket_x .- earth_x).^2 .+ (rocket_y .- earth_y).^2)

# ignore first 30 days to avoid finding minimum at launch
skip_steps = Int(30 * 24 * 3600 / dt)  # 30 days worth of steps
min_distance = minimum(rocket_earth_distance[skip_steps:end])
min_index = findfirst(==(min_distance), rocket_earth_distance[skip_steps:end]) + skip_steps - 1
time_of_min_distance = min_index * dt / 3600.0  # in hours

# truncate the rest of the rocket trajectory at minimum distance
rocket_x_truncated = rocket_x[1:min_index]
rocket_y_truncated = rocket_y[1:min_index]

# get velocities at closest approach
rocket_vel_at_min = rocket_vels[min_index]
rocket_speed = sqrt(sum(rocket_vel_at_min .^ 2))
rocket_direction = atan(rocket_vel_at_min[2], rocket_vel_at_min[1]) * 180 / π  # in degrees

# calculate earth velocity at this time from trajectory
if min_index < length(earth_traj)
	earth_vel = (earth_traj[min_index+1] .- earth_traj[min_index]) ./ dt
else
	earth_vel = (earth_traj[min_index] .- earth_traj[min_index-1]) ./ dt
end
earth_speed = sqrt(sum(earth_vel .^ 2))
earth_direction = atan(earth_vel[2], earth_vel[1]) * 180 / π  # in degrees
direction_difference = abs(rocket_direction - earth_direction)

println("\n--- closest approach analysis (mars to earth) ---")
println("minimum distance: $(round(min_distance / 1e6, digits=2)) million km")
println("time of closest approach: $(round(time_of_min_distance/24, digits=2)) days")
println("\nrocket velocity at closest approach:")
println("  speed: $(round(rocket_speed, digits=2)) m/s")
println("  direction: $(round(rocket_direction, digits=2))°")
println("\nearth velocity at closest approach:")
println("  speed: $(round(earth_speed, digits=2)) m/s")
println("  direction: $(round(earth_direction, digits=2))°")
println("initial velocity reduction: $(velocity_reduction) m/s")
println("\nvelocity direction difference: $(round(direction_difference, digits=2))°")

# --- plotting ---
distance_plot = plot(rocket_earth_distance ./ 1e6,
    title="Rocket to Earth Distance Over Time (Mars→Earth)",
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
      color=:blue,
      alpha=0.3)

plot!(mars_x, mars_y,
      label="Mars Orbit",
      color=:red,
      alpha=0.3)

plot!(rocket_x_truncated, rocket_y_truncated,
      label="Rocket Trajectory (Mars→Earth)",
      color=:purple,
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
         label="Earth (at closest)",
         markerstrokewidth=1,
         markerstrokecolor=:darkblue)

scatter!([mars_x[1]], [mars_y[1]],
         marker=:circle,
         markersize=8,
         color=:red,
         label="Mars (start)",
         markerstrokewidth=1,
         markerstrokecolor=:darkred)

scatter!([rocket_x[min_index]], [rocket_y[min_index]],
         marker=:star,
         markersize=10,
         color=:purple,
         label="Rocket (at closest)",
         markerstrokewidth=1,
         markerstrokecolor=:black)

# save plots 
savefig(orbits_plot, "rocket_earth_orbits_reverse.png")
savefig(distance_plot, "rocket_earth_distance_reverse.png")
println("saved: rocket_earth_distance_reverse.png")
println("saved: rocket_earth_orbits_reverse.png")
