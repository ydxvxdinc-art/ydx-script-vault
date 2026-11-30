-- yDxHook | Find The Country (Fast Country Highlighter & Auto Pin)
-- PlaceId: 100321734959591 | GameId: 10770370806

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local MapProjection = require(Shared:WaitForChild("MapProjection"))
local MapView = require(Shared:WaitForChild("MapView"))
local Remotes = require(Shared:WaitForChild("Remotes"))

if getgenv and getgenv()._YDX_COUNTRY_CLEANUP then
    pcall(getgenv()._YDX_COUNTRY_CLEANUP)
end

local COUNTRIES = {
    {id="AFG",iso="AF",name="Afghanistan",cont="Asia",lon=66.4966,lat=34.1643,cLon=69.1813,cLat=34.5186,cap="Kabul",b={"IRN","PAK","TKM","UZB","TJK","CHN"}},
    {id="AGO",iso="AO",name="Angola",cont="Africa",lon=17.9842,lat=-12.1828,cLon=13.2325,cLat=-8.8363,cap="Luanda",b={"COG","COD","ZMB","NAM"}},
    {id="ALB",iso="AL",name="Albania",cont="Europe",lon=20.1138,lat=40.6549,cLon=19.8189,cLat=41.3275,cap="Tirana",b={"MNE","GRC","MKD"}},
    {id="AND",iso="AD",name="Andorra",cont="Europe",lon=1.5394,lat=42.5476,cLon=1.5165,cLat=42.5,cap="Andorra la Vella",b={"FRA","ESP"}},
    {id="ARE",iso="AE",name="United Arab Emirates",cont="Asia",lon=54.5473,lat=23.4663,cLon=54.3666,cLat=24.4667,cap="Abu Dhabi",b={"OMN","SAU"}},
    {id="ARG",iso="AR",name="Argentina",cont="South America",lon=-64.1733,lat=-33.5012,cLon=-58.3995,cLat=-34.6006,cap="Buenos Aires",b={"BOL","BRA","CHL","PRY","URY"}},
    {id="ARM",iso="AM",name="Armenia",cont="Asia",lon=44.8006,lat=40.4591,cLon=44.5116,cLat=40.1831,cap="Yerevan",b={"AZE","GEO","IRN","TUR"}},
    {id="ATG",iso="AG",name="Antigua and Barbuda",cont="North America",lon=-61.7906,lat=17.3522,cLon=-61.85,cLat=17.118,cap="Saint John\'s",b={}},
    {id="AUS",iso="AU",name="Australia",cont="Oceania",lon=134.0497,lat=-24.1295,cLon=149.129,cLat=-35.283,cap="Canberra",b={}},
    {id="AUT",iso="AT",name="Austria",cont="Europe",lon=14.1305,lat=47.5189,cLon=16.3647,cLat=48.202,cap="Vienna",b={"CZE","DEU","HUN","ITA","LIE","SVK","SVN","CHE"}},
    {id="AZE",iso="AZ",name="Azerbaijan",cont="Asia",lon=47.211,lat=40.4024,cLon=49.8603,cLat=40.3972,cap="Baku",b={"ARM","GEO","IRN","RUS","TUR"}},
    {id="BDI",iso="BI",name="Burundi",cont="Africa",lon=29.9171,lat=-3.3328,cLon=29.36,cLat=-3.3761,cap="Gitega",b={"COD","RWA","TZA"}},
    {id="BEL",iso="BE",name="Belgium",cont="Europe",lon=4.8004,lat=50.7854,cLon=4.3314,cLat=50.8353,cap="Brussels",b={"FRA","DEU","LUX","NLD"}},
    {id="BEN",iso="BJ",name="Benin",cont="Africa",lon=2.352,lat=10.3248,cLon=2.6166,cLat=6.4833,cap="Porto-Novo",b={"BFA","NER","NGA","TGO"}},
    {id="BFA",iso="BF",name="Burkina Faso",cont="Africa",lon=-1.3639,lat=12.673,cLon=-1.5267,cLat=12.3723,cap="Ouagadougou",b={"BEN","CIV","GHA","MLI","NER","TGO"}},
    {id="BGD",iso="BD",name="Bangladesh",cont="Asia",lon=89.685,lat=24.215,cLon=90.4066,cLat=23.725,cap="Dhaka",b={"MMR","IND"}},
    {id="BGR",iso="BG",name="Bulgaria",cont="Europe",lon=25.1571,lat=42.5088,cLon=23.3147,cLat=42.6853,cap="Sofia",b={"GRC","MKD","ROU","SRB","TUR"}},
    {id="BHR",iso="BH",name="Bahrain",cont="Asia",lon=50.5548,lat=26.056,cLon=50.5831,cLat=26.2361,cap="Manama",b={}},
    {id="BHS",iso="BS",name="Bahamas",cont="North America",lon=-77.1467,lat=26.4018,cLon=-77.35,cLat=25.0834,cap="Nassau",b={}},
    {id="BIH",iso="BA",name="Bosnia",cont="Europe",lon=18.0684,lat=44.0911,cLon=18.383,cLat=43.85,cap="Sarajevo",b={"HRV","MNE","SRB"}},
    {id="BLR",iso="BY",name="Belarus",cont="Europe",lon=28.4177,lat=53.8219,cLon=27.5647,cLat=53.9019,cap="Minsk",b={"LVA","LTU","POL","RUS","UKR"}},
    {id="BLZ",iso="BZ",name="Belize",cont="North America",lon=-88.713,lat=17.2021,cLon=-88.7671,cLat=17.252,cap="Belmopan",b={"GTM","MEX"}},
    {id="BOL",iso="BO",name="Bolivia",cont="South America",lon=-64.5934,lat=-16.666,cLon=-65.2595,cLat=-19.041,cap="Sucre",b={"ARG","BRA","CHL","PRY","PER"}},
    {id="BRA",iso="BR",name="Brazil",cont="South America",lon=-49.5594,lat=-12.0987,cLon=-47.918,cLat=-15.7814,cap="Brasilia",b={"ARG","BOL","COL","GUY","PRY","PER","SUR","URY","VEN"}},
    {id="BRB",iso="BB",name="Barbados",cont="North America",lon=-59.569,lat=13.1637,cLon=-59.6165,cLat=13.102,cap="Bridgetown",b={}},
    {id="BRN",iso="BN",name="Brunei",cont="Asia",lon=114.5519,lat=4.4483,cLon=114.9333,cLat=4.8833,cap="Bandar Seri Begawan",b={"MYS"}},
    {id="BTN",iso="BT",name="Bhutan",cont="Asia",lon=90.0403,lat=27.5367,cLon=89.639,cLat=27.473,cap="Thimphu",b={"CHN","IND"}},
    {id="BWA",iso="BW",name="Botswana",cont="Africa",lon=24.1792,lat=-22.1026,cLon=25.9119,cLat=-24.6463,cap="Gaborone",b={"NAM","ZAF","ZMB","ZWE"}},
    {id="CAF",iso="CF",name="Central African Republic",cont="Africa",lon=20.9069,lat=6.9897,cLon=18.5583,cLat=4.3666,cap="Bangui",b={"CMR","TCD","COD","COG","SDN"}},
    {id="CAN",iso="CA",name="Canada",cont="North America",lon=-101.9107,lat=60.3243,cLon=-75.702,cLat=45.4186,cap="Ottawa",b={"USA"}},
    {id="CHE",iso="CH",name="Switzerland",cont="Europe",lon=7.464,lat=46.7191,cLon=7.467,cLat=46.9167,cap="Bern",b={"AUT","FRA","ITA","LIE","DEU"}},
    {id="CHL",iso="CL",name="Chile",cont="South America",lon=-72.3189,lat=-38.1518,cLon=-71.623,cLat=-33.0458,cap="Santiago",b={"ARG","BOL","PER"}},
    {id="CHN",iso="CN",name="China",cont="Asia",lon=106.3373,lat=32.4982,cLon=87.5731,cLat=43.807,cap="Beijing",b={"AFG","BTN","MMR","IND","KAZ","NPL","PRK","KGZ","LAO","MNG","PAK","RUS","TJK","VNM"}},
    {id="CIV",iso="CI",name="Ivory Coast",cont="Africa",lon=-5.5686,lat=7.4914,cLon=-5.2755,cLat=6.8184,cap="Yamoussoukro",b={"BFA","GHA","GIN","LBR","MLI"}},
    {id="CMR",iso="CM",name="Cameroon",cont="Africa",lon=12.4735,lat=4.585,cLon=11.5147,cLat=3.8686,cap="Yaounde",b={"CAF","TCD","COG","GNQ","GAB","NGA"}},
    {id="COD",iso="CD",name="DR Congo",cont="Africa",lon=23.4588,lat=-1.8582,cLon=15.313,cLat=-4.3278,cap="Kinshasa",b={"AGO","BDI","CAF","COG","RWA","TZA","UGA","ZMB"}},
    {id="COG",iso="CG",name="Congo",cont="Africa",lon=15.9005,lat=0.1423,cLon=15.2827,cLat=-4.2572,cap="Brazzaville",b={"AGO","CMR","CAF","COD","GAB"}},
    {id="COL",iso="CO",name="Colombia",cont="South America",lon=-73.1743,lat=3.3731,cLon=-74.0853,cLat=4.5984,cap="Bogota",b={"BRA","ECU","PAN","PER","VEN"}},
    {id="COM",iso="KM",name="Comoros",cont="Africa",lon=43.3181,lat=-11.7277,cLon=43.2402,cLat=-11.7042,cap="Moroni",b={}},
    {id="CPV",iso="CV",name="Cape Verde",cont="Africa",lon=-23.6394,lat=15.0748,cLon=-23.5167,cLat=14.9167,cap="Praia",b={}},
    {id="CRI",iso="CR",name="Costa Rica",cont="North America",lon=-84.0779,lat=10.0651,cLon=-84.086,cLat=9.937,cap="San Jose",b={"NIC","PAN"}},
    {id="CUB",iso="CU",name="Cuba",cont="North America",lon=-77.9759,lat=21.334,cLon=-82.3661,cLat=23.1339,cap="Havana",b={}},
    {id="CYP",iso="CY",name="Cyprus",cont="Asia",lon=33.0842,lat=34.9133,cLon=33.3666,cLat=35.1667,cap="Nicosia",b={}},
    {id="CZE",iso="CZ",name="Czechia",cont="Europe",lon=15.3776,lat=49.8824,cLon=14.464,cLat=50.0853,cap="Prague",b={"AUT","DEU","POL","SVK"}},
    {id="DEU",iso="DE",name="Germany",cont="Europe",lon=9.6783,lat=50.9617,cLon=13.3996,cLat=52.5238,cap="Berlin",b={"AUT","BEL","CZE","DNK","FRA","LUX","NLD","POL","CHE"}},
    {id="DJI",iso="DJ",name="Djibouti",cont="Africa",lon=42.4988,lat=11.9763,cLon=43.148,cLat=11.595,cap="Djibouti",b={"ERI","ETH","SOM"}},
    {id="DMA",iso="DM",name="Dominica",cont="North America",lon=-61.345,lat=15.4588,cLon=-61.387,cLat=15.301,cap="Roseau",b={}},
    {id="DNK",iso="DK",name="Denmark",cont="Europe",lon=9.0182,lat=55.967,cLon=12.5615,cLat=55.6805,cap="Copenhagen",b={"DEU"}},
    {id="DOM",iso="DO",name="Dominican Republic",cont="North America",lon=-70.654,lat=19.1041,cLon=-69.902,cLat=18.472,cap="Santo Domingo",b={"HTI"}},
    {id="DZA",iso="DZ",name="Algeria",cont="Africa",lon=2.8082,lat=27.3974,cLon=3.0486,cLat=36.765,cap="Algiers",b={"TUN","LBY","NER","MRT","MLI","MAR"}},
    {id="ECU",iso="EC",name="Ecuador",cont="South America",lon=-78.1884,lat=-1.2591,cLon=-78.502,cLat=-0.213,cap="Quito",b={"COL","PER"}},
    {id="EGY",iso="EG",name="Egypt",cont="Africa",lon=29.4458,lat=26.1862,cLon=31.248,cLat=30.0519,cap="Cairo",b={"LBY","SDN"}},
    {id="ERI",iso="ER",name="Eritrea",cont="Africa",lon=38.2856,lat=15.7874,cLon=38.9333,cLat=15.3333,cap="Asmara",b={"DJI","ETH","SDN"}},
    {id="ESP",iso="ES",name="Spain",cont="Europe",lon=-3.4647,lat=40.091,cLon=-3.6853,cLat=40.402,cap="Madrid",b={"AND","FRA","PRT","MAR"}},
    {id="EST",iso="EE",name="Estonia",cont="Europe",lon=25.8671,lat=58.7249,cLon=24.728,cLat=59.4339,cap="Tallinn",b={"LVA","RUS"}},
    {id="ETH",iso="ET",name="Ethiopia",cont="Africa",lon=39.0886,lat=8.0328,cLon=38.6981,cLat=9.0353,cap="Addis Ababa",b={"DJI","ERI","KEN","SOM","SDN"}},
    {id="FIN",iso="FI",name="Finland",cont="Europe",lon=27.2764,lat=63.2524,cLon=24.9322,cLat=60.1775,cap="Helsinki",b={"NOR","SWE","RUS"}},
    {id="FJI",iso="FJ",name="Fiji",cont="Oceania",lon=177.9754,lat=-17.8261,cLon=178.4417,cLat=-18.133,cap="Suva",b={}},
    {id="FRA",iso="FR",name="France",cont="Europe",lon=2.5523,lat=46.6961,cLon=2.3314,cLat=48.8686,cap="Paris",b={"AND","BEL","DEU","ITA","LUX","MCO","ESP","CHE"}},
    {id="GAB",iso="GA",name="Gabon",cont="Africa",lon=11.8359,lat=-0.4377,cLon=9.458,cLat=0.3854,cap="Libreville",b={"CMR","COG","GNQ"}},
    {id="GBR",iso="GB",name="United Kingdom",cont="Europe",lon=-2.1163,lat=54.4027,cLon=-0.1187,cLat=51.5019,cap="London",b={"IRL"}},
    {id="GEO",iso="GE",name="Georgia",cont="Asia",lon=43.7357,lat=41.8701,cLon=44.7888,cLat=41.727,cap="Tbilisi",b={"ARM","AZE","RUS","TUR"}},
    {id="GHA",iso="GH",name="Ghana",cont="Africa",lon=-1.0369,lat=7.7176,cLon=-0.2187,cLat=5.552,cap="Accra",b={"BFA","CIV","TGO"}},
    {id="GIN",iso="GN",name="Guinea",cont="Africa",lon=-10.0164,lat=10.6185,cLon=-13.6822,cLat=9.5335,cap="Conakry",b={"CIV","GNB","LBR","MLI","SEN","SLE"}},
    {id="GMB",iso="GM",name="Gambia",cont="Africa",lon=-14.9983,lat=13.6417,cLon=-16.5917,cLat=13.4539,cap="Banjul",b={"SEN"}},
    {id="GNB",iso="GW",name="Guinea-Bissau",cont="Africa",lon=-14.5241,lat=12.1637,cLon=-15.5984,cLat=11.865,cap="Bissau",b={"GIN","SEN"}},
    {id="GNQ",iso="GQ",name="Equatorial Guinea",cont="Africa",lon=8.9902,lat=2.333,cLon=8.7833,cLat=3.75,cap="Ciudad de la Paz",b={"CMR","GAB"}},
    {id="GRC",iso="GR",name="Greece",cont="Europe",lon=21.7257,lat=39.4928,cLon=23.7314,cLat=37.9853,cap="Athens",b={"ALB","BGR","TUR","MKD"}},
    {id="GRD",iso="GD",name="Grenada",cont="North America",lon=-61.6805,lat=12.1132,cLon=-61.7416,cLat=12.0526,cap="St. George\'s",b={}},
    {id="GTM",iso="GT",name="Guatemala",cont="North America",lon=-90.4971,lat=14.9821,cLon=-90.5289,cLat=14.6231,cap="Guatemala City",b={"BLZ","SLV","HND","MEX"}},
    {id="GUY",iso="GY",name="Guyana",cont="South America",lon=-58.9426,lat=5.1243,cLon=-58.167,cLat=6.802,cap="Georgetown",b={"BRA","SUR","VEN"}},
    {id="HND",iso="HN",name="Honduras",cont="North America",lon=-86.8876,lat=14.7948,cLon=-87.2195,cLat=14.104,cap="Tegucigalpa",b={"GTM","SLV","NIC"}},
    {id="HRV",iso="HR",name="Croatia",cont="Europe",lon=16.3724,lat=45.8058,cLon=16.0,cLat=45.8,cap="Zagreb",b={"BIH","HUN","MNE","SRB","SVN"}},
    {id="HTI",iso="HT",name="Haiti",cont="North America",lon=-72.2241,lat=19.2638,cLon=-72.338,cLat=18.543,cap="Port-au-Prince",b={"DOM"}},
    {id="HUN",iso="HU",name="Hungary",cont="Europe",lon=19.4479,lat=47.0868,cLon=19.0814,cLat=47.502,cap="Budapest",b={"AUT","HRV","ROU","SRB","SVK","SVN","UKR"}},
    {id="IDN",iso="ID",name="Indonesia",cont="Asia",lon=101.8929,lat=-0.9544,cLon=106.8275,cLat=-6.1725,cap="Jakarta",b={"TLS","MYS","PNG"}},
    {id="IND",iso="IN",name="India",cont="Asia",lon=79.3581,lat=22.6869,cLon=77.2,cLat=28.6,cap="New Delhi",b={"BGD","BTN","MMR","CHN","NPL","PAK"}},
    {id="IRL",iso="IE",name="Ireland",cont="Europe",lon=-7.7986,lat=53.0787,cLon=-6.2509,cLat=53.335,cap="Dublin",b={"GBR"}},
    {id="IRN",iso="IR",name="Iran",cont="Asia",lon=54.9315,lat=32.1662,cLon=51.4224,cLat=35.6739,cap="Tehran",b={"AFG","ARM","AZE","IRQ","PAK","TUR","TKM"}},
    {id="IRQ",iso="IQ",name="Iraq",cont="Asia",lon=43.2618,lat=33.094,cLon=44.3919,cLat=33.3406,cap="Baghdad",b={"IRN","JOR","KWT","SAU","SYR","TUR"}},
    {id="ISL",iso="IS",name="Iceland",cont="Europe",lon=-18.6737,lat=64.7793,cLon=-21.95,cLat=64.15,cap="Reykjavik",b={}},
    {id="ITA",iso="IT",name="Italy",cont="Europe",lon=11.0769,lat=44.7325,cLon=12.4813,cLat=41.8979,cap="Rome",b={"AUT","FRA","SMR","SVN","CHE","VAT"}},
    {id="JAM",iso="JM",name="Jamaica",cont="North America",lon=-77.3188,lat=18.1371,cLon=-76.7674,cLat=17.9771,cap="Kingston",b={}},
    {id="JOR",iso="JO",name="Jordan",cont="Asia",lon=36.376,lat=30.805,cLon=35.9314,cLat=31.952,cap="Amman",b={"IRQ","SAU","SYR"}},
    {id="JPN",iso="JP",name="Japan",cont="Asia",lon=138.4422,lat=36.1425,cLon=135.7481,cLat=35.0319,cap="Tokyo",b={}},
    {id="KAZ",iso="KZ",name="Kazakhstan",cont="Asia",lon=68.6855,lat=49.0541,cLon=71.4278,cLat=51.1811,cap="Astana",b={"CHN","KGZ","RUS","TKM","UZB"}},
    {id="KEN",iso="KE",name="Kenya",cont="Africa",lon=37.9076,lat=0.549,cLon=36.8147,cLat=-1.2814,cap="Nairobi",b={"ETH","SOM","TZA","UGA"}},
    {id="KGZ",iso="KG",name="Kyrgyzstan",cont="Asia",lon=74.5326,lat=41.6685,cLon=74.5833,cLat=42.875,cap="Bishkek",b={"CHN","KAZ","TJK","UZB"}},
    {id="KHM",iso="KH",name="Cambodia",cont="Asia",lon=104.5049,lat=12.6476,cLon=104.9147,cLat=11.552,cap="Phnom Penh",b={"LAO","THA","VNM"}},
    {id="KNA",iso="KN",name="Saint Kitts and Nevis",cont="North America",lon=-62.758,lat=17.3366,cLon=-62.717,cLat=17.302,cap="Basseterre",b={}},
    {id="KOR",iso="KR",name="South Korea",cont="Asia",lon=128.1295,lat=36.3849,cLon=126.9978,cLat=37.5683,cap="Seoul",b={"PRK"}},
    {id="KWT",iso="KW",name="Kuwait",cont="Asia",lon=47.314,lat=29.4136,cLon=47.9764,cLat=29.3717,cap="Kuwait City",b={"IRQ","SAU"}},
    {id="LAO",iso="LA",name="Laos",cont="Asia",lon=102.5339,lat=19.4318,cLon=102.6,cLat=17.9667,cap="Vientiane",b={"MMR","KHM","CHN","THA","VNM"}},
    {id="LBN",iso="LB",name="Lebanon",cont="Asia",lon=35.9929,lat=34.1334,cLon=35.5078,cLat=33.8739,cap="Beirut",b={"SYR"}},
    {id="LBR",iso="LR",name="Liberia",cont="Africa",lon=-9.4604,lat=6.4472,cLon=-10.7997,cLat=6.3146,cap="Monrovia",b={"GIN","CIV","SLE"}},
    {id="LBY",iso="LY",name="Libya",cont="Africa",lon=18.011,lat=26.6389,cLon=13.18,cLat=32.8925,cap="Tripoli",b={"DZA","TCD","EGY","NER","SDN","TUN"}},
    {id="LCA",iso="LC",name="Saint Lucia",cont="North America",lon=-60.9801,lat=13.8924,cLon=-61.0,cLat=14.002,cap="Castries",b={}},
    {id="LIE",iso="LI",name="Liechtenstein",cont="Europe",lon=9.5594,lat=47.1114,cLon=9.5167,cLat=47.1337,cap="Vaduz",b={"AUT","CHE"}},
    {id="LKA",iso="LK",name="Sri Lanka",cont="Asia",lon=80.7048,lat=7.5811,cLon=79.95,cLat=6.9,cap="Colombo",b={"IND"}},
    {id="LSO",iso="LS",name="Lesotho",cont="Africa",lon=28.2466,lat=-29.4802,cLon=27.4833,cLat=-29.3167,cap="Maseru",b={"ZAF"}},
    {id="LTU",iso="LT",name="Lithuania",cont="Europe",lon=24.0899,lat=55.1037,cLon=25.3166,cLat=54.6834,cap="Vilnius",b={"BLR","LVA","POL","RUS"}},
    {id="LUX",iso="LU",name="Luxembourg",cont="Europe",lon=6.0776,lat=49.7337,cLon=6.13,cLat=49.6117,cap="Luxembourg",b={"BEL","FRA","DEU"}},
    {id="LVA",iso="LV",name="Latvia",cont="Europe",lon=25.4587,lat=57.0669,cLon=24.1,cLat=56.95,cap="Riga",b={"BLR","EST","LTU","RUS"}},
    {id="MAR",iso="MA",name="Morocco",cont="Africa",lon=-7.1873,lat=31.6507,cLon=-13.2,cLat=27.15,cap="Rabat",b={"DZA","ESP"}},
    {id="MCO",iso="MC",name="Monaco",cont="Europe",lon=7.3983,lat=43.7397,cLon=7.4069,cLat=43.7396,cap="Monaco",b={"FRA"}},
    {id="MDA",iso="MD",name="Moldova",cont="Europe",lon=28.4879,lat=47.435,cLon=28.8577,cLat=47.005,cap="Chisinau",b={"ROU","UKR"}},
    {id="MDG",iso="MG",name="Madagascar",cont="Africa",lon=46.7042,lat=-18.6283,cLon=47.5147,cLat=-18.9147,cap="Antananarivo",b={}},
    {id="MDV",iso="MV",name="Maldives",cont="Asia",lon=73.5076,lat=4.1744,cLon=73.4999,cLat=4.1667,cap="Male",b={}},
    {id="MEX",iso="MX",name="Mexico",cont="North America",lon=-102.2894,lat=23.92,cLon=-100.3319,cLat=25.6719,cap="Mexico City",b={"BLZ","GTM","USA"}},
    {id="MKD",iso="MK",name="North Macedonia",cont="Europe",lon=21.5558,lat=41.5582,cLon=21.4335,cLat=42.0,cap="Skopje",b={"ALB","BGR","GRC","SRB"}},
    {id="MLI",iso="ML",name="Mali",cont="Africa",lon=-2.0385,lat=18.6927,cLon=-8.002,cLat=12.652,cap="Bamako",b={"DZA","BFA","GIN","CIV","MRT","NER","SEN"}},
    {id="MLT",iso="MT",name="Malta",cont="Europe",lon=14.433,lat=35.8929,cLon=14.5147,cLat=35.8997,cap="Valletta",b={}},
    {id="MMR",iso="MM",name="Myanmar",cont="Asia",lon=95.8045,lat=21.5739,cLon=96.1167,cLat=19.7685,cap="Naypyidaw",b={"BGD","CHN","IND","LAO","THA"}},
    {id="MNE",iso="ME",name="Montenegro",cont="Europe",lon=19.1437,lat=42.8031,cLon=19.2663,cLat=42.466,cap="Podgorica",b={"ALB","BIH","HRV","SRB"}},
    {id="MNG",iso="MN",name="Mongolia",cont="Asia",lon=104.1504,lat=45.9975,cLon=106.9147,cLat=47.9186,cap="Ulan Bator",b={"CHN","RUS"}},
    {id="MOZ",iso="MZ",name="Mozambique",cont="Africa",lon=37.8379,lat=-13.9432,cLon=32.5872,cLat=-25.9533,cap="Maputo",b={"MWI","ZAF","SWZ","TZA","ZMB","ZWE"}},
    {id="MRT",iso="MR",name="Mauritania",cont="Africa",lon=-9.7403,lat=19.5871,cLon=-15.9753,cLat=18.0864,cap="Nouakchott",b={"DZA","MLI","SEN"}},
    {id="MUS",iso="MU",name="Mauritius",cont="Africa",lon=57.5658,lat=-20.2995,cLon=57.5,cLat=-20.1666,cap="Port Louis",b={}},
    {id="MWI",iso="MW",name="Malawi",cont="Africa",lon=33.6081,lat=-13.3867,cLon=33.7833,cLat=-13.9833,cap="Lilongwe",b={"MOZ","TZA","ZMB"}},
    {id="MYS",iso="MY",name="Malaysia",cont="Asia",lon=113.8371,lat=2.5287,cLon=101.7019,cLat=2.914,cap="Kuala Lumpur",b={"BRN","IDN","THA"}},
    {id="NAM",iso="NA",name="Namibia",cont="Africa",lon=17.1082,lat=-20.5753,cLon=17.0835,cLat=-22.57,cap="Windhoek",b={"AGO","BWA","ZAF","ZMB"}},
    {id="NER",iso="NE",name="Niger",cont="Africa",lon=9.5044,lat=17.4462,cLon=2.1147,cLat=13.5187,cap="Niamey",b={"DZA","BEN","BFA","TCD","LBY","MLI","NGA"}},
    {id="NGA",iso="NG",name="Nigeria",cont="Africa",lon=7.5032,lat=9.4398,cLon=7.5314,cLat=9.0853,cap="Abuja",b={"BEN","CMR","TCD","NER"}},
    {id="NIC",iso="NI",name="Nicaragua",cont="North America",lon=-85.0693,lat=12.6707,cLon=-86.2704,cLat=12.155,cap="Managua",b={"CRI","HND"}},
    {id="NLD",iso="NL",name="Netherlands",cont="Europe",lon=5.6114,lat=52.4222,cLon=4.27,cLat=52.08,cap="Amsterdam",b={"BEL","DEU"}},
    {id="NOR",iso="NO",name="Norway",cont="Europe",lon=9.68,lat=61.3571,cLon=10.748,cLat=59.9186,cap="Oslo",b={"FIN","SWE","RUS"}},
    {id="NPL",iso="NP",name="Nepal",cont="Asia",lon=83.6399,lat=28.2979,cLon=85.3147,cLat=27.7186,cap="Kathmandu",b={"CHN","IND"}},
    {id="NZL",iso="NZ",name="New Zealand",cont="Oceania",lon=172.787,lat=-39.759,cLon=174.7833,cLat=-41.3,cap="Wellington",b={}},
    {id="OMN",iso="OM",name="Oman",cont="Asia",lon=57.3366,lat=22.1204,cLon=58.5933,cLat=23.6133,cap="Muscat",b={"SAU","ARE","YEM"}},
    {id="PAK",iso="PK",name="Pakistan",cont="Asia",lon=68.5456,lat=29.3284,cLon=73.1647,cLat=33.7019,cap="Islamabad",b={"AFG","CHN","IND","IRN"}},
    {id="PAN",iso="PA",name="Panama",cont="North America",lon=-80.3521,lat=8.722,cLon=-79.535,cLat=8.97,cap="Panama City",b={"COL","CRI"}},
    {id="PER",iso="PE",name="Peru",cont="South America",lon=-72.9002,lat=-12.9767,cLon=-77.052,cLat=-12.0461,cap="Lima",b={"BOL","BRA","CHL","COL","ECU"}},
    {id="PHL",iso="PH",name="Philippines",cont="Asia",lon=122.465,lat=11.198,cLon=120.5699,cLat=16.43,cap="Manila",b={}},
    {id="PNG",iso="PG",name="Papua New Guinea",cont="Oceania",lon=143.9102,lat=-5.6953,cLon=147.1925,cLat=-9.4647,cap="Port Moresby",b={"IDN"}},
    {id="POL",iso="PL",name="Poland",cont="Europe",lon=19.4905,lat=51.9903,cLon=20.9981,cLat=52.2519,cap="Warsaw",b={"BLR","CZE","DEU","LTU","RUS","SVK","UKR"}},
    {id="PRK",iso="KP",name="North Korea",cont="Asia",lon=126.4445,lat=39.8853,cLon=125.7527,cLat=39.0214,cap="Pyongyang",b={"CHN","KOR","RUS"}},
    {id="PRT",iso="PT",name="Portugal",cont="Europe",lon=-8.2718,lat=39.6067,cLon=-9.1468,cLat=38.7247,cap="Lisbon",b={"ESP"}},
    {id="PRY",iso="PY",name="Paraguay",cont="South America",lon=-60.1464,lat=-21.6745,cLon=-57.6435,cLat=-25.2945,cap="Asuncion",b={"ARG","BOL","BRA"}},
    {id="QAT",iso="QA",name="Qatar",cont="Asia",lon=51.1435,lat=25.2374,cLon=51.533,cLat=25.2866,cap="Doha",b={"SAU"}},
    {id="ROU",iso="RO",name="Romania",cont="Europe",lon=24.9726,lat=45.7332,cLon=26.098,cLat=44.4353,cap="Bucharest",b={"BGR","HUN","MDA","SRB","UKR"}},
    {id="RUS",iso="RU",name="Russia",cont="Europe",lon=44.6865,lat=58.2494,cLon=37.6136,cLat=55.7541,cap="Moscow",b={"AZE","BLR","CHN","EST","FIN","GEO","KAZ","PRK","LVA","LTU","MNG","NOR","POL","UKR"}},
    {id="RWA",iso="RW",name="Rwanda",cont="Africa",lon=30.1039,lat=-1.8972,cLon=30.0586,cLat=-1.9516,cap="Kigali",b={"BDI","COD","TZA","UGA"}},
    {id="SAU",iso="SA",name="Saudi Arabia",cont="Asia",lon=44.6996,lat=23.8069,cLon=46.7708,cLat=24.6428,cap="Riyadh",b={"IRQ","JOR","KWT","OMN","QAT","ARE","YEM"}},
    {id="SDN",iso="SD",name="Sudan",cont="Africa",lon=29.2607,lat=16.3307,cLon=32.5322,cLat=15.59,cap="Khartoum",b={"CAF","TCD","EGY","ERI","ETH","LBY"}},
    {id="SDS",iso="SS",name="South Sudan",cont="Africa",lon=30.3902,lat=7.2305,cLon=31.58,cLat=4.83,cap="Juba",b={"CAF","COD","ETH","KEN","SDN","UGA"}},
    {id="SEN",iso="SN",name="Senegal",cont="Africa",lon=-14.7786,lat=15.1381,cLon=-17.4751,cLat=14.7178,cap="Dakar",b={"GMB","GIN","GNB","MLI","MRT"}},
    {id="SGP",iso="SG",name="Singapore",cont="Asia",lon=103.8169,lat=1.3666,cLon=103.8539,cLat=1.295,cap="Singapore",b={}},
    {id="SLB",iso="SB",name="Solomon Islands",cont="Oceania",lon=159.1705,lat=-8.0295,cLon=159.9498,cLat=-9.438,cap="Honiara",b={}},
    {id="SLE",iso="SL",name="Sierra Leone",cont="Africa",lon=-11.7637,lat=8.6174,cLon=-13.2362,cLat=8.472,cap="Freetown",b={"GIN","LBR"}},
    {id="SLV",iso="SV",name="El Salvador",cont="North America",lon=-88.8901,lat=13.6854,cLon=-89.205,cLat=13.7119,cap="San Salvador",b={"GTM","HND"}},
    {id="SMR",iso="SM",name="San Marino",cont="Europe",lon=12.4412,lat=43.9339,cLon=12.4418,cLat=43.9361,cap="City of San Marino",b={"ITA"}},
    {id="SOM",iso="SO",name="Somalia",cont="Africa",lon=45.1924,lat=3.5689,cLon=45.3647,cLat=2.0686,cap="Mogadishu",b={"DJI","ETH","KEN"}},
    {id="SRB",iso="RS",name="Serbia",cont="Europe",lon=20.788,lat=44.1899,cLon=20.466,cLat=44.8206,cap="Belgrade",b={"BIH","BGR","HRV","HUN","MKD","MNE","ROU"}},
    {id="STP",iso="ST",name="Sao Tome and Principe",cont="Africa",lon=7.021,lat=0.9709,cLon=6.7333,cLat=0.3334,cap="Sao Tome",b={}},
    {id="SUR",iso="SR",name="Suriname",cont="South America",lon=-55.9109,lat=4.144,cLon=-55.167,cLat=5.835,cap="Paramaribo",b={"BRA","GUY"}},
    {id="SVK",iso="SK",name="Slovakia",cont="Europe",lon=19.0499,lat=48.734,cLon=17.117,cLat=48.15,cap="Bratislava",b={"AUT","CZE","HUN","POL","UKR"}},
    {id="SVN",iso="SI",name="Slovenia",cont="Europe",lon=14.9153,lat=46.0608,cLon=14.515,cLat=46.0553,cap="Ljubljana",b={"AUT","HRV","ITA","HUN"}},
    {id="SWE",iso="SE",name="Sweden",cont="Europe",lon=19.0171,lat=65.8592,cLon=18.0954,cLat=59.3527,cap="Stockholm",b={"FIN","NOR"}},
    {id="SWZ",iso="SZ",name="Eswatini",cont="Africa",lon=31.4673,lat=-26.5337,cLon=31.2,cLat=-26.4667,cap="Lobamba",b={"MOZ","ZAF"}},
    {id="SYC",iso="SC",name="Seychelles",cont="Africa",lon=55.4802,lat=-4.6767,cLon=55.45,cLat=-4.6166,cap="Victoria",b={}},
    {id="SYR",iso="SY",name="Syria",cont="Asia",lon=38.2778,lat=35.0066,cLon=36.2981,cLat=33.502,cap="Damascus",b={"IRQ","JOR","LBN","TUR"}},
    {id="TCD",iso="TD",name="Chad",cont="Africa",lon=18.645,lat=15.143,cLon=15.0472,cLat=12.115,cap="N\'Djamena",b={"CMR","CAF","LBY","NER","NGA","SDN"}},
    {id="TGO",iso="TG",name="Togo",cont="Africa",lon=1.0581,lat=8.8072,cLon=1.2208,cLat=6.1339,cap="Lome",b={"BEN","BFA","GHA"}},
    {id="THA",iso="TH",name="Thailand",cont="Asia",lon=101.0732,lat=15.4597,cLon=100.5147,cLat=13.7519,cap="Bangkok",b={"MMR","KHM","LAO","MYS"}},
    {id="TJK",iso="TJ",name="Tajikistan",cont="Asia",lon=72.5873,lat=38.1998,cLon=68.7739,cLat=38.56,cap="Dushanbe",b={"AFG","CHN","KGZ","UZB"}},
    {id="TKM",iso="TM",name="Turkmenistan",cont="Asia",lon=58.6766,lat=39.8552,cLon=58.3833,cLat=37.95,cap="Ashgabat",b={"AFG","IRN","KAZ","UZB"}},
    {id="TLS",iso="TL",name="East Timor",cont="Asia",lon=125.8547,lat=-8.8037,cLon=125.5795,cLat=-8.5594,cap="Dili",b={"IDN"}},
    {id="TON",iso="TO",name="Tonga",cont="Oceania",lon=-175.163,lat=-21.21,cLon=-175.2206,cLat=-21.1385,cap="Nuku\'alofa",b={}},
    {id="TTO",iso="TT",name="Trinidad and Tobago",cont="North America",lon=-60.9184,lat=10.9989,cLon=-61.517,cLat=10.652,cap="Port of Spain",b={}},
    {id="TUN",iso="TN",name="Tunisia",cont="Africa",lon=9.0079,lat=33.6873,cLon=10.1797,cLat=36.8028,cap="Tunis",b={"DZA","LBY"}},
    {id="TUR",iso="TR",name="Turkey",cont="Asia",lon=34.5083,lat=39.3454,cLon=32.8624,cLat=39.9292,cap="Ankara",b={"ARM","AZE","BGR","GEO","GRC","IRN","IRQ","SYR"}},
    {id="TZA",iso="TZ",name="Tanzania",cont="Africa",lon=34.9592,lat=-6.0519,cLon=35.75,cLat=-6.1833,cap="Dodoma",b={"BDI","COD","KEN","MWI","MOZ","RWA","UGA","ZMB"}},
    {id="UGA",iso="UG",name="Uganda",cont="Africa",lon=32.9486,lat=1.9726,cLon=32.5814,cLat=0.3186,cap="Kampala",b={"COD","KEN","RWA","TZA"}},
    {id="UKR",iso="UA",name="Ukraine",cont="Europe",lon=32.1409,lat=49.7247,cLon=30.5147,cLat=50.4353,cap="Kyiv",b={"BLR","HUN","MDA","POL","ROU","RUS","SVK"}},
    {id="URY",iso="UY",name="Uruguay",cont="South America",lon=-55.9669,lat=-32.9611,cLon=-56.173,cLat=-34.8561,cap="Montevideo",b={"ARG","BRA"}},
    {id="USA",iso="US",name="United States",cont="North America",lon=-97.4826,lat=39.5385,cLon=-104.986,cLat=39.7411,cap="Washington D.C.",b={"CAN","MEX"}},
    {id="UZB",iso="UZ",name="Uzbekistan",cont="Asia",lon=64.0054,lat=41.6936,cLon=69.293,cLat=41.3136,cap="Tashkent",b={"AFG","KAZ","KGZ","TJK","TKM"}},
    {id="VAT",iso="VA",name="Vatican City",cont="Europe",lon=12.4534,lat=41.9033,cLon=12.4534,cLat=41.9033,cap="Vatican City",b={"ITA"}},
    {id="VEN",iso="VE",name="Venezuela",cont="South America",lon=-64.5994,lat=7.1825,cLon=-66.919,cLat=10.5029,cap="Caracas",b={"BRA","COL","GUY"}},
    {id="VNM",iso="VN",name="Vietnam",cont="Asia",lon=105.3873,lat=21.7154,cLon=105.8481,cLat=21.0353,cap="Hanoi",b={"KHM","CHN","LAO"}},
    {id="VUT",iso="VU",name="Vanuatu",cont="Oceania",lon=166.9088,lat=-15.3715,cLon=168.3166,cLat=-17.7334,cap="Port Vila",b={}},
    {id="WSM",iso="WS",name="Samoa",cont="Oceania",lon=-172.4382,lat=-13.6391,cLon=-171.7386,cLat=-13.8415,cap="Apia",b={}},
    {id="YEM",iso="YE",name="Yemen",cont="Asia",lon=45.8744,lat=15.3282,cLon=44.2046,cLat=15.3567,cap="Sana\'a",b={"OMN","SAU"}},
    {id="ZAF",iso="ZA",name="South Africa",cont="Africa",lon=23.6657,lat=-29.7088,cLon=26.2299,cLat=-29.12,cap="Pretoria",b={"BWA","LSO","MOZ","NAM","SWZ","ZWE"}},
    {id="ZMB",iso="ZM",name="Zambia",cont="Africa",lon=26.3953,lat=-14.6608,cLon=28.2814,cLat=-15.4147,cap="Lusaka",b={"AGO","BWA","COD","MWI","MOZ","NAM","TZA","ZWE"}},
    {id="ZWE",iso="ZW",name="Zimbabwe",cont="Africa",lon=29.9254,lat=-18.9116,cLon=31.0428,cLat=-17.8158,cap="Harare",b={"BWA","MOZ","ZAF","ZMB"}}
}


