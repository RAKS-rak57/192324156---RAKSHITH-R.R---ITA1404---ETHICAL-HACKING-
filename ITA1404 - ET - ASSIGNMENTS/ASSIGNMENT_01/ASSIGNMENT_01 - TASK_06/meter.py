import subprocess,sys,time,resource
s=time.time();rc=subprocess.call(sys.argv[2:],stdin=subprocess.DEVNULL,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
u=resource.getrusage(resource.RUSAGE_CHILDREN)
open(sys.argv[1],'w').write(f'seconds={time.time()-s:.1f} cpu_seconds={u.ru_utime+u.ru_stime:.1f} peak_ram_mb={u.ru_maxrss/1024:.0f} exit={rc}\n')
