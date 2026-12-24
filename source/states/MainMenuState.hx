package states;

import backend.WeekData;
import flixel.addons.transition.FlxTransitionableState;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.effects.FlxFlicker;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.math.FlxMath;
import flixel.math.FlxRect;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import options.OptionsState;

class MainMenuState extends MusicBeatState
{
	public static var psychEngineVersion:String = '1.0.4';
	public static var rememberedSelectedIndex:Int = 0;

	var bg:FlxSprite;
	var bgFront:FlxSprite;
	var camFollow:FlxObject;
	var camFollowExtras:FlxObject;
	var bgCurtainBorders:Array<FlxSprite> = new Array<FlxSprite>();

	var menuItems:Array<FlxSprite>;
	var menuCallbacks:Array<Dynamic>;
	var menuHitboxes:Array<FlxObject>;
	var menuNames:Array<String>;
	var menuBorders:Array<FlxSprite>;
	var menuClips:Array<FlxRect>;
	var menuStartIndex:Int = -1;
	var minCamX:Float = 0;
	var maxCamX:Float = 0;
	var isSpreading:Bool = false;
	var isWideScreen:Bool = false;

	var pagesMenuItems:Array<Array<FlxSprite>> = new Array<Array<FlxSprite>>();
	var pagesMenuCallbacks:Array<Array<Dynamic>> = new Array<Array<Dynamic>>();
	var pagesMenuHitboxes:Array<Array<FlxObject>> = new Array<Array<FlxObject>>();
	var pagesMenuNames:Array<Array<String>> = new Array<Array<String>>();
	var pagesMenuBorders:Array<Array<FlxSprite>> = new Array<Array<FlxSprite>>();
	var pagesMenuClips:Array<Array<FlxRect>> = new Array<Array<FlxRect>>();
	var pagesMenuOriginalX:Array<Array<Float>> = new Array<Array<Float>>();
	var pagesMenuBorderOriginalX:Array<Array<Float>> = new Array<Array<Float>>();
	var pagesMenuFullScale:Array<Array<Float>> = new Array<Array<Float>>();
	var pagesMenuStartIndex:Array<Int> = new Array<Int>();
	var pagesMinCamX:Array<Float> = new Array<Float>();
	var pagesMaxCamX:Array<Float> = new Array<Float>();
	var pagesIsSpreading:Array<Bool> = new Array<Bool>();

	var currentPage:Int = 0;
	var camExtras:FlxCamera;
	var camMain:FlxCamera;
	var pageSlideDistance:Float;
	var pageTransitionTime:Float = 0.35;

	var selectedIndex:Int = 0;
	var canNavigate:Bool = false;
	var isBusy:Bool = false;
	var isExiting:Bool = false;
	var hasSelection:Bool = false;

	var idleTimer:FlxTimer;
	var idleTimeoutSeconds:Float = 3.0;

	var horizontalSpacing:Float = 30;
	var baseY:Float = 360;
	var camMinOffset:Float = -10;
	var camMaxOffset:Float = 150;
	var itemScrollFactorX:Float = 0.1;
	var itemScrollFactorY:Float = 0;