local ById = {}
local ByIso = {}
local ByName = {}
local ByCapital = {}

local function norm(s)
    if type(s) ~= "string" then return "" end
    local res = string.upper(s)
    res = string.gsub(res, "\195\163", "A")
    res = string.gsub(res, "\195\131", "A")
    res = string.gsub(res, "\195\169", "E")
    res = string.gsub(res, "\195\137", "E")
    res = string.gsub(res, "\195\173", "I")
    res = string.gsub(res, "\195\141", "I")
    res = string.gsub(res, "!", "")
    res = string.gsub(res, "%?", "")
    res = string.gsub(res, "^%s+", "")
    res = string.gsub(res, "%s+$", "")
    return res
end

local function decodeFlagEmoji(txt)
    if type(txt) ~= "string" or txt == "" then return nil end
    local ok, codes = pcall(function()
        local t = {}
        for _, c in utf8.codes(txt) do
            if c >= 127462 and c <= 127487 then
                table.insert(t, string.char(c - 127462 + 65))
            end
        end
        return table.concat(t)
    end)
    if ok and codes and #codes == 2 then
        return codes
    end
    return nil
end

for _, c in ipairs(COUNTRIES) do
    ById[c.id] = c
    ByIso[string.upper(c.iso)] = c
    ByName[norm(c.name)] = c
    if c.cap and c.cap ~= "" then
        ByCapital[norm(c.cap)] = c
    end
    c.borderSet = {}
    for _, b in ipairs(c.b) do
        c.borderSet[b] = true
    end
