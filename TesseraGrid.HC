// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Honey Badger Universe LLC
#include "TGCore.HC"

U8 *tg_names[TG_MODES]={"Conway Life","HighLife","Brian's Brain",
  "Wireworld","Langton's Ant","Custom B/S","Generations",
  "Hexagonal Life","Immigration","Rainbow","Elementary 1D"};
U8 *tg_edges[3]={"Wrap","Fixed","Reflect"};
I64 tg_colors[16]={0,10,11,14,13,12,15,1,3,2,4,5,6,8,7,15};
I64 tg_cx=TG_W/2,tg_cy=TG_H/2,tg_running=FALSE;
I64 tg_delay=100,tg_digit=3,tg_brush=1,tg_random_seed=42;

U0 TGDraw(CTask *task,CDC *dc)
{
  I64 x,y,s,cell=7,ox=8,oy=64,edge=tg_boundary;
  if (tg_mode==TG_ANT || tg_mode==TG_HEX) edge=0;
  if (task->pix_width<TG_W*cell+16 ||
      task->pix_height<TG_H*cell+90) cell=5;
  dc->color=BLACK;
  GrRect(dc,0,0,task->pix_width,task->pix_height);
  dc->color=WHITE;
  GrPrint(dc,8,4,"TesseraGrid / TempleOS - %s",tg_names[tg_mode]);
  GrPrint(dc,8,16,"Gen %d  Pop %d  %s  %d ms  Run %d",
    tg_gen,tg_pop,tg_edges[edge],tg_delay,tg_running);
  if (tg_mode==TG_ELEMENTARY)
    GrPrint(dc,8,28,"Rule %d  [ ] change",tg_rule);
  else if (tg_mode==TG_CUSTOM || tg_mode==TG_GENERATIONS)
    GrPrint(dc,8,28,"B mask %X S mask %X C%d bit %d",
      tg_birth,tg_survive,tg_states,tg_digit);
  else
    GrPrint(dc,8,28,"Brush %d  Space paint  WASD move  X erase",tg_brush);
  GrPrint(dc,8,40,"P run/pause N step M mode G pattern R random C clear");
  GrPrint(dc,8,52,"E edge +/- speed B/V rule K states F brush Q quit");
  for (y=0;y<TG_H;y++)
    for (x=0;x<TG_W;x++) {
      s=tg_cells[y*TG_W+x];
      if (s) {
        dc->color=tg_colors[s];
        GrRect(dc,ox+x*cell,oy+y*cell,cell-1,cell-1);
      }
    }
  if (tg_mode==TG_ANT) {
    dc->color=12;
    GrRect(dc,ox+tg_ax*cell,oy+tg_ay*cell,cell-1,cell-1);
  }
  dc->color=WHITE;
  GrRect(dc,ox+tg_cx*cell,oy+tg_cy*cell,cell-1,1);
  GrRect(dc,ox+tg_cx*cell,oy+tg_cy*cell,1,cell-1);
}

U0 TesseraGrid()
{
  I64 ch,sc,elapsed=0,i;
  Bool done=FALSE;
  SettingsPush;
  WinMax;
  DocClear;
  DocCursor(OFF);
  tg_running=FALSE;
  TGPattern();
  Fs->draw_it=&TGDraw;
  while (!done) {
    while (ScanMsg(&ch,&sc,1<<MSG_KEY_DOWN)==MSG_KEY_DOWN) {
      if ('A'<=ch && ch<='Z') ch+=32;
      if ('0'<=ch && ch<='8') tg_digit=ch-'0';
      switch (ch) {
        case 'q':
        case 27: done=TRUE; break;
        case 'p': tg_running=!tg_running; break;
        case 'n': tg_running=FALSE; TGStep(); break;
        case 'm':
          tg_running=FALSE;
          tg_mode=(tg_mode+1)%TG_MODES;
          tg_brush=1;
          TGPattern();
          break;
        case 'g': tg_running=FALSE; TGPattern(); break;
        case 'r':
          tg_running=FALSE;
          TGRandomize(tg_random_seed++);
          break;
        case 'c': tg_running=FALSE; TGClear(); break;
        case 'e': tg_boundary=(tg_boundary+1)%3; break;
        case 'w': tg_cy=(tg_cy+TG_H-1)%TG_H; break;
        case 'a': tg_cx=(tg_cx+TG_W-1)%TG_W; break;
        case 's': tg_cy=(tg_cy+1)%TG_H; break;
        case 'v':
          if (tg_mode==TG_CUSTOM || tg_mode==TG_GENERATIONS)
            tg_survive^=1<<tg_digit;
          break;
        case 'd': tg_cx=(tg_cx+1)%TG_W; break;
        case ' ':
          tg_running=FALSE;
          if (tg_mode==TG_ELEMENTARY) tg_cy=tg_row;
          TGPut(tg_cx,tg_cy,tg_brush);
          TGCount();
          break;
        case 'x':
          tg_running=FALSE;
          if (tg_mode==TG_ELEMENTARY) tg_cy=tg_row;
          TGPut(tg_cx,tg_cy,0);
          TGCount();
          break;
        case 'f': tg_brush=1+tg_brush%TGMaxState(); break;
        case 'b':
          if (tg_mode==TG_CUSTOM || tg_mode==TG_GENERATIONS)
            tg_birth^=1<<tg_digit;
          break;
        case 'k':
          if (tg_mode==TG_GENERATIONS) {
            tg_states=3+(tg_states-2)%13;
            for (i=0;i<TG_SIZE;i++)
              if (tg_cells[i]>=tg_states) tg_cells[i]=0;
            tg_brush=1;
            TGCount();
          }
          break;
        case '[': tg_rule=(tg_rule+255)&255; break;
        case ']': tg_rule=(tg_rule+1)&255; break;
        case '+':
        case '=': if (tg_delay>10) tg_delay-=10; break;
        case '-': if (tg_delay<1000) tg_delay+=10; break;
      }
      if (done) break;
    }
    if (done) break;
    if (tg_running && elapsed>=tg_delay) {
      TGStep();
      elapsed=0;
    }
    Sleep(10);
    if (tg_running) elapsed+=10;
    else elapsed=0;
  }
  Fs->draw_it=NULL;
  SettingsPop;
}

TesseraGrid();
