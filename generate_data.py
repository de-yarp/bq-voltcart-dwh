"""
VoltCart seed data generator.
200k orders (~900k line items) — sufficient for partitioning/clustering demos.
"""

import csv, random, os
from datetime import datetime, timezone

random.seed(42)
OUTPUT_DIR = "data"
os.makedirs(OUTPUT_DIR, exist_ok=True)

NUM_CUSTOMERS = 28_000
NUM_ORDERS = 200_000
# 14 months: Jan 2025 - Mar 2026
TS_START = datetime(2025, 1, 1, tzinfo=timezone.utc).timestamp()
TS_END = datetime(2026, 3, 1, tzinfo=timezone.utc).timestamp()
TS_RANGE = TS_END - TS_START

def fmt(ts):
    return datetime.fromtimestamp(ts, tz=timezone.utc).strftime("%Y-%m-%d %H:%M:%S+00")

CATEGORIES = [
    "Laptops","Smartphones","Tablets","Headphones","Monitors",
    "Keyboards","Mice","Cables & Adapters","Storage Drives",
    "Cameras","Speakers","Smartwatches","Chargers & Power Banks",
    "Networking","Gaming Accessories","Printers","Computer Components"
]

PRODUCTS_RAW = [
    (1,"ProBook 14 i5",649.99),(1,"ProBook 14 i7",899.99),(1,"ProBook 16 i7",1049.99),
    (1,"AirSlim 13",549.99),(1,"AirSlim 15",699.99),(1,"WorkStation X1",1399.99),
    (1,"BudgetNote 14",349.99),(1,"BudgetNote 15",399.99),(1,"GamerPro 15",1199.99),
    (1,"GamerPro 17",1499.99),(1,"UltraBook Pro",999.99),(1,"ChromeLight 14",279.99),
    (2,"Galaxy V20",799.99),(2,"Galaxy V20 Lite",499.99),(2,"Galaxy V10",349.99),
    (2,"PixelOne 8",699.99),(2,"PixelOne 8a",449.99),(2,"NovaPhone Pro",599.99),
    (2,"NovaPhone SE",349.99),(2,"BudgetCall X1",149.99),(2,"BudgetCall X2",199.99),
    (2,"FlagShip Ultra",1099.99),(2,"FlagShip Ultra Mini",899.99),
    (3,"TabPro 10",449.99),(3,"TabPro 12",649.99),(3,"TabLite 8",229.99),
    (3,"TabLite 10",299.99),(3,"DrawPad Pro",549.99),(3,"KidsTab 7",129.99),
    (3,"eReader Plus",179.99),(3,"eReader Basic",99.99),
    (4,"SoundMax Pro ANC",299.99),(4,"SoundMax Lite",149.99),(4,"BassBoost 500",79.99),
    (4,"BassBoost 300",49.99),(4,"StudioCans HD",199.99),(4,"SportBuds Pro",129.99),
    (4,"SportBuds Lite",69.99),(4,"BudgetBuds",24.99),(4,"BudgetBuds Plus",34.99),
    (4,"KidSafe Headphones",29.99),(4,"GamerSound 7.1",89.99),(4,"GamerSound Pro",159.99),
    (5,"UltraWide 34 QHD",549.99),(5,"UltraWide 34 4K",799.99),(5,"Office 24 FHD",179.99),
    (5,"Office 27 QHD",299.99),(5,"GamerView 27 165Hz",399.99),(5,"GamerView 32 4K",649.99),
    (5,"Portable 15.6",249.99),(5,"ProDesign 27 4K",699.99),
    (6,"MechType Pro RGB",129.99),(6,"MechType TKL",89.99),(6,"MechType Mini",69.99),
    (6,"SlimKey Wireless",59.99),(6,"SlimKey BT",49.99),(6,"BudgetBoard USB",19.99),
    (6,"ErgoSplit Pro",159.99),(6,"GamerKeys 100%",109.99),
    (7,"PrecisionGlide Pro",79.99),(7,"PrecisionGlide Lite",39.99),(7,"ErgoMouse Vertical",59.99),
    (7,"GamerMouse 16K",69.99),(7,"GamerMouse Pro",99.99),(7,"BasicClick USB",9.99),
    (7,"BasicClick Wireless",19.99),(7,"TrackBall Pro",49.99),
    (8,"USB-C Cable 1m",9.99),(8,"USB-C Cable 2m",12.99),(8,"USB-C to HDMI Adapter",24.99),
    (8,"USB-C Hub 7-in-1",39.99),(8,"Lightning Cable 1m",14.99),(8,"HDMI Cable 2m",11.99),
    (8,"HDMI Cable 5m",19.99),(8,"DisplayPort Cable 2m",14.99),(8,"Ethernet Cat6 3m",8.99),
    (8,"USB-A to USB-C Adapter",6.99),(8,"Multi-Charger Cable 3in1",16.99),
    (9,"SSD 500GB SATA",49.99),(9,"SSD 1TB SATA",79.99),(9,"SSD 1TB NVMe",99.99),
    (9,"SSD 2TB NVMe",169.99),(9,"HDD 2TB External",69.99),(9,"HDD 4TB External",99.99),
    (9,"USB Flash 64GB",9.99),(9,"USB Flash 128GB",16.99),(9,"USB Flash 256GB",29.99),
    (9,"MicroSD 128GB",14.99),(9,"MicroSD 256GB",24.99),(9,"MicroSD 512GB",44.99),
    (10,"ActionCam 4K",199.99),(10,"ActionCam 4K Pro",349.99),(10,"WebCam HD 1080p",49.99),
    (10,"WebCam 4K",129.99),(10,"SecurityCam Indoor",39.99),(10,"SecurityCam Outdoor",79.99),
    (10,"DashCam Dual",89.99),(10,"InstaCam Mini",119.99),
    (11,"SoundBar 2.1",149.99),(11,"SoundBar 5.1",299.99),(11,"PortaBoom Mini",39.99),
    (11,"PortaBoom XL",89.99),(11,"SmartSpeaker Hub",99.99),(11,"SmartSpeaker Mini",49.99),
    (11,"BookShelf 2.0",129.99),(11,"PartyBlast 200",179.99),
    (12,"FitTrack Pro",249.99),(12,"FitTrack Lite",129.99),(12,"FitTrack SE",79.99),
    (12,"SmartRing V1",199.99),(12,"KidWatch GPS",69.99),(12,"ClassicSmart Hybrid",179.99),
    (12,"RunnerWatch Ultra",299.99),
    (13,"FastCharge 65W USB-C",34.99),(13,"FastCharge 100W USB-C",49.99),
    (13,"PowerBank 10000mAh",24.99),(13,"PowerBank 20000mAh",39.99),
    (13,"PowerBank 20000mAh Solar",54.99),(13,"Wireless Charger Pad",19.99),
    (13,"Wireless Charger Stand",29.99),(13,"Car Charger Dual USB",14.99),
    (13,"Multi-Port Charger 4x",44.99),
    (14,"WiFi Router AX3000",89.99),(14,"WiFi Router AX5400",149.99),
    (14,"Mesh WiFi 3-pack",249.99),(14,"WiFi Extender",34.99),
    (14,"USB WiFi Adapter",19.99),(14,"Ethernet Switch 5-port",24.99),
    (14,"Ethernet Switch 8-port",39.99),(14,"Travel Router Mini",44.99),
    (15,"GamePad Pro Wireless",59.99),(15,"GamePad Pro Wired",39.99),
    (15,"Racing Wheel GT",249.99),(15,"VR Headset Entry",299.99),
    (15,"Headset Stand RGB",29.99),(15,"Mouse Pad XXL",19.99),
    (15,"Mouse Pad RGB",29.99),(15,"Stream Deck Mini",79.99),(15,"Stream Deck XL",199.99),
    (15,"Capture Card HD",119.99),
    (16,"InkJet Color A4",89.99),(16,"InkJet Photo A4",149.99),
    (16,"LaserPrint Mono",179.99),(16,"LaserPrint Color",299.99),
    (16,"Portable Photo Printer",99.99),(16,"Label Printer",49.99),
    (17,"RAM 16GB DDR5",59.99),(17,"RAM 32GB DDR5",109.99),
    (17,"CPU Cooler Air",39.99),(17,"CPU Cooler AIO 240",99.99),
    (17,"Case Mid Tower",79.99),(17,"Case Mini ITX",69.99),
    (17,"PSU 650W 80+ Gold",89.99),(17,"PSU 850W 80+ Gold",119.99),
    (17,"Thermal Paste 4g",7.99),(17,"Case Fan 3-pack RGB",29.99),
]

