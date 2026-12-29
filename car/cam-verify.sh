#!/bin/sh
# 回读校验：34 处
#   31 处应为 b001c39090（恒 true）
#    3 处 webcamInteriorOnlyMode 应为 b000c39090（恒 false）
# 用法: 设置 CG/CV/CS 后 sh cam-verify.sh
ok=0; bad=0
chkt() {  # 期望 b001c39090
  got=$(od -An -tx1 -j "$2" -N 5 "$1" 2>/dev/null | tr -d ' \n')
  if [ "$got" = "b001c39090" ]; then ok=$((ok+1)); else bad=$((bad+1)); echo "BAD(true) $1 @ $2 -> $got"; fi
}
chkf() {  # 期望 b000c39090
  got=$(od -An -tx1 -j "$2" -N 5 "$1" 2>/dev/null | tr -d ' \n')
  if [ "$got" = "b000c39090" ]; then ok=$((ok+1)); else bad=$((bad+1)); echo "BAD(false) $1 @ $2 -> $got"; fi
}
[ -n "$CG" ] && for o in 63913808 63914208 63868768 63868896 55742960 63913936 63964320 63964368 63912960 63867408 63869424; do chkt "$CG" "$o"; done
[ -n "$CG" ] && chkf "$CG" 63914576
[ -n "$CV" ] && for o in 7612240 7612640 7567200 7567328 7612368 7662752 7662800 7611392 7565840 7567856; do chkt "$CV" "$o"; done
[ -n "$CV" ] && chkf "$CV" 7613008
[ -n "$CS" ] && for o in 12732768 12733296 12682176 12682480 12733024 12792528 12792784 12731440 12683232 12680288; do chkt "$CS" "$o"; done
[ -n "$CS" ] && chkf "$CS" 12733712
echo "OK=$ok BAD=$bad"
