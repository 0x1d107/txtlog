#!/bin/env python
# @desc Android emulator fake gps track player 
import os,sys
from lxml import etree
from telnetlib import Telnet
from time import sleep
from math import *
from dateutil.parser import parse as parse_date
import math
tl = Telnet('127.0.0.1',5554)
def read():
    resp = tl.read_until(b'OK').decode('utf-8')
    #print(resp)
    return resp
def send(msg):
    #print(msg)
    tl.write(msg.encode('utf-8'))
def get_pressure_at(altitude):
    p0 = 101325
    g = 9.80665
    R = 8.3144598
    M = 0.0289644
    T = 293.15
    return p0*math.exp(-g*M*altitude/R/T) / 100 # HectoPascals !
read()
with open(os.path.expanduser('~/.emulator_console_auth_token')) as tok:
    send(f"auth {tok.read()}\r\n")
read()
filename = 'route.gpx'
route = etree.parse(filename)
last_time =0 
send("sensor get acceleration\r\n")
a_x,a_y,a_z = tuple(float(x) for x in read().split()[2].split(':'))
print("gravity:",a_y)


def jerk(seconds):
    dt = .03
    frq = 12
    for i in range(int(seconds/dt+.5)):
        new_acc = a_y + 5*sin(i*pi*2/frq)
        acc = ":".join(str(x) for x in (a_x,new_acc,a_z))
        send(f"sensor set acceleration {acc}\r\n")
        read()
        sleep(dt)
track_speed = 1
try:
    for i,trackpoint in enumerate(route.iterfind('.//{*}trkpt')):
        lon,lat = trackpoint.get('lon'),trackpoint.get('lat')
        elevation = float(trackpoint.find('{*}ele').text)
        time = parse_date(trackpoint.find('{*}time').text).timestamp()
        pressure = get_pressure_at(elevation)
        if last_time:
            #sleep(time-last_time)
            jerk((time-last_time)/track_speed)
        send(f"geo fix {lon} {lat} {elevation} 10\r\n")
        read()
        send(f"sensor set pressure {pressure}\r\n")
        print(f"#{i} Position {lat} {lon} {elevation} {pressure} hPa")
        read()
        last_time=time
finally:
    acc = ":".join(str(x) for x in (a_x,a_y,a_z))
    send(f"sensor set acceleration {acc}\r\n")
    read()