FNAMES = ["James","Emma","Lukas","Marie","Jakub","Anna","Matteo","Sofia","Lars","Hanna",
    "Pierre","Camille","Miguel","Lucia","Andrei","Elena","Tomas","Marta","Erik","Julia",
    "Oscar","Elise","Adam","Nora","David","Clara","Simon","Lea","Max","Sarah",
    "Leo","Nina","Oliver","Ava","Finn","Zoe","Noah","Lena","Liam","Mia",
    "Jan","Petra","Ivan","Katarina","Marek","Tereza","Pavel","Monika",
    "Robert","Linda","Daniel","Martina","Thomas","Andrea","Marco","Chiara",
    "Hans","Ingrid","Stefan","Birgit","Sven","Astrid","Klaus","Helga"]
LNAMES = ["Muller","Schmidt","Schneider","Fischer","Weber","Meyer","Wagner",
    "Dupont","Martin","Bernard","Dubois","Laurent","Moreau","Leroy",
    "DeJong","VanDijk","Jansen","VanDenBerg","Bakker","Visser",
    "Nowak","Kowalski","Wisniewski","Wojcik","Kaminski","Zielinski",
    "Novak","Dvorak","Cerny","Horak","Kucera","Vesely",
    "Rossi","Russo","Ferrari","Esposito","Bianchi","Romano",
    "Garcia","Fernandez","Lopez","Martinez","Sanchez","Gonzalez",
    "Andersson","Johansson","Karlsson","Nilsson","Eriksson","Larsson",
    "Hansen","Johansen","Olsen","Pedersen","Jensen","Nielsen",
    "Kovacs","Szabo","Toth","Nagy","Horvath","Varga",
    "Popescu","Ionescu","Popa","Stan","Dumitru",
    "Smith","Johnson","Williams","Brown","Jones","Davis",
    "OBrien","Murphy","Walsh","Kelly","Ryan","Sullivan"]
