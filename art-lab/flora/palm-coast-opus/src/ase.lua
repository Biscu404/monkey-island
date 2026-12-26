for n in string.gmatch(app.params.names,"[^,]+") do local s=app.open(n..".png"); s:saveAs(n..".aseprite"); s:close() end
