-- title:  Cazavampiros - Aldea (demo TIC-80)
-- author: miconser
-- desc:   Simulacion fiel del inicio de la pantalla 1 del juego HTML
-- script: lua

local GROUND=124
local WORLD=1600

local hero={x=60,y=GROUND-9,vy=0,dir=1,onG=true,f=0,t=0,atk=0,moving=false}
local cam=0
local tick=0
local flash=0
local boltX=120

local candles={{x=180},{x=420},{x=760},{x=1040},{x=1350}}
for _,c in ipairs(candles) do c.ph=math.random(0,20) end

local barrels={260,700,1150}

local zombies={
 {x=300,home=300,dir=1,t=0,f=0,dead=0},
 {x=650,home=650,dir=-1,t=0,f=0,dead=0},
 {x=950,home=950,dir=1,t=0,f=0,dead=0},
 {x=1250,home=1250,dir=-1,t=0,f=0,dead=0},
}

local bats={}
for i=1,4 do
 bats[i]={x=150+i*380,y=26+(i*13)%26,ph=i*1.3,sp=0.35+i*0.07}
end

local stars={}
for i=1,60 do
 stars[i]={x=math.random(0,239),y=math.random(2,72),c=(math.random(2)==1) and 6 or 13}
end

local clouds={
 {x=120,y=14,w=40},{x=520,y=30,w=54},{x=980,y=10,w=46},{x=1420,y=24,w=36},
}

local flies={}
for i=1,10 do
 flies[i]={x=math.random(0,WORLD),y=GROUND-2-math.random(0,14),ph=math.random(0,60)}
end

local houses={
 {x=40,w=90,h=56},{x=200,w=70,h=44},{x=345,w=110,h=62},{x=520,w=80,h=46},
 {x=705,w=120,h=66},{x=900,w=90,h=50},{x=1080,w=140,h=72},{x=1300,w=100,h=54},
}

local trees={150,480,860,1200,1450}

local fences={{x=160,w=40},{x=300,w=36},{x=640,w=40},{x=1000,w=44},{x=1400,w=36}}

local parts={}

local HCOL={K=0,S=15,G=5,R=8,B=4}