end

-- Extra aliases
ByName["SAO TOME AND PRINCIPE"] = ById["STP"]
ByName["BOSNIA AND HERZEGOVINA"] = ById["BIH"]
ByName["CZECH REPUBLIC"] = ById["CZE"]
ByName["TIMOR-LESTE"] = ById["TLS"]
ByName["CABO VERDE"] = ById["CPV"]
ByName["COTE D'IVOIRE"] = ById["CIV"]
ByName["SWAZILAND"] = ById["SWZ"]
ByName["BURMA"] = ById["MMR"]
ByName["REPUBLIC OF THE CONGO"] = ById["COG"]
ByName["DEMOCRATIC REPUBLIC OF THE CONGO"] = ById["COD"]
ByName["USA"] = ById["USA"]
ByName["UK"] = ById["GBR"]
ByName["UAE"] = ById["ARE"]

-- Also index any translated country names from the live IndexGui if open/loaded!
pcall(function()
    local countriesFrame = PlayerGui:FindFirstChild("Countries", true)
    if countriesFrame then
        for _, card in ipairs(countriesFrame:GetChildren()) do
            if card:IsA("Frame") and ById[card.Name] then
                local found = card:FindFirstChild("Found")
                local cLbl = found and found:FindFirstChild("Country")
                if cLbl and cLbl:IsA("TextLabel") and cLbl.Text ~= "" then
                    ByName[norm(cLbl.Text)] = ById[card.Name]
                end
            end
        end
    end
end)

