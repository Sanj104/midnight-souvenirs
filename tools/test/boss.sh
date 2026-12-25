#!/bin/bash
one(){ for a in 1 2 3; do ./play.sh $1 $2 285 60 $3 | grep -E "try|FAIL|PASS|SCRIPT|thread" > b_$1_$3.txt; grep -q thread b_$1_$3.txt || break; done; echo "$1 $3: $(grep -c lost b_$1_$3.txt) lost, $(grep -oE 'won in [0-9]+ s' b_$1_$3.txt) $(grep -oE 'FAIL.*|SCRIPT.*' b_$1_$3.txt | head -1)"; }
export -f one; (for p in ${1:-maldives norway brazil egypt baghdad florence mexico japan london home}; do echo "$p 0.6 boss"; echo "$p 0.4 avg"; done) | xargs -P 2 -L1 bash -c 'one $0 $1 $2'