	override function create()
	{
		#if MODS_ALLOWED
		Mods.pushGlobalMods();
		#end
		Mods.loadTopMod();

		for (page in 0...2)
		{
			pagesMenuItems.push(new Array<FlxSprite>());
			pagesMenuCallbacks.push(new Array<Dynamic>());
			pagesMenuHitboxes.push(new Array<FlxObject>());
			pagesMenuNames.push(new Array<String>());
			pagesMenuBorders.push(new Array<FlxSprite>());
			pagesMenuClips.push(new Array<FlxRect>());
			pagesMenuOriginalX.push(new Array<Float>());
			pagesMenuBorderOriginalX.push(new Array<Float>());
			pagesMenuFullScale.push(new Array<Float>());
			pagesMenuStartIndex.push(-1);
			pagesMinCamX.push(0);
			pagesMaxCamX.push(0);
			pagesIsSpreading.push(false);
		}

		transIn = FlxTransitionableState.defaultTransIn;
		transOut = FlxTransitionableState.defaultTransOut;

		persistentUpdate = true;
		persistentDraw = true;

		super.create();

		FlxG.camera.bgColor = FlxColor.BLACK;

		bg = new FlxSprite();
		bg.makeGraphic(Std.int(FlxG.width * 1.2), Std.int(FlxG.height * 1.1), FlxColor.BLACK);
		bg.scrollFactor.set(0, 0);
		bg.updateHitbox();
		bg.screenCenter();
		add(bg);

		var curtain1 = new FlxSprite(-FlxG.width * 0.1, 0);
		curtain1.makeGraphic(Std.int(FlxG.width * 0.6), Std.int(FlxG.height * 1.1), FlxColor.BLACK);
		curtain1.scrollFactor.set(0, 0);
		curtain1.updateHitbox();
		add(curtain1);

		var curtain2 = new FlxSprite(FlxG.width / 2, 0);
		curtain2.makeGraphic(Std.int(FlxG.width * 0.6), Std.int(FlxG.height * 1.1), FlxColor.BLACK);
		curtain2.scrollFactor.set(0, 0);
		curtain2.updateHitbox();
		add(curtain2);

		bgCurtainBorders.push(curtain1);
		bgCurtainBorders.push(curtain2);

		camFollow = new FlxObject(0, 0, 1, 1);
		camFollowExtras = new FlxObject(0, 0, 1, 1);
		add(camFollow);
		add(camFollowExtras);

		idleTimer = new FlxTimer();
		pageSlideDistance = FlxG.width * 0.95;

		camExtras = new FlxCamera();
		camExtras.bgColor.alpha = 0;
		camExtras.zoom = 0.9;
		camExtras.visible = false;
		FlxG.cameras.add(camExtras, false);

		camMain = new FlxCamera();
		camMain.bgColor.alpha = 0;
		FlxG.cameras.add(camMain, false);

		curtain1.cameras = [camMain];
		curtain2.cameras = [camMain];

		var path:String = 'menus/mainmenu/';
		isWideScreen = FlxG.width > 1280;

		pagesMenuStartIndex.insert(1, members.length);
		createMenuItem('trophies', path + 'trophies', openTrophyState, 0.87, 1);
		createMenuItem('side', path + 'side', goToFreeplay, 0.87, 1);
		createMenuItem('credits', path + 'credits', goToCredits, 1.0, 1);
		createMenuItem('gallery', path + 'gallerylocked', interactLocked, 0.75, 1);

		pagesMenuStartIndex.insert(0, members.length);
		createMenuItem('story', path + 'story', goToStory, 0.87, 0);
		createMenuItem('freeplay', path + 'firstfreeplay', interactLocked, 0.87, 0);
		createMenuItem('extras', path + 'extras', goToExtras, 1.0, 0);
		createMenuItem('options', path + 'options', goToOptions, 0.75, 0);

		if (isWideScreen)
			camMaxOffset += 400;

		positionMenuItems(0);
		positionMenuItems(1);

		var extraItemsList = getPageSprites(1);
		var extraHitboxesList = getPageObjects(1);
		var extraBordersList = getPageBorders(1);
		for (i in 0...extraItemsList.length)
		{
			var extraItem = extraItemsList.slice(i, i + 1).shift();
			var extraHitbox = extraHitboxesList.slice(i, i + 1).shift();
			var extraBorder = extraBordersList.slice(i, i + 1).shift();

			extraItem.cameras = [camExtras];
			if (extraBorder != null) extraBorder.cameras = [camExtras];
			extraHitbox.cameras = [camExtras];
			extraHitbox.exists = false;
		}

		var mainItemsList = getPageSprites(0);
		var mainHitboxesList = getPageObjects(0);
		var mainBordersList = getPageBorders(0);
		for (i in 0...mainItemsList.length)
		{
			var mainItem = mainItemsList.slice(i, i + 1).shift();
			var mainHitbox = mainHitboxesList.slice(i, i + 1).shift();
			var mainBorder = mainBordersList.slice(i, i + 1).shift();

			mainItem.cameras = [camMain];
			if (mainBorder != null) mainBorder.cameras = [camMain];
			mainHitbox.cameras = [camMain];
		}

		applyActivePageData(0);

		selectedIndex = rememberedSelectedIndex;
		if (selectedIndex >= menuItems.length) selectedIndex = 0;

		setIdleState(false);

		camFollow.setPosition(FlxG.width / 2 + camMinOffset, baseY);
		camFollowExtras.setPosition(FlxG.width / 2 + camMinOffset, baseY);
		resetCamera(isSpreading, camMain, camFollow);
		resetCamera(getPageBool(1), camExtras, camFollowExtras);

		if (FlxG.sound.music == null)
			FlxG.sound.playMusic(Paths.music('freakyMenu'), 0.7);

		new FlxTimer().start(0.4, function(_:FlxTimer)
		{
			canNavigate = true;
		});
	}

	function getPageSprites(p:Int):Array<FlxSprite>
	{
		return pagesMenuItems.slice(p, p + 1).shift();
	}

	function getPageCallbacks(p:Int):Array<Dynamic>
	{
		return pagesMenuCallbacks.slice(p, p + 1).shift();
	}

	function getPageObjects(p:Int):Array<FlxObject>
	{
		return pagesMenuHitboxes.slice(p, p + 1).shift();
	}

	function getPageStrings(p:Int):Array<String>
	{
		return pagesMenuNames.slice(p, p + 1).shift();
	}

	function getPageBorders(p:Int):Array<FlxSprite>
	{
		return pagesMenuBorders.slice(p, p + 1).shift();
	}

	function getPageRects(p:Int):Array<FlxRect>
	{
		return pagesMenuClips.slice(p, p + 1).shift();
	}

	function getPageFloats(arr:Array<Array<Float>>, p:Int):Array<Float>
	{
		return arr.slice(p, p + 1).shift();
	}

