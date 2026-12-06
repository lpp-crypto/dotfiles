#!/usr/bin/sh

server=$(echo "get_variable emacs-server" | nc -U /tmp/etabli.sock -N)
dir=$(echo "get_variable dir" | nc -U /tmp/etabli.sock -N)
if [ ! $dir ]; then
    dir="~"
fi
file=$dir/meup.org

if [ $server ]; then 
    emacsclient -socket-name="$server" -c  -F '((title . "capture"))' "$file"
else
    notify-send "you need to start an emacs server!" -t 2000
fi