local ShapeCache = (getgenv and getgenv()._YDX_SHAPE_CACHE) or {}
if getgenv then
    getgenv()._YDX_SHAPE_CACHE = ShapeCache
end

local State = {
    enabled = true,
    autoZoom = true,
    autoPin = false,
    round = 0,
    mode = "Normal",
    targets = {},
    clues = {},
    markers = {},
    shapes = {},
    connections = {},
    statusText = "Waiting for round...",
    matchMapView = nil,
    lastKey = ""
}

-- Resolve MatchClient's true MapView instance (not SpectateGui's MapView.Last!)
local function getMatchMapView()
    if State.matchMapView and State.matchMapView.Frame and State.matchMapView.Frame.Parent then
        return State.matchMapView
    end
    pcall(function()
        if getconnections and debug and debug.getupvalue then
            for _, conn in ipairs(getconnections(Remotes.RoundStart.OnClientEvent)) do
                local fn = conn.Function
                if fn then
                    for i = 1, 40 do
                        local ok, val = pcall(debug.getupvalue, fn, i)
                        if ok and type(val) == "table" and val.Frame and val.Canvas and val.Overlay then
                            if string.find(val.Frame:GetFullName(), "MatchGui") then
                                State.matchMapView = val
                                return
                            end
                        end
                    end
                end
            end
        end
    end)
    if State.matchMapView then
        return State.matchMapView
    end
    pcall(function()
        if getgc then
            for _, obj in ipairs(getgc(true)) do
                if type(obj) == "table" and rawget(obj, "Frame") and rawget(obj, "Canvas") and rawget(obj, "Overlay") then
                    local okF, fullName = pcall(function()
                        local fr = rawget(obj, "Frame")
                        return typeof(fr) == "Instance" and fr:GetFullName() or ""
                    end)
                    if okF and string.find(fullName, "MatchGui") then
                        State.matchMapView = obj
                        break
                    end
                end
            end
        end
    end)
    return State.matchMapView or MapView.Last
