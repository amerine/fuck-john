Rem
A wonderful twist on the classic game for the enjoyment of John Barry
EndRem
Import "player.bmx"
Import "cloud.bmx"
Import "baddie.bmx"
Import "particle.bmx"

AppTitle = "Fuck You John"

SeedRnd MilliSecs()

Incbin "media/background.png"
Incbin "media/crosshair.png"
Incbin "media/score_box.png"
Incbin "media/cloud-2.png"
Incbin "media/jbarry.png"
Incbin "media/flying-john-2.png"
Incbin "media/purple_d.png"

Incbin "media/blast.wav"
Incbin "media/start_game.wav"


Global ScreenWidth = 1024
Global ScreenHeight = 768
Global ScreenWidthMid = ScreenWidth/2
Global ScreenHeightMid = ScreenHeight/2


Global media_background:TImage
Global media_crosshair:TImage
Global media_score_box:TImage
Global media_cloud:TImage
Global media_jbarry_mug:TImage
Global media_purple_d:TImage
Global media_flying_john:TImage

Global sound_blast:TSound
Global sound_start_music:TSound

Global MainPlayer:Player

Global JBarry_rotation:Float=0.0

' Debug mode
Global debug_mode:Int = False
Global fps_counter:Int = 0
Global fps_display:Int = 0
Global fps_timer:Int = 0

Global CloudList:TList  = New TList
Global BaddieList:TList = New TList


Global GameTimer= CreateTimer( TIMER_FREQUENCY )

MainPlayer = Player.Create()


'Game Vars
Global max_levels = 10

' === GAME CONSTANTS ===
' Configuration
Const TIMER_FREQUENCY:Int = 40
Const POINTS_PER_KILL:Int = 100
Const STARTING_BULLETS:Int = 3
Const MAX_BULLETS:Int = 3
Const MASK_COLOR_R:Int = 211
Const MASK_COLOR_G:Int = 20
Const MASK_COLOR_B:Int = 200
Const GRAPHICS_DEPTH:Int = 32
Const GRAPHICS_HERTZ:Int = 60

' Sprite dimensions and animation
Const FLYING_JOHN_WIDTH:Int = 165
Const FLYING_JOHN_HEIGHT:Int = 100
Const FLYING_JOHN_FRAMES:Int = 5

' Rendering scales
Const CROSSHAIR_SCALE:Float = 0.5
Const BADDIE_SCALE:Float = 0.7
Const PARTICLE_SCALE:Float = 0.1

' Collision detection scales
Const BADDIE_COLLISION_SCALE:Float = 0.7
Const CROSSHAIR_COLLISION_SCALE:Float = 0.5

' Particle physics
Const PARTICLE_GRAVITY:Float = 0.1
Const PARTICLE_MIN_VELOCITY:Float = -4.0
Const PARTICLE_MAX_VELOCITY:Float = 4.0

' Baddie behavior
Const BADDIE_BASE_SPEED:Float = 0.09
Const BADDIE_SPAWN_Y_OFFSET:Int = -100

' Cloud generation
Const CLOUD_MIN_COUNT:Int = 3
Const CLOUD_MAX_COUNT:Int = 7
Const CLOUD_MIN_SCALE:Float = 0.5
Const CLOUD_MAX_SCALE:Float = 1.7

' Animation
Const ROTATION_INCREMENT:Float = 5.0
Const MAX_ROTATION:Float = 360.0

' UI Positions
Const SCORE_BOX_X:Int = 890
Const SCORE_BOX_Y:Int = 738
Const HUD_Y:Int = 725

Graphics ScreenWidth,ScreenHeight,GRAPHICS_DEPTH,GRAPHICS_HERTZ,GRAPHICS_BACKBUFFER
SetMaskColor MASK_COLOR_R,MASK_COLOR_G,MASK_COLOR_B
HideMouse
AutoImageFlags MASKEDIMAGE|FILTEREDIMAGE|MIPMAPPEDIMAGE

LoadMedia()
t$="***** FUCK YOU JOHN BARRY *****"
t2$="This is a a game just for you"
w=TextWidth(t)
h=TextHeight(t)

w2=TextWidth(t2)
h2=TextWidth(t2)

r#=0

tim#=0

start_music=CueSound(sound_start_music)
ResumeChannel start_music

