from playwright.sync_api import sync_playwright
from pathlib import Path
import json
import shutil
from datetime import date, timedelta
future_date=(date.today()+timedelta(days=30)).isoformat()
past_date=(date.today()-timedelta(days=1)).isoformat()
base=Path(__file__).parent
src=base.parent/'src'
shots=base.parent.parent/'docs'/'screenshots'
shots.mkdir(parents=True,exist_ok=True)
results=[]
def record(test_id,desc,pre,expected,actual,status):
 results.append({'id':test_id,'description':desc,'precondition':pre,'expected':expected,'actual':actual,'status':status})
with sync_playwright() as p:
 launch_args={'headless':True,'args':['--no-sandbox']}
 chromium_path=shutil.which('chromium') or shutil.which('chromium-browser')
 if chromium_path: launch_args['executable_path']=chromium_path
 browser=p.chromium.launch(**launch_args)
 page=browser.new_page(viewport={'width':1440,'height':1000}, device_scale_factor=1)
 html=(src/'index.html').read_text(encoding='utf-8')
 html=html.replace('<link rel="stylesheet" href="styles.css">', '<style>'+ (src/'styles.css').read_text(encoding='utf-8') + '</style>')
 html=html.replace('<script src="api.js" defer></script>', '<script>'+ (src/'api.js').read_text(encoding='utf-8') + '</script>')
 html=html.replace('<script src="app.js" defer></script>', '<script>'+ (src/'app.js').read_text(encoding='utf-8') + '</script>')
 page.set_content(html, wait_until='load')
 page.wait_for_timeout(200)
 page.screenshot(path=str(shots/'01-search.png'),full_page=True)
 # Empty search
 page.locator('#searchForm button[type=submit]').click()
 msg=page.locator('#searchError').inner_text()
 record('UI-01','Empty search form','No station/date selected','Validation message; remain on search screen',msg,'PASS' if 'Please select' in msg else 'FAIL')
 # identical stations
 page.locator('#origin').select_option('1'); page.locator('#destination').select_option('1'); page.locator('#travelDate').fill(future_date); page.locator('#searchForm button[type=submit]').click()
 msg=page.locator('#searchError').inner_text()
 record('UI-02','Identical origin and destination','Both stations set to Gaziantep','Validation message; results not shown',msg,'PASS' if 'must be different' in msg else 'FAIL')
 # past date
 page.locator('#destination').select_option('4'); page.locator('#travelDate').fill(past_date); page.locator('#searchForm button[type=submit]').click()
 msg=page.locator('#searchError').inner_text()
 record('UI-15','Past travel date','Gaziantep to Adana, yesterday','Validation message; results not shown',msg,'PASS' if 'past' in msg else 'FAIL')
 page.locator('#travelDate').fill(future_date)
 # successful search
 page.locator('#destination').select_option('4'); page.locator('#searchForm button[type=submit]').click(); page.wait_for_timeout(150)
 n=page.locator('.journey-card').count()
 record('UI-03','Successful journey search','Gaziantep to Adana, valid date','Sample journeys displayed',f'{n} journey cards','PASS' if n==3 else 'FAIL')
 page.screenshot(path=str(shots/'02-results.png'),full_page=True)
 # select journey, wagon
 page.locator('[data-journey="0"]').click(); page.wait_for_timeout(100)
 page.screenshot(path=str(shots/'03-wagons.png'),full_page=True)
 page.locator('[data-wagon="1"]').click()
 wagon_ok=page.locator('[data-wagon="1"]').get_attribute('aria-pressed')=='true' and not page.locator('#toSeats').is_disabled()
 record('UI-04','Wagon selection','Journey selected; choose Economy 1','Wagon selected and continue enabled','Economy 1 selected' if wagon_ok else 'Wagon selection failed','PASS' if wagon_ok else 'FAIL')
 page.locator('#toSeats').click(); page.wait_for_timeout(100)
 # occupied and available based segment
 occupied=page.locator('[data-seat="1A"]').is_disabled()
 record('UI-05','Attempt to select occupied seat','Gaziantep–Adana includes sample reservation interval 1A [1,4)','Seat 1A disabled',f'1A disabled={occupied}','PASS' if occupied else 'FAIL')
 page.locator('[data-seat="5A"]').click()
 page.screenshot(path=str(shots/'04-seat-selection.png'),full_page=True)
 selected=page.locator('[data-seat="5A"]').get_attribute('class')
 record('UI-06','Select available seat','Seat 5A available','Seat 5A receives selected state',selected,'PASS' if 'selected' in selected else 'FAIL')
 page.locator('[data-seat="5A"]').click()
 deselected='selected' not in page.locator('[data-seat="5A"]').get_attribute('class')
 record('UI-07','Deselect selected seat','Seat 5A selected','Seat returns to available state',str(deselected),'PASS' if deselected else 'FAIL')
 page.locator('[data-seat="5A"]').click(); page.locator('#toPassenger').click(); page.wait_for_timeout(100)
 page.screenshot(path=str(shots/'05-passenger.png'),full_page=True)
 # seat must stay selected after going back
 page.locator('[data-go="seats"]').click()
 kept=page.locator('#selectedSeatLabel').inner_text()
 record('UI-16','Seat kept after going back','Seat 5A selected; return from passenger screen','Seat 5A still selected',kept,'PASS' if kept=='Seat 5A' else 'FAIL')
 page.locator('#toPassenger').click()
 # passenger validation
 page.locator('#passengerForm button[type=submit]').click(); msg=page.locator('#passengerError').inner_text()
 record('UI-08','Missing passenger information','All passenger fields empty','Validation message; remain on passenger screen',msg,'PASS' if 'complete all' in msg else 'FAIL')
 page.locator('#firstName').fill('Alex');page.locator('#lastName').fill('Morgan');page.locator('#email').fill('alex@example.com');page.locator('#phone').fill('+90 555 123 4567');page.locator('#passengerForm button[type=submit]').click();page.wait_for_timeout(100)
 page.screenshot(path=str(shots/'06-booking-summary.png'),full_page=True)
 summary=page.locator('#summaryContent').inner_text()
 summary_ok=all(x in summary for x in ['Alex Morgan','Gaziantep','Adana','Economy 1','5A'])
 record('UI-09','Booking summary accuracy','Valid passenger and selected journey/wagon/seat','Summary displays all selected values',summary[:250],'PASS' if summary_ok else 'FAIL')
 # confirmation
 page.locator('#confirmBooking').click();page.wait_for_timeout(100)
 ref=page.locator('#bookingReference').inner_text()
 page.screenshot(path=str(shots/'07-confirmation.png'),full_page=True)
 record('UI-10','Demo confirmation','Valid summary; user confirms','Local sample reference shown; no real booking',ref,'PASS' if ref.startswith('RAIL-') else 'FAIL')
 # navigation back/edit search
 page.locator('#newSearch').click(); nav_ok=not page.locator('#screen-search').is_hidden()
 record('UI-11','Navigation between screens','Confirmation displayed; start new search clicked','Return to search screen',str(nav_ok),'PASS' if nav_ok else 'FAIL')
 # segment test: A-C interval occupied; C-D non-overlap re-evaluate using station numbers 1->4, then 4->5
 page.locator('#origin').select_option('4');page.locator('#destination').select_option('5');page.locator('#searchForm button[type=submit]').click();page.locator('[data-journey="0"]').click();page.locator('[data-wagon="1"]').click();page.locator('#toSeats').click();page.wait_for_timeout(100)
 c_d_seat=page.locator('[data-seat="1A"]').is_disabled()
 record('UI-12','Segment-based availability demonstration','Search Adana–Tarsus; sample seat 1A has Gaziantep–Adana interval [1,4)','Seat 1A available because intervals meet at boundary only',f'1A disabled={c_d_seat}','PASS' if not c_d_seat else 'FAIL')
 # Business wagon capacity/layout check
 page.set_viewport_size({'width':1440,'height':1000})
 page.locator('[data-go="wagon"]').click();page.locator('[data-wagon="0"]').click();page.locator('#toSeats').click();page.wait_for_timeout(100)
 business_count=page.locator('.seat').count()
 record('UI-14','Business wagon seat count','Business 1 selected','Display 10 seats (5 rows × A-B)',f'{business_count} seats rendered','PASS' if business_count==10 else 'FAIL')
 # Responsive viewport: seat map first, then search screen
 page.set_viewport_size({'width':390,'height':844});page.wait_for_timeout(150)
 wide='document.documentElement.scrollWidth > document.documentElement.clientWidth'
 overflow=page.evaluate(wide)
 page.screenshot(path=str(shots/'08-mobile-seat-map.png'),full_page=True)
 page.locator('#restartTop').click();page.wait_for_timeout(600)
 overflow=overflow or page.evaluate(wide)
 page.screenshot(path=str(shots/'08-mobile-search.png'),full_page=True)
 record('UI-13','Responsive layout behavior','Viewport width 390px','No horizontal page overflow',f'horizontal overflow={overflow}','PASS' if not overflow else 'FAIL')
