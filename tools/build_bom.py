"""Build the planning workbook. Requires openpyxl."""
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.datavalidation import DataValidation

w = Workbook()
a = w.active
a.title = 'Inputs'
for row in [
    ['Input', 'Value', 'Unit / status'],
    ['Shelf levels N', 4, 'Example only'],
    ['Lanes per level M', 9, 'Example only; total across cabinet'],
    ['Door switches', 3, 'Model has 3 doors'],
    ['Glide packs of 6', 2, 'Example: one 9-lane glide per level'],
    ['Glide pack price', 199.99, 'USD/6-pack; source 2026-11-30; verify'],
    ['Labor hours', 'QUOTE REQUIRED', 'Hours; enter quote or 0 if confirmed'],
    ['Labor rate', 'QUOTE REQUIRED', 'USD/hour; enter quote or 0 if confirmed'],
    ['Tax fraction', 'QUOTE REQUIRED', 'Fraction; enter rate or 0 if confirmed'],
    ['Shipping', 'QUOTE REQUIRED', 'USD; enter quote or 0 if confirmed'],
    ['Contingency fraction', 0.20, 'Applied to hardware subtotal'],
    ['Instrumented glides', 4, 'Example only; count all glides'],
    ['Max lanes per glide', 9, 'Example; used to size each glide mux'],
]: a.append(row)
items = [
# item, unit price, fixed, mobile, weight, source
('9-lane glide pack, 6 units', '=Inputs!B6', '=Inputs!B5', '=Inputs!B5', '=Inputs!B5', 'https://displaytechnologies.com/sku/VISINVEAU'),
('VL53L5CX breakout', 19.95, '=Inputs!B2*Inputs!B3', '=Inputs!B3', 0, 'https://www.adafruit.com/product/6503'),
('TCA9548A mux', 6.95, '=ROUNDUP(Inputs!B2*Inputs!B3/8,0)', '=ROUNDUP(Inputs!B3/8,0)', 0, 'https://www.adafruit.com/product/2717'),
('ESP32-S3 controller', 17.50, '=ROUNDUP(ROUNDUP(Inputs!B2*Inputs!B3/8,0)/8,0)', '=1', '=ROUNDUP(Inputs!B2*Inputs!B3/8,0)', 'https://www.adafruit.com/product/5323'),
('Door contact', 'QUOTE REQUIRED', '=Inputs!B4', '=Inputs!B4', '=Inputs!B4', 'https://www.adafruit.com/product/375'),
('5 V power supply', 'QUOTE REQUIRED', '=ROUNDUP(ROUNDUP(Inputs!B2*Inputs!B3/8,0)/8,0)', 1, '=ROUNDUP(Inputs!B2*Inputs!B3/8,0)', 'https://www.adafruit.com/product/4298'),
('Load cell, one per lane', 'QUOTE REQUIRED', 0, 0, '=Inputs!B2*Inputs!B3', 'https://www.sparkfun.com/load-cell-5kg-straight-bar-tal220b.html'),
('HX711 amplifier, one per lane', 4.95, 0, 0, '=Inputs!B2*Inputs!B3', 'https://www.sparkfun.com/sparkfun-load-cell-amplifier-hx711.html'),
('Optical cable per sensor', 'QUOTE REQUIRED', '=Inputs!B2*Inputs!B3', '=Inputs!B3', 0, 'https://www.adafruit.com/product/5384'),
('Wire and connectors allowance', 'QUOTE REQUIRED', 1, 1, 1, 'Allowance; quote required'),
('External enclosure and fusing allowance', 'QUOTE REQUIRED', '=ROUNDUP(ROUNDUP(Inputs!B2*Inputs!B3/8,0)/8,0)', 1, '=ROUNDUP(Inputs!B2*Inputs!B3/8,0)', 'Allowance; quote required'),
('Print material and fasteners allowance', 'QUOTE REQUIRED', 1, 1, 1, 'Allowance; quote required'),
('Manual rail, stops and locks allowance', 'QUOTE REQUIRED', 0, 1, 0, 'Allowance; quote required'),
('Load platforms and overload stops allowance', 'QUOTE REQUIRED', 0, 0, '=Inputs!B2*Inputs!B3', 'Allowance per lane; quote required'),
('Glide bar clips and mounts, per glide', 'QUOTE REQUIRED', 0, 0, 0, 'Planning allowance; validate fit and quote'),
('Removable cable connection, per glide', 'QUOTE REQUIRED', 0, 0, 0, 'Planning allowance; select cold and wet rated parts'),
]
s=w.create_sheet('BOM')
s.append(['Part / allowance','Unit USD','Wall qty','Moving qty','Weight qty','Wall USD','Moving USD','Weight USD','Glide qty','Glide USD','Source'])
for i,(name,price,q1,q2,q3,link) in enumerate(items,2):
    if name in ('Glide bar clips and mounts, per glide', 'Removable cable connection, per glide'):
        q4 = '=Inputs!B12'
    elif name == 'TCA9548A mux':
        q4 = '=Inputs!B12*ROUNDUP(Inputs!B13/8,0)'
    elif name in ('ESP32-S3 controller', '5 V power supply', 'External enclosure and fusing allowance'):
        q4 = '=ROUNDUP(Inputs!B12*ROUNDUP(Inputs!B13/8,0)/8,0)'
    else:
        q4 = q1
    s.append([name,price,q1,q2,q3,f'=IF(C{i}=0,0,IF(ISNUMBER(B{i}),B{i}*C{i},"QUOTE REQUIRED"))',f'=IF(D{i}=0,0,IF(ISNUMBER(B{i}),B{i}*D{i},"QUOTE REQUIRED"))',f'=IF(E{i}=0,0,IF(ISNUMBER(B{i}),B{i}*E{i},"QUOTE REQUIRED"))',q4,f'=IF(I{i}=0,0,IF(ISNUMBER(B{i}),B{i}*I{i},"QUOTE REQUIRED"))',link])
