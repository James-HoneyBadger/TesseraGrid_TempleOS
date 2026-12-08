#include <stdint.h>
#include <assert.h>
#include <stdio.h>
#include <string.h>
typedef uint8_t U8;
typedef int64_t I64;
typedef void U0;
#include "../TGCore.HC"
int main(void)
{
  U8 before[TG_SIZE];
  int mode,i,j,b;
  TGClear();
  TGPut(10,10,1);TGPut(11,10,1);TGPut(12,10,1);
  TGStep();
  assert(tg_pop==3 && TGGet(11,9)==1 && TGGet(11,11)==1);
  TGStep();
  assert(tg_pop==3 && TGGet(10,10)==1 && TGGet(12,10)==1);
  tg_mode=TG_WIRE;TGClear();TGPut(10,10,1);TGPut(11,10,3);
  TGStep();assert(TGGet(10,10)==2 && TGGet(11,10)==1);
  tg_mode=TG_ANT;TGClear();TGStep();
  assert(tg_ax==TG_W/2+1 && tg_ay==TG_H/2 && tg_pop==1);
  tg_mode=TG_ELEMENTARY;tg_rule=0;TGPattern();TGStep();
  assert(tg_row==1 && tg_pop==1);
  for(mode=0;mode<TG_MODES;mode++) {
    tg_mode=mode;
    for(b=0;b<3;b++) {
      tg_boundary=b;
      TGRandomize(42);
      for(j=0;j<60;j++) TGStep();
      memcpy(before,tg_cells,TG_SIZE);
      TGRandomize(42);
      for(j=0;j<60;j++) TGStep();
      assert(!memcmp(before,tg_cells,TG_SIZE));
      for(i=0;i<TG_SIZE;i++) assert(tg_cells[i]<=TGMaxState());
      assert(tg_gen==60);
    }
  }
  puts("PASS: fixtures and deterministic runs for all 11 modes / 3 boundaries");
  return 0;
}