CNTRY = ["DE","FR","NL","PL","CZ","AT","SK","IT","ES","SE",
    "NO","DK","FI","BE","PT","IE","RO","HU","BG","HR","GB","CH","US","CA"]
CNTRY_W = [18,14,8,10,5,4,3,7,6,3,2,2,2,3,2,2,3,2,1,1,5,2,3,1]

print("=== VoltCart Seed Data Generator ===\n")

# --- Customers ---
print(f"customers ({NUM_CUSTOMERS})...", end=" ", flush=True)
reg_start = TS_START - 30*86400
reg_range = (TS_END - 30*86400) - reg_start
with open(f"{OUTPUT_DIR}/customers.csv","w",newline="") as f:
    w = csv.writer(f); w.writerow(["customer_id","email","first_name","last_name","country","registered_at"])
    for i in range(1, NUM_CUSTOMERS+1):
        fn = random.choice(FNAMES); ln = random.choice(LNAMES)
        w.writerow([i, f"{fn.lower()}.{ln.lower()}{i}@example.com",
                     fn if random.random()>0.03 else "", ln if random.random()>0.03 else "",
                     random.choices(CNTRY,weights=CNTRY_W,k=1)[0],
                     fmt(reg_start + random.random()*reg_range)])
print("done.")

# --- Categories ---
print(f"categories ({len(CATEGORIES)})...", end=" ", flush=True)
with open(f"{OUTPUT_DIR}/categories.csv","w",newline="") as f:
    w = csv.writer(f); w.writerow(["category_id","category_name"])
    for i,n in enumerate(CATEGORIES,1): w.writerow([i,n])
