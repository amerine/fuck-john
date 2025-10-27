Rem
Particle type for visual effects
EndRem

Type Particle
	Global ParticleList:TList ' The list for all objects of this type...
	Global Gravity# = PARTICLE_GRAVITY

	Field x#
	Field y#
	Field xs#
	Field ys#
	Field r#,g#,b#

	Field rotation:Float

	Field image:TImage

	' The New method is called whenever one of these objects is created. If
	' the list hasn't yet been created, it's created here. The object is then
	' added to the list...

	Method New ()
		If ParticleList = Null
			ParticleList = New TList
		EndIf
		ParticleList.AddLast Self
	End Method

	Function Create:Particle (x, y, image:TImage)
		p:Particle = New Particle
		p.x = x
		p.y = y
		p.image = image
		p.rotation = Rand(0, MAX_ROTATION)
		p.xs = Rnd(PARTICLE_MIN_VELOCITY, PARTICLE_MAX_VELOCITY)
		p.ys = 0
		p.r = Rand(255)
		p.g = Rand(255)
		p.b = Rand(255)
		Return p
	End Function

	Function UpdateAll ()
		' Better check the list exists before trying to use it...
		If ParticleList = Null Return
			' Iterate through list...
			For p:Particle = EachIn ParticleList
				p.ys = p.ys + Gravity
				p.x = p.x + p.xs
				p.y = p.y + p.ys
				SetColor(p.r,p.g,p.b)
				'DrawRect p.x, p.y, 8, 8
				SetColor 255,255,255
				SetScale PARTICLE_SCALE, PARTICLE_SCALE
				SetRotation p.rotation
				DrawImage(p.image, p.x, p.y)
				SetRotation 0.0
				p.rotation :+ ROTATION_INCREMENT
				If p.rotation > MAX_ROTATION Then p.rotation=0.0
				' Properly remove particles that are offscreen to prevent memory leaks
				If p.y > GraphicsHeight()
					ParticleList.Remove(p)
				EndIf
			Next
		End Function
End Type
