Music_ManBehindTree_Ch1_sub_0:
	note E_, 4
	note D#, 4
	note B_, 4
	note F#, 4
	note A_, 4
	note G_, 4
	rest 4
	note F#, 4
	note G_, 4
	rest 12
	note D_, 4
	note C#, 4
	note A_, 4
	note E_, 4
	note G_, 4
	note F_, 4
	rest 4
	note E_, 4
	note F_, 4
	sound_ret

Music_ManBehindTree_Ch1::
	tempo 148
	note_type 12, 0, 0
	rest 4
	vibrato 0, 0, 0
	duty_cycle 2
	note_type 12, 13, 3
	octave 4
.mainloop:
	sound_call Music_ManBehindTree_Ch1_sub_0
	rest 12
	sound_call Music_ManBehindTree_Ch1_sub_0
	rest 12
	sound_loop 0, .mainloop

Music_ManBehindTree_Ch2_sub_0:
	note E_, 4
	note D#, 4
	note B_, 4
	note F#, 4
	note A_, 4
	note G_, 4
	rest 4
	note F#, 4
	note G_, 4
	rest 12
	note D_, 4
	note C#, 4
	note A_, 4
	note E_, 4
	note G_, 4
	note F_, 4
	rest 4
	note E_, 4
	note F_, 4
	sound_ret

Music_ManBehindTree_Ch2::
	note_type 12, 0, 0
	rest 8
	vibrato 0, 0, 0
	duty_cycle 0
	note_type 12, 6, 3
	octave 4
.mainloop:
	sound_call Music_ManBehindTree_Ch2_sub_0
	rest 12
	sound_call Music_ManBehindTree_Ch2_sub_0
	rest 12
	sound_loop 0, .mainloop

Music_ManBehindTree_Ch3_sub_0:
	note G_, 4
	rest 4
	note C_, 4
	note G_, 4
	rest 4
	note C_, 4
	note G_, 4
	rest 4
	note C_, 4
	note G_, 4
	rest 4
	octave 2
	note A#, 4
	octave 3
	note F_, 4
	rest 4
	octave 2
	note A#, 4
	octave 3
	note F_, 4
	rest 4
	octave 2
	note A#, 4
	octave 3
	note F_, 4
	rest 4
	octave 2
	note A#, 4
	octave 3
	note F_, 4
	sound_ret

Music_ManBehindTree_Ch3::
	vibrato 0, 0, 0
	note_type 12, 1, 2
	octave 3
.mainloop:
	note C_, 4
	sound_call Music_ManBehindTree_Ch3_sub_0
	rest 4
	note C_, 4
	sound_call Music_ManBehindTree_Ch3_sub_0
	rest 4
	sound_loop 0, .mainloop

Music_ManBehindTree_Ch4::
	sound_ret
