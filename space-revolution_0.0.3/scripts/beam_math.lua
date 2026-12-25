local M={}
local tau=2*math.pi
function M.heading(a,b)
  return (math.atan2(b.x-a.x,a.y-b.y)/tau)%1
end
function M.turn(current,wanted,step)
  local delta=(wanted-current+0.5)%1-0.5
  return (current+math.max(-step,math.min(step,delta)))%1,math.abs(delta)<=step
end
function M.point(origin,heading,length)
  return {x=origin.x+math.sin(heading*tau)*length,y=origin.y-math.cos(heading*tau)*length}
end
-- Squared distance to finite segment; beam hits all hostile entity centers in its capsule.
function M.in_beam(p,a,b,width)
  local dx,dy=b.x-a.x,b.y-a.y
  local len=dx*dx+dy*dy
  local t=len>0 and math.max(0,math.min(1,((p.x-a.x)*dx+(p.y-a.y)*dy)/len)) or 0
  local ex,ey=p.x-a.x-t*dx,p.y-a.y-t*dy
  return ex*ex+ey*ey<=(width/2)^2
end
return M