end

-- Extract live u153 round state directly from MatchClient upvalues
local function getLiveRoundState()
    local foundState = nil
    local foundPhase = nil
    pcall(function()
        if getconnections and debug and debug.getupvalue then
            for _, conn in ipairs(getconnections(Remotes.RoundStart.OnClientEvent)) do
                local fn = conn.Function
                if fn then
                    for i = 1, 35 do
                        local ok, val = pcall(debug.getupvalue, fn, i)
                        if ok then
                            if type(val) == "table" and rawget(val, "round") and rawget(val, "seconds") then
                                foundState = val
                            elseif val == "Round" or val == "Locked" or val == "Reveal" or val == "Idle" or val == "Intro" or val == "Result" then
                                foundPhase = val
                            end
                        end
                    end
                end
            end
        end
    end)
    return foundState, foundPhase
end

-- Clean Floating HUD
local GuiParent = PlayerGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "yDxCountryHighlight"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999
ScreenGui.Parent = GuiParent

local Panel = Instance.new("Frame")
Panel.Name = "Panel"
Panel.Size = UDim2.fromOffset(290, 96)
Panel.Position = UDim2.new(0.5, 165, 0, 10)
Panel.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
Panel.BackgroundTransparency = 0.08
Panel.BorderSizePixel = 0
Panel.Active = true
Panel.Draggable = true
Panel.Parent = ScreenGui

