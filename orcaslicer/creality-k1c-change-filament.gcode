; Change filament G-code for the Creality K1C (single extruder, manual filament change).
; Paste this whole file into OrcaSlicer: Printer settings > Machine G-code > Change filament G-code.
;
; The stock profile does not pause for a swap. This code does, and keeps the tapping on the printer's
; screen to a minimum by unloading the old filament and purging by itself.
;
; At each pause:
;   1. Pull the old filament out (it is already free of the extruder gears).
;   2. Push the new filament in while pressing Extrude, until it comes out of the nozzle.
;   3. Press Resume.
; After the print, remove the purge blobs from the back-left corner of the plate.

G2 Z{z_after_toolchange + 0.4} I0.86 J0.86 P1 F10000
                                         ; small spiral up, 0.4 mm off the print
G91                                      ; switch to relative moves (move BY an amount)
G1 Z10 F600                              ; lower the bed 10 mm so the nozzle clears the print
G90                                      ; switch back to absolute moves (move TO a position)
G1 X{5 + 20 * next_extruder} Y217 F30000 ; go to the back-left corner: X5 for filament 1, X25 for
                                         ; filament 2, so the blobs do not pile up
G1 E5 F300                               ; push 5 mm of filament to soften the tip
G1 E-45 F1800                            ; pull the filament 45 mm back, out of the hotend
G1 E-45 F1800                            ; pull 45 mm more, out of the extruder gears
SET_IDLE_TIMEOUT TIMEOUT=3600            ; keep motors and heaters on for up to 1 hour while paused
                                         ; next line: show a message on the screen, if it supports
                                         ; one (kept on its own, so the comment is not shown as part
                                         ; of it)

M117 Load filament {next_extruder + 1}, then Resume
PAUSE                                    ; wait for you: swap the filament, then press Resume
                                         ; next line: clear the message
M117

G1 E40 F300                              ; purge 40 mm to clear the old color
G1 E-0.8 F2400                           ; pull back 0.8 mm so it does not drip on the way back
G1 Y195 F12000                           ; move forward, off the purge blob
G1 Z{z_after_toolchange} F600            ; raise the bed back to the exact layer height