'"TITLE" screen for JOHN
While Not KeyHit(KEY_SPACE)
	tim :+ 2

	Cls
	
	If Rand (100) > 75
		p:Particle = Particle.Create (ScreenWidthMid, 0, media_purple_d)
		p:Particle = Particle.Create (GraphicsWidth()/4, 0, media_purple_d)
		p:Particle = Particle.Create (((ScreenWidthMid) + GraphicsWidth()/4), 0, media_purple_d)
	EndIf

	Particle.UpdateAll ()
	
	
	SetScale 1.5+1*Cos(tim), 1.5+1*Cos(tim)
	SetRotation jbarry_rotation
	SetColor 255,255,255
	DrawImage media_jbarry_mug,ScreenWidthMid/2,ScreenHeightMid
	SetRotation 0.0
	JBarry_rotation :+ ROTATION_INCREMENT
	If JBarry_rotation > MAX_ROTATION Then JBarry_rotation=0.0
		
	r:+2
	SetOrigin 512,384
	SetHandle w/2,h/2
	SetTransform r,2,5

	SetColor 0,0,255
	DrawRect 0,0,w,h
	SetColor 255,255,255
	DrawText t,0,0
	
	SetOrigin 512,460
	DrawText t2,0,0

	SetOrigin 0,0
	SetHandle 0,0	
	SetTransform 0,1,1
	
	
	SetTransform 0,1.5,1.5
	DrawText "Press Space to Continue", 370,720
	SetTransform 0,1,1
	
	Flip
Wend

FlushMouse()
StopChannel start_music

SetupClouds()

While Not KeyDown(KEY_ESCAPE)
  Cls

	' Debug mode toggle
	If KeyHit(KEY_D)
		debug_mode = Not debug_mode
		FlushKeys()
	EndIf

	' Level skip (debug only)
	If debug_mode And KeyHit(KEY_L)
		ChangeLevel()
		FlushKeys()
	EndIf

	SetupBaddies()
  	DrawLevel()
	DrawObjects()
	PlayerInput()
	DrawScore()
	DrawDebug()
	DrawMouse()

	' FPS counter
	fps_counter :+ 1
	If MilliSecs() - fps_timer >= 1000
		fps_display = fps_counter
		fps_counter = 0
		fps_timer = MilliSecs()
	EndIf

	WaitTimer GameTimer
  Flip
Wend
End


Function LoadMedia()
	AutoMidHandle True
	media_crosshair  = LoadImage("incbin::media/crosshair.png",-1)
	media_background = LoadImage("incbin::media/background.png")
	media_score_box  = LoadImage("incbin::media/score_box.png", -1)
	media_cloud      = LoadImage("incbin::media/cloud-2.png", -1)
	media_jbarry_mug = LoadImage("incbin::media/jbarry.png", -1)
	media_purple_d   = LoadImage("incbin::media/purple_d.png", -1)
	media_flying_john = LoadAnimImage("incbin::media/flying-john-2.png", FLYING_JOHN_WIDTH, FLYING_JOHN_HEIGHT, 0, FLYING_JOHN_FRAMES)
	
	sound_blast = LoadSound("incbin::media/blast.wav")
	sound_start_music = LoadSound("incbin::media/start_game.wav", SOUND_LOOP)
EndFunction

Function SetupBaddies()
	If MainPlayer.kills < MainPlayer.current_level
		If MainPlayer.currently_killing = False
			For b=1 To MainPlayer.current_level
				baddie.Create(Rand(ScreenWidth/3, (ScreenWidth/3)*2),ScreenHeight+BADDIE_SPAWN_Y_OFFSET,media_flying_john,FLYING_JOHN_FRAMES)
			Next
			MainPlayer.currently_killing = True
		EndIf
	EndIf
EndFunction

Function DrawLevel()
  'SetBlend SOLIDBLEND
  SetColor 255,255,255
  SetScale 1,1
  DrawImage media_background,ScreenWidthMid,ScreenHeightMid
	'SetBlend MASKBLEND
	DrawImage media_score_box, SCORE_BOX_X, SCORE_BOX_Y
EndFunction

Function DrawMouse()
	SetScale CROSSHAIR_SCALE, CROSSHAIR_SCALE
	DrawImage media_crosshair, MouseX(), MouseY()
	SetScale 1,1
