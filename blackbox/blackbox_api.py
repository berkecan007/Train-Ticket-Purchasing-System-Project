import requests, datetime as dt, time, json, statistics as st, subprocess
from concurrent.futures import ThreadPoolExecutor as TP
H="http://127.0.0.1:8000"; B=H+"/api"
D=lambda n:(dt.date.today()+dt.timedelta(n)).isoformat()
def q(sql): return subprocess.run(["docker","compose","exec","-T","db","psql","-tA","-U","postgres","-d","train_db","-c",sql],capture_output=True,text=True).stdout.strip()
def clean(): q("truncate tickets, ticket_segments")
def show(n,r):
    t=r.text.replace("\n"," ")
    try: j=r.json(); t=j.get("code") or json.dumps(j,ensure_ascii=False)[:90] if isinstance(j,dict) else json.dumps(j,ensure_ascii=False)[:90]
    except Exception: t=t[:50]
    print(f"{n:34} {r.status_code} {t}")
def trips(d=2,a=1,b=4): return requests.get(f"{B}/trips?from_station={a}&to_station={b}&date={D(d)}").json()
def seats(t,a=1,b=4): return requests.get(f"{B}/trips/{t}/seats?from_stop={a}&to_stop={b}").json()["wagons"]
def book(t,s,a=1,b=4,name="Ada",**kw): return requests.post(f"{B}/bookings",json=dict(trip_id=t,seat_id=s,from_stop=a,to_stop=b,passenger_name=name,**kw))
clean()
T=trips()[0]; t=T["trip_id"]; W=seats(t); E=[s["seat_id"] for w in W if w["seat_class_id"]==1 for s in w["seats"]]; BZ=[s["seat_id"] for w in W if w["seat_class_id"]==2 for s in w["seats"]]
print("== GİRDİ FUZZ")
for n,u in [("sql injection station","trips?from_station=1%20OR%201=1&to_station=4&date="+D(2)),("aynı istasyon",f"trips?from_station=1&to_station=1&date={D(2)}"),("istasyon 99",f"trips?from_station=1&to_station=99&date={D(2)}"),("tarih 2026-13-01","trips?from_station=1&to_station=4&date=2026-13-01"),("tarih 9999-12-31","trips?from_station=1&to_station=4&date=9999-12-31"),("trip id 10^30",f"trips/{10**30}/seats?from_stop=1&to_stop=4"),("durak 1..99",f"trips/{t}/seats?from_stop=1&to_stop=99"),("olmayan rota /api/x","x"),("quote id 10^30",f"quote?tripId={10**30}&seatClass=1&from=1&to=4")]:
    show(n,requests.get(f"{B}/{u}"))
show("path traversal",requests.get(H+"/..%2F..%2Fbackend%2Fapp%2Fapi.py"))
for n,kw in [("isim 101 karakter",dict(name="A"*101)),("isim NUL byte",dict(name="a\x00b")),("isim dict",dict(name={"x":1})),("expected 'abc'",dict(expected_price_tl="abc")),("expected Infinity",dict(expected_price_tl="inf")),("yanlış expected",dict(expected_price_tl=1)),("from_stop 1.9 (float)",dict(a=1.9)),("from>to",dict(a=5,b=2))]:
    r=book(t,E[-1],**kw); show(n,r)
    if r.ok: print("     kayıt:",r.json()["passenger_name"],r.json()["from_stop"]); clean()
show("seat_id Infinity",requests.post(B+"/bookings",data='{"trip_id":%d,"seat_id":Infinity,"from_stop":1,"to_stop":4,"passenger_name":"a"}'%t,headers={"Content-Type":"application/json"}))
show("body = liste",requests.post(B+"/bookings",json=[1]))
show("başka trenin koltuğu",book(t,1 if 1 not in BZ else 2))
show("GET / yerine PUT booking",requests.put(B+"/bookings/1"))
print("== YETKİ"); clean()
r=book(t,E[0]).json(); i,tok=r["booking_id"],r["booking_token"]
show("GET tokensız",requests.get(f"{B}/bookings/{i}")); show("DELETE yanlış token",requests.delete(f"{B}/bookings/{i}",headers={"X-Booking-Token":"x"}))
show("GET token ?token= ile",requests.get(f"{B}/bookings/{i}?token={tok}")); show("GET token unicode",requests.get(f"{B}/bookings/{i}?token=%C5%9F"))
with TP(20) as x: c=list(x.map(lambda _:requests.delete(f"{B}/bookings/{i}",headers={"X-Booking-Token":tok}).status_code,range(20)))
print("20 paralel DELETE:",{k:c.count(k) for k in set(c)})
print("== EŞZAMANLILIK"); clean()
with TP(50) as x: c=list(x.map(lambda _:book(t,E[0]).status_code,range(200)))
print("aynı koltuk, 200 istek:",{k:c.count(k) for k in set(c)})
clean()
with TP(50) as x: R=list(x.map(lambda s:book(t,s),E))
ok=[r.json()["price_tl"] for r in R if r.ok]; print("120 ekonomi paralel:",len(ok),"başarılı; fiyat->adet:",{p:ok.count(p) for p in sorted(set(ok))})
print("çakışan segment satırı:",q("select count(*) from (select 1 from ticket_segments group by trip_id,seat_id,segment_no having count(*)>1) x"))
print("== FİYAT TUTARLILIĞI"); clean()
p=lambda:trips()[0]["classes"][0]["price_tl"]
def quote(): return requests.get(f"{B}/quote?tripId={t}&seatClass=1&from=1&to=4").json()["price"]
a=p(); book(t,E[0]); b=p(); print(f"bilet öncesi {a} TL, 1 bilet sonrası {b} TL (+%{(b/a-1)*100:.0f}); /api/quote aynı anda: {quote()} TL")
show("compat POST (expected=trips)",requests.post(B+"/bookings",json=dict(tripId=t,wagon=2,seat="9D",**{"from":1,"to":4},passengerName="z",expectedPrice=b)))
x=book(t,E[5],expected_price_tl=b); book(t,E[6]); print("trips fiyatıyla alım:",x.status_code)
print("== İŞ KURALI")
for d in (1,2):
    for tr in trips(d,4,9): print(f"Adana→Antalya, aranan {D(d)}: kalkış {tr['departure_time']} {tr['train_name']}")
print("== İSTİSMAR"); clean()
t0=time.time()
with TP(20) as x: c=list(x.map(lambda s:book(t,s,1,12,"bot").status_code,E+BZ))
print(f"tek istemci {c.count(201)}/130 koltuğu {time.time()-t0:.1f} sn'de tuttu (limit/ödeme yok)")
print("== PERFORMANS (ms)")
def bench(u,n,c):
    def f(_):
        s=time.perf_counter(); r=requests.get(u); return (time.perf_counter()-s)*1000,r.status_code
    s=time.time()
    with TP(c) as x: R=list(x.map(f,range(n)))
    l=sorted(a for a,_ in R); print(f"{u.split('/api/')[1][:30]:30} c={c:<3} p50={l[n//2]:.0f} p95={l[int(n*.95)]:.0f} rps={n/(time.time()-s):.0f} hata={sum(k!=200 for _,k in R)}")
for c in (1,20,100):
    n=max(100,c*3)
    bench(f"{B}/stations",n,c); bench(f"{B}/trips?from_station=1&to_station=4&date={D(2)}",n,c); bench(f"{B}/trips/{t}/seats?from_stop=1&to_stop=4",n,c)
clean()
