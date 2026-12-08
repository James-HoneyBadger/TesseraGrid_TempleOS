// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Honey Badger Universe LLC
// HolyC cellular automata engine. Rule logic adapted from TesseraGrid 2000.

#define TG_W 72
#define TG_H 48
#define TG_SIZE (TG_W*TG_H)
#define TG_MODES 11
#define TG_LIFE 0
#define TG_HIGH 1
#define TG_BRAIN 2
#define TG_WIRE 3
#define TG_ANT 4
#define TG_CUSTOM 5
#define TG_GENERATIONS 6
#define TG_HEX 7
#define TG_IMMIGRATION 8
#define TG_RAINBOW 9
#define TG_ELEMENTARY 10

U8 tg_cells[TG_SIZE],tg_next[TG_SIZE];
I64 tg_mode=0,tg_boundary=0,tg_birth=8,tg_survive=12;
I64 tg_states=8,tg_rule=110,tg_row=0;
I64 tg_ax=TG_W/2,tg_ay=TG_H/2,tg_heading=0;
I64 tg_gen=0,tg_pop=0,tg_seed=1;

U0 TGCount()
{
  I64 i;
  tg_pop=0;
  for (i=0;i<TG_SIZE;i++)
    if (tg_cells[i]) tg_pop++;
}

U0 TGClear()
{
  I64 i;
  for (i=0;i<TG_SIZE;i++) tg_cells[i]=0;
  tg_gen=0;
  tg_pop=0;
  tg_row=0;
  tg_ax=TG_W/2;
  tg_ay=TG_H/2;
  tg_heading=0;
}

I64 TGMaxState()
{
  switch (tg_mode) {
    case TG_BRAIN: return 2;
    case TG_WIRE:
    case TG_IMMIGRATION: return 3;
    case TG_RAINBOW: return 6;
    case TG_GENERATIONS: return tg_states-1;
    default: return 1;
  }
  return 1;
}

I64 TGResolve(I64 x,I64 n,I64 b)
{
  if (x>=0 && x<n) return x;
  if (b==1) return -1;
  if (b==2) {
    if (x<0) return 0;
    return n-1;
  }
  if (x<0) return n-1;
  return 0;
}

I64 TGGet(I64 x,I64 y)
{
  I64 b=tg_boundary;
  if (tg_mode==TG_HEX) b=0;
  x=TGResolve(x,TG_W,b);
  y=TGResolve(y,TG_H,b);
  if (x<0 || y<0) return 0;
  return tg_cells[y*TG_W+x];
}

U0 TGPut(I64 x,I64 y,I64 s)
{
  if (x>=0 && x<TG_W && y>=0 && y<TG_H &&
      s>=0 && s<=TGMaxState())
    tg_cells[y*TG_W+x]=s;
}

