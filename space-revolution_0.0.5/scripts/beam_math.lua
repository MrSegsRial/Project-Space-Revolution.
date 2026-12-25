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
-- Flat ends keep the damage inside the advertised range.
function M.in_beam(p,a,b,width)
  local dx,dy=b.x-a.x,b.y-a.y
  local len=dx*dx+dy*dy
  if len==0 then return false end
  local t=((p.x-a.x)*dx+(p.y-a.y)*dy)/len
  if t<0 or t>1 then return false end
  local ex,ey=p.x-a.x-t*dx,p.y-a.y-t*dy
  return ex*ex+ey*ey<=(width/2)^2
end
return M