# Dönüş yönü: ⇄ butonu istasyonları değiştirir ve ters yönde sefer bulunur
 page.locator('#origin').select_option('1'); page.locator('#destination').select_option('4')
 page.locator('#swapStations').click()
 swapped=(page.locator('#origin').input_value(), page.locator('#destination').input_value())
 page.locator('#travelDate').fill(future_date); page.locator('#searchForm button[type=submit]').click(); page.wait_for_timeout(150)
 n=page.locator('.journey-card').count(); route=page.locator('#resultsRoute').inner_text()
 record('UI-17','Return direction with swap button','Gaziantep to Adana selected, swap clicked','Adana to Gaziantep search shows 3 journeys',f'{swapped}; {n} cards; {route}','PASS' if swapped==('4','1') and n==3 and route=='Adana → Gaziantep' else 'FAIL')
# ---- Sunucu modu: docs/api.md biçiminde sahte (mock) cevaplarla deneme ----
 import json as _json
 sent={}
 def mock_api(route):
  req=route.request
  cors={'access-control-allow-origin':'*','access-control-allow-headers':'*','access-control-allow-methods':'GET,POST,OPTIONS'}
  if req.method=='OPTIONS':
   return route.fulfill(status=204,headers=cors)
  path=req.url.split('/api',1)[1].split('?')[0]
  if path=='/stations':
   body=[{'station_id':i+1,'name':n} for i,n in enumerate(['Gaziantep','İslahiye','Osmaniye','Adana','Tarsus','Mersin','Tece','Alanya','Antalya','Döşemealtı','Kaş','Muğla'])]
  elif path=='/trips':
   sent['trips_query']=req.url.split('?',1)[1]
   body=[{'trip_id':12,'train_name':'Train 1','departure_time':future_date+'T08:00:00','arrival_time':None,'from_stop':1,'to_stop':4,'distance_km':220.0,'classes':[{'seat_class_id':1,'class_name':'Economy','price_tl':240.0,'available_seats':100}]}]
  elif path=='/trips/12/seats':
   sent['seats_query']=req.url.split('?',1)[1]
   wagons=[]
   for no,cls in [(1,'Business'),(2,'Economy'),(3,'Economy'),(4,'Economy')]:
    letters='AB' if no==1 else 'ABCD'; rows=5 if no==1 else 10
    seats=[{'seat_id':no*100+r*10+k,'seat_number':f'{r}{l}','status':'occupied' if (no==2 and r==1 and l=='A') else 'available'} for r in range(1,rows+1) for k,l in enumerate(letters)]
    wagons.append({'wagon_id':no,'wagon_number':no,'seat_class_id':1,'class_name':cls,'seats':seats})
   body={'trip_id':12,'from_stop':1,'to_stop':4,'wagons':wagons}
  elif path=='/bookings':
   sent['booking']=_json.loads(req.post_data)
   return route.fulfill(status=201,headers=cors,content_type='application/json',body=_json.dumps({'booking_id':101,'price_tl':240.0,'status':'booked'}))
  else:
   return route.fulfill(status=404,headers=cors,content_type='application/json',body='{}')
  route.fulfill(status=200,headers=cors,content_type='application/json',body=_json.dumps(body))
 api_page=browser.new_page(viewport={'width':1440,'height':1000})
 api_page.route('http://localhost:8000/api/**',mock_api)
 api_page.goto((src/'index.html').resolve().as_uri()+'?api'); api_page.wait_for_timeout(400)
 api_page.locator('#origin').select_option('1'); api_page.locator('#destination').select_option('4'); api_page.locator('#travelDate').fill(future_date)
 api_page.locator('#searchForm button[type=submit]').click(); api_page.wait_for_timeout(300)
 cards=api_page.locator('.journey-card').count(); card_text=api_page.locator('.journey-card').first.inner_text()
 api_page.locator('[data-journey="0"]').click(); api_page.wait_for_timeout(100)
 wagon_cards=api_page.locator('[data-wagon]').count()
 api_page.locator('[data-wagon="1"]').click(); api_page.locator('#toSeats').click(); api_page.wait_for_timeout(300)
 occupied_1a=api_page.locator('[data-seat="1A"]').is_disabled()
 api_page.locator('[data-seat="5A"]').click(); api_page.locator('#toPassenger').click()
 api_page.locator('#firstName').fill('Alex'); api_page.locator('#lastName').fill('Morgan'); api_page.locator('#email').fill('alex@example.com'); api_page.locator('#phone').fill('5551234567')
 api_page.locator('#passengerForm button[type=submit]').click(); api_page.locator('#confirmBooking').click(); api_page.wait_for_timeout(300)
 ref=api_page.locator('#bookingReference').inner_text()
 b=sent.get('booking',{})
 ok=cards==1 and wagon_cards==3 and occupied_1a and ref=='RAIL-000101' and 'Arrival time to be announced' in card_text and b=={'trip_id':12,'seat_id':250,'from_stop':1,'to_stop':4,'passenger_name':'Alex Morgan','expected_price_tl':240.0} and 'from_stop=1&to_stop=4' in sent.get('seats_query','') and sent.get('trips_query','')=='from_station=1&to_station=4&date='+future_date
 record('UI-18','Server mode matches docs/api.md (mock responses)','Mock backend returns api.md-shaped JSON; Gaziantep to Adana; Economy 1; seat 5A','Correct requests sent; 1A disabled; reference RAIL-000101; arrival shown as not yet available',f'wagons={wagon_cards}; 1A disabled={occupied_1a}; ref={ref}; booking body={b}','PASS' if ok else 'FAIL')
 api_page.close()
 browser.close()
results.sort(key=lambda item:int(item['id'].split('-')[1]))
(base/'test-results.json').write_text(json.dumps(results,indent=2),encoding='utf-8')
print(json.dumps(results,indent=2))
