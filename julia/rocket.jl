# --- rocket simulation functions ---
function simulate_rocket_trajectory(
	rocket::Planet,
	bodies_trajectories::Tuple,
	bodies::Tuple,
	timespan::Float64,
	dt::Float64
)
	n_steps = length(bodies_trajectories[1])
	rocket_trajectory = Vector{Tuple{Float64, Float64, Float64}}(undef, n_steps)
	rocket_velocities = Vector{Tuple{Float64, Float64, Float64}}(undef, n_steps)

	r⃗_rocket = rocket.r⃗
	v⃗_rocket = rocket.v⃗
	rocket_trajectory[1] = r⃗_rocket
	rocket_velocities[1] = v⃗_rocket

	for i in 2:n_steps
		# calculate total force from all bodies
		F⃗_total = (0.0, 0.0, 0.0)

		for (body_traj, body) in zip(bodies_trajectories, bodies)
			r⃗_body = body_traj[i-1]

			# force from this body on rocket
			d⃗ = r⃗_body .- r⃗_rocket
			d = sqrt(sum(d⃗ .^ 2))

			# skip if distance is effectively zero
			if d > 1.0
				F⃗ = G * rocket.mass * body.mass .* (d⃗ ./ d^3)
				F⃗_total = F⃗_total .+ F⃗
			end
		end

		# update rocket delocity and position
		a⃗_rocket = F⃗_total ./ rocket.mass
		v⃗_rocket = v⃗_rocket .+ a⃗_rocket .* dt
		r⃗_rocket = r⃗_rocket .+ v⃗_rocket .* dt

		rocket_trajectory[i] = r⃗_rocket
		rocket_velocities[i] = v⃗_rocket

	end

	return (rocket_trajectory, rocket_velocities)
end

