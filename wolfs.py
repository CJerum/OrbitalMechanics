#
# Program to demonstrate the orbit of the earth around the sun.
# We can use this program to explore what type of variations in the
# initial conditions would change the orbit of the earth significantly
#
# Program is based on orbit.py which is included in the vpython distribution.
#
# Frank L. H. Wolfs
# U of R, September 2005
#

#
# Define some scene parameter: no autoscale and the range for x, y, and z.
#
#scene.autoscale = 1
#scene.background = color.white
#scene.range = vector(1.0e12,1.0e12,1.0e12)
#scene.center = vector(0.,0.,0.)
#scene.title = "Orbital motion"


# Define the scene.
width = 1.0E12   # Eange.

scene.autoscale = 0
scene.title = "Projectile motion"
scene.background = color.white
scene.up = vector(0.,1.,0.)
scene.forward = vector(0.,0.,-1.)
scene.width=500
scene.height=500
scene.range = 0.5*width
scene.center=vector(0.,0.,0.)


#
# Define the properties of the sun.
#
sun = sphere()
sun.pos = vector(0,0,0)
sun.radius = 10*0.7e9  #  factor of 10 to make the sun visible ....
sun.color = color.red
sun.mass = 2e30
sun.p = vector(0, 0, 0)

#
# Define the properties of the earth.
#
earth = sphere()
earth.pos = vector(1.5e11,0,0)
earth.radius = 1000*6.4e6  # factor of 1000 to make the earth visible ....
earth.color = color.yellow
earth.mass = 6e24
#earth.mass = 6e30
earth.p = vector(0, earth.mass * sqrt(6.7e-11 * sun.mass / mag(earth.pos)), 0)

#
# Now change the momentum from the "perfect" value.
# Suggestions:
#   pFactor = 1: circular motion
#           = 1.2 or 0.8: nice ellipse
#           = 0.4 interesting pattern (significant rotation due to
#                 numerical accuracy (after viewing decrease time step
#                 by a factor of 10 to see dramatic changes).
#
pFactor = 1.0
earth.p = pFactor * earth.p


#
# Define graphs of the positions of the earth and the sun
#
gdisplay(width=500,height=250,title="x and y positions of the sun",xtitle='x (m)', 
            ytitle='y (m)')
xSun = gcurve(color=color.blue)
ySun = gcurve(color=color.red)

gdisplay(width=500,height=250,title="x and y positions of the Earth",xtitle='x (m)', 
            ytitle='y (m)')
xEarth = gcurve(color=color.blue)
yEarth = gcurve(color=color.red)





#
# Define the color of the curve showing the track.,
#
for a in [sun, earth]:
  a.orbit = curve(color=a.color, radius = 2e9)

time = 0         # Start time
dt = 86400       # Time step size.

while 1:
  rate(100)
  
  #
  # Calculate the force.
  #
  dist = earth.pos - sun.pos
  force = 6.7e-11 * sun.mass * earth.mass * dist / mag(dist)**3

  #
  # Calculate the new momenta of the earth and the sun.
  #
  sun.p = sun.p + force*dt
  earth.p = earth.p - force*dt

  #
  # Update the positions.
  #
  for a in [sun, earth]:
    a.pos = a.pos + a.p/a.mass * dt
    a.orbit.append(pos=a.pos)

  #
  # Update the graphs
  #
  xSun.plot(pos=(time,sun.pos.x))
  ySun.plot(pos=(time,sun.pos.y))
  
  xEarth.plot(pos=(time,earth.pos.x))
  yEarth.plot(pos=(time,earth.pos.y))




  #
  # Update the time
  #
  time = time + dt
