local C = {}
C.prefix = "sr-"
C.machines = {
  ["sr-crusher"]={speed=2,power=400000},
  ["sr-blast-furnace"]={speed=3,power=1000000},
  ["sr-alloy-furnace"]={speed=2,power=1500000},
  ["sr-industrial-assembler"]={speed=2,power=500000}
}
C.weapons = {
  ["sr-thunderhawk"]={label="Thunderhawk",size=5,range=96,width=5,rotation=30,charge=90,fire=180,cooldown=480,dps=5000,power=50000000,health=5000,color={r=0.1,g=0.65,b=1,a=0.9}},
  ["sr-point-breaker"]={label="Point Breaker",size=9,range=224,width=10,rotation=18,charge=150,fire=300,cooldown=720,dps=30000,power=250000000,health=18000,color={r=0.6,g=0.3,b=1,a=0.9}},
  ["sr-mass-destruction"]={label="Mass Destruction",size=15,range=512,width=22,rotation=9.9,charge=1200,fire=1140,cooldown=2700,dps=250000,power=2000000000,health=60000,color={r=1,g=0.15,b=0.08,a=0.95}}
}
C.clock_min=100
C.clock_max=500
C.clock_step=25
C.damage_interval=6
C.target_interval=30
function C.energy(w) return w.power*w.fire/60 end
function C.clock(p) return p/100,(p/100)^2 end
return C
