#!/bin/bash

# script to copy new XFree86 binary

mv $1/bin/XFree86 $1/bin/XFree86.old
cp -p extras/XFree86 $1/bin/XFree86
