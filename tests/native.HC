#include "TGCore.HC"

I64 TGNativeTest()
{
  U8 before[TG_SIZE];
  I64 mode,i,j,b;
  tg_mode=TG_LIFE;TGClear();
  TGPut(10,10,1);TGPut(11,10,1);TGPut(12,10,1);
  TGStep();
  if (tg_pop!=3 || TGGet(11,9)!=1 || TGGet(11,11)!=1) return 1;
  TGStep();
  if (tg_pop!=3 || TGGet(10,10)!=1 || TGGet(12,10)!=1) return 2;
  tg_mode=TG_WIRE;TGClear();TGPut(10,10,1);TGPut(11,10,3);
  TGStep();if (TGGet(10,10)!=2 || TGGet(11,10)!=1) return 3;
  tg_mode=TG_ANT;TGClear();TGStep();
  if (tg_ax!=TG_W/2+1 || tg_ay!=TG_H/2 || tg_pop!=1) return 4;
  tg_mode=TG_ELEMENTARY;tg_rule=0;TGPattern();TGStep();
  if (tg_row!=1 || tg_pop!=1) return 5;
  for(mode=0;mode<TG_MODES;mode++) {
    tg_mode=mode;
    for(b=0;b<3;b++) {
      tg_boundary=b;
      TGRandomize(42);
      for(j=0;j<60;j++) TGStep();
      for(i=0;i<TG_SIZE;i++) before[i]=tg_cells[i];
      TGRandomize(42);
      for(j=0;j<60;j++) TGStep();
      for(i=0;i<TG_SIZE;i++)
        if (before[i]!=tg_cells[i] || tg_cells[i]>TGMaxState()) return 6;
      if (tg_gen!=60) return 7;
    }
  }
  "PASS: native TesseraGrid fixtures, all 11 modes, 3 boundaries\n";
  return 0;
}
TGNativeTest();
