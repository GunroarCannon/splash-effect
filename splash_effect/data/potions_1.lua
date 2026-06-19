local potions = {}
local p = potions

p.base = {
    name = "base",
    color = getColor("lightblue",.5),
    values = {
        earth = {0,0},
        water = {0,2},
        fire = {0,1},
        air = {0,1}
    }
}

p.toxic = {
    name = "toxic",
    of = "toxicity",
    color = "green",
    
    effect = {
        boost = {
            health = -.5,
            flammable = 5,
        },
        lasts = 3.5,
        gas = "green",
        spread = 1
    },
    
    values = {
        earth = {4,6},
    },
    
    differences = {
        -- earth minus water should be between 1 and 1000
        earth = {"water", {1, 1000}},
    }
}

p.burning = {
    name = "burning",
    of = "burning",
    color = "fire",
    
    effect = {
        boost = {
            health = -1,
            strength = .2
        },
        negated = {
            wet = 1
        },
        spark = 1,
        lasts = 4,
        spread = .5
    },
    
    values = {
        fire = {5,10},
        water = {-1000,-1},
    }
}

p.stress = {
    name = "stress",
    of = "stress",
    color = "yellow",
    
    effect = {
        boost = {
            strength = .2,
            accuracy = -.2,
        },
        lasts = 2,
        spread = .2
    },
    
    values = {
        fire = {1,4},
        earth = {1,3}
    }
}

p.fear = {
    name = "fear",
    of = "fearfulness",
    color = "darkpurple",
    
    effect = {
        boost = {
            strength = -.4,
            accuracy = -.5,
        },
        lasts = 2,
        spread = .2,
        negated = {
            bravery = 1
        }
    },
    
    values = {
        earth = {1,10},
        fire = {1,10},
        air = {1,10}
    }
}

p.wet = {
    name = "wet",
    of = "wettness",
    color = "water",
    
    effect = {
        boost = {
            accuracy = -.2,
        },
        negated = {burning=1},
        lasts = 3,
    },
    
    values = {
        water = {1,2},
        earth = {0,3}
    }
    
}

p.confusion = {
    name = "confusion",
    color = "pink",
    
    effect = {
        boost = {
            accuracy = -10,
        },
        negated = {healing=true},
        lasts = 3,
        once = true
    },
    
    values = {
        earth = {1,5},
        air = {1,10},
    }
}

p.hastening = {
    name = "hastening",
    color = "orange",
    
    effect = {
        boost = {
            speed = 2
        },
        lasts = 3,
        once = true,
    },
    
    values = {
        air = {1,10},
        water = {1,10},
        fire = {0,3}
    }
    
}

p.death = {
    name = "death",
    color = "darkgrey",
    
    effect = {
        boost = {
            health = -1000
        },
        spread = .1
    },
    
    values = {
        fire = {10,20},
        earth = {10, 20}
    }
}

p.berserking = {
    name = "berserking",
    color = "blood",
    
    effect = {
        boost = {
            
        },
        on_effect = function(user, inc)
            
            user.stats.health = user.stats.max_health/100
            user.stats.strength = user.stats.strength+1*inc
        end,
        lasts = 2,
    },
    
    values = {
        air = {4,15},
        earth = {1,4},
        fire = {1,10},
        water = {1,10}
    }
}

p.strength = {
    name = "strength",
    color = "blue",
    
    effect = {
        name = "strengthen",
        boost = {
            strength = 2,
        },
        lasts = .3,
        wither = false
    },
    
    values = {
        fire = {1,20},
        water = {1,20},
    },
    
    differences = {
        water = {"fire",{1,1000}}
    }
}

p.freezing = {
    name = "freezing",
    color = "cyan",
    
    effect = {
        name = "freeze",
        past = "frozen",
        continuous = "freezing",
        
        boost = {
            accuracy = -5
        },
        lasts = 2,
        negated = {
            burning = .5,
            wet = -.5,
        },
    },
    
    values = {
        water = {1,20},
        fire = {-15,-1}
    }
}

p.protection = {
    name = "protection",
    color = "grey",
    
    effect = {
        name = "shield",
        
        boost = {
            defense = 5
        },
        lasts = 0,
        wither = 3,
    },
    
    values = {
        water = {1,10},
        earth = {1,10}
    },
    
    differences = {
        earth = {"water",{1,1000}}
    }
}

return potions