import urllib.request
url = 'http://localhost/wpframe-site/'
with urllib.request.urlopen(url, timeout=10) as r:
    print(r.status)
    print(r.headers.get('Server'))
    data = r.read(200)
    print(data[:200].decode('utf-8', errors='replace'))
