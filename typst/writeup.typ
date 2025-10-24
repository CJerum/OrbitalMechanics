#import "@local/homework:1.0.0": *

#homework_setup(title: "Extra Credit Assignment 2", date: "October 24, 2025", course: "PHYS 235")[
_I affirm that I did not give or receive any unauthorized help on this assignment, and that this work is my own._

=== Add the orbital motion of Mars to this script and use realistic values of the distance and velocity of Mars. Include only the influence of the Sun on Mars to determine its orbit. Make sure that you check the step size you use for these simulations.
#align(center)[#figure(image("figures/mars_orbit_sun_only.png", width: 80%), caption: "Orbits followed by Mars and the Sun, when only the gravitational force between them is considered.")]

=== Now include the force between the Earth and Mars in your simulations. Compare the details of the orbit of Mars obtained in this manner with the orbit you obtained in part a).
#align(center)[#figure(image("figures/mars_orbit_with_earth.png", width: 80%), caption: "Orbits followed by Mars, Earth, and the Sun, when the gravitational forces between all three bodies are considered.")]

=== Now consider the launch of a rocket from Earth with the goal of reaching Mars. Simulate the launch of this rocket and follow it trajectory after launch. Determine the extra velocity you need to give the rocket in order to reach the orbit of Mars. Note your target is that when the rocket reaches the orbit of Mars, the direction of its velocity is the same as the direction of the velocity of Mars (see Fig. 1).
#align(center)[#figure(image("figures/rocket_mars_orbits.png", width: 80%), caption: "Orbits followed by Mars, Earth, and the rocket launched from Earth to reach Mars.")]

#align(center)[#figure(image("figures/rocket_mars_distance.png", width: 80%), caption: "Distance between the rocket and Mars as a function of time after launch.")]

For the simulation parameters of $v_("launch") = 2937 "m/s"$, the rocket comes within $1616.96$ million km of Mars. At it's closest approach, the velocity direction difference is $0.12 degree$.

=== Determine the time required to travel from Earth to Mars.
The time for the transfer orbit was 261.79 days.

=== We can use the same technique to travel back to Earth. Determine the required velocity of the rocket when it leaves Mars in order to return to Earth. Note: your target is that when the rocket reaches the orbit of Earth, the direction of its velocity is the same as the direction of the velocity of the Earth (see Figure above). How long does it take to return to Earth? How does this compare to the time required to reach Mars?
#align(center)[#figure(image("figures/rocket_earth_orbits_reverse.png", width: 80%), caption: "Orbits followed by Earth, Mars, and the rocket launched from Mars to return to Earth.")]

#align(center)[#figure(image("figures/rocket_earth_distance_reverse.png", width: 80%), caption: "Distance between the rocket and Earth as a function of time after launch from Mars.")]

The velocity required to leave Mars is $v_("launch") = 2657 "m/s"$. We reach earth with a velocity direction difference of $3.86 degree$, which isn't perfect but also not too bad. The time for the return trip was 277.92 days, a little longer than the trip to Mars.
]