EndFunction

Function PlayerInput()
	ResetCollisions
	If MouseHit(1)
		SetClsColor 255,255,255
		SetClsColor 0,0,0
		If MainPlayer.bullets > 0
			SetClsColor 255,255,255
			Cls
			SetClsColor 0,0,0
			PlaySound sound_blast
			Local b:Baddie
			For b=EachIn BaddieList
				If ImagesCollide2(b.image, b.x, b.y, b.frame,0,BADDIE_COLLISION_SCALE,BADDIE_COLLISION_SCALE,media_crosshair, MouseX(), MouseY(),0,0,CROSSHAIR_COLLISION_SCALE,CROSSHAIR_COLLISION_SCALE)
					MainPlayer.kills:+1
					MainPlayer.score = MainPlayer.score + POINTS_PER_KILL
					BaddieList.remove(b)
				EndIf
			Next
			MainPlayer.bullets = MainPlayer.bullets - 1
		EndIf
	EndIf

	If MouseHit(2)
		MainPlayer.bullets = MAX_BULLETS
	EndIf
	
	If MainPlayer.kills = MainPlayer.current_level
		ChangeLevel()
	EndIf

	If MainPlayer.missed >= MainPlayer.current_level
		GameOver()
	EndIf
EndFunction

Function DrawScore()
	SetTransform 0,2,2
	DrawText "LEVEL: " + MainPlayer.current_level, 250, HUD_Y
	DrawText "SCORE: " + MainPlayer.score, 770, HUD_Y

	For k=1 To MainPlayer.bullets
		DrawText "*", 10+(k*20), HUD_Y
	Next
EndFunction

Function DrawDebug()
	If Not debug_mode Return

	SetTransform 0,1.5,1.5
	SetColor 0,255,0

	' FPS Display
	DrawText "FPS: " + fps_display, 10, 40

	' Debug info
	DrawText "BADDIES: " + BaddieList.Count(), 10, 60
	DrawText "PARTICLES: " + Particle.ParticleList.Count(), 10, 80
	DrawText "MISSED: " + MainPlayer.missed, 10, 100

	' Controls
	SetTransform 0,1,1
	SetColor 255,255,0
	DrawText "DEBUG MODE (D: Toggle | L: Skip Level)", 10, 700
	SetColor 255,255,255

	' Draw hitboxes for baddies
	SetAlpha 0.3
	For Local b:Baddie = EachIn BaddieList
		SetColor 255,0,0
		DrawRect b.x - 50, b.y - 35, 100, 70
	Next
	SetAlpha 1.0
	SetColor 255,255,255

	SetTransform 0,1,1
EndFunction

Function GameOver()
	SetScale 4,5
	game_over$ = "GAME OVER"
	DrawText game_over, ScreenWidthMid-TextWidth(game_over)*2, ScreenHeightMid
	SetScale 1,1
	space_text$ = "Press Space to Start Over"
	DrawText space_text, ScreenWidthMid-TextWidth(space_text), 450
	If KeyHit(KEY_SPACE)
		ResetGame()
	EndIf
EndFunction

Function ResetGame()
	MainPlayer.score = 0
	MainPlayer.missed = 0
	MainPlayer.kills = 0
	MainPlayer.bullets = STARTING_BULLETS
	MainPlayer.current_level=1
	MainPlayer.currently_killing = False
	SetupBaddies()
EndFunction

Function ChangeLevel()
	MainPlayer.missed = 0
	MainPlayer.kills = 0
	MainPlayer.current_level:+1
	MainPlayer.bullets = STARTING_BULLETS
	MainPlayer.currently_killing = False
	SetupBaddies()
EndFunction

Function DrawObjects()
	Local c:Cloud
	For c=EachIn CloudList
		c.Update()
	Next
	
	For c=EachIn CloudList
		c.Draw()
	Next
	
	Local b:Baddie
	For b=EachIn BaddieList
		b.Update()
	Next
	
	For b=EachIn BaddieList
		b.Draw()
	Next
EndFunction

Function SetupClouds()
	Local a
	For a=0 Until Rand(CLOUD_MIN_COUNT, CLOUD_MAX_COUNT)
  		cloud.Create( Rand(-1000,0), Rand(340) )
	Next
EndFunction
