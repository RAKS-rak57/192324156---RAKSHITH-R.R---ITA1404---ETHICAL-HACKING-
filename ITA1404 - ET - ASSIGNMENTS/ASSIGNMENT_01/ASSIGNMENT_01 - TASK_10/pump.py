import socket,sys,time
port=int(sys.argv[1]); window=[]
s=socket.socket();s.setsockopt(socket.SOL_SOCKET,socket.SO_REUSEADDR,1)
s.bind(('127.0.0.1',port));s.listen(4)
while True:
    c,_=s.accept();now=time.time()
    window[:] = [t for t in window if now-t<2.0]; window.append(now)
    if len(window)>3:
        try:c.sendall(b'ERR overload\r\n')
        except OSError:pass
        c.close(); sys.exit(1)   # simulated crash: fragile embedded device under load
    try:
        c.settimeout(1); c.sendall(b'PumpOS/1.0 ready\r\n'); c.recv(64)
    except OSError:pass
    c.close()
