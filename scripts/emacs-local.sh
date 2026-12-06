#!/usr/bin/sh

dir=$(echo "get_variable dir" | nc -U /tmp/etabli.sock -N)
if [ ! $dir ]; then
    dir="~"
fi

server=$(echo "get_variable emacs-server" | nc -U /tmp/etabli.sock -N)
if [ $server ]; then
    if [ $# -ge 1 ]; then
        emacsclient -socket-name="$server" -c $@
    else
        emacsclient -socket-name="$server" -c "$dir" 
    fi
else
    level=$(echo "current_level" | nc -U /tmp/etabli.sock -N)
    # checking if the server is already on (e.g. if the level was killed)
    server_already_on=0
    emacsclient -s $level -e 't' && server_already_on=1
    if [ "$server_already_on" -eq "1" ]; then
        notify-send "Found emacs server $level" -t 3000
    else
        notify-send "Starting emacs server $level" -t 3000
        emacs --daemon="$level"
    fi
    echo "set_variable emacs-server $level" | nc -U /tmp/etabli.sock -N
    emacsclient -socket-name=$level -c
fi
