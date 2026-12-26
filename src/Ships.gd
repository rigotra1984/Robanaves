class_name Ships
## Las naves que se pueden pilotar y todos sus numeros. Para equilibrar el juego se empieza por aqui.

enum Kind { CARGO, GREEN, RED, MINER, MOTHER }
enum Power { NONE, ACID, RAM, MEGA }

const DATA := {
	Kind.CARGO: {name = "Carguero", size = 4.4, armor = 4, power = Power.NONE, color = Color("ff8a2b"), damage = 1.0, drain = 0.0},
	Kind.GREEN: {name = "Verde", size = 5.0, armor = 4, power = Power.ACID, color = Color("6dff5a"), damage = 1.0, drain = 2.0},
	Kind.RED: {name = "Roja", size = 5.0, armor = 5, power = Power.RAM, color = Color("ff5a4a"), damage = 1.3, drain = 2.0},
	# Los jefes se pilotan solo unos segundos: disparan solos a lo grande y al final se lanzan como un misil enorme.
	Kind.MINER: {name = "Comepiedras", size = 7.0, armor = 8, power = Power.MEGA, color = Color("ffc928"), damage = 3.0, drain = 13.0},
	Kind.MOTHER: {name = "Tragona", size = 8.0, armor = 8, power = Power.MEGA, color = Color("4fe0d0"), damage = 4.0, drain = 13.0},
}

## Una nave robada se gasta (drain, por segundo): asi siempre conviene robar otra. La energia va de 0 a 100.
const POWER_COST := 28.0
const LOW_ENERGY := 25.0 # desde aqui avisa: hay que ir buscando otra nave


static func is_boss(k: Kind) -> bool:
	return DATA[k].power == Power.MEGA
