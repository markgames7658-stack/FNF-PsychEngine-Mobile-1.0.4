package states;

import backend.WeekData;
import flixel.addons.transition.FlxTransitionableState;
import flixel.input.keyboard.FlxKey;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.graphics.frames.FlxFrame;
import flixel.group.FlxGroup;
import flixel.input.gamepad.FlxGamepad;
import flixel.FlxSprite;
import flixel.FlxG;
import flixel.math.FlxPoint;
import flixel.util.FlxColor;
import flixel.math.FlxMath;
import flixel.util.FlxTimer;
import flixel.FlxCamera;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import haxe.Json;
import openfl.Assets;
import openfl.display.Bitmap;
import openfl.display.BitmapData;
import shaders.ColorSwap;
import states.StoryMenuState;
import states.MainMenuState;
import states.RetroMainMenu;
import states.RetroTitleWarnings;

typedef TitleData =
{
	var titlex:Float;
	var titley:Float;
	var startx:Float;
	var starty:Float;
	var gfx:Float;
	var gfy:Float;
	var backgroundSprite:String;
	var bpm:Float;

	@:optional var animation:String;
	@:optional var dance_left:Array<Int>;
	@:optional var dance_right:Array<Int>;
	@:optional var idle:Bool;
}

class TitleState extends MusicBeatState
{
	public static var muteKeys:Array<FlxKey> = [FlxKey.ZERO];
	public static var volumeDownKeys:Array<FlxKey> = [FlxKey.NUMPADMINUS, FlxKey.MINUS];
	public static var volumeUpKeys:Array<FlxKey> = [FlxKey.NUMPADPLUS, FlxKey.PLUS];

	public static var initialized:Bool = false;
	public static var warningsShown:Bool = false;

	var credGroup:FlxGroup = new FlxGroup();
	var textGroup:FlxGroup = new FlxGroup();
	var blackScreen:FlxSprite;
	var credTextShit:Alphabet;
	var ngSpr:FlxSprite;

	var titleTextColors:Array<FlxColor> = [0xFF33FFFF, 0xFF3333CC];
	var titleTextAlphas:Array<Float> = [1, .64];

	var curWacky:Array<String> = [];
	var wackyImage:FlxSprite;

	#if TITLE_SCREEN_EASTER_EGG
	final easterEggKeys:Array<String> = ['SHADOW', 'RIVEREN', 'BBPANZU', 'PESSY'];
	final allowedKeys:String = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
	var easterEggKeysBuffer:String = '';
	#end

	override public function create():Void
	{
		Paths.clearStoredMemory();
		super.create();
		Paths.clearUnusedMemory();

		if(!initialized)
		{
			ClientPrefs.loadPrefs();
		}

		curWacky = FlxG.random.getObject(getIntroTextShit());
		if (curWacky == null) curWacky = ['VS RETROSPECTER', 'INFERNADISE'];

		if(!initialized)
		{
			if(FlxG.save.data != null && FlxG.save.data.fullscreen)
				FlxG.fullscreen = FlxG.save.data.fullscreen;

			persistentUpdate = true;
			persistentDraw = true;
		}

		if (FlxG.save.data.weekCompleted != null)
			StoryMenuState.weekCompleted = FlxG.save.data.weekCompleted;

		FlxG.mouse.visible = false;

		#if FREEPLAY
		MusicBeatState.switchState(new FreeplayState());
		#elseif CHARTING
		MusicBeatState.switchState(new ChartingState());
		#else
		if (!initialized && !warningsShown && (FlxG.save.data.retroTitleDisclaimer != true || FlxG.save.data.retroTitleDisclaimerSuggestive != true))
		{
			warningsShown = true;
			FlxTransitionableState.skipNextTransIn = true;
			FlxTransitionableState.skipNextTransOut = true;
			MusicBeatState.switchState(new RetroTitleWarnings());
			return;
		}

		if (FlxG.save.data.flashing == null)
		{
			FlxG.save.data.flashing = true;
			FlxG.save.flush();
		}

		startIntro();
		#end
	}

	var logoBl:FlxSprite;
	var gfDance:FlxSprite;
	var danceLeft:Bool = false;
	var titleText:FlxSprite;
	var swagShader:ColorSwap = null;

