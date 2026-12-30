/bin/sh -c 'exit 7'
echo "an external command at the top of a script returned $?"
if /bin/sh -c 'sleep 1 ; exit 7' ; then echo this shouldnt show up ; else echo a failing command takes the else branch ; fi
