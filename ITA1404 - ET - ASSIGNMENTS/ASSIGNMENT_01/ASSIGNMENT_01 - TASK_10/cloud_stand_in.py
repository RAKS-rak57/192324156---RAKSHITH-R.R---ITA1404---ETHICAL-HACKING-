import http.server,socketserver,json
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self,*a):pass
    def do_GET(self):
        if self.path=='/' or self.path=='/index.html':
            b=b'<h1>SentryCare Cloud Patient Portal (lab)</h1>'
        elif self.path=='/bucket/' or self.path=='/bucket':
            b=b'<ListBucketResult><Key>patients_export_2026.csv</Key><Key>db_backup_2026-12-01.sql.gz</Key><Key>staff_roster.xlsx</Key></ListBucketResult>'
        elif self.path.startswith('/bucket/'):
            b=b'id,name\n101,Dummy Patient A\n102,Dummy Patient B\n'
        elif self.path=='/latest/meta-data/iam/security-credentials/':
            b=b'sentrycare-app-role'
        elif self.path=='/latest/meta-data/iam/security-credentials/sentrycare-app-role':
            b=json.dumps({"AccessKeyId":"DUMMY-LAB-KEY","SecretAccessKey":"dummy-lab-secret","Token":"dummy"}).encode()
        else:
            self.send_response(404);self.end_headers();return
        self.send_response(200);self.send_header('Content-type','text/plain');self.end_headers();self.wfile.write(b)
socketserver.TCPServer(('127.0.0.1',9000),H).serve_forever()
