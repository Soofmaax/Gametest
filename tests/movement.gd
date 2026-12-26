extends SceneTree
const Player = preload("res://game/player.gd")
const Street = preload("res://game/water_street.gd")
const STEP := 1./60.
var c := {"axis":-1., "jump":false,"up":false,"down":false,"crouch":false,"run":true}
var s := {"p":Player.create(),"cart":81.,"blocks":Street.BLOCKS,"objects":Street.objects(),
	"agents":[],"noise":0.,"gate":0.,"door":false,"module":false,"events":[]}

func advance(n: int):
	for i in n:
		Player.tick(s,c,STEP)
		c.jump = false

func simple_jumps():
	# Partir du pied de chaque obstacle sans aucune course préalable.
	c.run = false
	s.gate = 3.
	for center in s.blocks + [81.,77.]:
		s.cart = 77. if center == 77. else 81.
		for direction in [-1.,1.]:
			s.p = Player.create()
			s.p.x = center - direction * Player.EDGE
			c.axis = direction
			c.jump = true
			advance(100)
			assert((s.p.x-center)*direction > Player.EDGE and s.p.ground)
	print("OK · sauts simples sans élan devant les huit caisses et le chariot, dans les deux sens")

func _initialize():
	advance(240)
	assert(is_equal_approx(s.p.x,184.+Player.EDGE))
	c.jump = true
	advance(60)
	assert(s.p.x<183 and s.p.ground and s.noise>=8.)
	c.crouch = true
	advance(20)
	assert(s.p.vx == -Player.SNEAK)
	s.p.x = 202.
	c.axis = 1.
	c.crouch = false
	advance(200)
	assert(s.p.x == 213.6)
	s.p.x = 75.
	c.axis = 0.
	c.up = true
	advance(125)
	assert(s.p.y == 0.)
	s.cart = 77.
	advance(125)
	assert(s.p.y == 4.)
	c.up = false
	c.axis = 1.
	advance(60)
	assert(s.p.ground and s.p.y == Player.HEIGHT or s.p.y == 0.)
	s.p.x = 163.
	Street.illuminate(s,STEP)
	assert(s.light == .5)
	s.module = true
	Street.illuminate(s,1.9)
	assert(s.light == .5)
	Street.illuminate(s,.11)
	assert(s.light == 1.)
	print("OK · course, saut, accroupi, grille, échelle, chute, lampe")
	simple_jumps()
	quit()