	function createWrathBackground():Void
	{
		var bg3 = new FlxSprite(-600, -500).loadGraphic(Paths.image('stages/Wrath/wrath_sky'));
		bg3.antialiasing = ClientPrefs.data.antialiasing;
		add(bg3);

		var bg = new FlxSprite(-100, -550);
		bg.frames = Paths.getSparrowAtlas('stages/Wrath/Vortex');
		bg.animation.addByPrefix('idle', 'Vortex', 24, true);
		bg.animation.play('idle', true);
		bg.scale.set(2, 2);
		bg.updateHitbox();
		bg.antialiasing = ClientPrefs.data.antialiasing;
		add(bg);

		var bg2 = new FlxSprite(-400, 50);
		bg2.frames = Paths.getSparrowAtlas('stages/Wrath/flames_colorchange');
		bg2.animation.addByPrefix('idle', 'Symbol 1 Instanz', 24, true);
		bg2.animation.play('idle', true);
		bg2.scale.set(1.3, 0.75);
		bg2.updateHitbox();
		bg2.antialiasing = ClientPrefs.data.antialiasing;
		add(bg2);

		var left = new FlxSprite(-400, -700).loadGraphic(Paths.image('stages/Wrath/wrath_runes2'));
		left.antialiasing = ClientPrefs.data.antialiasing;
		add(left);

		var right = new FlxSprite(-800, -500).loadGraphic(Paths.image('stages/Wrath/wrath_runes'));
		right.flipX = true;
		right.antialiasing = ClientPrefs.data.antialiasing;
		add(right);

		var floor = new FlxSprite(-700, 600);
		floor.frames = Paths.getSparrowAtlas('stages/Wrath/Ground');
		floor.animation.addByPrefix('idle', 'green', 24, true);
		floor.animation.play('idle', true);
		floor.scale.set(2.2, 1.9);
		floor.updateHitbox();
		floor.antialiasing = ClientPrefs.data.antialiasing;
		add(floor);

		var fg3 = new FlxSprite(800, 600);
		fg3.frames = Paths.getSparrowAtlas('stages/Wrath/HellCrack');
		fg3.animation.addByPrefix('idle', 'HellcrackBop', 24, true);
		fg3.animation.play('idle', true);
		fg3.antialiasing = ClientPrefs.data.antialiasing;
		add(fg3);

		var fg2 = new FlxSprite(-700, -300).loadGraphic(Paths.image('stages/Wrath/wrath_overlay'));
		fg2.antialiasing = ClientPrefs.data.antialiasing;
		add(fg2);

		var fg4 = new FlxSprite(-800, -700);
		fg4.frames = Paths.getSparrowAtlas('stages/Wrath/frontRocks');
		fg4.animation.addByPrefix('idle', 'green', 24, true);
		fg4.animation.play('idle', true);
		fg4.antialiasing = ClientPrefs.data.antialiasing;
		add(fg4);
	}

	function startIntro()
	{
		persistentUpdate = true;

		if (!initialized && FlxG.sound.music == null)
			FlxG.sound.playMusic(Paths.music('freakyMenu'), 0);

		loadJsonData();
		#if TITLE_SCREEN_EASTER_EGG easterEggData(); #end
		Conductor.bpm = musicBPM;

		createWrathBackground();

		logoBl = new FlxSprite(logoPosition.x, logoPosition.y);
		logoBl.frames = Paths.getSparrowAtlas('logoBumpin');
		logoBl.antialiasing = ClientPrefs.data.antialiasing;
		logoBl.animation.addByPrefix('bump', 'logo bumpin', 24, false);
		logoBl.animation.play('bump');
		logoBl.updateHitbox();

		gfDance = new FlxSprite(gfPosition.x, gfPosition.y);
		gfDance.antialiasing = ClientPrefs.data.antialiasing;

		if(ClientPrefs.data.shaders)
		{
			swagShader = new ColorSwap();
			gfDance.shader = swagShader.shader;
			logoBl.shader = swagShader.shader;
		}

		gfDance.frames = Paths.getSparrowAtlas(characterImage);

		if(!useIdle)
		{
			gfDance.animation.addByIndices('danceLeft', animationName, danceLeftFrames, "", 24, false);
			gfDance.animation.addByIndices('danceRight', animationName, danceRightFrames, "", 24, false);
			gfDance.animation.play('danceRight');
		}
		else
		{
			gfDance.animation.addByPrefix('idle', animationName, 24, false);
			gfDance.animation.play('idle');
		}

		gfDance.updateHitbox();
		gfDance.screenCenter();

		var animFrames:Array<FlxFrame> = [];
		titleText = new FlxSprite(enterPosition.x, enterPosition.y);
		titleText.frames = Paths.getSparrowAtlas('titleEnter');

		@:privateAccess
		{
			titleText.animation.findByPrefix(animFrames, "ENTER IDLE");
			titleText.animation.findByPrefix(animFrames, "ENTER FREEZE");
		}

		if (newTitle = animFrames.length > 0)
		{
			titleText.animation.addByPrefix('idle', "ENTER IDLE", 24);
			titleText.animation.addByPrefix('press', ClientPrefs.data.flashing ? "ENTER PRESSED" : "ENTER FREEZE", 24);
		}
		else
		{
			titleText.animation.addByPrefix('idle', "Press Enter to Begin", 24);
			titleText.animation.addByPrefix('press', "ENTER PRESSED", 24);
		}

		titleText.animation.play('idle');
		titleText.updateHitbox();

		blackScreen = new FlxSprite().makeGraphic(1, 1, FlxColor.BLACK);
		blackScreen.scale.set(FlxG.width, FlxG.height);
		blackScreen.updateHitbox();
		credGroup.add(blackScreen);

		credTextShit = new Alphabet(0, 0, "", true);
		credTextShit.screenCenter();
		credTextShit.visible = false;

		ngSpr = new FlxSprite(0, FlxG.height * 0.52).loadGraphic(Paths.image('newgrounds_logo'));
		ngSpr.visible = false;
		ngSpr.setGraphicSize(Std.int(ngSpr.width * 0.8));
		ngSpr.updateHitbox();
		ngSpr.screenCenter(X);
		ngSpr.antialiasing = ClientPrefs.data.antialiasing;

		add(gfDance);
		add(logoBl);
		add(titleText);
		add(credGroup);
		add(ngSpr);

		if (initialized)
			skipIntro();
		else
			initialized = true;
	}

