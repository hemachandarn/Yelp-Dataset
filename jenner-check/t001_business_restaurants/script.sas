LIBNAME yelp '.';

/* sample of yelp_business.csv standing in for the PROC IMPORT of the full file */
DATA YELP.business;
	length business_id $6 name $20 address $20 neighborhood $10 city $12 state $3 postal_code $7 categories $80;
	infile datalines dlm='|' dsd;
	input business_id $ name $ address $ neighborhood $ city $ state $ postal_code $ stars review_count is_open categories $;
datalines;
b001|Joes Diner|1 Main St||Phoenix|AZ|85001|4.0|120|1|Restaurants;Diners;Breakfast
b002|Sushi Go|2 Oak Ave||Toronto|ON|M5V1A1|4.5|300|1|Restaurants;Sushi Bars;Japanese
b003|Cuts Barber|3 Pine Rd||Las Vegas|NV|89101|3.5|20|0|Barbers;Beauty
b004|Taco Hut|4 Elm St||Phoenix|AZ|85001|3.0|45|0|Restaurants;Mexican
b005|Pizza Place|5 Ash St||Charlotte|NC|28201|4.0|210|1|Restaurants;Pizza;Italian;Bars
b006|Bank One|6 Fir St||Pittsburgh|PA|15201|2.5|8|1|Banks;Financial Services
b007|Poutine Palace|7 Rue St||Montreal|QC|H2X1Y4|4.5|98|1|Restaurants;Canadian;Fast Food;Poutineries
b008|Burger Barn|8 Bay Dr||Cleveland|OH|44101|3.5|75|1|Restaurants;Burgers;American;Bars;Nightlife
b009|Pub Edinburgh|9 High St||Edinburgh|EDH|EH11|4.0|60|1|Restaurants;Pubs
b010|Gym Zone|10 Elm St||Las Vegas|NV|89101|4.0|33|1|Gyms;Fitness
b011|Wok Express|11 Oak Ave||Toronto|ON|M5V1A2|3.5|150|0|Restaurants;Chinese
b012|Steak House|12 Pine Rd||Las Vegas|NV|89102|4.5|500|1|Restaurants;Steakhouses;American;Nightlife;Bars
;
RUN;

DATA YELP.business; SET YELP.business;
	drop address neighborhood;
RUN;

PROC CONTENTS DATA=YELP.business; 
RUN;

PROC FREQ DATA = YELP.business ORDER= freq;
	table state;
RUN;

DATA YELP.business2one; SET YELP.business;
		categorycount = countw(categories, ";");
RUN;

PROC FREQ DATA = YELP.business2one;
 table categorycount;
RUN;

DATA YELP.business2two; SET YELP.business;
	category1 = scan(categories, 1, ';');
	category2 = scan(categories, 2, ';');
	category3 = scan(categories, 3, ';');
	category4 = scan(categories, 4, ';');
	category5 = scan(categories, 5, ';');
RUN;

PROC FREQ data = YELP.business2two ORDER= freq;
	tables category1 category2 category3 category4 category5;
RUN;

data YELP.business3; set YELP.business;
	if index(categories, 'Restaurants');
	categorycount = countw(categories, ";");
RUN;

PROC FREQ DATA = YELP.business3 ORDER= freq;
	table state;
RUN;

PROC FREQ DATA = YELP.business3;
	table categorycount;
RUN;

DATA YELP.business4; set YELP.business3;
IF state IN ("ON", "AZ", "NV", "QC", "OH", "NC" ,"PA");
RUN;

PROC FREQ DATA = YELP.business4;
TABLES stars * is_open;
RUN;
