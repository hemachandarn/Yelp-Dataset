LIBNAME yelp '.';

/* mock stand-in for YELP.business4, the restaurant subset built from yelp_business.csv */
DATA YELP.business4;
	length business_id $6 name $12 city $10 state $3 postal_code $6 categories $40;
	do i = 1 to 60;
		business_id = cats('b', put(i, z3.));
		name = cats('Rest', i);
		city = 'Phoenix'; state = 'AZ';
		postal_code = cats('85', put(mod(i, 5) + 1, z3.));
		latitude = 33.4 + mod(i, 7) / 100;
		longitude = -112.0 - mod(i, 11) / 100;
		stars = 1 + mod(i * 3, 9) / 2;
		review_count = 5 + mod(i * 37, 180);
		is_open = (mod(i * 7, 10) < 3 + (stars >= 3) * 4);
		categories = 'Restaurants;American';
		categorycount = 2;
		output;
	end;
	drop i;
RUN;

PROC SQL; 
CREATE TABLE YELP.ZIPDENSITY 
AS 
SELECT BUSINESS4.postal_code, COUNT(BUSINESS4.business_id)
AS bus_count 
FROM YELP.BUSINESS4 BUSINESS4 
GROUP BY BUSINESS4.postal_code 
ORDER BY bus_count DESC; 
QUIT;

PROC SQL; 
CREATE TABLE YELP.LOGIT 
AS 
SELECT BUSINESS4.business_id, BUSINESS4.name, BUSINESS4.city, BUSINESS4.state, BUSINESS4.postal_code, BUSINESS4.latitude, BUSINESS4.longitude, BUSINESS4.stars, BUSINESS4.review_count, BUSINESS4.is_open, BUSINESS4.categories, BUSINESS4.categorycount, ZIPDENSITY.bus_count 
FROM YELP.BUSINESS4 BUSINESS4 
LEFT JOIN YELP.ZIPDENSITY ZIPDENSITY 
ON 
   ( BUSINESS4.postal_code = ZIPDENSITY.postal_code ) ; 
QUIT;

ods noproctitle;
ods graphics / imagemap=on;

proc logistic data=YELP.LOGIT;
	model is_open(event='1')=stars review_count bus_count / link=logit 
		technique=fisher;
run;

ods graphics / reset width=6.4in height=4.8in imagemap;

proc sgplot data=YELP.BUSINESS4;
	histogram stars / scale=count nbins=10;
	density stars;
	yaxis grid;
run;

ods graphics / reset;