local PanelCorner = Instance.new("UICorner")
PanelCorner.CornerRadius = UDim.new(0, 10)
PanelCorner.Parent = Panel

local PanelStroke = Instance.new("UIStroke")
PanelStroke.Color = Color3.fromRGB(0, 255, 130)
PanelStroke.Thickness = 2
PanelStroke.Parent = Panel

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -16, 0, 20)
TitleLabel.Position = UDim2.fromOffset(8, 4)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 13
TitleLabel.TextColor3 = Color3.fromRGB(0, 255, 140)
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Text = "yDx Country Highlighter [ESP ON]"
TitleLabel.Parent = Panel

local TargetLabel = Instance.new("TextLabel")
TargetLabel.Size = UDim2.new(1, -16, 0, 26)
TargetLabel.Position = UDim2.fromOffset(8, 24)
TargetLabel.BackgroundTransparency = 1
TargetLabel.Font = Enum.Font.GothamBlack
TargetLabel.TextSize = 16
TargetLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TargetLabel.TextXAlignment = Enum.TextXAlignment.Left
TargetLabel.TextTruncate = Enum.TextTruncate.AtEnd
TargetLabel.Text = "Target: Waiting..."
TargetLabel.Parent = Panel

local function makeBtn(text, xScale, widthScale, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(widthScale, -8, 0, 32)
    btn.Position = UDim2.new(xScale, 6, 0, 56)
    btn.BackgroundColor3 = color
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = text
    btn.AutoButtonColor = true
    btn.Parent = Panel
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 7)
    c.Parent = btn
    return btn
end

local PinBtn = makeBtn("PIN TARGET [F]", 0, 0.36, Color3.fromRGB(0, 175, 95))
local AutoPinBtn = makeBtn("AutoPin: OFF", 0.36, 0.32, Color3.fromRGB(45, 50, 70))
local ZoomBtn = makeBtn("Zoom: ON", 0.68, 0.32, Color3.fromRGB(35, 110, 175))

local function clearHighlights()
    for _, m in ipairs(State.markers) do
        pcall(function() m:Destroy() end)
    end
    table.clear(State.markers)
    for _, s in ipairs(State.shapes) do
        pcall(function() s:Destroy() end)
    end
    table.clear(State.shapes)
end

