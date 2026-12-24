import datetime as dt, requests
from playwright.sync_api import sync_playwright
H="http://127.0.0.1:8000"; d=(dt.date.today()+dt.timedelta(2)).isoformat()
with sync_playwright() as p:
    br=p.chromium.launch()
    def start(vp):
        pg=br.new_page(viewport=vp); log=[]
        pg.on("pageerror",lambda e:log.append("JS: "+str(e)))
        pg.on("response",lambda r:log.append(f"HTTP {r.status} {r.request.method} {r.url.split('8000')[1]}") if r.status>=400 else None)
        pg.goto(H); pg.wait_for_selector("#origin option[value='4']",state="attached")
        pg.select_option("#origin","1"); pg.select_option("#destination","4"); pg.fill("#travelDate",d); pg.click("#searchForm [type=submit]")
        pg.wait_for_selector("[data-journey]"); pg.click("[data-journey='0']"); pg.click("[data-wagon='1']"); pg.click("#toSeats"); pg.wait_for_selector("[data-seat='5C']")
        return pg,log
    def passenger(pg,first):
        pg.click("#toPassenger"); pg.fill("#firstName",first); pg.fill("#lastName","Test"); pg.fill("#email","a@b.co"); pg.fill("#phone","05551234567"); pg.click("#passengerForm [type=submit]")
    print("== S1: mutlu yol")
    pg,log=start({"width":1280,"height":800}); pg.click("[data-seat='5C']"); passenger(pg,"<img src=x onerror=alert(1)>"); pg.click("#confirmBooking"); pg.wait_for_timeout(1500)
    print("onay:",pg.inner_text("#bookingReference"),"| XSS img enjekte:",pg.locator("img[src=x]").count(),"| hata:",log); pg.screenshot(path="/tmp/shots/s1.png")
    print("== S2: özet ekranındayken başkası bilet alıyor (fiyat değişir)")
    pg,log=start({"width":1280,"height":800}); pg.click("[data-seat='6C']"); passenger(pg,"Ayse")
    j=requests.get(f"{H}/api/trips?from_station=1&to_station=4&date={d}").json()[0]["trip_id"]
    w=requests.get(f"{H}/api/trips/{j}/seats?from_stop=1&to_stop=4").json()["wagons"]
    free=[s["seat_id"] for x in w if x["seat_class_id"]==1 for s in x["seats"] if s["status"]=="available" and s["seat_number"]!="6C"]
    for s in free[:65]: requests.post(f"{H}/api/bookings",json=dict(trip_id=j,seat_id=s,from_stop=1,to_stop=4,passenger_name="x"))
    for n in (1,2):
        pg.click("#confirmBooking"); pg.wait_for_timeout(1500)
        print(f"deneme {n}: ekran={pg.eval_on_selector('.screen.active, .confirmation-screen.active','e=>e.id')} toast='{pg.inner_text('#toast')}'")
        if n == 1:
            if pg.is_visible("[data-journey='0']"):
                pg.click("[data-journey='0']")
                pg.click("[data-wagon='1']")
                pg.click("#toSeats")
                pg.wait_for_selector("[data-seat='6C']")
                pg.click("[data-seat='6C']")
                passenger(pg, "Ayse")
            elif pg.is_visible("#toPassenger"):
                if pg.is_disabled("#toPassenger"): pg.click("[data-seat='6C']")
                passenger(pg, "Ayse")
    print("hata:",log); pg.screenshot(path="/tmp/shots/s2.png")
    print("== S3: mobil 375px")
    pg,log=start({"width":375,"height":700}); print("yatay taşma px:",pg.evaluate("document.documentElement.scrollWidth-innerWidth"),"| iptal butonu:",pg.get_by_text("Cancel booking").count()); pg.screenshot(path="/tmp/shots/s3.png")
    br.close()
