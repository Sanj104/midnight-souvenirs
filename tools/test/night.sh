#!/bin/bash
f(){ sed 's#/home/claude/tcopy#/home/claude/ncopy#' play.sh > pn_$1.sh; chmod +x pn_$1.sh; ./pn_$1.sh $1 0.4 900 60 night | grep -E "PASS|FAIL|SCRIPT|bump" | tail -3; }
export -f f; echo $@ | tr ' ' '\n' | xargs -P 2 -I{} bash -c 'f {}'
