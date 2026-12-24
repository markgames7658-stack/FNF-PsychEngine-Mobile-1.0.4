package states;

import backend.WeekData;
import flixel.addons.transition.FlxTransitionableState;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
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
	var menuBorders:Array<FlxSprite>;
	var menuClips:Array<FlxRect>;
	var minCamX:Float = 0;
	var maxCamX:Float = 0;
	var isSpreading:Bool = false;
	var isWideScreen:Bool = false;

	var pagesMenuItems:Array<Array<FlxSprite>> = new Array<Array<FlxSprite>>();
	var pagesMenuCallbacks:Array<Array<Dynamic>> = new Array<Array<Dynamic>>();
	var pagesMenuHitboxes:Array<Array<FlxObject>> = new Array<Array<FlxObject>>();
	var pagesMenuBorders:Array<Array<FlxSprite>> = new Array<Array<FlxSprite>>();
	var pagesMenuClips:Array<Array<FlxRect>> = new Array<Array<FlxRect>>();
	var pagesMenuOriginalX:Array<Array<Float>> = new Array<Array<Float>>();
	var pagesMenuBorderOriginalX:Array<Array<Float>> = new Array<Array<Float>>();
	var pagesMenuFullScale:Array<Array<Float>> = new Array<Array<Float>>();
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
	var baseY:Float = 360;
	var camMinOffset:Float = -10;
	var camMaxOffset:Float = 150;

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
			pagesMenuBorders.push(new Array<FlxSprite>());
			pagesMenuClips.push(new Array<FlxRect>());
			pagesMenuOriginalX.push(new Array<Float>());
			pagesMenuBorderOriginalX.push(new Array<Float>());
			pagesMenuFullScale.push(new Array<Float>());
			pagesMinCamX.push(0);
			pagesMaxCamX.push(0);
			pagesIsSpreading.push(false);
		}

		persistentUpdate = true;
		persistentDraw = true;
		super.create();

		FlxG.camera.bgColor = FlxColor.BLACK;

		bg = new FlxSprite().makeGraphic(Std.int(FlxG.width * 1.2), Std.int(FlxG.height * 1.1), FlxColor.BLACK);
		bg.scrollFactor.set(0, 0);
		bg.screenCenter();
		add(bg);

		var curtain1 = new FlxSprite(-FlxG.width * 0.1, 0).makeGraphic(Std.int(FlxG.width * 0.6), Std.int(FlxG.height * 1.1), FlxColor.BLACK);
		curtain1.scrollFactor.set(0, 0);
		add(curtain1);

		var curtain2 = new FlxSprite(FlxG.width / 2, 0).makeGraphic(Std.int(FlxG.width * 0.6), Std.int(FlxG.height * 1.1), FlxColor.BLACK);
		curtain2.scrollFactor.set(0, 0);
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

		createMenuItem('trophies', path + 'trophies', openTrophyState, 0.87, 1);
		createMenuItem('side', path + 'side', goToFreeplay, 0.87, 1);
		createMenuItem('credits', path + 'credits', goToCredits, 1.0, 1);
		createMenuItem('gallery', path + 'gallerylocked', interactLocked, 0.75, 1);

		createMenuItem('story', path + 'story', goToStory, 0.87, 0);
		createMenuItem('freeplay', path + 'firstfreeplay', interactLocked, 0.87, 0);
		createMenuItem('extras', path + 'extras', goToExtras, 1.0, 0);
		createMenuItem('options', path + 'options', goToOptions, 0.75, 0);

		if (isWideScreen) camMaxOffset += 400;

		positionMenuItems(0);
		positionMenuItems(1);

		for (p in 0...2)
		{
			var itemsList = pagesMenuItems.slice(p, p + 1).shift();
			var boxesList = pagesMenuHitboxes.slice(p, p + 1).shift();
			var bordersList = pagesMenuBorders.slice(p, p + 1).shift();
			var targetCam = (p == 0 ? camMain : camExtras);
			for (i in 0...itemsList.length)
			{
				itemsList.slice(i, i + 1).shift().cameras = [targetCam];
				var b = bordersList.slice(i, i + 1).shift();
				if (b != null) b.cameras = [targetCam];
				var box = boxesList.slice(i, i + 1).shift();
				box.cameras = [targetCam];
				if (p == 1) box.exists = false;
			}
		}

		applyActivePageData(0);

		selectedIndex = rememberedSelectedIndex;
		if (selectedIndex >= menuItems.length) selectedIndex = 0;

		setIdleState(false);

		camFollow.setPosition(FlxG.width / 2 + camMinOffset, baseY);
		camFollowExtras.setPosition(FlxG.width / 2 + camMinOffset, baseY);
		resetCamera(isSpreading, camMain, camFollow);
		resetCamera(pagesIsSpreading.slice(1, 2).shift(), camExtras, camFollowExtras);

		if (FlxG.sound.music == null)
			FlxG.sound.playMusic(Paths.music('freakyMenu'), 0.7);

		new FlxTimer().start(0.4, function(_:FlxTimer) { canNavigate = true; });
	}

	function applyActivePageData(page:Int):Void
	{
		menuItems = pagesMenuItems.slice(page, page + 1).shift();
		menuCallbacks = pagesMenuCallbacks.slice(page, page + 1).shift();
		menuHitboxes = pagesMenuHitboxes.slice(page, page + 1).shift();
		menuClips = pagesMenuClips.slice(page, page + 1).shift();
		menuBorders = pagesMenuBorders.slice(page, page + 1).shift();
		minCamX = pagesMinCamX.slice(page, page + 1).shift();
		maxCamX = pagesMaxCamX.slice(page, page + 1).shift();
		isSpreading = pagesIsSpreading.slice(page, page + 1).shift();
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

		pagesMenuFullScale.slice(page, page + 1).shift().push(item.scale.x);

		var cutLeft:Float = item.frameWidth / (isWideScreen ? 4.5 : 4.0);
		var cutRight:Float = cutLeft;

		switch (name)
		{
			case 'story', 'firststory': cutLeft = 20; cutRight += 50;
			case 'options', 'gallery': cutRight = 70;
			case 'credits': cutLeft -= 10; cutRight += 69;
			case 'extras': cutLeft -= 50; cutRight += 50;
			case 'side': cutLeft -= 20; cutRight += 43;
			case 'freeplay': cutLeft -= 20; cutRight += 100;
			default:
		}

		var clipW:Float = item.frameWidth - cutLeft - cutRight;
		var clipH:Float = item.frameHeight;

		var border = new FlxSprite(0, 0).makeGraphic(Std.int(item.frameWidth / 2), Std.int(item.frameHeight * 1.5), FlxColor.BLACK);
		border.angle = -11;
		border.scrollFactor.set(0.1, 0);

		var pBorders = pagesMenuBorders.slice(page, page + 1).shift();
		pBorders.push(border);
		pagesMenuClips.slice(page, page + 1).shift().push(new FlxRect(cutLeft, 0, clipW, clipH));

		var pItems = pagesMenuItems.slice(page, page + 1).shift();
		item.ID = pItems.length;
		item.scrollFactor.set(0.1, 0);

		var hitbox:FlxObject = new FlxObject(0, 0, item.frameWidth * 0.65 * item.scale.x, clipH * item.scale.y);
		hitbox.scrollFactor.set(0.1, 0);
		pagesMenuHitboxes.slice(page, page + 1).shift().push(hitbox);
		add(hitbox);

		pItems.push(item);
		pagesMenuCallbacks.slice(page, page + 1).shift().push(callback);

		add(item);
		add(border);
		if (name == 'options' || name == 'gallery')
		{
			border.destroy();
			pBorders.pop();
			pBorders.push(null);
		}
	}

	function positionMenuItems(page:Int):Void
	{
		var items = pagesMenuItems.slice(page, page + 1).shift();
		var hitboxes = pagesMenuHitboxes.slice(page, page + 1).shift();
		var borders = pagesMenuBorders.slice(page, page + 1).shift();
		var clips = pagesMenuClips.slice(page, page + 1).shift();

		var totalItems:Int = items.length;
		if (totalItems == 0) return;

		var totalSpriteWidth:Float = 0;
		var screenWidths:Array<Float> = new Array<Float>();

		for (i in 0...totalItems)
		{
			var itemRef = items.slice(i, i + 1).shift();
			var clipRef = clips.slice(i, i + 1).shift();
			var w:Float = clipRef.width * itemRef.scale.x;
			screenWidths.push(w);
			totalSpriteWidth += w;
		}

		var sidePadding:Float = -30;
		var availableWidth:Float = FlxG.width - (sidePadding * 2);
		var naturalWidth:Float = totalSpriteWidth + (30 * (totalItems - 1));
		var spreading:Bool = naturalWidth <= availableWidth;
		pagesIsSpreading.insert(page, spreading);

		var finalSpacing:Float = 30;
		var currentX:Float = page == 0 ? -100 : -35;

		if (spreading)
		{
			if (totalItems > 1)
				finalSpacing = Math.max(30, (availableWidth - totalSpriteWidth) / (totalItems - 1));
			currentX = sidePadding;
		}

		var origXArr = pagesMenuOriginalX.slice(page, page + 1).shift();
		var origBorderXArr = pagesMenuBorderOriginalX.slice(page, page + 1).shift();

selectItem(next, true, true); }
}
if (controls.ACCEPT && hasSelection) { confirmSelection(); return; }
var backPressed:Bool = controls.BACK;
#if android
if (FlxG.android.justReleased.BACK) backPressed = true;
#end
if (backPressed)
{
if (currentPage == 1) goBackToMain();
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