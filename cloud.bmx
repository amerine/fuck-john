Rem
Cloud type for background decoration
EndRem

Type Cloud
	Field x#,y#,scale#

	Method Update()
		x:+RndFloat()
		'y:+RndFloat()
		If x>(ScreenWidth + 200) x=Rand(-600,0)
  EndMethod

  Method Draw()
		SetScale scale,scale
    DrawImage media_cloud,x,y
		SetScale 1,1
  EndMethod


  Function Create:Cloud( x#, y# )
		Local c:Cloud = New Cloud
		c.x= x
		c.y= y
		c.scale = Rnd(CLOUD_MIN_SCALE, CLOUD_MAX_SCALE)
		CloudList.AddLast c
		Return c
	EndFunction
EndType
