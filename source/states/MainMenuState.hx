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
		for (i in 0...totalItems)
		{
			var item = items.slice(i, i + 1).shift();
			var hitbox = hitboxes.slice(i, i + 1).shift();
			var border = borders.slice(i, i + 1).shift();
			var clip = clips.slice(i, i + 1).shift();
			var sx:Float = item.scale.x;
			var sy:Float = item.scale.y;
			var borderOffset:Float = 0;
			var hitboxOffsetX:Float = !spreading ? -155 : 20;
			var hitboxAdjustment:Float = 0;

			item.x = currentX - clip.x * sx;
			item.y = baseY - (item.height / 2);

			switch (i)
			{
				case 0:
					item.x += (page == 0 ? 13 : 55);
					borderOffset = (page == 0 ? 25 : -13);
				case 1:
					if (page == 0) item.x += 7;
					borderOffset = 25;
				case 2:
					item.x += (page == 0 ? 38 : 30);
					hitboxAdjustment -= (page == 0 ? 140 : 40);
					borderOffset = 57;
				case 3:
					item.x += (page == 1 ? 40 : 60);
			}

			if (border != null)
			{
				border.x = item.x + item.frameWidth - (border.width / 1.5) + borderOffset;
				border.screenCenter(Y);
			}

			var itemCenterX:Float = item.x + ((item.frameWidth * sx) / 2);
			hitbox.width = ((item.frameWidth * 0.65) * sx) + hitboxAdjustment;
			hitbox.height = clip.height * sy;
			hitbox.x = itemCenterX - (hitbox.width / 2) + hitboxOffsetX;
			hitbox.y = item.y + (clip.y * sy);

			origXArr.push(item.x);
			origBorderXArr.push(border != null ? border.x : 0);

			currentX += screenWidths.slice(i, i + 1).shift() + finalSpacing;
		}

		if (spreading)
		{
			pagesMinCamX.insert(page, FlxG.width / 2);
			pagesMaxCamX.insert(page, FlxG.width / 2);
		}
		else
		{
			var lastItem = items.slice(totalItems - 1, totalItems).shift();
			var lastClip = clips.slice(totalItems - 1, totalItems).shift();
			var minVal:Float = (FlxG.width / 2) + camMinOffset;
			var maxVal:Float = lastItem.x + ((lastClip.x + lastClip.width) * lastItem.scale.x) - (FlxG.width / 2) + camMaxOffset;
			if (maxVal < minVal) maxVal = minVal;
			pagesMinCamX.insert(page, minVal);
			pagesMaxCamX.insert(page, maxVal);
		}
	}

	function setIdleState(?doTween:Bool = true):Void
	{
		hasSelection = false;
		for (i in 0...menuItems.length)
		{
			var item = menuItems.slice(i, i + 1).shift();
			if (item != null)
			{
				item.animation.play('bright');
				updateItemScale(i, false, doTween);
			}
		}
		idleTimer.cancel();
	}

	function updateItemScale(index:Int, isSelected:Bool, ?doTween:Bool = true):Void
	{
		var item = menuItems.slice(index, index + 1).shift();
		if (item == null) return;
		var baseScale:Float = pagesMenuFullScale.slice(currentPage, currentPage + 1).shift().slice(index, index + 1).shift();
		var targetScale:Float = isSelected ? baseScale * 1.03 : baseScale;
		FlxTween.cancelTweensOf(item.scale);
		if (doTween)
			FlxTween.tween(item.scale, {x: targetScale, y: targetScale}, 0.3, {ease: FlxEase.circOut});
		else
			item.scale.set(targetScale, targetScale);
	}

	function selectItem(index:Int, playSound:Bool = true, ?moveCam:Bool = false):Void
	{
		if (index < 0 || index >= menuItems.length) return;
		hasSelection = true;
		selectedIndex = index;

		for (i in 0...menuItems.length)
		{
			var isThisSelected:Bool = (i == selectedIndex);
			var item = menuItems.slice(i, i + 1).shift();
			if (item != null)
			{
				item.animation.play(isThisSelected ? 'bright' : 'dark');
				updateItemScale(i, isThisSelected, true);
			}
		}

		if (moveCam && menuItems.length > 1)
		{
			var firstItem = menuItems.slice(0, 1).shift();
			var lastItem = menuItems.slice(menuItems.length - 1, menuItems.length).shift();
			var selected = menuItems.slice(selectedIndex, selectedIndex + 1).shift();
			var firstClip = menuClips.slice(0, 1).shift();
			var lastClip = menuClips.slice(menuClips.length - 1, menuClips.length).shift();
			var selClip = menuClips.slice(selectedIndex, selectedIndex + 1).shift();

			var firstCenter:Float = firstItem.x + firstClip.x * firstItem.scale.x + firstClip.width * firstItem.scale.x / 2;
			var lastCenter:Float = lastItem.x + lastClip.x * lastItem.scale.x + lastClip.width * lastItem.scale.x / 2;
			var selectedCenter:Float = selected.x + selClip.x * selected.scale.x + selClip.width * selected.scale.x / 2;
			

			var t:Float = (lastCenter != firstCenter) ? (selectedCenter - firstCenter) / (lastCenter - firstCenter) : 0;
			activeCamFollow().setPosition(FlxMath.lerp(minCamX, maxCamX, FlxMath.bound(t, 0, 1)), baseY);
		}

		if (playSound) FlxG.sound.play(Paths.sound('scrollMenu'));
		idleTimer.cancel();
		idleTimer.start(3.0, function(_:FlxTimer) { setIdleState(true); });
	}

	function confirmSelection():Void
	{
		if (!hasSelection || isBusy || isExiting || selectedIndex < 0 || selectedIndex >= menuItems.length) return;
		isBusy = true;
		canNavigate = false;
		idleTimer.cancel();
		var callback:Dynamic = menuCallbacks.slice(selectedIndex, selectedIndex + 1).shift();
		new FlxTimer().start(0.12, function(_:FlxTimer)
		{
			isBusy = false;
			rememberedSelectedIndex = selectedIndex;
			if (callback != null) callback();
		});
	}

	function goToStory():Void
	{
		FlxG.sound.play(Paths.sound('confirmMenu'));
		startExitState(function() { WeekData.reloadWeekFiles(true); MusicBeatState.switchState(new StoryMenuState()); });
	}

	function goToFreeplay():Void
	{
		FlxG.sound.play(Paths.sound('confirmMenu'));
		startExitState(function() { WeekData.reloadWeekFiles(false); MusicBeatState.switchState(new FreeplayState()); });
	}

	function goToOptions():Void
	{
		FlxG.sound.play(Paths.sound('confirmMenu'));
		startExitState(function() { OptionsState.onPlayState = false; MusicBeatState.switchState(new OptionsState()); });
	}

	function goToCredits():Void
	{
		FlxG.sound.play(Paths.sound('confirmMenu'));
		startExitState(function() { MusicBeatState.switchState(new CreditsState()); });
	}

	function openTrophyState():Void
	{
		#if ACHIEVEMENTS_ALLOWED
		FlxG.sound.play(Paths.sound('confirmMenu'));
		startExitState(function() { MusicBeatState.switchState(new AchievementsMenuState()); });
		#else
		interactLocked();
		#end
	}

	function interactLocked():Void
	{
		if (isBusy || isExiting) return;
		FlxG.sound.play(Paths.sound('cancelMenu'));
		camMain.shake(0.003, 0.1, null, true);
		camExtras.shake(0.003, 0.1, null, true);
		isBusy = false;
		canNavigate = true;
		isExiting = false;
	}

	function goToExtras():Void
	{
		if (isBusy || isExiting || currentPage != 0) return;
		FlxG.sound.play(Paths.sound('confirmMenu'));
		setIdleState(true);
		startPageTransition(1);
	}

	function goBackToMain():Void
	{
		if (isBusy || isExiting || currentPage != 1) return;
		FlxG.sound.play(Paths.sound('cancelMenu'));
		setIdleState(false);
		startPageTransition(0);
	}

	function startPageTransition(toPage:Int):Void
	{
		isBusy = true;
		canNavigate = false;
		idleTimer.cancel();
		if (toPage == 1) camExtras.visible = true;

		var goingForward:Bool = (toPage == 1);
		var hiddenPage:Int = goingForward ? 0 : 1;

		var hiddenItems = pagesMenuItems.slice(hiddenPage, hiddenPage + 1).shift();
		var hiddenHitboxes = pagesMenuHitboxes.slice(hiddenPage, hiddenPage + 1).shift();
		var hiddenBorders = pagesMenuBorders.slice(hiddenPage, hiddenPage + 1).shift();
		var hiddenOrigX = pagesMenuOriginalX.slice(hiddenPage, hiddenPage + 1).shift();
		var hiddenBorderOrigX = pagesMenuBorderOriginalX.slice(hiddenPage, hiddenPage + 1).shift();

		var revealedItems = pagesMenuItems.slice(toPage, toPage + 1).shift();
		var revealedBorders = pagesMenuBorders.slice(toPage, toPage + 1).shift();
		var revealedOrigX = pagesMenuOriginalX.slice(toPage, toPage + 1).shift();
		var revealedBorderOrigX = pagesMenuBorderOriginalX.slice(toPage, toPage + 1).shift();

		var c1StartX:Float = -FlxG.width * 0.1;
		var c2StartX:Float = FlxG.width / 2;
		var curtainMoveDist:Float = FlxG.width * 0.6;

		var easeCurtain = goingForward ? FlxEase.expoOut : FlxEase.expoIn;
		FlxTween.tween(bgCurtainBorders.slice(0, 1).shift(), {x: goingForward ? (c1StartX - curtainMoveDist) : c1StartX}, pageTransitionTime, {ease: easeCurtain});
		FlxTween.tween(bgCurtainBorders.slice(1, 2).shift(), {x: goingForward ? (c2StartX + curtainMoveDist) : c2StartX}, pageTransitionTime, {ease: easeCurtain});

		for (i in 0...hiddenItems.length)
		{
			var offset:Float = goingForward ? ((i < 2 ? -1 : 1) * pageSlideDistance) : 0;
			FlxTween.tween(hiddenItems.slice(i, i + 1).shift(), {x: hiddenOrigX.slice(i, i + 1).shift() + offset}, pageTransitionTime, {ease: FlxEase.quintIn});
			var hBorder = hiddenBorders.slice(i, i + 1).shift();
			if (hBorder != null)
				FlxTween.tween(hBorder, {x: hiddenBorderOrigX.slice(i, i + 1).shift() + offset}, pageTransitionTime, {ease: FlxEase.quintIn});
			hiddenHitboxes.slice(i, i + 1).shift().exists = false;
		}

		FlxTween.tween(camExtras, {zoom: goingForward ? 1.0 : 0.9}, pageTransitionTime, {ease: goingForward ? FlxEase.quintIn : FlxEase.expoOut});

		for (i in 0...revealedItems.length)
		{
			FlxTween.tween(revealedItems.slice(i, i + 1).shift(), {x: revealedOrigX.slice(i, i + 1).shift()}, pageTransitionTime, {ease: FlxEase.expoOut});
			var rBorder = revealedBorders.slice(i, i + 1).shift();
			if (rBorder != null)
				FlxTween.tween(rBorder, {x: revealedBorderOrigX.slice(i, i + 1).shift()}, pageTransitionTime, {ease: FlxEase.expoOut});
		}

		new FlxTimer().start(pageTransitionTime, function(_:FlxTimer)
		{
			currentPage = toPage;
			if (currentPage == 0) camExtras.visible = false;
			applyActivePageData(toPage);
			for (hitbox in menuHitboxes) hitbox.exists = true;
			selectedIndex = 0;
			activeCamFollow().setPosition(FlxG.width / 2 + camMinOffset, baseY);
			resetCamera(isSpreading, activeCamera(), activeCamFollow());
			setIdleState(false);
			isBusy = false;
			canNavigate = true;
		});
	}

	function cleanupCameras():Void
	{
		if (camMain != null) { FlxG.cameras.remove(camMain, true); camMain = null; }
		if (camExtras != null) { FlxG.cameras.remove(camExtras, true); camExtras = null; }
	}

	function startExitState(callback:Void->Void):Void
	{
		if (isExiting) return;
		isExiting = true;
		canNavigate = false;
		idleTimer.cancel();
persistentUpdate = false;
persistentDraw = false;
bgFront = new FlxSprite().makeGraphic(Std.int(FlxG.width * 1.1), Std.int(FlxG.height * 1.1), FlxColor.BLACK);
bgFront.scrollFactor.set(0, 0);
bgFront.screenCenter();
bgFront.alpha = 0;
bgFront.cameras = [camMain];
add(bgFront);
FlxTween.tween(bgFront, {alpha: 1}, 0.15, {
ease: FlxEase.cubeIn,
onComplete: function(_:FlxTween) { cleanupCameras(); callback(); }
});
}
function resetCamera(snap:Bool = true, ?cam:FlxCamera, ?follow:FlxObject):Void
{
if (cam == null) cam = FlxG.camera;
if (follow == null) follow = camFollow;
cam.follow(follow, null, 0.3);
if (snap) cam.snapToTarget();
}
function activeCamera():FlxCamera { return currentPage == 0 ? camMain : camExtras; }
function activeCamFollow():FlxObject { return currentPage == 0 ? camFollow : camFollowExtras; }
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
if (!hasSelection || i != selectedIndex) selectItem(i, true, true);
else confirmSelection();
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
if (!hasSelection || i != selectedIndex) selectItem(i, true, true);
else confirmSelection();
return;
}
}
}
#end
if (controls.UI_LEFT_P || controls.UI_UP_P)
{
var next:Int = selectedIndex - 1;
if (!hasSelection) selectItem(selectedIndex, true, true);
else { if (next < 0) next = menuItems.length - 1; selectItem(next, true, true); }
}
if (controls.UI_RIGHT_P || controls.UI_DOWN_P)
{
var next:Int = selectedIndex + 1;
if (!hasSelection) selectItem(selectedIndex, true, true);
else { if (next >= menuItems.length) next = 0; selectItem(next, true, true); }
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