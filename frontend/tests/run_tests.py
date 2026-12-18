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
 browser.close()
results.sort(key=lambda item:int(item['id'].split('-')[1]))
(base/'test-results.json').write_text(json.dumps(results,indent=2),encoding='utf-8')
print(json.dumps(results,indent=2))
