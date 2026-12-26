# bash walk/shots.sh name x y zoom [true|false] ...   one picture per 5 words, all at once
cd "$(dirname "$0")/.."; CH="/c/Program Files/Google/Chrome/Application/chrome.exe"
while [ $# -gt 0 ]; do n=$1; ( sed "s/window.M={/setTimeout(()=>M.set($2,$3,$4,$5),0);window.onerror=e=>document.title='ERR '+e;window.M={/; s/<div id=\"bar\">/<div id=\"bar\" style=\"display:none\">/" walk/index.html > check/_$n.html
 timeout 50 "$CH" --headless --disable-gpu --user-data-dir="$TEMP/ws-$n" --window-size=1280,720 --virtual-time-budget=3000 --screenshot="$(cygpath -w "$PWD/check/$n.png")" "file:///D:/Monkey%20Island/art-lab/flora/white-sands-opus/check/_$n.html" 2>&1 | grep -iE "error:|written|uncaught" ; rm check/_$n.html ) & shift 5; done; wait
