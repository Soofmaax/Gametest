extends RefCounted
## Pilote de vérification. Il lit le niveau et ne produit que des entrées.
const D = preload("res://game/director.gd")
const I = D.Interactable
const STEP := 1./60.
var waited := {}


func drive(s: Dictionary, high: bool, line: String) -> Dictionary:
	var p: Dictionary = s.p
	var c := D.IDLE.duplicate()
	var action := I.choice(s)
	c.run = true
	c.axis = 1. if s.module else -1.
	if line == "B" and s.phase == "A" and p.x > 82.96 and action=="hide":
		c.use = true
	if action in [line,"module","door"] or (action == "cart" and high and not s.module):
		c.use = true
	var key: String = str(roundi(p.x)) + s.phase
	if action == "hide" and not s.module and absf(p.x-83.) < .1 and not waited.has(key):
		waited[key] = s.time + (6. if high else 25.)
		c.use = true
	if s.module and not high and action=="hide" and absf(p.x-61.) < .02 and not waited.has("low"):
		waited.low = true
		c.use = true
	if s.phase == "B" and action == "hide":
		for x in [128.,142.,177.,208.]:
			if absf(p.x-x)<.1 and not waited.has(x):
				waited[x] = true
				c.use = true
	if p.hidden:
		if not s.module:
			c.use = s.time >= waited[key]
		elif p.x == 128.:
			c.use = s.agents[1].x<113. and s.agents[0].x>160. and s.agents[0].dir>0
		elif p.x == 142.:
			c.use = s.agents[0].x<138.0
		elif p.x == 177.:
			c.use = s.agents[3].x>220. and s.agents[3].dir>0
		elif p.x == 208.:
			c.use = s.agents[3].x<p.x-8.
		elif p.x == 61.:
			c.use = s.agents[2].x < 56.0
		else:
			c.use = s.phase == "B" and s.gate >= 3. and s.agents[1].x>106. and s.agents[1].x<106.1 and s.agents[1].dir>0
	if p.ground and p.y == 0:
		for x in s.blocks+[s.cart]:
			if x==s.cart and high and not s.module and s.cart>77.:
				continue
			if (x-p.x)*c.axis > 0 and absf(x-p.x)<1.9:
				c.jump = true
		if high and not s.module and absf(p.x-75.) < .25:
			c.up = true
		if high and s.module and absf(p.x-20.) < .25:
			c.up = true
	return c

