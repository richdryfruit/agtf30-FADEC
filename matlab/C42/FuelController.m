% Run OpenC42 first.
assert(bdIsLoaded('AGTF30_G36_Labeled'),'Run OpenC42 first.')
open_system(getfullname(Simulink.ID.getHandle('AGTF30_G36_Labeled:1193')),'window')
open_system(getfullname(Simulink.ID.getHandle('AGTF30_G36_Labeled:1225')),'window')