	var characterImage:String = 'gfDanceTitle';
	var animationName:String = 'gfDance';

	var gfPosition:FlxPoint = FlxPoint.get(512, 40);
	var logoPosition:FlxPoint = FlxPoint.get(-150, -100);
	var enterPosition:FlxPoint = FlxPoint.get(100, 576);

	var useIdle:Bool = false;
	var musicBPM:Float = 102;
	var danceLeftFrames:Array<Int> = [];
	var danceRightFrames:Array<Int> = [];

	function loadJsonData()
	{
		if(Paths.fileExists('images/gfDanceTitle.json', TEXT))
		{
			var titleRaw:String = Paths.getTextFromFile('images/gfDanceTitle.json');

			if(titleRaw != null && titleRaw.length > 0)
			{
				try
				{
					var titleJSON:TitleData = tjson.TJSON.parse(titleRaw);
					gfPosition.set(titleJSON.gfx, titleJSON.gfy);
					logoPosition.set(titleJSON.titlex, titleJSON.titley);
					enterPosition.set(titleJSON.startx, titleJSON.starty);
					musicBPM = titleJSON.bpm;

					if(titleJSON.animation != null && titleJSON.animation.length > 0)
						animationName = titleJSON.animation;

					if(titleJSON.dance_left != null && titleJSON.dance_left.length > 0)
						danceLeftFrames = titleJSON.dance_left;

					if(titleJSON.dance_right != null && titleJSON.dance_right.length > 0)
						danceRightFrames = titleJSON.dance_right;

					useIdle = (titleJSON.idle == true);
				}
				catch(e:haxe.Exception)
				{
					trace('[WARN] Title JSON might broken, ignoring issue...\n${e.details()}');
				}
			}
		}
	}

	function easterEggData()
	{
		if (FlxG.save.data.psychDevsEasterEgg == null)
			FlxG.save.data.psychDevsEasterEgg = '';

		var easterEgg:String = FlxG.save.data.psychDevsEasterEgg;

FlxG.sound.play(Paths.sound('JinglePessy'));
default:
remove(ngSpr);
remove(credGroup);
FlxG.camera.flash(FlxColor.WHITE, 2);
skippedIntro = true;
FlxG.sound.playMusic(Paths.music('freakyMenu'), 0);
FlxG.sound.music.fadeIn(4, 0, 0.7);
return;
}
transitioning = true;
if(easteregg == 'SHADOW')
{
new FlxTimer().start(3.2, function(tmr:FlxTimer)
{
remove(ngSpr);
remove(credGroup);
FlxG.camera.flash(FlxColor.WHITE, 0.6);
transitioning = false;
});
}
else
{
remove(ngSpr);
remove(credGroup);
FlxG.camera.flash(FlxColor.WHITE, 3);
sound.onComplete = function()
{
FlxG.sound.playMusic(Paths.music('freakyMenu'), 0);
FlxG.sound.music.fadeIn(4, 0, 0.7);
transitioning = false;
#if ACHIEVEMENTS_ALLOWED
if(easteregg == 'PESSY')
Achievements.unlock('pessy_easter_egg');
#end
};
}
}
else #end
{
remove(ngSpr);
remove(credGroup);
FlxG.camera.flash(FlxColor.WHITE, 4);
var easteregg:String = FlxG.save.data.psychDevsEasterEgg;
if (easteregg == null) easteregg = '';
easteregg = easteregg.toUpperCase();
#if TITLE_SCREEN_EASTER_EGG
if(easteregg == 'SHADOW')
{
FlxG.sound.music.fadeOut();
if(FreeplayState.vocals != null)
FreeplayState.vocals.fadeOut();
}
#end
}
skippedIntro = true;
}
}
}