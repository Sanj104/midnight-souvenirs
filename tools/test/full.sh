#!/bin/bash
f(){ for a in 1 2 3; do ./play.sh $1 0.45 1500 90 > full_$1.txt; grep -q "Caller thread" full_$1.txt || break; done; }
export -f f; echo ${1:-maldives norway brazil egypt baghdad florence mexico japan london home} | tr ' ' '\n' | xargs -P 2 -I{} bash -c 'f {}'; echo ALLDONE > full_done.txt
