Rem
Baddie type for enemy entities
EndRem

Type Baddie
	Field x#,y#,frame#,total_frames#
	Field image:TImage
	Field dir# = 1
	Field speed:Float = BADDIE_BASE_SPEED
	Field xs#, ys#

	Method Update()
		If frame = total_frames-1 Then dir = -1
		If frame = 0 Then dir = 1
		frame:+dir

		ys = ys + speed
		x = x + xs
		y = y - ys

		If y < 0
			BaddieList.remove(Self)
			MainPlayer.missed:+1
		EndIf

	EndMethod

	Method Draw()
		SetScale BADDIE_SCALE, BADDIE_SCALE
		DrawImage image, x, y, frame
		CollideImage image, x, y, 0, 0, 1
		SetScale 1,1
	EndMethod

	Function Create:Baddie(x#,y#,image:TImage,frames#)
		Local b:Baddie = New Baddie
		b.x= x
		b.y= y
		b.xs = Rand(0,1)
		b.ys = Rand(0,1)
		b.frame = 0
		b.image = image
		b.total_frames = frames
		BaddieList.AddLast b
		Return b
	EndFunction
EndType