print("done.")

# --- Products ---
num_prod = len(PRODUCTS_RAW)
print(f"products ({num_prod})...", end=" ", flush=True)
prod_ids = list(range(1, num_prod+1))
prod_prices = {}
with open(f"{OUTPUT_DIR}/products.csv","w",newline="") as f:
    w = csv.writer(f); w.writerow(["product_id","product_name","category_id","unit_price","is_active"])
    for pid,(cid,pn,bp) in enumerate(PRODUCTS_RAW,1):
        p = round(bp*random.uniform(0.95,1.05),2); prod_prices[pid]=p
        w.writerow([pid, pn, cid if random.random()>0.01 else "",
                     f"{p:.2f}", "true" if random.random()>0.05 else "false"])
print("done.")

# --- Orders + Items ---
print(f"orders ({NUM_ORDERS}) + items...", end=" ", flush=True)
cust_ids = list(range(1, NUM_CUSTOMERS+1))
cust_w = [random.paretovariate(1.5) for _ in cust_ids]
ST = ["completed","pending","cancelled","refunded"]; ST_W = [78,8,10,4]
QV = [1,2,3,4,5]; QW = [55,25,12,5,3]

order_meta = []
of = open(f"{OUTPUT_DIR}/orders.csv","w",newline="")
itf = open(f"{OUTPUT_DIR}/order_items.csv","w",newline="")
ow = csv.writer(of); iw = csv.writer(itf)
ow.writerow(["order_id","customer_id","ordered_at","status"])
iw.writerow(["order_id","product_id","quantity","unit_price"])
ti = 0
for oid in range(1, NUM_ORDERS+1):
    ots = TS_START + random.random()*TS_RANGE
    st = random.choices(ST,weights=ST_W,k=1)[0]
    ow.writerow([oid, random.choices(cust_ids,weights=cust_w,k=1)[0], fmt(ots), st])
    order_meta.append((oid, ots, st))
    for pid in random.sample(prod_ids, random.randint(1,8)):
        iw.writerow([oid, pid, random.choices(QV,weights=QW,k=1)[0],
                      f"{round(prod_prices[pid]*random.uniform(0.90,1.05),2):.2f}"])
        ti += 1
    if oid % 50_000 == 0: print(f"{oid}k..", end=" ", flush=True)
of.close(); itf.close()
print(f"done. {ti} items.")

# --- Payments ---
print("payments...", end=" ", flush=True)
PM = ["credit_card","debit_card","paypal","bank_transfer"]; PM_W = [45,25,22,8]
pf = open(f"{OUTPUT_DIR}/payments.csv","w",newline="")
pw = csv.writer(pf)
pw.writerow(["payment_id","order_id","payment_method","amount","payment_status","paid_at"])
pid = 1
for oid, ots, st in order_meta:
    m = random.choices(PM,weights=PM_W,k=1)[0]
    a = f"{round(random.uniform(15.0,2500.0),2):.2f}"
    if st=="completed":
        if random.random()<0.12:
            pw.writerow([pid,oid,m,a,"failed",fmt(ots+random.randint(60,1800))]); pid+=1
        pw.writerow([pid,oid,m,a,"success",fmt(ots+random.randint(60,3600))]); pid+=1
    elif st=="pending":
        if random.random()<0.60:
            pw.writerow([pid,oid,m,a,"pending",""]); pid+=1
    elif st=="cancelled":
        if random.random()<0.30:
            pw.writerow([pid,oid,m,a,"failed",fmt(ots+random.randint(60,1800))]); pid+=1
    elif st=="refunded":
        pw.writerow([pid,oid,m,a,"success",fmt(ots+random.randint(60,3600))]); pid+=1
pf.close()
print(f"done. {pid-1} records.")

print("\n=== File sizes ===")
for fn in ["customers.csv","categories.csv","products.csv","orders.csv","order_items.csv","payments.csv"]:
    print(f"  {fn}: {os.path.getsize(f'{OUTPUT_DIR}/{fn}')/1024/1024:.1f} MB")
print("\nAll done.")