local function drawSprite(map,x,y,flip)
 for r=1,#map do
  local row=map[r]
  for c=1,#row do
   local ch=row:sub(c,c)
   if ch~="." then
    local col=HCOL[ch]
    if col then
     local px=flip and (x+#row-c) or (x+c-1)
     pix(px,y+r-1,col)
    end
   end
  end
 end
end

local function drawHouse(h)
 local sx=h.x-cam
 if sx<-h.w or sx>240 then return end
 local hx=math.floor(sx)
 rect(hx,GROUND-h.h,h.w,h.h,0)
 tri(hx-4,GROUND-h.h,hx+h.w/2,GROUND-h.h-h.w/4,hx+h.w+4,GROUND-h.h,0)
 rect(hx+h.w-14,GROUND-h.h-h.w/4+6,5,10,0)
 for wx=8,h.w-10,14 do
  for wy=12,h.h-14,14 do
   local lit=((h.x+wx+wy)%3)~=0
   local col=1
   if lit then col=(tick%40<30) and 10 or 9 end
   rect(hx+wx,GROUND-h.h+wy,6,7,col)
   if lit then pix(hx+wx+2,GROUND-h.h+wy+3,7) end
  end
 end
 rect(hx+h.w/2-3,GROUND-14,6,14,2)
 pix(hx+h.w/2+2,GROUND-8,9)
end

local function drawTree(x,s)
 local sx=x-cam
 if sx<-20 or sx>250 then return end
 sx=math.floor(sx)
 rect(sx-1,GROUND-26*s,2,26*s,0)
 line(sx,GROUND-26*s,sx-8*s,GROUND-38*s,0)
 line(sx-4*s,GROUND-30*s,sx-14*s,GROUND-34*s,0)
 line(sx,GROUND-24*s,sx+9*s,GROUND-36*s,0)
 line(sx+5*s,GROUND-30*s,sx+14*s,GROUND-32*s,0)
 line(sx+2*s,GROUND-33*s,sx+6*s,GROUND-44*s,0)
end

local function drawFence(f)
 local sx=f.x-cam
 if sx<-50 or sx>250 then return end
 sx=math.floor(sx)
 for x=sx,sx+f.w,6 do
  rect(x,GROUND-10,1,10,0)
 end
 rect(sx,GROUND-8,f.w,1,0)
end

local function drawCandle(c)
 local sx=c.x-cam
 if sx<-6 or sx>244 then return end
 sx=math.floor(sx)
 rect(sx,GROUND-7,2,5,7)
 rect(sx-1,GROUND-2,4,2,5)
 local fh=((tick+c.ph)%10<5) and 0 or 1
 pix(sx,GROUND-9+fh,10)
 pix(sx,GROUND-10+fh,9)
 circb(sx,GROUND-9,3,4)
end

local function drawZombie(z)
 if z.dead>0 then return end
 local sx=math.floor(z.x-cam)-3
 if sx<-10 or sx>245 then return end
 local flip=z.dir<0
 local legs
 if z.f==0 then legs={".3..3.",".3..3."} else legs={".3..3.","..KK.."} end
 local map={
  ".3333.",
  ".8338.",
  "333333",
  ".3535.",
  legs[1],
  legs[2],
 }
 local HCOL2={["3"]=3,["8"]=8,["5"]=5,K=0}
 for r=1,#map do
  local row=map[r]
  for c=1,#row do
   local ch=row:sub(c,c)
   if ch~="." and HCOL2[ch] then
    local px=flip and (sx+#row-c) or (sx+c-1)
    pix(px,GROUND-6+r-1,HCOL2[ch])
   end
  end
 end
end

local function drawBat(b)
 local sx=math.floor(b.x-cam)
 if sx<-14 or sx>248 then return end
 local y=math.floor(b.y+math.sin(tick*0.05+b.ph)*5)
 local fl=(math.floor(tick/8+b.ph)%2==0)
 rect(sx+3,y,2,2,0)
 pix(sx+3,y,8)
 if fl then
  tri(sx,y,sx+3,y-3,sx+3,y,0)
  tri(sx+3,y,sx+8,y-3,sx+5,y,0)
 else
  tri(sx,y,sx+3,y+3,sx+3,y,0)
  tri(sx+3,y,sx+8,y+3,sx+5,y,0)
 end
end

local function drawHero()
 local sx=math.floor(hero.x-cam)-3
 local sy=math.floor(hero.y)
 local flip=hero.dir<0
 local bob=0
 local legs
 if not hero.onG then
  legs={".B..B.",".K..K."}
 elseif hero.moving then
  if hero.f==0 then
   legs={".B..B.",".K..K."}
  else
   legs={".BB...",".KK..."}
   bob=-1
  end
 else
  legs={".B..B.",".K..K."}
 end
 local map={
  "KKKKKK",
  ".KKKK.",
  ".SSSS.",
  "SKSSKS",
  ".RRRR.",
  "SBBBBS",
  ".GGGG.",
  legs[1],
  legs[2],
 }
 drawSprite(map,sx,sy+bob,flip)
 if hero.atk>0 then
  local prog
  if hero.atk>7 then prog=(14-hero.atk)/7 else prog=hero.atk/7 end
  local len=math.floor(prog*16)
  local y0=sy+bob+5
  local x0=sx+(hero.dir>0 and 6 or -1)
  for i=0,len do
   local wob=math.sin(tick*0.8+i*0.7)*(i/16)
   pix(x0+hero.dir*i,math.floor(y0+wob),(i==len) and 7 or 10)
  end
 end
end

local function drawCastle()
 local sx=math.floor(1080-cam*0.35)
 if sx<-150 or sx>250 then return end
 rect(sx,GROUND-40,60,38,0)
 rect(sx+8,GROUND-58,10,20,0)
 rect(sx+42,GROUND-54,10,16,0)
 tri(sx+6,GROUND-58,sx+13,GROUND-66,sx+20,GROUND-58,0)
 tri(sx+40,GROUND-54,sx+47,GROUND-62,sx+54,GROUND-54,0)
 pix(sx+12,GROUND-52,8)
 pix(sx+46,GROUND-48,8)
 pix(sx+28,GROUND-30,8)
end

function TIC()
 tick=tick+1

 if flash>0 then flash=flash-1 end
 if flash==0 and tick%260==0 then
  flash=3
  boltX=math.random(30,210)
 end

 local mv=0
 if btn(2) then mv=-1 hero.dir=-1 end
 if btn(3) then mv=1 hero.dir=1 end
 if btn(2) and btn(3) then mv=0 end
 hero.x=hero.x+mv*0.9
 hero.moving=(mv~=0)
 if hero.moving then
  hero.t=hero.t+1
  if hero.t>=7 then hero.t=0 hero.f=1-hero.f end
 end
 if hero.atk>0 then hero.atk=hero.atk-1 end
 if btnp(1) and hero.atk==0 then hero.atk=14 end
 if btnp(0) and hero.onG then
  hero.vy=-3.2
  hero.onG=false
 end
 if not hero.onG then
  hero.vy=hero.vy+0.17
  hero.y=hero.y+hero.vy
  if hero.y>=GROUND-9 then
   hero.y=GROUND-9
   hero.vy=0
   hero.onG=true
  end
 end
 hero.x=math.max(6,math.min(WORLD-6,hero.x))
 cam=math.max(0,math.min(WORLD-240,hero.x-118))

 for _,z in ipairs(zombies) do
  if z.dead>0 then
   z.dead=z.dead-1
   if z.dead==0 then z.x=z.home end
  else
   z.x=z.x+z.dir*0.25
   if z.x>z.home+28 then z.dir=-1 end
   if z.x<z.home-28 then z.dir=1 end
   z.t=z.t+1
   if z.t>=16 then z.t=0 z.f=1-z.f end
   if hero.atk>4 and hero.atk<12 then
    local hx=hero.x+hero.dir*10
    if math.abs(hx-z.x-3)<8 then
     z.dead=200
     for i=1,14 do
      parts[#parts+1]={x=z.x+3,y=GROUND-8,vx=(math.random()-0.5)*1.6,
       vy=-math.random()*1.4,life=20+math.random(15),c=(math.random(2)==1) and 3 or 5}
     end
    end
   end
  end
 end

 for _,b in ipairs(bats) do
  b.x=b.x-b.sp
  if b.x<-20 then b.x=WORLD+20 end
 end

 for _,c in ipairs(clouds) do
  c.x=c.x+0.02
 end

 for _,f in ipairs(flies) do
  f.x=f.x+math.sin(tick*0.02+f.ph)*0.1
 end

 for i=#parts,1,-1 do
  local p=parts[i]
  p.x=p.x+p.vx
  p.y=p.y+p.vy
  p.vy=p.vy+0.05
  p.life=p.life-1
  if p.life<=0 then table.remove(parts,i) end
 end

 local skycol=1
 if flash>0 then skycol=6 end
 cls(skycol)

 for _,s in ipairs(stars) do
  if flash==0 then pix(s.x,s.y,s.c) end
 end

 if flash==0 then
  local mx=math.floor(190-cam*0.1)
  circb(mx,26,14,13)
  circ(mx,26,12,6)
  pix(mx-4,22,13)
  pix(mx+3,28,13)
  pix(mx-1,31,13)
 end

 for _,c in ipairs(clouds) do
  local sx=math.floor((c.x-cam*0.3)%260)-30
  elli(sx,c.y,c.w/2,5,0)
  elli(sx-10,c.y+3,c.w/3,4,0)
 end

 if flash>0 then
  local bx=math.floor(boltX)
  line(bx,0,bx-6,22,7)
  line(bx-6,22,bx+4,44,7)
  line(bx+4,44,bx-3,70,7)
  line(bx-3,70,bx+2,GROUND-56,7)
 end

 drawCastle()

 for _,h in ipairs(houses) do drawHouse(h) end
 for _,f in ipairs(fences) do drawFence(f) end
 for _,t in ipairs(trees) do drawTree(t,1) end

 rect(0,GROUND,240,136-GROUND,5)
 rect(0,GROUND,240,1,3)
 local gs=math.floor(cam/12)*12
 for wx=gs,gs+252,12 do
  local sx=math.floor(wx-cam)
  pix(sx,GROUND-1,3)
  pix(sx+3,GROUND-1,3)
  if wx%24==0 then pix(sx+5,GROUND-2,3) end
 end
 local st=math.floor(cam/57)*57
 for wx=st,st+300,57 do
  rect(math.floor(wx-cam),GROUND+6,3,2,13)
 end

 for _,bx in ipairs(barrels) do
  local sx=math.floor(bx-cam)
  if sx>=-8 and sx<=244 then
   rect(sx,GROUND-8,6,8,4)
   rect(sx,GROUND-8,6,1,5)
   rect(sx,GROUND-2,6,1,5)
  end
 end

 for _,c in ipairs(candles) do drawCandle(c) end
 for _,z in ipairs(zombies) do drawZombie(z) end
 drawHero()
 for _,b in ipairs(bats) do drawBat(b) end

 for _,f in ipairs(flies) do
  local sx=math.floor(f.x-cam)
  if sx>=0 and sx<240 then
   if (tick+f.ph)%90<14 then
    pix(sx,math.floor(f.y+math.sin((tick+f.ph)*0.1)*2),10)
   end
  end
 end

 for _,p in ipairs(parts) do
  local sx=math.floor(p.x-cam)
  if sx>=0 and sx<240 then pix(sx,math.floor(p.y),p.c) end
 end

 print("CAZAVAMPIROS",8,4,8,true)
 print("Z SALTAR   X LATIGO",70,128,13,true)
end
