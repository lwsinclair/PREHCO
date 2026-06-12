/* PREHCO Frailty - Grip Strength Categorization
   Adapted from: Prehco fraility code 1.20.2021 trb - gripstrength.sas
   External LIBNAME HOME replaced with inline DATALINES mock data.
   Applies Fried frailty criteria for grip strength weakness by sex/BMI category,
   plus chair stand time (GETUP) thresholds. */

/* Mock data matching variables used in the frailty grip script:
   WOM_GENDER (0=men, 1=women), BMI2 (wave 2 BMI), GRIP_1_W2 (wave 2 grip kg),
   GETUP_W1 / GETUP_W2 (chair stand time seconds) */
DATA PREHCODATAREDUCED01202021;
  INPUT CASEID WOM_GENDER BMI2 GRIP_1_W2 GETUP_W1 GETUP_W2;
  DATALINES;
10001  0  22.1  31.0  8.2  7.8
10002  1  21.5  15.0  10.5  11.2
10003  0  25.3  29.0  6.5  6.0
10004  1  24.8  17.5  9.1  8.8
10005  0  27.2  28.0  11.0  10.5
10006  1  28.5  19.0  7.5  8.0
10007  0  31.0  30.0  12.5  13.0
10008  1  30.1  20.5  5.5  6.2
10009  0  23.5  25.0  9.8  9.5
10010  1  25.8  16.0  13.5  14.0
10011  0  24.5  32.0  7.0  7.5
10012  1  22.8  18.0  8.5  9.0
10013  0  26.8  29.5  6.8  7.2
10014  1  29.0  22.0  10.2  11.5
10015  0  28.8  33.0  8.0  8.5
;
RUN;

/* Apply the grip strength frailty categorization from the original script.
   Thresholds follow the Fried frailty phenotype (Fried et al. 2001),
   stratified by sex and BMI quartile as implemented in the PREHCO study. */
DATA PREHCODATAREDUCED01212021;
  SET PREHCODATAREDUCED01202021;

  GRIP_1_W2CAT = .;

  /* Men: thresholds by BMI category */
  IF WOM_GENDER = 0 AND BMI2 LE 24 AND GRIP_1_W2 <29 THEN GRIP_1_W2CAT = 1;
  IF WOM_GENDER = 0 AND BMI2 LE 24 AND GRIP_1_W2 GE 29 THEN GRIP_1_W2CAT = 0;

  IF WOM_GENDER = 0 AND (24.1<BMI2<26.1) AND GRIP_1_W2 <30 THEN GRIP_1_W2CAT = 1;
  IF WOM_GENDER = 0 AND (24.1<BMI2<26.1) AND GRIP_1_W2 GE 30 THEN GRIP_1_W2CAT = 0;

  IF WOM_GENDER = 0 AND (26 <BMI2<28) AND GRIP_1_W2 <30 THEN GRIP_1_W2CAT = 1;
  IF WOM_GENDER = 0 AND (26 <BMI2<28) AND GRIP_1_W2 GE 30 THEN GRIP_1_W2CAT = 0;

  IF WOM_GENDER = 0 AND BMI2 GE 28 AND GRIP_1_W2 <32 THEN GRIP_1_W2CAT = 1;
  IF WOM_GENDER = 0 AND BMI2 GE 28 AND GRIP_1_W2 GE 32 THEN GRIP_1_W2CAT = 0;

  /* Women: thresholds by BMI category */
  IF WOM_GENDER = 1 AND BMI2 LE 23 AND GRIP_1_W2 <17 THEN GRIP_1_W2CAT = 1;
  IF WOM_GENDER = 1 AND BMI2 LE 23 AND GRIP_1_W2 GE 17 THEN GRIP_1_W2CAT = 0;

  IF WOM_GENDER = 1 AND (23<BMI2<26.1) AND GRIP_1_W2 <17.3 THEN GRIP_1_W2CAT = 1;
  IF WOM_GENDER = 1 AND (23<BMI2<26.1) AND GRIP_1_W2 GE 17.3 THEN GRIP_1_W2CAT = 0;

  IF WOM_GENDER = 1 AND (26<BMI2<30) AND GRIP_1_W2 <18 THEN GRIP_1_W2CAT = 1;
  IF WOM_GENDER = 1 AND (26<BMI2<30) AND GRIP_1_W2 GE 18 THEN GRIP_1_W2CAT = 0;

  IF WOM_GENDER = 1 AND BMI2 GE 29 AND GRIP_1_W2 <21 THEN GRIP_1_W2CAT = 1;
  IF WOM_GENDER = 1 AND BMI2 GE 29 AND GRIP_1_W2 GE 21 THEN GRIP_1_W2CAT = 0;

  /* Chair stand time: threshold at 9 seconds (slow = frailty indicator) */
  GETUP_W1CAT = .;
  IF GETUP_W1 GE 9 THEN GETUP_W1CAT = 1;
  ELSE IF GETUP_W1 < 9 THEN GETUP_W1CAT = 0;

  GETUP_W2CAT = .;
  IF GETUP_W2 GE 9 THEN GETUP_W2CAT = 1;
  ELSE IF GETUP_W2 < 9 THEN GETUP_W2CAT = 0;

RUN;

/* Frequency of frailty indicators */
PROC FREQ DATA=PREHCODATAREDUCED01212021;
  TABLES WOM_GENDER * GRIP_1_W2CAT / NOROW NOCOL NOPERCENT;
  TABLES GETUP_W1CAT GETUP_W2CAT;
RUN;

/* Means of grip strength and chair stand time by frailty category */
PROC MEANS DATA=PREHCODATAREDUCED01212021 N MEAN STD MIN MAX;
  CLASS WOM_GENDER;
  VAR BMI2 GRIP_1_W2 GETUP_W1 GETUP_W2;
RUN;