local function createTargetMarkerGui(labelStr, color, isSecond)
    local holder = Instance.new("Frame")
    holder.Name = "yDxTargetMarker"
    holder.BackgroundTransparency = 1
    holder.Size = UDim2.fromOffset(0, 0)
    holder.ZIndex = 25

    -- Outer pulsing ring
    local outer = Instance.new("Frame")
    outer.Name = "OuterRing"
    outer.AnchorPoint = Vector2.new(0.5, 0.5)
    outer.Position = UDim2.fromOffset(0, 0)
    outer.Size = UDim2.fromOffset(56, 56)
    outer.BackgroundTransparency = 1
    outer.ZIndex = 25
    outer.Parent = holder

    local outerCorner = Instance.new("UICorner")
    outerCorner.CornerRadius = UDim.new(1, 0)
    outerCorner.Parent = outer

    local outerStroke = Instance.new("UIStroke")
    outerStroke.Color = color
    outerStroke.Thickness = 4
    outerStroke.Parent = outer

    -- Inner ring
    local inner = Instance.new("Frame")
    inner.Name = "InnerRing"
    inner.AnchorPoint = Vector2.new(0.5, 0.5)
    inner.Position = UDim2.fromOffset(0, 0)
    inner.Size = UDim2.fromOffset(24, 24)
    inner.BackgroundColor3 = color
    inner.BackgroundTransparency = 0.55
    inner.ZIndex = 25
    inner.Parent = holder

    local innerCorner = Instance.new("UICorner")
    innerCorner.CornerRadius = UDim.new(1, 0)
    innerCorner.Parent = inner

    local innerStroke = Instance.new("UIStroke")
    innerStroke.Color = Color3.fromRGB(255, 255, 255)
    innerStroke.Thickness = 2.5
    innerStroke.Parent = inner

    -- Crosshair lines
    local hLine = Instance.new("Frame")
    hLine.AnchorPoint = Vector2.new(0.5, 0.5)
    hLine.Position = UDim2.fromOffset(0, 0)
    hLine.Size = UDim2.fromOffset(36, 2)
    hLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    hLine.BorderSizePixel = 0
    hLine.ZIndex = 26
    hLine.Parent = holder

    local vLine = Instance.new("Frame")
    vLine.AnchorPoint = Vector2.new(0.5, 0.5)
    vLine.Position = UDim2.fromOffset(0, 0)
    vLine.Size = UDim2.fromOffset(2, 36)
    vLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    vLine.BorderSizePixel = 0
    vLine.ZIndex = 26
    vLine.Parent = holder

    -- Center dot
    local dot = Instance.new("Frame")
    dot.Name = "CenterDot"
    dot.AnchorPoint = Vector2.new(0.5, 0.5)
    dot.Position = UDim2.fromOffset(0, 0)
    dot.Size = UDim2.fromOffset(9, 9)
    dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    dot.BorderSizePixel = 0
    dot.ZIndex = 27
    dot.Parent = holder

    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot

    -- Tag badge above target
    local badge = Instance.new("Frame")
    badge.Name = "Badge"
    badge.AnchorPoint = Vector2.new(0.5, 1)
    badge.Position = UDim2.fromOffset(0, isSecond and 52 or -32)
    badge.Size = UDim2.fromOffset(180, 26)
    badge.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
    badge.BackgroundTransparency = 0.1
    badge.ZIndex = 28
    badge.Parent = holder

    local badgeCorner = Instance.new("UICorner")
    badgeCorner.CornerRadius = UDim.new(0, 6)
    badgeCorner.Parent = badge

    local badgeStroke = Instance.new("UIStroke")
    badgeStroke.Color = color
    badgeStroke.Thickness = 2
    badgeStroke.Parent = badge

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -8, 1, 0)
    lbl.Position = UDim2.fromOffset(4, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = 13
    lbl.TextColor3 = color
    lbl.TextStrokeTransparency = 0.15
    lbl.Text = labelStr
    lbl.ZIndex = 29
    lbl.Parent = badge

    return holder
end

local function getTargetCoords(c, mode)
    if mode == "Capitals" and c.cLon and c.cLat then
        return c.cLon, c.cLat
    elseif mode == "Farthest" then
        local antiLon = ((c.lon + 180 + 180) % 360) - 180
        local antiLat = -c.lat
        return antiLon, antiLat
    end
    return c.lon, c.lat
end

local function pinTargets(autoLock)
    local mv = getMatchMapView()
    if not mv or #State.targets == 0 then return end
    if State.mode == "Double" and #State.targets >= 2 then
        local c1 = State.targets[1]
        local c2 = State.targets[2]
        local lon1, lat1 = getTargetCoords(c1, State.mode)
        local lon2, lat2 = getTargetCoords(c2, State.mode)
        local u1, v1 = MapProjection.ToMap(lon1, lat1)
        local u2, v2 = MapProjection.ToMap(lon2, lat2)
        if mv.OnTap then
            pcall(mv.OnTap, u1, v1)
            task.wait(0.05)
            pcall(mv.OnTap, u2, v2)
        end
        if autoLock and State.round > 0 then
            task.wait(0.08)
            pcall(function()
                Remotes.SubmitGuess:FireServer(State.round, lon1, lat1, lon2, lat2)
            end)
        end
    else
        local c1 = State.targets[1]
        local lon1, lat1 = getTargetCoords(c1, State.mode)
        local u1, v1 = MapProjection.ToMap(lon1, lat1)
        if mv.OnTap then
            pcall(mv.OnTap, u1, v1)
        end
        if autoLock and State.round > 0 then
            task.wait(0.08)
            pcall(function()
                Remotes.SubmitGuess:FireServer(State.round, lon1, lat1)
            end)
        end
    end
end

local function renderHighlights(doZoom)
    clearHighlights()
    if not State.enabled then
        TargetLabel.Text = "Highlight Disabled"
        return
    end

    local mv = getMatchMapView()
    if not mv then
        TargetLabel.Text = "Waiting for MapView..."
        return
    end

    if #State.targets == 0 then
        TargetLabel.Text = State.statusText
        return
    end

    local names = {}
    local minU, minV = 1, 1
    local maxU, maxV = 0, 0

    for idx, c in ipairs(State.targets) do
        if idx <= 4 then
            local color = (idx == 1) and Color3.fromRGB(0, 255, 130)
                or (idx == 2) and Color3.fromRGB(0, 210, 255)
                or Color3.fromRGB(255, 215, 0)

            local lon, lat = getTargetCoords(c, State.mode)
            local u, v = MapProjection.ToMap(lon, lat)

            local tag = string.upper(c.name)
            if State.mode == "Capitals" and c.cap then
                tag = tag .. " (" .. string.upper(c.cap) .. ")"
            elseif State.mode == "Farthest" then
                tag = "FAR FROM " .. tag
            end
            table.insert(names, tag)

            local gui = createTargetMarkerGui(tag, color, idx == 2)
            local ok, marker = pcall(function()
                return mv:AddMarker(gui, u, v)
            end)
            if ok and marker then
                table.insert(State.markers, marker)
            end

            local cachedShape = ShapeCache[c.id] or ShapeCache[norm(c.name)]
            if type(cachedShape) == "table" and cachedShape.image and State.mode ~= "Farthest" then
                local okS, img = pcall(function()
                    return mv:ShowShape(cachedShape, color)
                end)
                if okS and img then
                    img.ImageTransparency = 0.25
                    if img.Parent then
                        table.insert(State.shapes, img.Parent)
                    end
                end
            end

            minU = math.min(minU, math.clamp(u - 0.06, 0, 1))
            minV = math.min(minV, math.clamp(v - 0.06, 0, 1))
            maxU = math.max(maxU, math.clamp(u + 0.06, 0, 1))
            maxV = math.max(maxV, math.clamp(v + 0.06, 0, 1))
        end
    end

    if #State.targets > 4 then
        TargetLabel.Text = string.format("%d Candidates (%s...)", #State.targets, names[1] or "?")
    else
        TargetLabel.Text = "Target: " .. table.concat(names, " & ")
    end

    if doZoom and State.autoZoom and #State.targets >= 1 and #State.targets <= 2 then
        task.delay(0.12, function()
            pcall(function()
                local cx, cy, zoom = mv:ViewFor(minU, minV, maxU, maxV, 0.45)
                mv:FlyTo(cx, cy, math.min(zoom, 5.5), 0.45)
            end)
        end)
    end

    if doZoom and State.autoPin and (#State.targets == 1 or (State.mode == "Double" and #State.targets == 2)) then
        task.delay(0.22, function()
            pinTargets(true)
        end)
    end
end

local function solveNeighbors(nList)
    if type(nList) ~= "table" or #nList == 0 then return {} end
    local wantIds = {}
    for _, nName in ipairs(nList) do
        local c = ByName[norm(nName)]
        if c then
            table.insert(wantIds, c.id)
        end
    end
    if #wantIds == 0 then return {} end
    local matches = {}
    for _, c in ipairs(COUNTRIES) do
        local allOk = true
        for _, wid in ipairs(wantIds) do
            if not c.borderSet[wid] then
                allOk = false
                break
            end
        end
        if allOk then
            table.insert(matches, c)
        end
    end
    return matches
end

local function solveMystery()
    local matches = {}
    for _, c in ipairs(COUNTRIES) do
        local ok = true
        if State.clues.continent and norm(c.cont) ~= norm(State.clues.continent) then
            ok = false
        end
        if ok and State.clues.island and #c.b > 0 then
            ok = false
        end
        if ok and State.clues.neighbours then
            for _, wid in ipairs(State.clues.neighbours) do
                if not c.borderSet[wid] then
                    ok = false
                    break
                end
            end
        end
        if ok and State.clues.capital then
            if norm(c.cap) ~= norm(State.clues.capital) then
                ok = false
            end
        end
        if ok and State.clues.letter then
            local first = string.sub(norm(c.name), 1, 1)
            if first ~= norm(State.clues.letter) then
                ok = false
            end
        end
        if ok and State.clues.flag then
            if string.upper(c.iso) ~= string.upper(State.clues.flag) then
                ok = false
            end
        end
        if ok then
            table.insert(matches, c)
        end
    end
    return matches
end

local function processRoundData(data)
    if type(data) ~= "table" then return end
    local key = string.format("%s|%s|%s|%s|%s",
        tostring(data.round or 0),
        tostring(data.mode or ""),
        tostring(data.name or ""),
        tostring(data.name2 or ""),
        tostring(data.iso or "")
    )
    local isNew = (key ~= State.lastKey)
    State.lastKey = key

    State.round = tonumber(data.round) or State.round
    if type(data.mode) == "string" then
        State.mode = data.mode
    end
    if isNew then
        State.clues = {}
    end
    State.targets = {}

    if data.pick then
        State.statusText = "Pick Mode: Choose any country!"
        renderHighlights(isNew)
        return
    end

    if State.mode == "Double" then
        local c1 = ByName[norm(data.name)]
        local c2 = ByName[norm(data.name2)]
        if c1 then table.insert(State.targets, c1) end
        if c2 then table.insert(State.targets, c2) end
    elseif State.mode == "Flag" then
        local c = (data.iso and ByIso[string.upper(tostring(data.iso))]) or ByName[norm(data.name)]
        if c then table.insert(State.targets, c) end
    elseif State.mode == "Neighbors" then
        State.targets = solveNeighbors(data.neighbours)
    elseif State.mode == "Mystery" then
        if next(State.clues) then
            State.targets = solveMystery()
        else
            State.statusText = "Mystery: Waiting for clues..."
        end
    else
        local c = (data.iso and ByIso[string.upper(tostring(data.iso))]) or ByName[norm(data.name)]
        if c then
            table.insert(State.targets, c)
        elseif type(data.silhouette) == "table" then
            for cid, sh in pairs(ShapeCache) do
                if type(sh) == "table" and sh.image == data.silhouette.image and sh.x == data.silhouette.x and sh.y == data.silhouette.y then
                    local foundC = ById[cid] or ByName[cid]
                    if foundC then
                        table.insert(State.targets, foundC)
                        break
                    end
                end
            end
            if #State.targets == 0 then
                State.statusText = "Shape Mode (Use Reveal)"
            end
        end
    end

    if type(data.reveal) == "table" and data.reveal.u0 then
        local u = (data.reveal.u0 + data.reveal.u1) / 2
        local v = (data.reveal.v0 + data.reveal.v1) / 2
        local lon, lat = MapProjection.ToLonLat(u, v)
        if #State.targets == 0 then
            table.insert(State.targets, {
                id = "REV",
                iso = "",
                name = data.name or "REVEALED SHAPE",
                lon = lon,
                lat = lat,
                cLon = lon,
                cLat = lat,
                b = {}
            })
        end
    end

    renderHighlights(isNew)
end

-- Fallback: inspect Banner UI directly (Flag emoji or Country text) if RoundStart event was missed
local function inspectBannerFallback()
    local matchGui = PlayerGui:FindFirstChild("MatchGui")
    if not matchGui or not matchGui.Enabled then return end
    local banner = matchGui:FindFirstChild("Banner", true)
    if not banner or not banner.Visible then return end

    local flagLbl = banner:FindFirstChild("Flag", true)
    local countryLbl = banner:FindFirstChild("Country", true)

    -- Check flag emoji first (works in Flag mode AND Normal mode regardless of language!)
    if flagLbl and flagLbl:IsA("TextLabel") and flagLbl.Visible and flagLbl.Text ~= "" then
        local iso = decodeFlagEmoji(flagLbl.Text)
        if iso and ByIso[iso] then
            local c = ByIso[iso]
            local key = "BANNER_ISO|" .. iso
            if State.lastKey ~= key and #State.targets == 0 then
                State.lastKey = key
                State.targets = { c }
                renderHighlights(true)
                return
            end
        end
    end

    -- Check country text label
    if countryLbl and countryLbl:IsA("TextLabel") and countryLbl.Visible and countryLbl.Text ~= "" then
        local rawTxt = norm(countryLbl.Text)
        if rawTxt ~= "" and rawTxt ~= "???" then
            if string.find(rawTxt, " & ") then
                local parts = {}
                for p in string.gmatch(rawTxt, "([^&]+)") do
                    local c = ByName[norm(p)]
                    if c then table.insert(parts, c) end
                end
                if #parts == 2 and #State.targets == 0 then
                    State.lastKey = "BANNER_DBL|" .. rawTxt
                    State.targets = parts
                    renderHighlights(true)
                    return
                end
            else
                local c = ByName[rawTxt]
                if c and #State.targets == 0 then
                    State.lastKey = "BANNER_TXT|" .. rawTxt
                    State.targets = { c }
                    renderHighlights(true)
                    return
                end
            end
        end
    end
end

-- Hook RoundStart
table.insert(State.connections, Remotes.RoundStart.OnClientEvent:Connect(function(data)
    task.defer(function()
        processRoundData(data)
    end)
end))

-- Hook TrollState (in case player uses Reveal troll in Shape/Mystery mode!)
table.insert(State.connections, Remotes.TrollState.OnClientEvent:Connect(function(data)
    if type(data) == "table" and type(data.reveal) == "table" and data.reveal.u0 then
        local u = (data.reveal.u0 + data.reveal.u1) / 2
        local v = (data.reveal.v0 + data.reveal.v1) / 2
        local lon, lat = MapProjection.ToLonLat(u, v)
        State.targets = {{
            id = "REV",
            iso = "",
            name = "REVEALED TARGET",
            lon = lon,
            lat = lat,
            cLon = lon,
            cLat = lat,
            b = {}
        }}
        renderHighlights(true)
    end
end))

-- Hook Clue (for Mystery mode)
table.insert(State.connections, Remotes.Clue.OnClientEvent:Connect(function(data)
    if type(data) ~= "table" then return end
    local kind = tostring(data.kind)
    local text = data.text
    if kind == "continent" then
        State.clues.continent = tostring(text)
    elseif kind == "island" then
        State.clues.island = true
    elseif kind == "neighbours" then
        local list = {}
        for part in string.gmatch(tostring(text), "[^|]+") do
            local c = ByName[norm(part)]
            if c then
                table.insert(list, c.id)
            end
        end
        State.clues.neighbours = list
    elseif kind == "capital" then
        State.clues.capital = tostring(text)
        local c = ByCapital[norm(tostring(text))]
        if c then
            State.targets = { c }
            renderHighlights(true)
            return
        end
    elseif kind == "letter" then
        State.clues.letter = tostring(text)
    elseif kind == "flag" then
        State.clues.flag = tostring(text)
        local c = ByIso[string.upper(tostring(text))]
        if c then
            State.targets = { c }
            renderHighlights(true)
            return
        end
    end
    State.targets = solveMystery()
    renderHighlights(#State.targets <= 2)
end))

-- Hook RoundReveal to cache shapes and clear markers
table.insert(State.connections, Remotes.RoundReveal.OnClientEvent:Connect(function(data)
    if type(data) == "table" then
        if type(data.shape) == "table" and data.name then
            local c = ByName[norm(data.name)] or (data.iso and ByIso[string.upper(tostring(data.iso))])
            if c then
                ShapeCache[c.id] = data.shape
            end
            ShapeCache[norm(data.name)] = data.shape
        end
    end
    State.lastKey = ""
    State.targets = {}
    clearHighlights()
    TargetLabel.Text = "Round Ended"
end))

table.insert(State.connections, Remotes.MatchResult.OnClientEvent:Connect(function()
    State.lastKey = ""
    State.targets = {}
    clearHighlights()
    TargetLabel.Text = "Match Finished"
end))

table.insert(State.connections, Remotes.MatchClosed.OnClientEvent:Connect(function()
    State.lastKey = ""
    State.targets = {}
    clearHighlights()
    TargetLabel.Text = "Waiting for round..."
end))

-- Continuous background sync (polls MatchClient upvalues & Banner every 0.25s so it NEVER misses a round!)
local lastPoll = 0
table.insert(State.connections, RunService.RenderStepped:Connect(function()
    local t = os.clock()
    local pulse = (math.sin(t * 7) + 1) * 0.5
    local size = 40 + pulse * 28
    for _, m in ipairs(State.markers) do
        local gui = m.gui
        if gui and gui.Parent then
            local outer = gui:FindFirstChild("OuterRing")
            if outer then
                outer.Size = UDim2.fromOffset(size, size)
            end
        end
    end

    if t - lastPoll >= 0.25 then
        lastPoll = t
        local liveData, livePhase = getLiveRoundState()
        if livePhase == "Round" or livePhase == "Locked" then
            if liveData then
                local key = string.format("%s|%s|%s|%s|%s",
                    tostring(liveData.round or 0),
                    tostring(liveData.mode or ""),
                    tostring(liveData.name or ""),
                    tostring(liveData.name2 or ""),
                    tostring(liveData.iso or "")
                )
                if key ~= State.lastKey or (#State.targets > 0 and #State.markers == 0) then
                    processRoundData(liveData)
                end
            end
            if #State.targets == 0 then
                inspectBannerFallback()
            end
        end
    end
end))

-- UI Buttons & Hotkeys
PinBtn.Activated:Connect(function()
    pinTargets(false)
end)

AutoPinBtn.Activated:Connect(function()
    State.autoPin = not State.autoPin
    AutoPinBtn.Text = State.autoPin and "AutoPin: ON" or "AutoPin: OFF"
    AutoPinBtn.BackgroundColor3 = State.autoPin and Color3.fromRGB(0, 175, 95) or Color3.fromRGB(45, 50, 70)
    if State.autoPin and #State.targets > 0 then
        pinTargets(true)
    end
end)

ZoomBtn.Activated:Connect(function()
    State.autoZoom = not State.autoZoom
    ZoomBtn.Text = State.autoZoom and "Zoom: ON" or "Zoom: OFF"
    ZoomBtn.BackgroundColor3 = State.autoZoom and Color3.fromRGB(35, 110, 175) or Color3.fromRGB(45, 50, 70)
end)

table.insert(State.connections, UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.F then
        pinTargets(false)
    elseif input.KeyCode == Enum.KeyCode.RightControl then
        State.enabled = not State.enabled
        TitleLabel.Text = State.enabled and "yDx Country Highlighter [ESP ON]" or "yDx Country Highlighter [ESP OFF]"
        renderHighlights(false)
    end
end))

-- Immediate sync on startup
task.defer(function()
    local liveData = getLiveRoundState()
    if liveData then
        processRoundData(liveData)
    end
    if #State.targets == 0 then
        inspectBannerFallback()
    end
end)

if getgenv then
    getgenv()._YDX_COUNTRY_CLEANUP = function()
        clearHighlights()
        for _, c in ipairs(State.connections) do
            pcall(function() c:Disconnect() end)
        end
        pcall(function() ScreenGui:Destroy() end)
    end
end