r=len(items)+2
s.append(['Known hardware subtotal (partial)',None,None,None,None,f'=SUM(F2:F{r-1})',f'=SUM(G2:G{r-1})',f'=SUM(H2:H{r-1})',None,f'=SUM(J2:J{r-1})'])
s.append(['Contingency on hardware',None,None,None,None,f'=F{r}*Inputs!B11',f'=G{r}*Inputs!B11',f'=H{r}*Inputs!B11',None,f'=J{r}*Inputs!B11'])
s.append(['Tax on hardware',None,None,None,None,f'=IF(ISNUMBER(Inputs!B9),F{r}*Inputs!B9,"QUOTE REQUIRED")',f'=IF(ISNUMBER(Inputs!B9),G{r}*Inputs!B9,"QUOTE REQUIRED")',f'=IF(ISNUMBER(Inputs!B9),H{r}*Inputs!B9,"QUOTE REQUIRED")',None,f'=IF(ISNUMBER(Inputs!B9),J{r}*Inputs!B9,"QUOTE REQUIRED")'])
s.append(['Shipping and labor',None,None,None,None,'=IF(AND(ISNUMBER(Inputs!B10),ISNUMBER(Inputs!B7),ISNUMBER(Inputs!B8)),Inputs!B10+Inputs!B7*Inputs!B8,"QUOTE REQUIRED")','=IF(AND(ISNUMBER(Inputs!B10),ISNUMBER(Inputs!B7),ISNUMBER(Inputs!B8)),Inputs!B10+Inputs!B7*Inputs!B8,"QUOTE REQUIRED")','=IF(AND(ISNUMBER(Inputs!B10),ISNUMBER(Inputs!B7),ISNUMBER(Inputs!B8)),Inputs!B10+Inputs!B7*Inputs!B8,"QUOTE REQUIRED")',None,'=IF(AND(ISNUMBER(Inputs!B10),ISNUMBER(Inputs!B7),ISNUMBER(Inputs!B8)),Inputs!B10+Inputs!B7*Inputs!B8,"QUOTE REQUIRED")'])
s.append(['Total; incomplete until quotes entered',None,None,None,None,f'=IF(OR(COUNTIF(F2:F{r-1},"QUOTE REQUIRED")>0,COUNT(F{r}:F{r+3})<4),"INCOMPLETE",SUM(F{r}:F{r+3}))',f'=IF(OR(COUNTIF(G2:G{r-1},"QUOTE REQUIRED")>0,COUNT(G{r}:G{r+3})<4),"INCOMPLETE",SUM(G{r}:G{r+3}))',f'=IF(OR(COUNTIF(H2:H{r-1},"QUOTE REQUIRED")>0,COUNT(H{r}:H{r+3})<4),"INCOMPLETE",SUM(H{r}:H{r+3}))',None,f'=IF(OR(COUNTIF(J2:J{r-1},"QUOTE REQUIRED")>0,COUNT(J{r}:J{r+3})<4),"INCOMPLETE",SUM(J{r}:J{r+3}))'])
s.append(['WARNING: QUOTE REQUIRED means unknown, not free. Partial subtotals are not budgets. See docs/bom.md.'])
for sheet in w:
    sheet.freeze_panes='B2'
    for cell in sheet[1]:
        cell.font=Font(bold=True,color='FFFFFF'); cell.fill=PatternFill('solid',fgColor='24536A')
    sheet.column_dimensions['A'].width=44
    for col in range(2,sheet.max_column+1): sheet.column_dimensions[get_column_letter(col)].width=19
s.column_dimensions['K'].width=65
auto = DataValidation(type='decimal',operator='greaterThanOrEqual',formula1=0); auto.error='Enter a value of zero or more.'; auto.errorTitle='Invalid value'; auto.showErrorMessage=True
a.add_data_validation(auto); auto.add('B2:B13')
w.calculation.fullCalcOnLoad=True
w.save('alternative_bom.xlsx')
