# (id, floor, name, cost, prereqs, kind, value)
M = {  # machine base payout per 2 s cycle
 'D1':4,'D2':8,'D3':12,'D4':20,'D5':32,'D6':56,'D7':88,'D8':136,'D9':208,'D10':320,'D11':480,'D12':720}
U = []
def u(i,f,n,c,p,k='decor',v=None): U.append((i,f,n,c,p,k,v))
# ---- Floor 1: Production Floor
u('T01',1,'Start Production (Tostolino Mk I)',0,[],'machine','D1')
u('T02',1,'Entrance Sign',15,['T01'])
u('T03',1,'Tostolino Mk II',30,['T01'],'machine','D2')
u('T04',1,'Lab Floor Tiles',40,['T03'])
u('T05',1,'Tostolino Chamber',70,['T03'],'chamber','toastobot')
u('T06',1,'Front Walls',100,['T02','T03'])
u('T07',1,'Angurino Mk I',150,['T03'],'machine','D3')
u('T08',1,'Potted Plants',120,['T06'])
u('T09',1,'Value Amplifier I',350,['T07'],'mult',1.25)
u('T10',1,'Angurino Chamber',300,['T07'],'chamber','melongator')
u('T11',1,'Side Walls & Windows',400,['T06'])
u('T12',1,'Angurino Mk II',650,['T07'],'machine','D4')
u('T13',1,'Lab Benches',500,['T11'])
u('T14',1,'Ceiling Lights & Pipes',900,['T12','T11'])
u('T15',1,'Squalino Mk I',2000,['T12'],'machine','D5')
u('T16',1,'Squalino Chamber',1500,['T15'],'chamber','fridgeshark')
u('T17',1,'Water Cooler & Lockers',1200,['T14'])
u('T18',1,'Squalino Mk II',5000,['T15'],'machine','D6')
u('T19',1,'Reception Desk',2500,['T17'])
u('T20',1,'Outdoor Hedges & Path Lights',3000,['T06'])
# ---- Floor 2: Specimen Wing
u('T21',2,'Staircase to Floor 2',6000,['T18'])
u('T22',2,'Floor 2 Slab',6500,['T21'])
u('T23',2,'Floor 2 Railings',4000,['T22'])
u('T24',2,'Lampadino Mk I',9000,['T22'],'machine','D7')
u('T25',2,'Specimen Hall Walls',7000,['T22'])
u('T26',2,'Drop Tube to Collector',5000,['T24'])
u('T27',2,'Lampadino Chamber',8000,['T24'],'chamber','species4')
u('T28',2,'Value Amplifier II',16000,['T24','T09'],'mult',1.5)
u('T29',2,'Lampadino Mk II',18000,['T24'],'machine','D8')
u('T30',2,'Big Windows',10000,['T25'])
u('T31',2,'Lounge Sofa & Rug',9000,['T25'])
u('T32',2,'Ventolino Mk I',30000,['T29'],'machine','D9')
u('T33',2,'Ventolino Chamber',20000,['T32'],'chamber','species5')
u('T34',2,'Snack Vending Machine',15000,['T31'])
u('T35',2,'Hall Lighting',18000,['T30'])
u('T36',2,'Ventolino Mk II',50000,['T32'],'machine','D10')
u('T37',2,'Arcade Cabinet',25000,['T34'])
u('T38',2,'Specimen Gallery Posters',22000,['T35'])
u('T39',2,'Balcony',30000,['T23','T30'])
u('T40',2,'Aquarium Wall',35000,['T38'])
# ---- Floor 3: Executive Lab
u('T41',3,'Staircase to Floor 3',60000,['T36'])
u('T42',3,'Floor 3 Slab',65000,['T41'])
u('T43',3,'Executive Walls',45000,['T42'])
u('T44',3,'Bradipiano Mk I',90000,['T42'],'machine','D11')
u('T45',3,'Glass Roof Frame',50000,['T43'])
u('T46',3,'Bradipiano Chamber',70000,['T44'],'chamber','species6')
u('T47',3,"Director's Desk",60000,['T43'])
u('T48',3,'Value Amplifier III',150000,['T44','T28'],'mult',2.0)
u('T49',3,'Bradipiano Mk II',160000,['T44'],'machine','D12')
u('T50',3,'Bookshelves & Globe',55000,['T47'])
u('T51',3,'Trophy Case',70000,['T47'])
u('T52',3,'Executive Lounge Chairs',65000,['T45'])
u('T53',3,'Rooftop Access',90000,['T49'])
u('T54',3,'Rooftop Garden',80000,['T53'])
u('T55',3,'Satellite Dish',100000,['T53'])
u('T56',3,'Observatory Telescope',120000,['T53'])
u('T57',3,'Landing Pad (decor)',140000,['T53'])
u('T58',3,'Giant Neon Lab Sign',180000,['T53','T47'])
u('T59',3,'Fountain Courtyard',110000,['T20','T54'])
u('T60',3,'Golden Brainrot Statue',250000,['T58','T46','T33','T27','T16','T10','T05'])
ids={x[0]:x for x in U}
def income(own):
    m=max([x[6] for x in U if x[0] in own and x[5]=='mult']+[1])
    return sum(M[x[6]]*m for x in U if x[0] in own and x[5]=='machine')/2
def sim(walk):
    own=set(); cash=0; t=0; log=[]
    while len(own)<len(U):
        av=[x for x in U if x[0] not in own and all(p in own for p in x[4])]
        av.sort(key=lambda x:x[3]); x=av[0]
        while cash<x[3]: t+=1; cash+=income(own)
        for _ in range(walk): t+=1; cash+=income(own)
        cash-=x[3]; own.add(x[0]); log.append((x[0],t))
    return t,log
for w in (0,8):
    t,log=sim(w); print(w, len(U), 'buttons', round(t/60,1),'min', 'final $/s', income(set(ids)))
t,log=sim(8)
import itertools
print([ (i,round(tt/60,1)) for i,tt in log if i in ('T21','T41','T60','T18','T36','T49')])
# longest gap
gaps=[(log[i][1]-log[i-1][1],log[i][0]) for i in range(1,len(log))]; print(sorted(gaps)[-5:])
for x in U:
    assert all(p in ids for p in x[4]), x
