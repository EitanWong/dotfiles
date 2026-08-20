#!/bin/bash
# tmux battery display: icon + percentage
pmset -g batt 2>/dev/null | awk -F';' '
NR==2{
  gsub(/.*\t/,""); s=$0; gsub(/;.*/,"",s)
  i=index($0,"charging")
  icon=(i>0 && substr($0,i-3,3)!="dis") ? "⚡" : "🔋"
  print icon " " s
}' || echo "🔋 ?%"