	function getPageMinCam(p:Int):Float
	{
		return pagesMinCamX.slice(p, p + 1).shift();
	}

	function getPageMaxCam(p:Int):Float
	{
		return pagesMaxCamX.slice(p, p + 1).shift();
	}

	function getPageBool(p:Int):Bool
	{
		return pagesIsSpreading.slice(p, p + 1).shift();
	}

	function applyActivePageData(page:Int):Void
	{
		menuItems = getPageSprites(page);
		menuCallbacks = getPageCallbacks(page);
		menuHitboxes = getPageObjects(page);
		menuNames = getPageStrings(page);
		menuClips = getPageRects(page);
		menuBorders = getPageBorders(page);
		menuStartIndex = pagesMenuStartIndex.slice(page, page + 1).shift();
		minCamX = getPageMinCam(page);
		maxCamX = getPageMaxCam(page);
		isSpreading = getPageBool(page);
	}

	function createMenuItem(name:String, atlasPath:String, callback:Dynamic, sizeMult:Float, page:Int):Void
	{
		var item:FlxSprite = new FlxSprite(0, 0);
		item.frames = Paths.getSparrowAtlas(atlasPath);

		var upperName:String = name.toUpperCase();
		item.animation.addByPrefix('bright', upperName + 'BRIGHT', 24, true);
		item.animation.addByPrefix('dark', upperName + 'DARK', 24, true);
		item.animation.play('bright');
		item.antialiasing = ClientPrefs.data.antialiasing;
		item.setGraphicSize(Std.int(sizeMult * FlxG.height), Std.int(sizeMult * FlxG.height));
		item.updateHitbox();

		getPageFloats(pagesMenuFullScale, page).push(item.scale.x);

		var cutLeft:Float = item.frameWidth / (isWideScreen ? 4.5 : 4.0);
		var cutRight:Float = cutLeft;

		switch (name)
		{
			case 'story', 'firststory':
				cutLeft = 20;
				cutRight += 50;
			case 'options':
				cutRight = 70;
			case 'gallery':
				cutRight = 70;
			case 'credits':
				cutLeft -= 10;
				cutRight += 69;
			case 'extras':
				cutLeft -= 50;
				cutRight += 50;
			case 'side':
				cutLeft -= 20;
				cutRight += 43;
			case 'freeplay':
				cutLeft -= 20;
				cutRight += 100;
			default:
		}

		var clipW:Float = item.frameWidth - cutLeft - cutRight;
		var clipH:Float = item.frameHeight;

return currentPage == 0 ? camMain : camExtras;
}
function activeCamFollow():FlxObject
{
return currentPage == 0 ? camFollow : camFollowExtras;
}
override function update(elapsed:Float):Void
{
super.update(elapsed);
if (!canNavigate || isBusy || isExiting) return;
var activeCam = activeCamera();
#if mobile
for (touch in FlxG.touches.justStarted())
{
for (i in 0...menuHitboxes.length)
{
var hitbox = menuHitboxes.slice(i, i + 1).shift();
if (hitbox != null && hitbox.exists && touch.overlaps(hitbox, activeCam))
{
if (!hasSelection || i != selectedIndex)
selectItem(i, true, true);
else
confirmSelection();
return;
}
}
}
#else
if (FlxG.mouse.justPressed)
{
for (i in 0...menuHitboxes.length)
{
var hitbox = menuHitboxes.slice(i, i + 1).shift();
if (hitbox != null && hitbox.exists && FlxG.mouse.overlaps(hitbox, activeCam))
{
if (!hasSelection || i != selectedIndex)
selectItem(i, true, true);
else
confirmSelection();
return;
}
}
}
#end
if (controls.UI_LEFT_P || controls.UI_UP_P)
{
var next:Int = selectedIndex - 1;
if (!hasSelection)
selectItem(selectedIndex, true, true);
else
{
if (next < 0) next = menuItems.length - 1;
selectItem(next, true, true);
}
}
if (controls.UI_RIGHT_P || controls.UI_DOWN_P)
{
var next:Int = selectedIndex + 1;
if (!hasSelection)
selectItem(selectedIndex, true, true);
else
{
if (next >= menuItems.length) next = 0;
selectItem(next, true, true);
}
}
if (controls.ACCEPT && hasSelection)
{
confirmSelection();
return;
}
var backPressed:Bool = controls.BACK;
#if android
if (FlxG.android.justReleased.BACK)
backPressed = true;
#end
if (backPressed)
{
if (currentPage == 1)
goBackToMain();
else
{
canNavigate = false;
rememberedSelectedIndex = selectedIndex;
FlxG.sound.play(Paths.sound('cancelMenu'));
TitleState.initialized = false;
camMain.fade(0xFF000000, 0.15, false, function()
{
cleanupCameras();
MusicBeatState.switchState(new TitleState());
});
}
}
}
override function destroy():Void
{
cleanupCameras();
super.destroy();
}
}