import socket,threading,time
def serve(p):
    s=socket.socket(2,2);s.bind(('0.0.0.0',p))
    while True:
        d,a=s.recvfrom(2048);s.sendto(b'lab-udp-reply',a)
for p in (123,161): threading.Thread(target=serve,args=(p,),daemon=True).start()
while True: time.sleep(60)