U0 TGStep()
{
  I64 i,x,y,dx,dy,s,n,k,v,ones,twos,sum,a,b,c;
  if (tg_mode==TG_ANT) {
    i=tg_ay*TG_W+tg_ax;
    s=tg_cells[i];
    tg_cells[i]=!s;
    if (s) tg_heading=(tg_heading+3)&3;
    else tg_heading=(tg_heading+1)&3;
    switch (tg_heading) {
      case 0: tg_ay=(tg_ay+TG_H-1)%TG_H; break;
      case 1: tg_ax=(tg_ax+1)%TG_W; break;
      case 2: tg_ay=(tg_ay+1)%TG_H; break;
      case 3: tg_ax=(tg_ax+TG_W-1)%TG_W; break;
    }
  } else if (tg_mode==TG_ELEMENTARY) {
    for (x=0;x<TG_W;x++) {
      a=TGGet(x-1,tg_row)!=0;
      b=TGGet(x,tg_row)!=0;
      c=TGGet(x+1,tg_row)!=0;
      tg_next[x]=(tg_rule>>((a<<2)|(b<<1)|c))&1;
    }
    if (tg_row==TG_H-1) {
      for (i=0;i<TG_SIZE-TG_W;i++)
        tg_cells[i]=tg_cells[i+TG_W];
    } else tg_row++;
    for (x=0;x<TG_W;x++)
      tg_cells[tg_row*TG_W+x]=tg_next[x];
  } else {
    for (y=0;y<TG_H;y++)
      for (x=0;x<TG_W;x++) {
        i=y*TG_W+x;
        s=tg_cells[i];
        n=0;
        ones=0;
        twos=0;
        sum=0;
        for (dy=-1;dy<=1;dy++)
          for (dx=-1;dx<=1;dx++) {
            if (!dx && !dy) goto tg_skip;
            if (tg_mode==TG_HEX && dy) {
              if ((y&1) && dx==-1) goto tg_skip;
              if (!(y&1) && dx==1) goto tg_skip;
            }
            k=TGGet(x+dx,y+dy);
            if (k==1) ones++;
            if (k==2) twos++;
            sum+=k;
            if (tg_mode==TG_WIRE || tg_mode==TG_BRAIN ||
                tg_mode==TG_GENERATIONS) n+=(k==1);
            else n+=(k!=0);
tg_skip:
            ;
          }
        v=0;
        switch (tg_mode) {
          case TG_WIRE:
            v=s;
            if (s==1) v=2;
            else if (s==2) v=3;
            else if (s==3 && (n==1 || n==2)) v=1;
            break;
          case TG_BRAIN:
            if (s==1) v=2;
            else if (!s && n==2) v=1;
            break;
          case TG_CUSTOM:
            if (s) v=(tg_survive>>n)&1;
            else v=(tg_birth>>n)&1;
            break;
          case TG_GENERATIONS:
            if (!s) v=(tg_birth>>n)&1;
            else if (s==1) {
              if ((tg_survive>>n)&1) v=1;
              else v=2;
            } else if (s+1<tg_states) v=s+1;
            break;
          case TG_HEX:
            if (s) v=(n==3 || n==4);
            else v=(n==2);
            break;
          case TG_IMMIGRATION:
            if (s) {
              if (n==2 || n==3) v=s;
            } else if (n==3) {
              if (twos>=2) v=2;
              else if (n-ones-twos>=2) v=3;
              else v=1;
            }
            break;
          case TG_RAINBOW:
            if (s) {
              if (n==2 || n==3) v=s;
            } else if (n==3) v=sum/3;
            break;
          default:
            if (s) v=(n==2 || n==3);
            else v=(n==3 || (tg_mode==TG_HIGH && n==6));
        }
        tg_next[i]=v;
      }
    for (i=0;i<TG_SIZE;i++) tg_cells[i]=tg_next[i];
  }
  tg_gen++;
  TGCount();
}

I64 TGRandom()
{
  tg_seed=(tg_seed*1664525+1013904223)&0xFFFFFFFF;
  return tg_seed;
}

U0 TGRandomize(I64 seed)
{
  I64 i,n=TG_SIZE,m=1;
  TGClear();
  tg_seed=seed&0xFFFFFFFF;
  if (tg_mode==TG_ELEMENTARY) n=TG_W;
  if (tg_mode==TG_IMMIGRATION || tg_mode==TG_RAINBOW)
    m=TGMaxState();
  for (i=0;i<n;i++)
    if (TGRandom()%100<25)
      tg_cells[i]=1+((TGRandom()>>16)%m);
  TGCount();
}

U0 TGPattern()
{
  I64 x=TG_W/2,y=TG_H/2,i,j;
  TGClear();
  if (tg_mode==TG_ELEMENTARY) TGPut(x,0,1);
  else if (tg_mode==TG_WIRE) {
    for (i=-8;i<=8;i++) {
      if (i<0) j=8+i;
      else j=8-i;
      TGPut(x+i,y+j,3);
      TGPut(x+i,y-j,3);
    }
    TGPut(x-8,y,1);
    TGPut(x-7,y+1,2);
  } else if (tg_mode!=TG_ANT) {
    TGPut(x,y-1,1);
    TGPut(x+1,y,1);
    TGPut(x-1,y+1,1);
    TGPut(x,y+1,1);
    TGPut(x+1,y+1,1);
  }
  TGCount();
}
