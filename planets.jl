# --- Packages ---
using ProgressMeter

# --- Constants ---
G = 6.67430e-11  # gravitational constant in m^3 kg^-1 s^-2

# --- Planet struct ---
mutable struct Planet
    name::String
    mass::Float64  # in kilograms
    radius::Float64  # in meters
    r⃗::Tuple{Float64, Float64, Float64}  # x, y, z in meters
    v⃗::Tuple{Float64, Float64, Float64}  # vx, vy, vz in m/s
    function Planet(
            name::String,
            m::Float64,
            radius::Float64,
            r⃗::Tuple{Float64, Float64, Float64},
            v⃗::Tuple{Float64, Float64, Float64}
        )
        new(name, m, radius, r⃗, v⃗)
    end
end

# --- Planet instances ---
sun = Planet("Sun", 1.989e30, 6.9634e8, (0.0, 0.0, 0.0), (0.0, 0.0, 0.0))

# earth circular orbital velocity: v = sqrt(G*M_sun/r) ≈ 29785 m/s in +y direction
earth = Planet("Earth", 5.972e24, 6.371e6, (1.496e11, 0.0, 0.0), (0.0, 29785.0, 0.0))

# mars circular orbital velocity: v = sqrt(G*M_sun/r) ≈ 24077 m/s in +y direction
mars = Planet("Mars", 6.4171e23, 3.3895e6, (2.2832e11, 0.0, 0.0), (0.0, 24077.0, 0.0))

# --- Helper functions ---
function get_force(p1::Planet, p2::Planet)
     d⃗ = p2.r⃗ .- p1.r⃗ # vector from p1 to p2
     d = sqrt(sum(d⃗ .^ 2)) # distance between p1 and p2
     d̂ = d⃗ ./ d
     F⃗ = G * p1.mass * p2.mass .* (d̂ ./ d^2) # you already know what it is
     return F⃗
end

function simulate_orbits(p1::Planet, p2::Planet, p3::Union{Planet, Nothing}, timespan::Float64, dt::Float64)
    # --- Initialize arrays ---
    n_steps = Int(ceil(timespan / dt))
    p1_trajectory = Vector{Tuple{Float64, Float64, Float64}}(undef, n_steps + 1)
    p2_trajectory = Vector{Tuple{Float64, Float64, Float64}}(undef, n_steps + 1)
    p3_trajectory = p3 !== nothing ? Vector{Tuple{Float64, Float64, Float64}}(undef, n_steps + 1) : nothing

    # --- Initialize positions and velocities from planet structs ---
    r⃗₁ = p1.r⃗
    r⃗₂ = p2.r⃗
    r⃗₃ = p3 !== nothing ? p3.r⃗ : (0.0, 0.0, 0.0)

    v⃗₁_current = p1.v⃗
    v⃗₂_current = p2.v⃗
    v⃗₃_current = p3 !== nothing ? p3.v⃗ : (0.0, 0.0, 0.0)

    # --- Store initial conditions ---
    p1_trajectory[1] = r⃗₁
    p2_trajectory[1] = r⃗₂
    if p3 !== nothing
        p3_trajectory[1] = r⃗₃
    end

    # --- Time integration loop ---
    # determine planet names for progress bar description
    if p3 !== nothing
        desc = "Simulating $(p1.name)-$(p2.name)-$(p3.name): "
    else
        desc = "Simulating $(p1.name)-$(p2.name): "
    end
    prog = Progress(n_steps, desc=desc, showspeed=true)

    t = 0.0
    step = 1
    while t < timespan && step < n_steps + 1
        # --- Compute forces ---
        # create temporary planet structs with current positions
        p1_temp = Planet(p1.name, p1.mass, p1.radius, r⃗₁, v⃗₁_current)
        p2_temp = Planet(p2.name, p2.mass, p2.radius, r⃗₂, v⃗₂_current)

        F⃗₁₂ = get_force(p1_temp, p2_temp)
        F⃗₂₁ = .- F⃗₁₂

        if p3 !== nothing
            p3_temp = Planet(p3.name, p3.mass, p3.radius, r⃗₃, v⃗₃_current)
            F⃗₁₃ = get_force(p1_temp, p3_temp)
            F⃗₃₁ = .- F⃗₁₃
            F⃗₂₃ = get_force(p2_temp, p3_temp)
            F⃗₃₂ = .- F⃗₂₃
        else
            F⃗₁₃ = (0.0, 0.0, 0.0)
            F⃗₃₁ = (0.0, 0.0, 0.0)
            F⃗₂₃ = (0.0, 0.0, 0.0)
            F⃗₃₂ = (0.0, 0.0, 0.0)
        end

        # --- Compute accelerations ---
        a⃗₁ = (F⃗₁₂ .+ F⃗₁₃) ./ p1.mass
        a⃗₂ = (F⃗₂₁ .+ F⃗₂₃) ./ p2.mass
        if p3 !== nothing
            a⃗₃ = (F⃗₃₁ .+ F⃗₃₂) ./ p3.mass
        end

        # --- Update velocities (semi-implicit euler) ---
        v⃗₁_current = v⃗₁_current .+ a⃗₁ .* dt
        v⃗₂_current = v⃗₂_current .+ a⃗₂ .* dt
        if p3 !== nothing
            v⃗₃_current = v⃗₃_current .+ a⃗₃ .* dt
        end

        # --- Update positions ---
        r⃗₁ = r⃗₁ .+ v⃗₁_current .* dt
        r⃗₂ = r⃗₂ .+ v⃗₂_current .* dt
        if p3 !== nothing
            r⃗₃ = r⃗₃ .+ v⃗₃_current .* dt
        end

        # --- Store trajectories ---
        step += 1
        p1_trajectory[step] = r⃗₁
        p2_trajectory[step] = r⃗₂
        if p3 !== nothing
            p3_trajectory[step] = r⃗₃
        end

        t += dt

        # update progress bar every 100 steps
        if step % 100 == 0
            update!(prog, step)
        end
    end

    # finish progress bar
    finish!(prog)

    # --- Return trajectories ---
    if p3 !== nothing
        return (p1_trajectory, p2_trajectory, p3_trajectory)
    else
        return (p1_trajectory, p2_trajectory)
    end
end









