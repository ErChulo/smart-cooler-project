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
    ['Labor hours', 0, 'Enter quote; excluded until set'],
    ['Labor rate', 0, 'USD/hour; excluded until set'],
    ['Tax fraction', 0, 'Enter local rate'],
    ['Shipping', 0, 'USD; enter quote'],
    ['Contingency fraction', 0.20, 'Applied to hardware subtotal'],
    ['Instrumented glides', 4, 'Example only; count all glides'],
    ['Max lanes per glide', 9, 'Example; used to size each glide mux'],
]: a.append(row)
items = [
# item, unit price, fixed, mobile, weight, source
('9-lane glide pack, 6 units', '=Inputs!B6', '=Inputs!B5', '=Inputs!B5', '=Inputs!B5', 'https://shop.display-technologies.com/products/20oz-visi-slide-9-wide'),
('VL53L5CX breakout', 30, '=Inputs!B2*Inputs!B3', '=Inputs!B3', 0, 'https://www.adafruit.com/product/5425'),
('TCA9548A mux', 7, '=ROUNDUP(Inputs!B2*Inputs!B3/8,0)', '=ROUNDUP(Inputs!B3/8,0)', 0, 'https://www.adafruit.com/product/2717'),
('ESP32-S3 controller', 20, '=ROUNDUP(ROUNDUP(Inputs!B2*Inputs!B3/8,0)/8,0)', '=1', '=ROUNDUP(Inputs!B2*Inputs!B3/8,0)', 'https://www.adafruit.com/product/5312'),
('Door contact', 4, '=Inputs!B4', '=Inputs!B4', '=Inputs!B4', 'https://www.adafruit.com/product/375'),
('5 V power supply', 15, '=ROUNDUP(ROUNDUP(Inputs!B2*Inputs!B3/8,0)/8,0)', 1, '=ROUNDUP(Inputs!B2*Inputs!B3/8,0)', 'https://www.adafruit.com/product/4298'),
('Load cell, one per lane', 10, 0, 0, '=Inputs!B2*Inputs!B3', 'https://www.sparkfun.com/load-cell-5kg-straight-bar-talon.html'),
('HX711 amplifier, one per lane', 6, 0, 0, '=Inputs!B2*Inputs!B3', 'https://www.sparkfun.com/sparkfun-load-cell-amplifier-hx711.html'),
('Optical cable per sensor', 2, '=Inputs!B2*Inputs!B3', '=Inputs!B3', 0, 'https://www.adafruit.com/product/4397'),
('Wire and connectors allowance', 45, 1, 1, 1, 'Allowance; quote required'),
('External enclosure and fusing allowance', 35, '=ROUNDUP(ROUNDUP(Inputs!B2*Inputs!B3/8,0)/8,0)', 1, '=ROUNDUP(Inputs!B2*Inputs!B3/8,0)', 'Allowance; quote required'),
('Print material and fasteners allowance', 45, 1, 1, 1, 'Allowance; quote required'),
('Manual rail, stops and locks allowance', 80, 0, 1, 0, 'Allowance; quote required'),
('Load platforms and overload stops allowance', 8, 0, 0, '=Inputs!B2*Inputs!B3', 'Allowance per lane; quote required'),
('Glide bar clips and mounts, per glide', 8, 0, 0, 0, 'Planning allowance; validate fit and quote'),
('Removable cable connection, per glide', 6, 0, 0, 0, 'Planning allowance; select cold and wet rated parts'),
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
    s.append([name,price,q1,q2,q3,f'=B{i}*C{i}',f'=B{i}*D{i}',f'=B{i}*E{i}',q4,f'=B{i}*I{i}',link])
r=len(items)+2
s.append(['Hardware subtotal',None,None,None,None,f'=SUM(F2:F{r-1})',f'=SUM(G2:G{r-1})',f'=SUM(H2:H{r-1})',None,f'=SUM(J2:J{r-1})'])
s.append(['Contingency on hardware',None,None,None,None,f'=F{r}*Inputs!B11',f'=G{r}*Inputs!B11',f'=H{r}*Inputs!B11',None,f'=J{r}*Inputs!B11'])
s.append(['Tax on hardware',None,None,None,None,f'=F{r}*Inputs!B9',f'=G{r}*Inputs!B9',f'=H{r}*Inputs!B9',None,f'=J{r}*Inputs!B9'])
s.append(['Shipping and labor',None,None,None,None,'=Inputs!B10+Inputs!B7*Inputs!B8','=Inputs!B10+Inputs!B7*Inputs!B8','=Inputs!B10+Inputs!B7*Inputs!B8',None,'=Inputs!B10+Inputs!B7*Inputs!B8'])
s.append(['Total; incomplete until quotes entered',None,None,None,None,f'=SUM(F{r}:F{r+3})',f'=SUM(G{r}:G{r+3})',f'=SUM(H{r}:H{r+3})',None,f'=SUM(J{r}:J{r+3})'])
s.append(['WARNING: Glide price is a dated listing. Tax, labor and shipping start at zero. Enter quotes. Other prices are allowances.'])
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
