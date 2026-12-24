import socket   # service that lies about its version
s=socket.socket();s.setsockopt(1,2,1);s.bind(('0.0.0.0',2121));s.listen(20)
while True:
    c,_=s.accept();c.settimeout(3)
    try:
        c.sendall(b'220 (vsFTPd 2.3.4)\r\n')
        while True:
            d=c.recv(200)
            if not d or d.startswith(b'QUIT'):break
            c.sendall(b'530 Please login with USER and PASS.\r\n')
    except OSError:pass
    c.close()
