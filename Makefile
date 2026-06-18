all : flash

TARGET:=main
TARGET_MCU?=CH32V003

# Fallback to the local directory 'ch32fun' if CH32FUN is not in the environment
CH32FUN ?= ch32fun

include $(CH32FUN)/ch32fun.mk

flash : cv_flash
clean : cv_clean
